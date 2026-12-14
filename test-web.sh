#!/usr/bin/env bash
# Basic smoke test for the Python website server.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOST="${TEST_HOST:-127.0.0.1}"
PORT="${PORT:-8000}"
URL="http://${HOST}:${PORT}/"
LOG_FILE="$(mktemp)"

cleanup() {
    if [[ -n "${SERVER_PID:-}" ]]; then
        kill "$SERVER_PID" 2>/dev/null || true
        wait "$SERVER_PID" 2>/dev/null || true
    fi
    rm -f "$LOG_FILE"
}
trap cleanup EXIT

if [[ ! -f "$ROOT_DIR/server.py" ]]; then
    echo "ERROR: server.py was not found in $ROOT_DIR"
    exit 1
fi

if [[ ! -f "$ROOT_DIR/index.html" ]]; then
    echo "ERROR: index.html was not found in $ROOT_DIR"
    exit 1
fi

echo "Starting the website server..."
cd "$ROOT_DIR"
SERVER_PID=$!

# Give the server up to 30 seconds to become available.
ready=0
for attempt in $(seq 1 30); do
    if curl --silent --fail "$URL" -o /tmp/carbon-website-test.html; then
        ready=1
        break
    fi

    if ! kill -0 "$SERVER_PID" 2>/dev/null; then
        echo "FAIL: server.py exited before becoming available."
        cat "$LOG_FILE"
        exit 1
    fi

    sleep 1
done

if [[ "$ready" -ne 1 ]]; then
    echo "FAIL: website did not respond at $URL"
    cat "$LOG_FILE"
    exit 1
fi

if [[ ! -s /tmp/carbon-website-test.html ]]; then
    echo "FAIL: website returned an empty response."
    exit 1
fi

if ! grep -Eqi '<html([[:space:]>])' /tmp/carbon-website-test.html; then
    echo "FAIL: response does not appear to contain an HTML document."
    cat /tmp/carbon-website-test.html
    exit 1
fi

rm -f /tmp/carbon-website-test.html
echo "PASS: website server starts and serves an HTML page at $URL"
