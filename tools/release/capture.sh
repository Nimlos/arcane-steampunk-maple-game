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
# Match the native --release-screenshots pumping station sequence on both revisions.
xvfb-run -a "$work/host" -env ARCANE_EXPEDITION=pump -scenario tools/release/menu.json -out "$out" -sock "$work/s" -- "$work/game"
