#!/bin/bash
# gn.sh name args.. : a picture of the living village (not frozen)
o=$1; shift; rm -f /tmp/god/out/$o.png; cd /tmp/god/project; timeout 55 xvfb-run -a -s "-screen 0 1800x1800x24" /tmp/gd/Godot_v4.5.1-stable_linux.x86_64 --path . --audio-driver Dummy --rendering-driver opengl3 --resolution ${R:-1688x780} -- --shot=/tmp/god/out/$o.png "$@" > /tmp/god/out/$o.log 2>&1; grep -A2 "ERROR" /tmp/god/out/$o.log | grep -v "^--" | cut -c1-200 | head -8
