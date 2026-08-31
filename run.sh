#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

if grep -q "CHANGE_ME" wsgidav.yaml; then
    echo "ERROR: set a real password in wsgidav.yaml (currently CHANGE_ME)" >&2
    exit 1
fi

mkdir -p share
exec uv run wsgidav -c wsgidav.yaml
