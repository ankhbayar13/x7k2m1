#!/bin/bash
# g.sh name args.. : like gd.sh with more time and short output
o=$1; shift; rm -f /tmp/god/out/$o.png; cd /tmp/god/wx; timeout ${T:-75} xvfb-run -a -s "-screen 0 1800x1800x24" /tmp/gd/Godot_v4.5.1-stable_linux.x86_64 --path . --audio-driver Dummy --rendering-driver opengl3 --resolution ${R:-1688x780} -- --shot=/tmp/god/out/$o.png --frozen --sim=/home/user/godot-page/w/ --season=1 "$@" > /tmp/god/out/$o.log 2>&1; grep -A3 "ERROR" /tmp/god/out/$o.log | grep -v "^--" | sort | uniq -c | sort -rn | cut -c1-200 | head -8; ls /tmp/god/out/$o.png | cut -c1-60
