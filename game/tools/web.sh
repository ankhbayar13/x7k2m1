#!/bin/bash
# Утасны холбоосны файлуудыг бэлдэнэ: tools/web.sh гаралтын_хавтас  (Godot 4.5.1, web template хэрэгтэй)
set -e; cd "$(dirname "$0")/.."; O=$(realpath -m "$1"); T=$(mktemp -d); mkdir -p "$O"
godot --headless --path . --export-release Web "$T/index.html" 2>&1 | grep -iE "error" || true
cp "$T"/index.js "$T"/index.audio*.js "$O"/
gzip -9nc "$T/index.wasm" | base64 -w0 > "$O/engine.wasm.gz.b64.txt"; gzip -9nc "$T/index.pck" | base64 -w0 > "$O/game.pck.gz.b64.txt"
z() { stat -c %s "$1"; }
sed "s|@FILES@|{ 'index.wasm': ['engine.wasm.gz.b64.txt', $(z "$O/engine.wasm.gz.b64.txt")], 'index.pck': ['game.pck.gz.b64.txt', $(z "$O/game.pck.gz.b64.txt")] }|; s|@SIZES@|{ 'index.pck': $(z "$T/index.pck"), 'index.wasm': $(z "$T/index.wasm") }|" web/index.html > "$O/index.html"
cp "$T/index.pck" "$T/index.wasm" "$O/.." 2>/dev/null || true; ls -l "$O"
