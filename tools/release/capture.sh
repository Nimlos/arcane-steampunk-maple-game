#!/usr/bin/env bash
# Run from the pipeline checkout. Use a short socket path for the VM host.
set -euo pipefail
game=$(realpath "$1")
mkdir -p "$2"
out=$(realpath "$2")
work=$(mktemp -d /tmp/arcane-capture.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
(cd factory/capture && go build -o "$work/host" .)
(cd "$game" && go build -tags ebitenginevmguest -o "$work/game" ./cmd/game)
xvfb-run -a "$work/host" -scenario tools/release/menu.json -out "$out" -sock "$work/s" -- "$work/game"
