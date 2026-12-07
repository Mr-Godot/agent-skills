#!/usr/bin/env bash
set -euo pipefail
AUTH_MODE="${COLAB_AUTH_MODE:-oauth2}"
colab --auth="$AUTH_MODE" usage
echo "---"
colab --auth="$AUTH_MODE" sessions
