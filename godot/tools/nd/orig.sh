#!/bin/bash
# orig.sh game out args..: the user's own build, as it is
g=$1; o=$2; shift 2; mkdir -p /tmp/nd/run/$g.d; cd /tmp/nd/run/$g.d; HOME=/tmp/nd/run/home_$o timeout ${T:-60} xvfb-run -a -s "-screen 0 1800x1800x24" /tmp/gd/Godot_v4.5.1-stable_linux.x86_64 --main-pack /tmp/nd/run/$g.pck --audio-driver Dummy --rendering-driver opengl3 --resolution ${R:-1688x780} -- "$@" > /tmp/nd/out/$o.log 2>&1; tail -5 /tmp/nd/out/$o.log
