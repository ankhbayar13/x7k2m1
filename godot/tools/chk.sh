#!/bin/bash
# chk.sh : loads the project without a picture and prints script errors
cd /tmp/god/project; timeout 40 /tmp/gd/Godot_v4.5.1-stable_linux.x86_64 --headless --path . --resolution 1688x780 --fixed-fps 60 --quit-after ${1:-90} -- "${@:2}" 2>&1 | grep -A2 "ERROR" | grep -v "^--\|RIDs\|leaked" | cut -c1-260 | awk '!a[$0]++' | head -${N:-30}
