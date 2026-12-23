#!/bin/bash
# web.sh N : exports the project and fills /home/user/godot-page with game-vN; then publish that folder to the artifact
set -e; N=$1; P=/home/user/godot-page; W=/tmp/god/web; rm -rf $W; mkdir -p $W
timeout 90 /tmp/gd/Godot_v4.5.1-stable_linux.x86_64 --headless --path /tmp/god/project --export-release Web $W/index.html 2>&1 | grep -i "error" || true
rm -f $P/game-v*.pck.b64.txt $P/win-v*.pak.b64.txt; base64 -w0 $W/index.pck > $P/game-v$N.pck.b64.txt; base64 -w0 /tmp/god/project/win.pak > $P/win-v$N.pak.b64.txt; cp $W/index*.js $P/
python3 - $N <<'PY'
import os,re,sys
N=sys.argv[1]; D='/home/user/godot-page/'; p=D+'index.html'; s=open(p).read(); e=os.path.getsize(D+'engine.wasm.gz.b64.txt'); g=os.path.getsize(D+f'game-v{N}.pck.b64.txt'); r=os.path.getsize('/tmp/god/web/index.pck')
s=re.sub(r"\['game-v\d+\.pck\.b64\.txt', \d+\]",f"['game-v{N}.pck.b64.txt', {g}]",s); s=re.sub(r'total = \d+',f'total = {e+g}',s); s=re.sub(r"'index\.pck': \d+,",f"'index.pck': {r},",s); x=os.path.getsize(D+f'win-v{N}.pak.b64.txt'); s=re.sub(r"const WIN = \['win-v\d+\.pak\.b64\.txt', \d+\]",f"const WIN = ['win-v{N}.pak.b64.txt', {x}]",s); open(p,'w').write(s); print('before play MB %.1f, after %.1f'%((e+g)/1e6,x/1e6))
PY
node /tmp/god/ptest.js
