#!/bin/sh
# Compiles the native module and puts the release archives in dist/.
set -eu
cd "$(dirname "$0")"
${CC:-cc} -shared -fPIC -O2 -s -Wall -Wextra -fvisibility=hidden busted/src/script_pack.c -o busted/libbusted.so -lpthread
rm -rf dist
mkdir -p dist/pengvin
cp -r busted dist/pengvin/
cp README.md LICENSE dist/pengvin/busted/
if [ -d licenses ]; then cp -r licenses dist/pengvin/busted/; fi
(cd dist/pengvin && zip -qrX ../busted-0.3.0-pengvin.zip busted)
mkdir -p dist/vise/scripts/busted
cp -r busted/scripts/. dist/vise/scripts/
cp README.md LICENSE dist/vise/scripts/busted/
if [ -d licenses ]; then cp -r licenses dist/vise/scripts/busted/; fi
(cd dist/vise && zip -qrX ../busted-0.3.0-vise-scripts.zip scripts)
rm -rf dist/pengvin dist/vise
