#!/bin/bash
# web.sh N : exports the game pack and fills /home/user/godot-page with game-vN, hero-vN and win-vN (win and hero only when changed);
# then publish the changed files to the artifact. The engine files there stay as they are (export templates are not needed).
set -e; N=$1; P=/home/user/godot-page; W=/tmp/god/web; J=/tmp/god/project; mkdir -p $W $P; rm -f $W/*.pck
[ -f $P/index.html ] || cp /tmp/wt/godot/web/index.html $P/
timeout 90 /tmp/gd/Godot_v4.5.1-stable_linux.x86_64 --headless --path $J --export-pack Web $W/index.pck 2>&1 | grep -i "error" || true
rm -f $P/game-v*.pck.b64.txt; base64 -w0 $W/index.pck > $P/game-v$N.pck.b64.txt
for q in win hero war camp; do base64 -w0 $J/$q.pak > $W/$q.b64; o=$(ls $P/$q-v*.pak.b64.txt 2>/dev/null | head -1); if [ -z "$o" ] || ! cmp -s "$o" $W/$q.b64; then rm -f $P/$q-v*.pak.b64.txt; cp $W/$q.b64 $P/$q-v$N.pak.b64.txt; fi; rm $W/$q.b64; done
python3 - $N <<'PY'
import os,re,sys,glob
N=sys.argv[1]; D='/home/user/godot-page/'; p=D+'index.html'; s=open(p).read(); e=int(re.search(r"engine\.wasm\.gz\.b64\.txt', (\d+)",s).group(1)); g=os.path.getsize(D+f'game-v{N}.pck.b64.txt'); r=os.path.getsize('/tmp/god/web/index.pck')
s=re.sub(r"\['game-v\d+\.pck\.b64\.txt', \d+\]",f"['game-v{N}.pck.b64.txt', {g}]",s); s=re.sub(r'total = \d+',f'total = {e+g}',s); s=re.sub(r"'index\.pck': \d+,",f"'index.pck': {r},",s); x=0
for q in ('win','hero','war','camp'): f=os.path.basename(glob.glob(D+q+'-v*.pak.b64.txt')[0]); x+=os.path.getsize(D+f); s=re.sub(rf"'{q}-v\d+\.pak\.b64\.txt'",f"'{f}'",s)
open(p,'w').write(s); print('before play MB %.1f, after %.1f'%((e+g)/1e6,x/1e6))
PY
node /tmp/god/ptest.js
