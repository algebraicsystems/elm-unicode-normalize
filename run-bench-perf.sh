#!/bin/sh

set -e

OUT_DIR="dist/bench-perf"
mkdir -p "$OUT_DIR"

(
    cd benchmarks
    ../node_modules/.bin/elm make --optimize src/Performance.elm --output="../$OUT_DIR/performance.js" >/dev/null
)

node benchmarks/performance.js
