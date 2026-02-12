#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

# Auto-detect runtime identifier
OS="$(uname -s)"
ARCH="$(uname -m)"

case "$OS" in
  Darwin) RID_OS="osx"; EXT="dylib" ;;
  Linux)  RID_OS="linux"; EXT="so" ;;
  *)      echo "Unsupported OS: $OS" >&2; exit 1 ;;
esac

case "$ARCH" in
  arm64|aarch64) RID_ARCH="arm64" ;;
  x86_64)        RID_ARCH="x64" ;;
  *)             echo "Unsupported architecture: $ARCH" >&2; exit 1 ;;
esac

RID="${RID_OS}-${RID_ARCH}"

echo "Building for $RID..."
cd "$ROOT_DIR/native_lib"
dotnet publish -c Release -r "$RID" -o "$ROOT_DIR/build"

LIB="$ROOT_DIR/build/NativeLib.$EXT"
if [ -f "$LIB" ]; then
  echo "Build succeeded: $LIB ($(du -h "$LIB" | cut -f1 | xargs))"
else
  echo "ERROR: $LIB not found" >&2
  exit 1
fi
