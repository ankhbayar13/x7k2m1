# График: Бага, Дунд, Өндөр. Мөн дулаан алтан өнгө (3D LUT), tonemap
extends RefCounted
const NAMES := ["Бага", "Дунд", "Өндөр"]
#            нягт  MSAA  сүүдэр  холд   зөөлөн өвс  холд  normal  particle  гялбаа
const LEVEL := [
	[0.62, 0, 1024, 11.0, 1, 0.22, 8.0, 0.0, 0.4, false],
	[0.80, 1, 2048, 14.0, 2, 0.50, 12.0, 1.0, 0.75, false],
	[1.00, 2, 4096, 18.0, 3, 1.00, 16.0, 1.0, 1.0, true]]
var level := 1
var bits := 1.0

func apply(i: int, vp: Viewport, land: Node3D) -> void:
	level = i
	var L: Array = LEVEL[i]
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale = L[0]
	vp.msaa_3d = L[1]
	vp.anisotropic_filtering_level = [Viewport.ANISOTROPY_DISABLED, Viewport.ANISOTROPY_2X, Viewport.ANISOTROPY_4X][i]
	RenderingServer.directional_shadow_atlas_set_size(L[2], true)
	RenderingServer.directional_soft_shadow_filter_set_quality(L[4])
	land.sun.directional_shadow_max_distance = L[3]
	land.thick(L[5], L[6])
	RenderingServer.global_shader_parameter_set("detail", L[7])
	bits = L[8]
	var e: Environment = land.env
	e.glow_enabled = L[9]
	e.glow_intensity = 0.35
	e.glow_strength = 0.9
	e.glow_bloom = 0.02
	e.glow_hdr_threshold = 1.0
	e.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT

static func grade(e: Environment) -> void:
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_exposure = 1.0
	e.tonemap_white = 5.0
	e.adjustment_enabled = true
	e.adjustment_color_correction = lut()

static func lut() -> ImageTexture3D:   # сүүдэр хөхөвтөр ягаан, гэрэл алтан
	var n := 17
	var L: Array[Image] = []
	for b in n:
		var im := Image.create(n, n, false, Image.FORMAT_RGB8)
		for g in n:
			for r in n:
				var c := Vector3(r, g, b) / (n - 1.0)
				var l := c.dot(Vector3(0.30, 0.59, 0.11))
				c = Vector3(l, l, l).lerp(c, 0.98)                                   # ханасан
				c = c.lerp(Vector3(_s(c.x), _s(c.y), _s(c.z)), 0.30)                 # тодосгол
				var sh := pow(1.0 - clampf(l, 0, 1), 3.0)
				var hi := smoothstep(0.25, 0.95, l)
				c += Vector3(0.018, 0.004, 0.030) * sh
				c *= Vector3(1.0, 1.0, 1.0).lerp(Vector3(1.04, 1.0, 0.92), hi)
				im.set_pixel(r, g, Color(clampf(c.x, 0, 1), clampf(c.y, 0, 1), clampf(c.z, 0, 1)))
		L.append(im)
	var t := ImageTexture3D.new()
	t.create(Image.FORMAT_RGB8, n, n, n, false, L)
	return t

static func _s(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)
