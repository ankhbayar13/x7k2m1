extends Control
# The 64 x 64 drawing board of the seal: one small picture shown with hard edges, enlarged by zoom.
var pg; var t: ImageTexture
func _init() -> void: mouse_filter = MOUSE_FILTER_IGNORE; texture_filter = TEXTURE_FILTER_NEAREST; clip_contents = true
func fresh() -> void:
	var im: Image = pg.image(pg.D, true)
	if t == null: t = ImageTexture.create_from_image(im)
	else: t.update(im)
	queue_redraw()
func _draw() -> void:
	if t == null: return
	var n: float = 64.0 / pg.zm; var c := size.x / n; draw_texture_rect_region(t, Rect2(Vector2.ZERO, size), Rect2(pg.off, Vector2(n, n))); var L := PackedVector2Array(); var f := Vector2(fposmod(-pg.off.x, 1.0), fposmod(-pg.off.y, 1.0)) * c
	for i in int(n) + 1: L.append_array([Vector2(f.x + i * c, 0), Vector2(f.x + i * c, size.y), Vector2(0, f.y + i * c), Vector2(size.x, f.y + i * c)])
	draw_multiline(L, Color(0, 0, 0, 0.13)); var m: Vector2 = (Vector2(32, 32) - pg.off) * c; draw_multiline(PackedVector2Array([Vector2(m.x, 0), Vector2(m.x, size.y), Vector2(0, m.y), Vector2(size.x, m.y)]), Color(0, 0, 0, 0.4), 1.5)
