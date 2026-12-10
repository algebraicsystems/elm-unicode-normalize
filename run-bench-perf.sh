#!/bin/sh

set -e

cd benchmarks
../node_modules/.bin/elm-bench run --skip-test src/Performance.elm
