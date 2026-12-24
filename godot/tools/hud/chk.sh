#!/bin/bash
# chk.sh files.. : quick check of the code, no pictures (common files first)
cd /tmp/god/project; one(){ timeout 25 /tmp/gd/Godot_v4.5.1-stable_linux.x86_64 --headless --path . --check-only -s $1.gd 2>&1 | grep -A1 "SCRIPT ERROR" | grep -v "^--\|Identifier not found" | sed "s/^ *at: GDScript::reload/  /;s/SCRIPT ERROR: Parse Error://" | head -${N:-8}; }
for f in hu hpage; do e=$(one $f); [ -n "$e" ] && { echo "$e"; exit; }; done; for f in "$@"; do one $f & done; wait
