#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

PRESET="debug"
RECONFIGURE=false
BUILD_ONLY=false
APP_ARGS=()

usage() {
    cat <<'EOF'
Usage: ./run.sh [options] [debug|release] [-- app_args...]

Options:
  -c, --configure   Force CMake reconfigure before building
  -b, --build-only  Build without running the executable
  -h, --help        Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        debug|release)
            PRESET="$1"
            shift
            ;;
        -c|--configure)
            RECONFIGURE=true
            shift
            ;;
        -b|--build-only)
            BUILD_ONLY=true
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        --)
            shift
            APP_ARGS+=("$@")
            break
            ;;
        *)
            echo "Unknown option: $1" >&2
            usage >&2
            exit 1
            ;;
    esac
done

BUILD_DIR="${ROOT_DIR}/build/${PRESET}"
BIN_PATH="${BUILD_DIR}/bin/VampireShitters"

if [[ "$RECONFIGURE" == true || ! -f "${BUILD_DIR}/CMakeCache.txt" ]]; then
    cmake --preset "$PRESET"
fi

if [[ -f "${BUILD_DIR}/compile_commands.json" ]]; then
    ln -sf "build/${PRESET}/compile_commands.json" "${ROOT_DIR}/compile_commands.json"
fi

cmake --build --preset "$PRESET" -j"$(nproc)"

if [[ "$BUILD_ONLY" == false ]]; then
    exec "$BIN_PATH" "${APP_ARGS[@]}"
fi
