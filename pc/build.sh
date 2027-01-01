#!/bin/bash
# Компьютерын хувилбар: ../game (логик, нэг ч мөр өөрчлөхгүй) + proj/ (шинэ төрх) -> нэг түр төсөл.
# build.sh ажлын_хавтас            зөвхөн нийлүүлнэ (зургуудыг импортолно)
# build.sh ажлын_хавтас гаралт     бас Windows файл гаргаж zip болгоно (Godot 4.5.1, Windows template хэрэгтэй)
set -e; H=$(cd "$(dirname "$0")" && pwd); O=$(realpath -m "$1"); G=$H/../game; T=$H/../turshilt; K=${KINO:-/mnt/project-files/jangar/ehlel/web}; D=${DUU:-/mnt/project-files/jangar/duu_web}; Y=${YARIA:-/mnt/project-files/jangar/yaria_duu_12-31/heseg1/zaigui}
mkdir -p "$O/pc/tex"
for f in "$G"/*.gd "$G"/*.uid "$G"/*.tscn "$G"/env "$G"/d3; do cp -ru "$f" "$O/"; done
cp -u "$T"/env/{uvs_a,uvs_n,shoroo_a,shoroo_n,had_a,had_n,uul0,uul1,uul_suuder,arisnuh,boss_a,boss_n,boss_o}.png* "$T"/env/tenger.* "$T"/icon.png* "$O/pc/tex/"
sed -i 's#res://env/#res://pc/tex/#g' "$O"/pc/tex/*.import
sed -i 's#^compress/mode=.*#compress/mode=0#;s#^mipmaps/generate=.*#mipmaps/generate=false#' "$O/pc/tex/tenger.webp.import"   # тэнгэр: өмнөх zip-үүдтэй адил шахаагүй (шахвал үүлс нь судалтана)
[ -z "$NEW" ] || find "$O/pc/tex" -name "*.webp.import" -delete   # тохиргоо нь өөрчлөгдсөн бол дахин импортлоно
(cd "$H/proj" && find . -type f ! -name "*.import" | while read -r f; do cmp -s "$f" "$O/$f" || cp --parents "$f" "$O/"; done; find . -name "*.import" -exec cp --parents -n {} "$O/" \;)   # Godot .import дотор зам нэмж бичдэг тул дарахгүй. Бусад файлыг агуулгаар нь тулгаж тавина: цэвэр хавтсанд game/-ийн хувь нь «шинэ» огноотой болж proj/-ийн дүр, манан орохгүй үлддэг байсан
N=; if [ -f "$K/kino.mp4" ] && [ -f "$D/duu.mp3" ]; then M=$(python3 "$H/duu_kino.py" "$O" "$K" "$D" "$Y"); echo "$M" | grep -q " 0 шинэ" || N=1; else echo "кино, дуу алга: дуугүй, шууд тоглоомоос эхэлнэ"; fi
[ -d "$O/.godot" ] && [ -z "$NEW$N" ] || godot --headless --path "$O" --import 2>&1 | grep -iE "error" || true
[ -z "$2" ] && exit 0
Z=$(realpath -m "$2"); rm -rf "$Z/Jangar"; mkdir -p "$Z/Jangar"; godot --headless --path "$O" --export-release Windows "$Z/Jangar/Jangar.exe" 2>&1 | grep -iE "error" || true
cp "$H/UNSH.txt" "$Z/Jangar/"; (cd "$Z" && rm -f Jangar_windows.zip && zip -qr9 Jangar_windows.zip Jangar); ls -l "$Z" "$Z/Jangar"
