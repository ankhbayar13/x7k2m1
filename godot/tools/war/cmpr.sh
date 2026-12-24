#!/bin/bash
# cmpr.sh old|new cfg seeds.. : the same battle several times, four at once
G=/tmp/gd/Godot_v4.5.1-stable_linux.x86_64; w=$1; c=$2; shift 2
for s in "$@"; do
 if [ $w = old ]; then (cd /tmp/war; SEED=$s PN=999999 timeout 100 $G --headless --path base --fixed-fps 60 -- --auto "--cfg=$(cat /tmp/god/war/$c.json)" 2>&1 | grep "RES win\|SCRIPT ERR" | sed "s/^/$w $c /" ) &
 else (cd /tmp/god/project; timeout 100 $G --headless --path . -s test/bsim.gd -- /tmp/god/war/$c.json $s 2>&1 | grep -A1 "RES win\|ERROR" | head -8 | sed "s/^/$w $c /") & fi
 while [ $(jobs -r | wc -l) -ge 4 ]; do wait -n; done
done; wait
