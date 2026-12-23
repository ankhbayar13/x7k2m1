#!/bin/bash
# gd.sh name args.. : one picture, short error list
o=$1; shift; rm -f /tmp/god/out/$o.png; cd /tmp/god/project; timeout 40 xvfb-run -a -s "-screen 0 1800x1800x24" /tmp/gd/Godot_v4.5.1-stable_linux.x86_64 --path . --audio-driver Dummy --rendering-driver opengl3 --resolution ${R:-1688x780} -- --shot=/tmp/god/out/$o.png --frozen --season=1 "$@" 2>&1 | grep -A1 "ERROR" | grep -v "^--" | sort | uniq -c | sort -rn | head -${N:-12}
