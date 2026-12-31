#!/bin/bash
# Компьютерын хувилбар: ../game (логик, нэг ч мөр өөрчлөхгүй) + proj/ (шинэ төрх) -> нэг түр төсөл.
# build.sh ажлын_хавтас            зөвхөн нийлүүлнэ (зургуудыг импортолно)
# build.sh ажлын_хавтас гаралт     бас Windows файл гаргаж zip болгоно (Godot 4.5.1, Windows template хэрэгтэй)
set -e; H=$(cd "$(dirname "$0")" && pwd); O=$(realpath -m "$1"); G=$H/../game; T=$H/../turshilt; K=${KINO:-/mnt/project-files/jangar/ehlel/web}; D=${DUU:-/mnt/project-files/jangar/duu_web}
mkdir -p "$O/pc/tex"
for f in "$G"/*.gd "$G"/*.uid "$G"/*.tscn "$G"/env "$G"/d3; do cp -ru "$f" "$O/"; done
cp -u "$T"/env/{uvs_a,uvs_n,shoroo_a,shoroo_n,had_a,had_n,uul0,uul1,uul_suuder,arisnuh,boss_a,boss_n,boss_o}.png* "$T"/env/tenger.* "$T"/icon.png* "$O/pc/tex/"
sed -i 's#res://env/#res://pc/tex/#g' "$O"/pc/tex/*.import
cp -r "$H"/proj/. "$O/"
[ -d "$O/.godot" ] && [ -z "$NEW" ] || godot --headless --path "$O" --import 2>&1 | grep -iE "error" || true
