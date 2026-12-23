#!/bin/bash
cd /tmp/god/project; timeout 50 xvfb-run -a -s "-screen 0 1800x1800x24" /tmp/gd/Godot_v4.5.1-stable_linux.x86_64 --path . --audio-driver Dummy --rendering-driver opengl3 --resolution 1688x780 -- --wtime "$@" 2>&1 | grep -v "^$\|Godot\|OpenGL\|WARN\|at:"
