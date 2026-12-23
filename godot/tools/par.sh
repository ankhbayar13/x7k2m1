#!/bin/bash
# par.sh file.gd.. : parse errors of single files
cd /tmp/god/project; for f in "$@"; do echo "== $f"; timeout 20 /tmp/gd/Godot_v4.5.1-stable_linux.x86_64 --headless --path . --check-only --script res://$f 2>&1 | grep -A1 "Parse Error" | grep -v "^--\|Could not resolve\|Could not find type \"GX\|not declared in the current scope" | cut -c1-240 | head -12; done
