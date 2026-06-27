#!/bin/bash
set -e

VENV=/src/.venv
REQ_HASH_FILE="$VENV/requirements.sha256"

if [ ! -f "$VENV/bin/activate" ]; then
    echo "==> First run: setting up Python virtual environment..."
    python3 -m venv "$VENV"
fi

# Re-run pip whenever requirements.txt changes (hash mismatch or no hash yet).
if ! sha256sum --status -c "$REQ_HASH_FILE" 2>/dev/null; then
    echo "==> Installing Python dependencies..."
    "$VENV/bin/pip" install -r /src/requirements.txt
    sha256sum /src/requirements.txt > "$REQ_HASH_FILE"
fi

# shellcheck disable=SC1091
source "$VENV/bin/activate"

exec "$@"
