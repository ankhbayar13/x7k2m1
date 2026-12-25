#!/bin/bash
# ck.sh files.. : parser errors only, all at once
cd /tmp/god/project; for f in "$@"; do (timeout 25 /tmp/gd/Godot_v4.5.1-stable_linux.x86_64 --headless --path . --check-only --script res://$f.gd 2>&1 | grep -A1 "SCRIPT ERROR" | grep -v "^--" | paste - - | grep -v "Could not resolve class" | sed 's/SCRIPT ERROR: //' | cut -c1-240 | head -5) & done; wait 2>/dev/null
