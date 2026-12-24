#!/bin/bash
# push.sh "message" : copies the working project to the godot branch (worktree /tmp/wt) and the shared folder
set -e; S=/tmp/god; D=/mnt/project-files/tal-nutgiin-khaan-godot; cd /tmp/wt; git fetch -q origin godot
for f in $S/project/*.gd $S/project/*.uid $S/project/*.pak $S/project/main.tscn $S/project/project.godot $S/project/export_presets.cfg; do cp "$f" godot/; done
cp $S/project/test/* godot/test/; cp /home/user/godot-page/index.html godot/web/index.html; cp $S/{gd.sh,shots.sh,stack.py,mon.sh,wt.sh,web.py,page.html,ptest2.js,push.sh,g.sh,gw.sh,shoot.sh,shootw.sh,tm2.sh} godot/tools/; git rm -q --ignore-unmatch godot/tools/web.sh godot/tools/ptest.js; mkdir -p godot/ay; cp $S/project/ay/*.webp godot/ay/; mkdir -p godot/tools/war; cp -r $S/war/* godot/tools/war/; (git rm -rq --cached godot/tools/war/data 2>/dev/null || true); rm -rf godot/tools/war/data; true
git add -A; git commit -qm "$1

Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>"; git pull -q --rebase origin godot; git push -q origin HEAD:godot; git log -1 --oneline; git show --stat --oneline HEAD | tail -1
cp godot/*.gd godot/*.uid godot/*.pak godot/*.md $D/project/; cp $D/project/README.md $D/README.md 2>/dev/null || true; cp godot/test/* $D/project/test/; mkdir -p $D/project/ay; cp godot/ay/* $D/project/ay/; cp -r godot/tools/* $D/tools/; cp godot/web/index.html $D/web/
