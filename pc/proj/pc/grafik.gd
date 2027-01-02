# Бага, Дунд, Өндөр: компьютерын хувилбарын утгууд. ../game/grafik.gd-г орлоно (D.gfx). «Тохиргоо» цонхны сонголт хэвээр
extends "res://grafik.gd"
#          3D нягт    MSAA  манан, мод хэр хол   нарийн мод   цэцэг        сүүдэр        зөөлөн  өвс нягт, хол   normal  гялбаа тоос
const PCL := [
	{"name": "Бага", "lines": 620, "msaa": 0, "view": 1.25, "fview": 1.1, "near": 9.0, "thin": 0.6, "crisp": 7.0, "fcrisp": 6.0, "fx": 0.5, "shade": 13.0, "sh": 1024, "shd": 12.0, "soft": 1, "grass": 0.24, "far": 8.5, "nm": 0.0, "glow": false},
	{"name": "Дунд", "lines": 900, "msaa": 1, "view": 1.6, "fview": 1.5, "near": 13.0, "thin": 1.0, "crisp": 11.0, "fcrisp": 9.0, "fx": 0.8, "shade": 13.0, "sh": 2048, "shd": 16.0, "soft": 2, "grass": 0.55, "far": 13.0, "nm": 1.0, "glow": false},
	{"name": "Өндөр", "lines": 4000, "msaa": 2, "view": 1.9, "fview": 1.8, "near": 13.0, "thin": 1.0, "crisp": 15.0, "fcrisp": 13.0, "fx": 1.0, "shade": 13.0, "sh": 4096, "shd": 22.0, "soft": 3, "grass": 1.0, "far": 17.0, "nm": 1.0, "glow": true}]
var P: Node
func says() -> Dictionary: return {"shadow": "Өндөр байх тусам мод, дүрийн сүүдэр нарийн, хол хүртэл гарна.", "hz": "60 бол хөдөлгөөн зөөлөн, 30 бол компьютер бага ачаална.", "res": "Өндөр байх тусам зураг тод, харин компьютер илүү ачаална."}
func of(i: float) -> Dictionary: return PCL[clampi(int(i), 0, 2)]
func set_level() -> void:
	super(); var W := now(); var S := pick("shadow"); var V: Viewport = D.get_viewport(); V.anisotropic_filtering_level = [Viewport.ANISOTROPY_DISABLED, Viewport.ANISOTROPY_2X, Viewport.ANISOTROPY_4X][clampi(int(D.menu.o.gfx), 0, 2)]
	RenderingServer.directional_shadow_atlas_set_size(S.sh, true); RenderingServer.directional_soft_shadow_filter_set_quality(S.soft); RenderingServer.global_shader_parameter_set("detail", W.nm)
	if P.land: P.land.sun.directional_shadow_max_distance = S.shd; P.land.glow(W.glow)
	if P.nut: P.nut.thick(W.grass, W.far)
