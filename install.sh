#!/usr/bin/env bash
# Install AI_skill customizations (skills, rules, hooks) and optional plugins
# into ~/.gemini/config on Linux / macOS.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$HOME/.gemini/config"

SKIP_UA=false
WITH_GRAPHIFY=false
UA_UPDATE=false

usage() {
  cat <<USAGE
Install AI_skill customizations into ${CONFIG_DIR}.

Usage:
  $(basename "$0") [options]

Options:
  --skip-understand-anything  Skip installing the Understand-Anything plugin
  --with-graphify             Also install Graphify CLI via install_graphify.sh
  --update                    Update Understand-Anything checkout and rebuild core
  -h, --help                  Show this help message
USAGE
}

parse_args() {
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --skip-understand-anything)
        SKIP_UA=true
        ;;
      --with-graphify)
        WITH_GRAPHIFY=true
        ;;
      --update)
        UA_UPDATE=true
        ;;
      -h|--help)
        usage
        exit 0
        ;;
      *)
        echo "Error: Unknown option: $1" >&2
        usage >&2
        exit 1
        ;;
    esac
    shift
  done
}

main() {
  parse_args "$@"

  echo "-> Copying skills, rules, hooks, and hooks.json to ${CONFIG_DIR}..."
  mkdir -p "$CONFIG_DIR"
  cp -a "$SCRIPT_DIR/skills" "$SCRIPT_DIR/rules" "$SCRIPT_DIR/hooks" "$SCRIPT_DIR/hooks.json" "$CONFIG_DIR/"
  chmod +x "$CONFIG_DIR/hooks/"*.py
  if compgen -G "$CONFIG_DIR/skills/graphify/scripts/*.sh" >/dev/null; then
    chmod +x "$CONFIG_DIR/skills/graphify/scripts/"*.sh
  fi

  if [[ "$SKIP_UA" == false ]]; then
    if [[ "$UA_UPDATE" == true ]]; then
      "$SCRIPT_DIR/scripts/install-understand-anything.sh" --update
    else
      "$SCRIPT_DIR/scripts/install-understand-anything.sh"
    fi
  fi

  if [[ "$WITH_GRAPHIFY" == true ]]; then
    "$CONFIG_DIR/skills/graphify/scripts/install_graphify.sh"
  fi

  echo "All requested AI_skill components installed."
}

main "$@"
