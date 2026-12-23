#!/bin/bash
timeout 40 xvfb-run -a -s "-screen 0 1200x1800x24" /tmp/gd/Godot_v4.5.1-stable_linux.x86_64 --path $1 --audio-driver Dummy --rendering-driver opengl3 --resolution 390x844 -- --bench "${@:2}" 2>&1 | grep -i "BENCH\|SCRIPT ERROR\|res://" | sort -u | head -8
