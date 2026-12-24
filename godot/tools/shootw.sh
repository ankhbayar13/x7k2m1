#!/bin/bash
# shoot.sh "name|args" ... : pictures made at the same time, then one sheet out/s.jpg. CK="file .." checks scripts first.
cd /tmp/god; e=$(war/ck.sh $CK | sort -u | head -6); [ -n "$e" ] && { echo "$e"; exit 1; }
N=(); for q in "$@"; do n=${q%%|*}; a=${q#*|}; N+=($n); ( eval "T=45 ./gw.sh $n $a" 2>&1 | grep -v "/out/" | head -c 700 ) & sleep 0.7; done; wait; python3 war/three.py ${N[@]}
