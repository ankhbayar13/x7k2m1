class_name MU
# Music (index.html MUSV, script vilmus): the village tune plays only in the village and its windows, and stops in every war,
# on the world map and in the Naadam games. The page plays it (window.gmus); the campaign has its own tunes (a_host.gd).
static var on := true; static var vol := 0.05  # as in the current game: 5% at first
static func js(s: String) -> void: if OS.has_feature("web"): JavaScriptBridge.eval(s)
static func village() -> void: js("window.gmus&&window.gmus(%s,%f)" % ["'v'" if on else "0", vol])
static func quiet() -> void: js("window.gmus&&window.gmus(0)")
static func set_on(v: bool) -> void: on = v; village()
static func set_vol(v: float) -> void: vol = clampf(snappedf(v, 0.05), 0, 1); js("window.gvol&&window.gvol(%f)" % vol)
