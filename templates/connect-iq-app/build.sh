#!/usr/bin/env bash
# Compile the app to a .prg for the target device.
#   ./build.sh            -> build for the default device (${templateOption:targetDevice})
#   ./build.sh fenix7     -> build for another device id from the manifest
set -euo pipefail

cd "$(dirname "$0")"

DEVICE="${1:-${templateOption:targetDevice}}"
OUT="bin/${templateOption:projectName}.prg"

if [ ! -f developer_key.der ]; then
    echo "developer_key.der missing — run .devcontainer/post-create.sh first." >&2
    exit 1
fi

mkdir -p bin
monkeyc \
    -f monkey.jungle \
    -o "$OUT" \
    -y developer_key.der \
    -d "$DEVICE" \
    --warn

echo "Built $OUT for $DEVICE"
