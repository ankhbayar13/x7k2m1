# Naadam: archery, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
const DL:= [["Хөх", 0, "1d3f8f", "dca952", "ffffff", 0, 0], ["Хүрэн", 0, "6b2a17", "dca952", "ffffff", 0, 0], ["Ногоон", 0, "1f5a35", "dca952", "ffffff", 0, 0], ["Улаан", 0, "8f1716", "dca952", "ffffff", 0, 0], ["Бор", 0, "7a5227", "dca952", "ffffff", 0, 0], ["Мөнгөлөг", 0, "8b93a3", "dca952", "ffffff", 0, 0], ["Хар", 0, "1b1b22", "dca952", "ffffff", 0, 0], ["Ягаан хүрэн", 0, "5a1440", "dca952", "ffffff", 0, 0],
	["Оюу торго", 1, "0f8f95", "f2e2b0", "4fdcd8", 1, 0], ["Дарс торго", 1, "8f1443", "f0c58a", "d8508a", 1, 0], ["Ногоон торго", 1, "1a7a3c", "f3dc8c", "3cc470", 1, 0], ["Хар торго", 1, "17171d", "d9d9e2", "6e6e86", 1, 0],
	["Үүлэн хээ", 2, "14318c", "f4e3b2", "e9eefc", 2, 0], ["Бадам хээ", 2, "a50f12", "ffd873", "f0b13a", 3, 0], ["Өлзий хээ", 2, "2f7f63", "f3f6ec", "e6f4dc", 4, 0],
	["Хөх луу", 3, "0b1f66", "ffcf55", "ffca45", 2, 1], ["Улаан луу", 3, "8c0a0c", "ffdc78", "ffd050", 3, 1], ["Цагаан луу", 3, "aeb4c4", "2f4fa8", "3258c0", 2, 1],
	["Аймгийн мэргэн", 4, "0f6a72", "e8eef7", "cfe4ff", 1, 2, 2], ["Дархан мэргэн", 4, "2c0a4a", "ffdf70", "ffcb45", 4, 2, 8]]
const GL:= [["Бор", 0, "6b3821", "d19a3d", "1c4a3d"], ["Хар", 0, "2b2628", "b98a44", "5c1512"], ["Улаан булгаар", 1, "7d1612", "f0c560", "151012"], ["Цагаан", 1, "d8d0c0", "2b57a8", "2b57a8"], ["Ногоон булгаар", 1, "1f4d2c", "f0d27a", "7a1410"], ["Хөх хатгамал", 2, "16306f", "f3f0e0", "c9a13a"], ["Хааны алтан", 3, "a8731c", "7d0f0f", "7d0f0f"], ["Мэргэний", 4, "2a0a44", "ffd760", "ffd760", 0, 0, 3]]
const BW:= [["Эвэр нум", 0, "a87850", "655044", "9e2219", "e4b458", "000000", 0, 0, 0, "ebe8df", "c39d69"], ["Хус нум", 1, "ecd9ae", "d9bd86", "b01818", "7a1410", "8a4a1c", 1, 0, 0, "d42a1c", "e6d3a4"], ["Мөнгөн нум", 2, "39455f", "24304d", "1f55b0", "e6ecf6", "cfdcf2", 2, 0, 0, "4f8fe8", "c9d2e0"], ["Хааны алтан", 3, "8a1210", "5a0c0e", "d79a1e", "ffd860", "ffcf4a", 3, 0, 0, "ffcf3a", "8f1a14"], ["Мэргэний нум", 4, "35105c", "1c0a34", "ffd760", "ffe07a", "ffd45a", 4, 0, 3, "a04cf0", "f0d27a"]]
const PR:= [[0, 160, 700, 1500, 0], [0, 80, 350, 800, 0], [0, 100, 400, 900, 0]]
const TN:= ["Энгийн", "Торгон", "Хатгамал", "Хааны", "Цолны"]
static func list(k: int) -> Array: return [DL, GL, BW][k]
static func need(k: int, i: int) -> int: var d: Array = list(k)[i]; return int(d[9]) if k == 2 and d[1] == 4 else int(d[7]) if d[1] == 4 else 0
static func price(k: int, i: int) -> int: return PR[k][list(k)[i][1]]
static var alt_:= -1
static var live:= false; static var net:={}; static var spent:= 0; static var sent:= ""
static func link() -> void:
	if live: return
	var s:= ""
	for a in NDG.args():
		if a == "--live": s = NDG.su_get(); live = true
		if a.begins_with("--net="): s = FileAccess.get_file_as_string(a.substr(6)); live = true
	var d = JSON.parse_string(s) if s != "" else null
	if d is Dictionary: net = d
static func send(o: Dictionary) -> void:
	o["sp"] = spent; sent = JSON.stringify(o)
	if live: NDG.su_put(sent)
static func alt() -> int:
	if live: return maxi(0, int(net.get("alt", 0)) - spent)
	if alt_ < 0: var f:= ConfigFile.new(); alt_ = int(f.get_value("a", "alt", 100000)) if f.load("user://alt.cfg") == OK else 100000
	return alt_
static func set_alt(v: int) -> void:
	if live: spent = maxi(spent, int(net.get("alt", 0)) - v); return
	alt_ = maxi(0, v); var f:= ConfigFile.new(); f.set_value("a", "alt", alt_); f.save("user://alt.cfg")
const EVERY:= 10800; const LONG:= 1200
static var forced:= 0.0
static func local() -> float:
	if live: return Time.get_unix_time_from_system() + float(net.get("off", 0)) / 1000.0 + 28800.0
	return Time.get_unix_time_from_system() + int(Time.get_time_zone_from_system().bias) * 60
static func nad_id() -> int: return int(forced) if local() < forced else int(local() / EVERY)
static func nad_left() -> float:
	var n:= local(); return maxf(maxf(0.0, LONG - fmod(n, EVERY)), forced - n)
static func nad_wait() -> float: return EVERY - fmod(local(), EVERY)
static func hms(x: float) -> String: var i:= int(ceil(x)); return "%02d:%02d:%02d" % [i / 3600, i / 60 % 60, i % 60] if i >= 3600 else "%02d:%02d" % [i / 60, i % 60]
static func nd_free() -> void: alt_ = -1; live = false; net = {}; spent = 0; sent = ""; forced = 0.0
