#!/bin/sh

set -e

choose_python() {
  for candidate in python3.10 python3.11 python3; do
    if command -v "$candidate" >/dev/null 2>&1; then
      printf '%s' "$candidate"
      return 0
    fi
  done
  return 1
}

PY_BIN="$(choose_python || true)"
if [ -z "$PY_BIN" ]; then
  echo "Python 3.10+ is required. Install Python 3.10 or 3.11 and retry."
  exit 1
fi

"$PY_BIN" -m venv .venv
echo "Created .venv with $PY_BIN"
