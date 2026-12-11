#!/bin/sh

set -e

OUT_DIR="dist/bench-size"
mkdir -p "$OUT_DIR"

(
    cd benchmarks
    ../node_modules/.bin/elm make --optimize src/SizeBaseline.elm --output="../$OUT_DIR/baseline.raw.js" >/dev/null
    ../node_modules/.bin/elm make --optimize src/SizeWithNormalize.elm --output="../$OUT_DIR/main.raw.js" >/dev/null
)

pnpm exec parcel build benchmarks/baseline.js --dist-dir "$OUT_DIR" >/dev/null
pnpm exec parcel build benchmarks/index.js --dist-dir "$OUT_DIR" >/dev/null

BASE_RAW=$(wc -c < "$OUT_DIR/baseline.raw.js")
BASE_MIN=$(wc -c < "$OUT_DIR/baseline.js")
BASE_GZ=$(gzip -c "$OUT_DIR/baseline.js" | wc -c)

MAIN_RAW=$(wc -c < "$OUT_DIR/main.raw.js")
MAIN_MIN=$(wc -c < "$OUT_DIR/index.js")
MAIN_GZ=$(gzip -c "$OUT_DIR/index.js" | wc -c)

DELTA_RAW=$((MAIN_RAW - BASE_RAW))
DELTA_MIN=$((MAIN_MIN - BASE_MIN))
DELTA_GZ=$((MAIN_GZ - BASE_GZ))

printf "%-22s %12s %12s %12s\n" "Bundle" "Unminified" "Minified" "Min + Gzip"
printf "%-22s %12s %12s %12s\n" "----------------------" "------------" "------------" "------------"
printf "%-22s %10d B %10d B %10d B\n" "Baseline" "$BASE_RAW" "$BASE_MIN" "$BASE_GZ"
printf "%-22s %10d B %10d B %10d B\n" "With package" "$MAIN_RAW" "$MAIN_MIN" "$MAIN_GZ"
printf "%-22s %10d B %10d B %10d B\n" "Difference" "$DELTA_RAW" "$DELTA_MIN" "$DELTA_GZ"
