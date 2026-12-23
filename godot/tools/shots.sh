#!/bin/bash
# shots.sh out "name|args|do" ... : several pictures at once (4 at a time), stacked
o=$1; shift; n=(); i=0
for a in "$@"; do IFS='|' read -r ar d <<<"$a"; q=z${o}_$i; n+=($q); /tmp/god/gd.sh $q $ar ${d:+"--do=$d"} & i=$((i+1)); [ $((i%4)) = 0 ] && wait; done; wait
python3 /tmp/god/stack.py $o "${n[@]}"
