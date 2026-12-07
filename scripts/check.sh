#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

echo "1. Running Python unit tests..."
python3 -m unittest discover -s tests -v

echo "2. Validating JSON templates and examples..."
python3 -m json.tool templates/profile.example.json > /dev/null
python3 -m json.tool examples/acme-app/profile.json > /dev/null

echo "3. Checking installer shell syntax..."
bash -n install.sh

echo "All checks passed."
