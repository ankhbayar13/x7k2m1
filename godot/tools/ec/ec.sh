#!/bin/bash
# ec.sh arg [seconds] : one of the village's test runs without a picture; stops at the first script error
cd /tmp/god/project; timeout ${2:-50} /tmp/gd/Godot_v4.5.1-stable_linux.x86_64 --headless --path . --resolution 1688x780 -- $1 2>&1 | awk '/SCRIPT ERROR/{e++} {print} e>2{exit}' | grep -A2 "ECNEW\|ECSIM\|SCRIPT" | cut -c1-800 | head -${N:-40}
