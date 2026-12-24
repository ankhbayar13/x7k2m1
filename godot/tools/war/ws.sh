#!/bin/bash
# ws.sh name json do [args] : picture of a battle or the world map in the app
n=$1; w=$2; d=$3; shift 3; cd /tmp/god/project; rm -f /tmp/god/out/$n.png
timeout ${T:-55} xvfb-run -a -s "-screen 0 1800x1800x24" /tmp/gd/Godot_v4.5.1-stable_linux.x86_64 --path . --audio-driver Dummy --rendering-driver opengl3 --resolution ${R:-1688x780} -- --shot=/tmp/god/out/$n.png --frozen --season=1 --war=$w "--do=$d" "$@" > /tmp/god/out/$n.log 2>&1; grep -A3 "ERROR\|SHADER\|TIME" /tmp/god/out/$n.log | grep -v "^--" | sort | uniq -c | sort -rn | head -${N:-14}; ls -la /tmp/god/out/$n.png 2>&1 | cut -c20-80
