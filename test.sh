#!/usr/bin/env bash
# Tests for the Carbon Emission Calculator command-line program.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="$ROOT_DIR/carbonemission.c"
BUILD_DIR="$(mktemp -d)"
PROGRAM="$BUILD_DIR/carbon-calculator"

cleanup() {
    rm -rf "$BUILD_DIR"
}
trap cleanup EXIT

if [[ ! -f "$SOURCE" ]]; then
    echo "ERROR: main.c was not found in $ROOT_DIR"
    exit 1
fi

CC="${CC:-gcc}"

echo "Compiling the C program..."
"$CC" -std=c11 -Wall -Wextra -pedantic "$SOURCE" -o "$PROGRAM" -lm

assert_contains() {
    local output="$1"
    local expected="$2"
    local description="$3"

    if ! grep -Fq "$expected" <<< "$output"; then
        echo "FAIL: $description"
        echo "Expected to find: $expected"
        echo "Actual output:"
        echo "$output"
        exit 1
    fi

    echo "PASS: $description"
}

assert_fails() {
    local description="$1"
    shift

    if "$PROGRAM" "$@" >"$BUILD_DIR/stdout.txt" 2>"$BUILD_DIR/stderr.txt"; then
        echo "FAIL: $description (program unexpectedly succeeded)"
        exit 1
    fi

    echo "PASS: $description"
}

echo
echo "Running command-line tests..."

# One car trip: 153.3 g/km * 10 km = 1.533 kg.
output="$("$PROGRAM" 1 1 10)"
assert_contains "$output" "1.533  kg CO2e per day" "one car trip calculation"

# Two trips: (153.3 * 10) + (35 * 20) = 2233 g = 2.233 kg.
output="$("$PROGRAM" 2 1 10 2 20)"
assert_contains "$output" "2.233  kg CO2e per day" "multiple trips calculation"

# Bicycle/walking has a zero emission factor.
output="$("$PROGRAM" 1 4 25)"
assert_contains "$output" "0.000  kg CO2e per day" "bicycle/walking calculation"

# A zero-distance trip should also produce zero emissions.
output="$("$PROGRAM" 1 5 0)"
assert_contains "$output" "0.000  kg CO2e per day" "zero-distance calculation"

# Invalid command-line arguments should be rejected.
assert_fails "reject zero trips" 0
assert_fails "reject an invalid transport option" 1 6 10
assert_fails "reject a negative distance" 1 1 -10
assert_fails "reject a non-numeric distance" 1 1 abc
assert_fails "reject a missing trip argument" 1 1

echo
echo "All command-line tests passed."
