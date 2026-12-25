#!/bin/bash
# ndr.sh out args.. : the app itself with a Naadam game, real window, software picture
o=$1; shift; cd ${P:-/tmp/god/project}; HOME=/tmp/nd/run/h_$o timeout ${T:-55} xvfb-run -a -s "-screen 0 1800x1800x24" /tmp/gd/Godot_v4.5.1-stable_linux.x86_64 ${MP:+--main-pack $MP} --audio-driver Dummy --rendering-driver opengl3 --resolution ${R:-1688x780} -- "$@" > /tmp/god/out/$o.log 2>&1; grep -A4 "ERROR\|^ND\|^TIME\|WARN" /tmp/god/out/$o.log | cut -c1-260 | head -${N:-24}
