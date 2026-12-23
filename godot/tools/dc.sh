#!/bin/bash
# dc.sh project view [args] : draw calls at a fixed view
BN=100 timeout 30 xvfb-run -a -s "-screen 0 1800x1800x24" /tmp/gd/Godot_v4.5.1-stable_linux.x86_64 --path $1 --audio-driver Dummy --rendering-driver opengl3 --resolution 844x390 -- --bench --stay --season=1 --view=$2 "${@:3}" 2>&1 | grep BENCH | sed "s/^/$2 ${*:3} /" | cut -c1-190
