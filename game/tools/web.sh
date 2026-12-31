#!/bin/bash
# Утасны холбоосны файлуудыг бэлдэнэ: tools/web.sh гаралтын_хавтас [киноны_хавтас]  (Godot 4.5.1, web template хэрэгтэй)
# Киноны хавтас: kino.mp4, kino.jpg, nuur.jpg, logo.webp, t_*.webp, ner_thumb.jpg (нэрийн дэлгэц: tools/ner_zurag.py), togsgol_1..3.webp (киноны туульчийн гурван кадр), tsonh_0..2.webp (цүнхний цонх: tools/build_tsonh.py), yaria.webp (ярианы цонх: tools/build_yaria.py). Repo нийтэд нээлттэй тул тэнд хадгалаагүй
set -e; cd "$(dirname "$0")/.."; O=$(realpath -m "$1"); K=$(realpath -m "${2:-/mnt/project-files/jangar/ehlel/web}"); T=$(mktemp -d); mkdir -p "$O"
for i in 1 2 3; do cp "$K/togsgol_$i.webp" "env/ger$i.bin" 2>/dev/null || echo "togsgol_$i.webp алга: туульчийн зураг зурагдахгүй"; done   # төгсгөлийн зураг (coda.gd), git-д ордоггүй
for i in 0 1 2; do cp "$K/tsonh_$i.webp" "env/tsonh$i.bin" 2>/dev/null || echo "tsonh_$i.webp алга: цүнхний цонх энгийн хүрээтэй гарна"; done   # цүнхний цонхны зураг (tsonh.gd), git-д ордоггүй
cp "$K/yaria.webp" env/yaria.bin 2>/dev/null || echo "yaria.webp алга: ярианы цонх энгийн хүрээтэй гарна"   # ярианы цонхны зураг (uge.gd), git-д ордоггүй
cp "$K/tovch.webp" env/tovch.bin 2>/dev/null || rm -f env/tovch.bin   # товчны дүрс (tovch.gd, tools/build_tovch.py), git-д ордоггүй. Байхгүй бол өнгөт дугуй товчтой
cp "$K/huree.webp" env/huree.bin 2>/dev/null || rm -f env/huree.bin   # тулааны Жангарын зургийн хүрээ (huree.gd, tools/build_huree.py), мөн git-д ордоггүй
godot --headless --path . --export-release Web "$T/index.html" 2>&1 | grep -iE "error" || true
cp "$T"/index.js "$T"/index.audio*.js "$O"/
gzip -9nc "$T/index.wasm" | base64 -w0 > "$O/engine.wasm.gz.b64.txt"; gzip -9nc "$T/index.pck" | base64 -w0 > "$O/game.pck.gz.b64.txt"
z() { stat -c %s "$1"; }
python3 tools/page.py "$O" "$K" "$(z "$T/index.pck")" "$(z "$T/index.wasm")"
cp "$T/index.pck" "$T/index.wasm" "$O/.." 2>/dev/null || true; ls -l "$O"
