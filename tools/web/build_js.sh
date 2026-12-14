#!/bin/bash
# Makes extensions/GMSodium/GMSodium.js, the extension's HTML5 file: libsodium.js (its WebAssembly module, unchanged)
# followed by GMSodium's web layer (source/web/GMSodium_web.js). Run it after changing either.
set -eu
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
EXT="$ROOT/source/GMSodium_gml/extensions/GMSodium"
OUT="$EXT/GMSodium.js"
{
    echo "/* GMSodium for HTML5. Made by tools/web/build_js.sh: edit source/web/GMSodium_web.js, not this file."
    echo " *"
    echo " * Part 1: libsodium.js 0.8.4 (libsodium 1.0.22 as WebAssembly), unchanged. Its licence:"
    echo " *"
    sed 's/^/ * /' "$EXT/source/third_party/libsodium.js/LICENSE"
    echo " */"
    cat "$EXT/source/third_party/libsodium.js/libsodium-sumo.js"
    echo
    echo "/* Part 2: GMSodium's web layer. GMSodium (c) its authors; see the README. */"
    cat "$EXT/source/web/GMSodium_web.js"
} > "$OUT"
echo "wrote $OUT ($(wc -c < "$OUT") bytes, $(gzip -9c "$OUT" | wc -c) gzipped)"
