#!/bin/bash
# ck.sh file.. : script errors
cd /tmp/god/project; for f in "$@"; do timeout 20 /tmp/gd/Godot_v4.5.1-stable_linux.x86_64 --headless --path . --check-only -s $f.gd 2>&1 | grep -A1 "SCRIPT ERROR" | grep -v "^--" | head -${N:-12}; done
