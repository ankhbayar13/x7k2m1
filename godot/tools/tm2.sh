#!/bin/bash
# tm.sh name "do" : cost of a screen without a picture (software drawing, so only the script time, draw calls and triangles count)
cd /tmp/god/project; T=${T:-55}; timeout $T xvfb-run -a -s "-screen 0 900x500x24" /tmp/gd/Godot_v4.5.1-stable_linux.x86_64 --path . --audio-driver Dummy --rendering-driver opengl3 --resolution 1688x780 -- --shot=/tmp/god/out/$1.png --season=1 $OP "--do=$2" > /tmp/god/out/$1.log 2>&1; grep -a "TIME\|ERROR" /tmp/god/out/$1.log | sort | uniq -c | cut -c1-260 | head -6
