extends SceneTree
# loads every script of nd/ and says which fail
func _init() -> void:
	for g in ["bu", "su", "mr"]:
		for f in DirAccess.get_files_at("res://nd/" + g): if f.ends_with(".gd"): var s = load("res://nd/%s/%s" % [g, f]); if s == null or not s.can_instantiate(): print("BAD ", g, " ", f)
	quit()
