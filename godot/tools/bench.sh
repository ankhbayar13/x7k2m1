#!/bin/bash
# bench.sh project [args]: windowed (draw calls) then headless (script cost only)
GD=/tmp/gd/Godot_v4.5.1-stable_linux.x86_64
timeout 40 xvfb-run -a -s "-screen 0 1200x1800x24" $GD --path $1 --audio-driver Dummy --rendering-driver opengl3 --resolution 390x844 -- --bench "${@:2}" 2>&1 | grep -i "BENCH\|SCRIPT ERROR" | sort -u
timeout 40 $GD --headless --path $1 -- --bench "${@:2}" 2>&1 | grep -i "BENCH\|SCRIPT ERROR" | sort -u | sed 's/^/headless /'
