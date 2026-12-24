#!/bin/bash
# hud_push.sh "message" : copies the HUD windows and the changed shared files to the branch copy, pushes, and copies to the shared folder
set -e; S=/tmp/god; G=/home/claude/gdt/godot; D=/mnt/project-files/tal-nutgiin-khaan-godot; cd /home/claude/gdt
F=$(cd $S/project; ls *.gd *.uid hud.pak hud0.pak export_presets.cfg); for f in $F; do cmp -s $S/project/$f $G/$f || cp $S/project/$f $G/$f; done; cp $S/project/test/monkey.gd $G/test/
mkdir -p $G/tools/hud; cp $S/{hd_pre.js,hd_a.js,hd_b.js,hd.sh,hudart.py,hud_merge.py,keys.py,join.py,pair.py,chk.sh,q.sh,hud_push.sh} $G/tools/hud/; cp $S/web.py $S/page.html $G/tools/
[ -f /home/user/godot-page/index.html ] && cp /home/user/godot-page/index.html $G/web/index.html
git add -A; git status --short | head -60; git commit -qm "$1

Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>"; git push -q origin HEAD:refs/heads/godot; git log -1 --oneline; git ls-remote origin godot
for f in $F; do cp $G/$f $D/project/; done; cp $G/test/monkey.gd $D/project/test/; cp $G/README.md $D/README.md; mkdir -p $D/tools/hud; cp $G/tools/hud/* $D/tools/hud/; cp $G/tools/{web.py,page.html} $D/tools/; cp $G/web/index.html $D/web/
