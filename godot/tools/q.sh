#!/bin/bash
# q.sh port < js
curl -s --noproxy '*' --max-time 60 -X POST --data-binary @- http://127.0.0.1:$1
