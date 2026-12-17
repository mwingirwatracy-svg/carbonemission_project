#!/usr/bin/env python3
"""Tiny web server for the Carbon Emission Calculator.

Serves index.html and forwards browser calculations to the C program running
inside the Docker image built from this project.
"""

from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path
import json
import re
import subprocess

HOST = "127.0.0.1"
PORT = int(__import__("os").environ.get("PORT", "8000"))
PROJECT_DIR = Path(__file__).resolve().parent
HTML_FILE = PROJECT_DIR / "index.html"
DOCKER_IMAGE = "carbonemission:1.0"
MAX_TRIPS = 50
TIMEOUT_SECONDS = 20


class RequestHandler(BaseHTTPRequestHandler):
    def send_json(self, status, payload):
        body = json.dumps(payload).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path not in ("/", "/index.html"):
            self.send_error(404, "Page not found")
            return

        try:
            html = HTML_FILE.read_bytes()
        except OSError:
            self.send_error(500, "Could not read index.html")
            return

        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(html)))
        self.end_headers()
        self.wfile.write(html)

    def do_POST(self):
        if self.path != "/calculate":
            self.send_json(404, {"error": "Endpoint not found"})
            return

        try:
            content_length = int(self.headers.get("Content-Length", "0"))
            if content_length <= 0 or content_length > 20_000:
                raise ValueError("Invalid request size")
            data = json.loads(self.rfile.read(content_length))
            if not isinstance(data, dict):
                raise ValueError("Request body must be a JSON object.")

            trips = data.get("trips")

            if not isinstance(trips, list) or not 1 <= len(trips) <= MAX_TRIPS:
                raise ValueError(f"Enter between 1 and {MAX_TRIPS} trips.")

            # The C program reads: number of trips, then a mode (1-5) and
            # distance for each trip. Each answer is sent on its own line.
            answers = [str(len(trips))]
            for trip in trips:
                if not isinstance(trip, dict):
                    raise ValueError("Each trip must be a JSON object.")

                mode = trip.get("mode")
                distance = trip.get("distance")

                if isinstance(mode, bool) or not isinstance(mode, int) or mode not in range(1, 6):
                    raise ValueError("Each transport mode must be an integer from 1 to 5.")
                if isinstance(distance, bool) or not isinstance(distance, (int, float)):
                    raise ValueError("Each distance must be a number.")
                if distance < 0 or distance != distance or distance == float("inf"):
                    raise ValueError("Distances must be finite, non-negative numbers.")

                answers.extend((str(mode), str(distance)))

            completed = subprocess.run(
                ["docker", "run", "--rm", "-i", DOCKER_IMAGE],
                input=("\n".join(answers) + "\n").encode("utf-8"),
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                timeout=TIMEOUT_SECONDS,
                check=False,
            )

            output = completed.stdout.decode("utf-8", errors="replace")
            if completed.returncode != 0:
                detail = completed.stderr.decode("utf-8", errors="replace").strip()
                self.send_json(500, {
                    "error": "The calculator container failed. Make sure Docker is running and the image is built.",
                    "details": detail[-1000:],
                })
                return

            # Extract the four totals printed by the existing C program.
            labels = ("day", "week", "month", "year")
            results = {}
            for label in labels:
                match = re.search(
                    rf"([0-9]+(?:\.[0-9]+)?)\s+kg CO2e per {label}",
                    output,
                    flags=re.IGNORECASE,
                )
                if not match:
                    self.send_json(500, {
                        "error": "Could not read the results from the C program.",
                        "details": output[-1500:],
                    })
                    return
                results[label] = float(match.group(1))

            self.send_json(200, {"results": results, "unit": "kg CO2e"})
        except (ValueError, TypeError, json.JSONDecodeError) as error:
            self.send_json(400, {"error": str(error)})
        except subprocess.TimeoutExpired:
            self.send_json(504, {"error": "The calculator took too long to respond."})
        except FileNotFoundError:
            self.send_json(500, {"error": "Docker CLI was not found. Install Docker and make sure it is on PATH."})

    def log_message(self, format_string, *args):
        print("%s - %s" % (self.client_address[0], format_string % args))


if __name__ == "__main__":
    print(f"Carbon Emission Calculator server: http://{HOST}:{PORT}")
    print(f"Using Docker image: {DOCKER_IMAGE}")
    HTTPServer((HOST, PORT), RequestHandler).serve_forever()
