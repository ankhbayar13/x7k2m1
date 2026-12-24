#!/bin/bash
# hd.sh part ... : runs tools/hd_<part>.js in the real game (tools/srv.js); writes hd/<part>.json and pictures to hs/
for p in "$@"; do (cat /tmp/god/hd_pre.js /tmp/god/hd_$p.js; echo "return await fin('$p');") | curl -s --max-time 100 --data-binary @- http://127.0.0.1:7070; echo; done
