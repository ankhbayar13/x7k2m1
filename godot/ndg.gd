class_name NDG
# The three new Naadam games (nd/bu wrestling, nd/su archery, nd/mr horse race) inside the running app. nd_host.gd shows one of them, this file is
# what the games ask for: where their files are, their saves, the wallet, the way out. Nothing goes to a server or to the page's storage yet:
# saves live as long as the app is open (save.bu, save.su, save.mr have the same content as bukh1, S.sur, hurdan1 of the current game).
static var host = null; static var save := {}; static var stage := ""; static var M := {}
static func map() -> Dictionary:
	if M.is_empty(): M = JSON.parse_string(FileAccess.get_file_as_string("res://nd/map.json"))
	return M
static func at(g: String, n: String) -> String: return "res://nd/%s/%s.bin" % [map().at[g][n], n]
static func args() -> PackedStringArray: return host.args
static func sharp(q: float) -> void: host.sharp(q)
static var title := {a = "Цолгүй харваач", r = "Нээгдсэн нас: Даага", w = "Цолгүй бөх"}  # what the Naadam window says under each game
static func played() -> void: HQ.did("nd")  # a whole match, contest or race: the «Наадамд тоглох» quests
static func out() -> void: host.leave.call_deferred()

# ---- archery pays with the app's Алт
static var paid := 0
static func su_get() -> String: paid = 0; return JSON.stringify({alt = int(GS.res.alt), off = 0, sv = save.get("su"), nm = [], sh = [], top = []})
static func su_put(s: String) -> void:
	var d: Dictionary = JSON.parse_string(s); save.su = d.sv; var sp := int(d.sp)
	if sp > paid: GS.res.alt = maxf(0, GS.res.alt - (sp - paid)); GS.ver += 1
	paid = sp

# ---- files. In the project they are all here; on the web each game is a pack (tools/web.py) brought when it is needed.
# c: all three, d: wrestling and archery, then one for each game; the horses are one pack for each age.
const AGES := ["daaga", "shudlen", "hyazaalan", "soyolon", "ihnas", "azarga"]
static var early := false; static var got := {}; static var asked := {}
static func file(p: String) -> String: return ("/tmp/god/web/" if Assets.sim else "/w/") + "nd_%s.pck" % p
static func have(p: String) -> bool:
	if Assets.FL.is_empty() or got.has(p): return true
	if not asked.has(p):
		asked[p] = Time.get_ticks_msec()
		if Assets.sim == "": JavaScriptBridge.eval("window.gfile('nd_%s.pck')" % p)
	if Assets.sim and Time.get_ticks_msec() - int(asked[p]) < 400: return false
	if not FileAccess.file_exists(file(p)) or not ProjectSettings.load_resource_pack(file(p)): return false
	got[p] = true; return true
static func all(L: Array) -> bool:
	var o := true; for p in L: if not have(p): o = false
	return o
static func drop(keep: Array) -> void:  # files of the other games leave the memory
	if Assets.FL.is_empty(): return
	for p in got.keys(): if not p in keep: got.erase(p); asked.erase(p); if Assets.sim == "": DirAccess.remove_absolute(file(p)); JavaScriptBridge.eval("window.gdrop('nd_%s.pck')" % p)
static func part(L: Array) -> float:  # how much has come, 0..1
	if Assets.FL.is_empty(): return 1.0
	if Assets.sim: return float(L.filter(func(p): return got.has(p)).size()) / L.size()
	return float(JavaScriptBridge.eval("window.gpart('%s')" % ",".join(L.map(func(p): return "nd_%s.pck" % p))))
static func needs(g: String) -> Array:
	if g != "mr": return ["c", "d", g]
	var a := 0; if save.has("mr"): var d = JSON.parse_string(save.mr); if d is Dictionary: a = clampi(int(d.get("open", 0)), 0, 5)
	return ["c", "mr", "mr%d" % a]
static func age(i: int) -> bool: return have("mr%d" % clampi(i, 0, 5))  # the horse race asks before it shows horses of another age
