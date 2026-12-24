# hud_merge.py project : puts the HUD windows into the shared files (win, kit, hud, assets, main). Run once on a fresh copy.
import sys
P=sys.argv[1]+'/'; B='/tmp/god/base/'  # B: the shared files as they were before
import shutil,os
for f in os.listdir(B): shutil.copy(B+f,P+f)
def ed(f,L):
    s=open(P+f).read()
    for a,b in L:
        if b in s: continue
        assert s.count(a)==1,(f,s.count(a),a[:70]); s=s.replace(a,b)
    open(P+f,'w').write(s)
ed('win.gd',[('GS.note = say; for f in [','GS.note = say; HU.load_all(self)\n\tfor f in ["w_rw", "w_input", "w_prof", "w_vip", "w_gift", "w_buy", "w_soc", "w_guild", "w_chat", "w_hmenu", "w_quest", "w_naad", "w_guide", '),(', "w_menu"',''),
 ('func shut() -> void:','func tab() -> void: unsheet(); build(true)  # another page of the same window, from its top\nfunc shut() -> void:')])
ed('kit.gd',[('var W := 100.0; var cap := 0.0','var W := 100.0; var cap := 0.0; var after := Callable()  # after: shapes drawn over the pictures, below the text'),
 ('miss = {}; Assets.hold(true); var q = paint.call(self); _out(); was = {};','miss = {}; after = Callable(); Assets.hold(true); var q = paint.call(self); _out()\n\tif after.is_valid(): after.call()\n\twas = {};')])
ed('assets.gd',[('static func more() -> bool:  # true when nothing that is waited for is still on its way\n','static func more() -> bool:  # true when nothing that is waited for is still on its way\n\tif want.any(func(i) -> bool: return i.contains("/u_") or i.begins_with("win/u/")) and not pack("hud"): return false\n')])
ed('hud.gd',[('m4 = "agh", menu = "menu"}','m4 = "agh", menu = "menu", prof = "prof", vip = "vip", ofb = "new", gift = "gift", box = "summon", clan = "guild", fr = "soc", shop = "buy", chat = "chat", season = "sealock", pwr = "pwr", herd = "mal", ppl = "wk", quest = "quests"}')])

ed('pane.gd',[('var lim := clampf(off, 0, room())\n','var lim := clampf(off, 0, room())\n\tif off - lim > 2000 and k.h > 0: off = lim; place()  # opened at its end (chat)\n')])
ed('export_presets.cfg',[('camp.pak"','camp.pak,hud.pak"')])
ed('clock.gd',[('static func night() -> float:','static var off := false  # the player switched the dark of the night off\nstatic func night() -> float:\n\tif off: return 0.0')])
ed('hud.gd',[('season = "sealock"}','season = "sealock", pwr = "pwr", herd = "mal", ppl = "wk", quest = "quests"}'),
 ('elif pressed != "none": msg','elif pressed == "night": Clk.off = not Clk.off; msg = "Шөнийн харанхуй хаалттай" if Clk.off else "Шөнийн харанхуй нээлттэй"; msg_t = 2.0\n\t\t\telif pressed != "none": msg'),
 ('hots[cur].append(["prof", Rect2(o + Vector2(4, 42), Vector2(78, 200))])','for h in [["prof", 42, 77], ["pwr", 119, 32], ["herd", 151, 19], ["ppl", 170, 40], ["vip", 210, 32]]: hots[cur].append([h[0], Rect2(o + Vector2(4, h[1]), Vector2(78, h[2]))])'),
 ('badge(c + 14, y - 2, "5")','if HU.gcount(): badge(c + 14, y - 2, str(HU.gcount()))'),
 ('var J := Rect2(g.jx, g.jy, g.jw, g.jh); im("chat", J)','_quest(); var J := Rect2(g.jx, g.jy, g.jw, g.jh); im("chat", J)'),
 ('slice("season_fr", Rect2(x, y, sw + 50, 28)','hots[cur].append(["season", Rect2(x, y - 6, 124, 40)]); hots[cur].append(["night", Rect2(x + 128, y - 6, 44, 40)])\n\tslice("season_fr", Rect2(x, y, sw + 50, 28)'),
 ('func ev() -> Vector2:','''var qst := []  # the quest that is being done: [text, progress, prize is ready]
func _quest() -> void:  # over the chat, beside the first gift
	if qst.is_empty(): return
	var r := Rect2(g.L + 36, g.jy - 42, 226, 36); var on: bool = qst[2]; hit("quest", r)
	box(r, Color("241709e6"), 1.6, Color("ffd24a") if on else Color("c9972b"), 11); cv.draw_circle(Vector2(r.position.x + 18, r.position.y + 18), 6, Color("ffd24a") if on else Color("c9972b"), false, 2.2, true); cv.draw_circle(Vector2(r.position.x + 18, r.position.y + 18), 2.4, Color("ffe9b0"), true, -1, true)
	var px := minf(11.5, 11.5 * 184 / maxf(1, Assets.width(IB, qst[0], 11.5))); tx(IB, qst[0], r.position.x + 33, r.position.y + 12, px, Color("fff3cf"), -1, 0); tx(IB, qst[1], r.position.x + 33, r.position.y + 26, 11, Color("9bf07a") if on else Color("ffd770"), -1, 0)

func ev() -> Vector2:''')])
ed('hud.gd',[('	if r != res or t != tot: res = r; tot = t; still()','''	if HU.D.is_empty(): return
	HQ.open(); var c := HQ.cur(); var z := []
	if c: var v := HQ.val(c); z = [c.t, "Шагнал авах" if v >= c.g else "%s / %s" % [GS.f(v), GS.f(c.g)], v >= c.g]
	if r != res or t != tot or z != qst: res = r; tot = t; qst = z; still()''')])
# what counts for the quests
ed('gs.gd',[('sold += g; say("+%s','sold += g; HQ.did("sell"); say("+%s'),
 ('if n > 0: res[o] += n; ws[k].ready -= n\n','if n > 0: res[o] += n; ws[k].ready -= n; HQ.did("col", int(n))\n'),
 ('	ws[k].n += m; return m','	ws[k].n += m; HQ.did("wsq"); return m'),
 ('ver += 1; say("%s Lv %d боллоо" % [D.bld[k].n, bld[k]]);','ver += 1; HQ.did("up"); say("%s Lv %d боллоо" % [D.bld[k].n, bld[k]]);')])
ed('gx.gd',[('upd(); GS.say("Тэрэг гарлаа")','upd(); HQ.did("ord"); GS.say("Тэрэг гарлаа")'),('	var q := hcalc(); if heal != null or q.n < 1 or not GS.has(q.c): return\n	var A := {}','	var q := hcalc(); if heal != null or q.n < 1 or not GS.has(q.c): return\n	HQ.did("heal"); var A := {}')])
ed('wg.gd',[('	mid += 1; mar.append(','	HQ.did("wms"); mid += 1; mar.append('),('	if r.win:\n		var P := {gold','	if r.win:\n		HQ.did("win"); var P := {gold')])
ed('cp.gd',[('	an += 1; return true','	an += 1; HQ.did("ta"); return true'),('		aw += 1; P.alt','		HQ.did("win"); aw += 1; P.alt'),('	var n := stars(F); var o := st(c, s, h); var b','	HQ.did("win"); var n := stars(F); var o := st(c, s, h); var b')])

p=P+'test/monkey.gd'; s=open(p).read(); s=s.replace('GS.D.at.merge(WG.D.get("at", {})); GS.res.stn','GS.D.at.merge(WG.D.get("at", {})); GS.D.at.merge(HU.D.at); GS.res.stn'); open(p,'w').write(s)
