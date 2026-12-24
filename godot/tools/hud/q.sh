#!/bin/bash
# q.sh out "files" "args|do" ... : checks the code first; pictures only when it is clean
o=$1; F=$2; shift 2; rm -f /tmp/god/out/$o.png; e=$(bash /tmp/god/chk.sh $F); [ -n "$e" ] && { echo "$e"; exit; }; bash /tmp/god/shots.sh $o "$@"
