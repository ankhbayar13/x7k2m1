#!/bin/bash
# shot.sh out.png [args]
cd /tmp/god/project; o=$1; shift; GD=/tmp/gd/Godot_v4.5.1-stable_linux.x86_64
for s in assets clock ent hud world main; do timeout 20 $GD --headless --path . --check-only -s $s.gd 2>&1 | grep -A1 "SCRIPT ERROR" | grep -v "Identifier not found\|^--" ; done
timeout ${T:-40} xvfb-run -a -s "-screen 0 1800x1800x24" $GD --path . --audio-driver Dummy --rendering-driver opengl3 --resolution ${R:-1688x780} -- --shot=$o "$@" 2>&1 | grep -v "^$\|V-Sync\|gl_manager\|^Godot\|^OpenGL" | head -${N:-20}
