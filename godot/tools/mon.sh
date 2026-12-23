#!/bin/bash
cd /tmp/god/project; for s in "$@"; do timeout 50 /tmp/gd/Godot_v4.5.1-stable_linux.x86_64 --headless --path . --resolution 1688x780 --fixed-fps 60 -- --monkey=$s > /tmp/god/out/mon$s.txt 2>&1 & done; wait
cat $(printf "/tmp/god/out/mon%s.txt " "$@") | grep -A2 "ERROR\|MONKEY" | grep -v "^--" | sort | uniq -c | sort -rn | cut -c1-420 | head -${N:-24}
