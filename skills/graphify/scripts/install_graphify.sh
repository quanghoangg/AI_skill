#!/usr/bin/env bash
set -euo pipefail

# Isolated installer for Graphify CLI (`graphifyy`) using Python 3.11+ venv.
# Usage: install_graphify.sh [--all]

INSTALL_EXTRAS=""
if [[ "${1:-}" == "--all" ]]; then
  INSTALL_EXTRAS="[all]"
fi

VENV_DIR="${HOME}/.local/share/graphify/venv"
BIN_DIR="${HOME}/.local/bin"
TARGET_LINK="${BIN_DIR}/graphify"

# Pick the newest compatible Python (3.11 - 3.14)
PYTHON_BIN=""
for candidate in python3.12 python3.13 python3.11 python3.14 python3; do
  if command -v "$candidate" >/dev/null 2>&1; then
    if "$candidate" -c 'import sys; exit(0 if (3, 11) <= sys.version_info[:2] <= (3, 14) else 1)' 2>/dev/null; then
      PYTHON_BIN="$(command -v "$candidate")"
      break
    fi
  fi
done

if [[ -z "$PYTHON_BIN" ]]; then
  echo "Error: Python 3.11–3.14 is required for graphifyy, but none was found." >&2
  exit 1
fi

echo "Using Python: $($PYTHON_BIN --version) ($PYTHON_BIN)"
mkdir -p "$(dirname "$VENV_DIR")" "$BIN_DIR"

if [[ ! -d "$VENV_DIR" ]]; then
  echo "Creating virtualenv at $VENV_DIR..."
  "$PYTHON_BIN" -m venv "$VENV_DIR"
fi

echo "Installing graphifyy${INSTALL_EXTRAS}..."
"$VENV_DIR/bin/pip" install --upgrade pip
"$VENV_DIR/bin/pip" install --upgrade "graphifyy${INSTALL_EXTRAS}"

if [[ ! -x "$VENV_DIR/bin/graphify" ]]; then
  echo "Error: graphify binary not found at $VENV_DIR/bin/graphify" >&2
  exit 1
fi

ln -sf "$VENV_DIR/bin/graphify" "$TARGET_LINK"
echo "Linked $TARGET_LINK -> $VENV_DIR/bin/graphify"

echo "Verifying installation..."
"$TARGET_LINK" --help >/dev/null
echo "Graphify installed successfully! Run 'graphify .' inside a project to build graphify-out/."
