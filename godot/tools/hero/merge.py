# merge.py project : joins the hero windows to the shared files (win, hud, w_menu, tests). Safe to run twice.
import sys,re
P=sys.argv[1]+'/'
def ed(f,L):
    s=open(P+f).read()
    for a,b,done in L:
        if done in s: continue
        assert a in s,(f,a); s=s.replace(a,b,1)
    open(P+f,'w').write(s)
ed('win.gd',[('"w_menu"]:','"w_menu", "w_hero", "w_harm", "w_sum"]:','"w_hero"')])
ed('hud.gd',[('m1 = "mal", ','m1 = "mal", m2 = "hero", ','m2 = "hero"')])
ed('w_menu.gd',[('const L := [','const L := [["hero", "Баатар", "ha_chinggis"], ["summon", "Дуудах", "hch0"], ','"hero"'),('(S.x - 28) / 5','(S.x - 35) / 6','/ 6'),('	for i in 10:','	HS.open()\n	for i in L.size():','L.size()'),('(i % 5) * (W + 7), (i / 5)','(i % 6) * (W + 7), (i / 6)','i % 6')])
ed('test/monkey.gd',[('"grp:tar", "grp:mod"][r.randi() % 18]','"grp:tar", "grp:mod", "hero", "summon", "rbox", "forge", "arm:chinggis:sword", "arm:chinggis:boots"][r.randi() % 24]','"forge"'),('GS.res = {}; GS.load_all();','GS.res = {}; GS.load_all(); GS.D.at.merge(HS.D.get("at", {})); GS.res.stn = 4e5;','HS.D')])
ed('test/wtime.gd',[('"fam", "res"]','"fam", "res", "hero", "arm:chinggis:sword", "forge", "summon", "rbox"]','"forge"')])
