#!/bin/bash
# push.sh "message" : copies the working project to the godot branch and the shared folder
set -e; S=/tmp/god; D=/mnt/project-files/tal-nutgiin-khaan-godot; cd /tmp/wt
for f in $S/project/*.gd $S/project/*.uid $S/project/*.pak $S/project/main.tscn $S/project/project.godot $S/project/export_presets.cfg; do cp "$f" godot/; done
mkdir -p godot/test godot/web; cp $S/project/test/* godot/test/; sed 's/--name=[^'"'"']*/--name=Тоглогч/' /home/user/godot-page/index.html > godot/web/index.html
cp $S/{winart.py,gd.sh,shots.sh,stack.py,mon.sh,wt.sh,web.sh,win.json,pack.py,atlas.py,ptest.js,push.sh,chk.sh,par.sh} godot/tools/; [ -f $S/winart_more.py ] && cp $S/winart_more.py godot/tools/
git add -A; git commit -qm "$1

Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>"; git pull -q --rebase origin godot; git push -q origin godot; git log -1 --oneline; git show --stat --oneline HEAD | tail -1
cp godot/*.gd godot/*.uid godot/*.pak godot/README.md $D/project/; cp godot/test/* $D/project/test/; cp -r godot/tools/* $D/tools/; cp /home/user/godot-page/index.html $D/web/
