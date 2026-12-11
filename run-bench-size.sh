#!/bin/sh

set -e

OUT_DIR="dist/bench-size"
mkdir -p "$OUT_DIR"

(
    cd benchmarks
    ../node_modules/.bin/elm make --optimize src/SizeBaseline.elm --output="../$OUT_DIR/baseline.raw.js" >/dev/null
    ../node_modules/.bin/elm make --optimize src/SizeWithNormalize.elm --output="../$OUT_DIR/main.raw.js" >/dev/null
    ../node_modules/.bin/elm make --optimize src/SizeWithNormalizeNFC.elm --output="../$OUT_DIR/nfc.raw.js" >/dev/null
    ../node_modules/.bin/elm make --optimize src/SizeWithNormalizeNFD.elm --output="../$OUT_DIR/nfd.raw.js" >/dev/null
    ../node_modules/.bin/elm make --optimize src/SizeWithNormalizeNFKC.elm --output="../$OUT_DIR/nfkc.raw.js" >/dev/null
    ../node_modules/.bin/elm make --optimize src/SizeWithNormalizeNFKD.elm --output="../$OUT_DIR/nfkd.raw.js" >/dev/null
)

pnpm exec parcel build benchmarks/baseline.js --dist-dir "$OUT_DIR" >/dev/null
pnpm exec parcel build benchmarks/index.js --dist-dir "$OUT_DIR" >/dev/null
pnpm exec parcel build benchmarks/nfc.js --dist-dir "$OUT_DIR" >/dev/null
pnpm exec parcel build benchmarks/nfd.js --dist-dir "$OUT_DIR" >/dev/null
pnpm exec parcel build benchmarks/nfkc.js --dist-dir "$OUT_DIR" >/dev/null
pnpm exec parcel build benchmarks/nfkd.js --dist-dir "$OUT_DIR" >/dev/null

BASE_RAW=$(wc -c < "$OUT_DIR/baseline.raw.js")
BASE_MIN=$(wc -c < "$OUT_DIR/baseline.js")
BASE_GZ=$(gzip -c "$OUT_DIR/baseline.js" | wc -c)

measure_case() {
    label="$1"
    raw_file="$2"
    min_file="$3"

    raw=$(wc -c < "$OUT_DIR/$raw_file")
    min=$(wc -c < "$OUT_DIR/$min_file")
    gz=$(gzip -c "$OUT_DIR/$min_file" | wc -c)

    delta_raw=$((raw - BASE_RAW))
    delta_min=$((min - BASE_MIN))
    delta_gz=$((gz - BASE_GZ))

    printf "%-22s %10d B %10d B %10d B\n" "$label" "$raw" "$min" "$gz"
    printf "%-22s %10d B %10d B %10d B\n" "  Over baseline" "$delta_raw" "$delta_min" "$delta_gz"
}

printf "%-22s %12s %12s %12s\n" "Bundle" "Unminified" "Minified" "Min + Gzip"
printf "%-22s %12s %12s %12s\n" "----------------------" "------------" "------------" "------------"
printf "%-22s %10d B %10d B %10d B\n" "Baseline" "$BASE_RAW" "$BASE_MIN" "$BASE_GZ"
measure_case "normalize" "main.raw.js" "index.js"
measure_case "normalizeNFC" "nfc.raw.js" "nfc.js"
measure_case "normalizeNFD" "nfd.raw.js" "nfd.js"
measure_case "normalizeNFKC" "nfkc.raw.js" "nfkc.js"
measure_case "normalizeNFKD" "nfkd.raw.js" "nfkd.js"
