#!/usr/bin/env bash
# Install, update, or unlink KnowifyLab/Understand-Anything as a native
# Antigravity global plugin on Linux / macOS without requiring root privileges.

set -euo pipefail

UA_REPO_URL="${UA_REPO_URL:-https://github.com/KnowifyLab/Understand-Anything.git}"
UA_DIR="${UA_DIR:-$HOME/.understand-anything/repo}"
NODE_VERSION="${NODE_VERSION:-22.24.0}"
PNPM_VERSION="${PNPM_VERSION:-10.6.2}"

PLUGIN_LINK="$HOME/.understand-anything-plugin"
AGY_PLUGIN_LINK="$HOME/.gemini/config/plugins/understand-anything"
ORIG_PATH="$PATH"
MODE="install"
OS=""
ARCH=""

usage() {
  cat <<USAGE
Install Understand-Anything as a native Antigravity plugin.

Usage:
  $(basename "$0")              Install or verify idempotently
  $(basename "$0") --update     Pull latest upstream changes and rebuild core
  $(basename "$0") --uninstall  Remove plugin symlinks (keeps repo checkout)
  $(basename "$0") -h, --help   Show this help message

Environment variables:
  UA_REPO_URL   Repository URL (default: ${UA_REPO_URL})
  UA_DIR        Checkout path  (default: ${UA_DIR})
  NODE_VERSION  Node.js version when auto-installing (default: ${NODE_VERSION})
  PNPM_VERSION  pnpm version when auto-installing    (default: ${PNPM_VERSION})
USAGE
}

detect_platform() {
  local kernel machine
  kernel="$(uname -s)"
  machine="$(uname -m)"

  case "$kernel" in
    Linux)  OS="linux" ;;
    Darwin) OS="darwin" ;;
    *)
      echo "Error: Unsupported OS: ${kernel} (supported: Linux, Darwin)" >&2
      exit 1
      ;;
  esac

  case "$machine" in
    x86_64|amd64)  ARCH="x64" ;;
    aarch64|arm64) ARCH="arm64" ;;
    *)
      echo "Error: Unsupported architecture: ${machine} (supported: x86_64, arm64)" >&2
      exit 1
      ;;
  esac
}

major_version() {
  local raw="$1"
  raw="${raw#v}"
  printf '%s\n' "${raw%%.*}"
}

ensure_node() {
  mkdir -p "$HOME/.local/bin"
  export PATH="$HOME/.local/bin:$PATH"

  if command -v node >/dev/null 2>&1; then
    local ver major
    ver="$(node -v)"
    major="$(major_version "$ver")"
    if [[ "$major" =~ ^[0-9]+$ ]] && (( major >= 22 )); then
      echo "-> Using existing Node.js ${ver} ($(command -v node))"
      return 0
    fi
    echo "-> Existing Node.js ${ver} is older than v22; installing v${NODE_VERSION} in user-space..."
  else
    echo "-> Node.js not found; installing v${NODE_VERSION} in user-space..."
  fi

  local node_dir="$HOME/.local/share/node-v22"
  local url="https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-${OS}-${ARCH}.tar.gz"
  mkdir -p "$node_dir"
  curl -fsSL "$url" | tar -xz --strip-components=1 -C "$node_dir"

  ln -sfn "$node_dir/bin/node" "$HOME/.local/bin/node"
  ln -sfn "$node_dir/bin/npm" "$HOME/.local/bin/npm"
  ln -sfn "$node_dir/bin/npx" "$HOME/.local/bin/npx"
  ln -sfn "$node_dir/bin/corepack" "$HOME/.local/bin/corepack"
  echo "-> Installed Node.js $(node -v) at ${node_dir}"
}

ensure_pnpm() {
  if command -v pnpm >/dev/null 2>&1; then
    local ver major
    ver="$(pnpm -v 2>/dev/null || true)"
    major="$(major_version "$ver")"
    if [[ "$major" =~ ^[0-9]+$ ]] && (( major >= 10 )); then
      echo "-> Using existing pnpm ${ver} ($(command -v pnpm))"
      return 0
    fi
    echo "-> Existing pnpm ${ver:-unknown} is older than v10; installing v${PNPM_VERSION}..."
  else
    echo "-> pnpm not found; installing standalone pnpm v${PNPM_VERSION}..."
  fi

  # pnpm release assets label macOS as "macos" instead of Node's "darwin".
  local pnpm_os="$OS"
  if [[ "$OS" == "darwin" ]]; then
    pnpm_os="macos"
  fi

  local pnpm_dir="$HOME/.local/share/pnpm-bin"
  local url="https://github.com/pnpm/pnpm/releases/download/v${PNPM_VERSION}/pnpm-${pnpm_os}-${ARCH}"
  mkdir -p "$pnpm_dir"
  curl -fsSL "$url" -o "$pnpm_dir/pnpm"
  chmod +x "$pnpm_dir/pnpm"
  ln -sfn "$pnpm_dir/pnpm" "$HOME/.local/bin/pnpm"
  echo "-> Installed pnpm $(pnpm -v) at ${pnpm_dir}/pnpm"
}

sync_repo() {
  if [[ ! -d "$UA_DIR/.git" ]]; then
    echo "-> Cloning ${UA_REPO_URL} -> ${UA_DIR}"
    mkdir -p "$(dirname "$UA_DIR")"
    git clone --depth 1 "$UA_REPO_URL" "$UA_DIR"
    return 0
  fi

  if [[ "$MODE" == "update" ]]; then
    echo "-> Updating checkout at ${UA_DIR}"
    git -C "$UA_DIR" pull --ff-only
  else
    echo "-> Reusing existing checkout at ${UA_DIR}"
  fi
}

build_core() {
  local check_script="$UA_DIR/understand-anything-plugin/scripts/check-core-build.mjs"
  if [[ "$MODE" != "update" ]] && node "$check_script" >/dev/null 2>&1; then
    echo "-> Plugin core build is already current; skipping install/rebuild."
    return 0
  fi

  echo "-> Installing @understand-anything/core and @understand-anything/skill dependencies..."
  export HTTPS_PROXY="${HTTPS_PROXY:-${https_proxy:-}}"
  export HTTP_PROXY="${HTTP_PROXY:-${http_proxy:-}}"
  export NO_PROXY="${NO_PROXY:-${no_proxy:-}}"
  # Avoid corepack auto-downloading another pnpm version inside corporate proxies.
  export pnpm_config_manage_package_manager_versions=false

  (
    cd "$UA_DIR"
    pnpm install \
      --filter @understand-anything/core... \
      --filter @understand-anything/skill \
      --frozen-lockfile \
      --prefer-offline \
      --network-concurrency=4 \
      --fetch-timeout=20000 \
      --fetch-retries=3 \
      --fetch-retry-mintimeout=1000 \
      --fetch-retry-maxtimeout=3000
    pnpm --filter @understand-anything/core build
    node "$check_script"
  )
}

link_and_validate() {
  local plugin_src="$UA_DIR/understand-anything-plugin"
  mkdir -p "$HOME/.gemini/config/plugins"
  ln -sfn "$plugin_src" "$PLUGIN_LINK"
  ln -sfn "$plugin_src" "$AGY_PLUGIN_LINK"
  echo "-> Linked ${PLUGIN_LINK} -> ${plugin_src}"
  echo "-> Linked ${AGY_PLUGIN_LINK} -> ${plugin_src}"

  if command -v agy >/dev/null 2>&1; then
    echo "-> Validating Antigravity plugin..."
    agy plugin validate "$AGY_PLUGIN_LINK"
  else
    echo "-> 'agy' CLI not found; skipped plugin validation."
  fi

  case ":${ORIG_PATH}:" in
    *":${HOME}/.local/bin:"*) ;;
    *)
      echo "Note: add 'export PATH=\"\$HOME/.local/bin:\$PATH\"' to your shell profile."
      ;;
  esac
}

uninstall_links() {
  for link in "$AGY_PLUGIN_LINK" "$PLUGIN_LINK"; do
    if [[ -L "$link" ]]; then
      rm -f "$link"
      echo "-> Removed symlink ${link}"
    fi
  done

  if [[ -d "$UA_DIR" ]]; then
    echo "Checkout kept at ${UA_DIR}. Remove manually if no longer needed:"
    echo "  rm -rf \"${UA_DIR}\""
  fi
}

parse_args() {
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --update)
        MODE="update"
        ;;
      --uninstall)
        MODE="uninstall"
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

  if [[ "$MODE" == "uninstall" ]]; then
    uninstall_links
    exit 0
  fi

  detect_platform
  ensure_node
  ensure_pnpm
  sync_repo
  build_core
  link_and_validate
  echo "Done. Understand-Anything is ready in Antigravity."
}

main "$@"
