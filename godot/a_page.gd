class_name APage
extends Control
# One campaign screen in the page's own units (941 high). Buttons are places with a call; a pressed one is drawn a little brighter.
var host; var W := 1671.0; var H := 941.0; var B := []; var down := ""; var t := 0.0
func _init() -> void: mouse_filter = MOUSE_FILTER_IGNORE; texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
func layer(fn: Callable, par: Node = null) -> Control:
	var c := Control.new(); c.mouse_filter = MOUSE_FILTER_IGNORE; c.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; if fn.is_valid(): c.draw.connect(fn.bind(c))
	(par if par else self).add_child(c); return c
func btn(id: String, r: Rect2, cb: Callable) -> Color: B.append([r, cb, id]); return Color(1.25, 1.25, 1.25) if down == id else Color.WHITE
func at(p: Vector2) -> int:
	for i in range(B.size() - 1, -1, -1): if B[i][0].has_point(p): return i
	return -1
func lay() -> void: pass
func tick(_dt: float) -> void: pass
func tap(_p: Vector2) -> void: pass
func swipe(_d: float) -> void: pass
func pressed() -> void: pass  # the look of a button changed
static func fm(n: float) -> String: return GS.f(roundf(n))
static func bez(p: float, x1: float, y1: float, x2: float, y2: float) -> float:  # css cubic-bezier
	var lo := 0.0; var hi := 1.0; var u := p
	for i in 14:
		u = (lo + hi) / 2; var x := 3 * u * (1 - u) * (1 - u) * x1 + 3 * u * u * (1 - u) * x2 + u * u * u
		if x < p: lo = u
		else: hi = u
	return 3 * u * (1 - u) * (1 - u) * y1 + 3 * u * u * (1 - u) * y2 + u * u * u
static func io(p: float) -> float: return bez(p, 0.42, 0, 0.58, 1)
