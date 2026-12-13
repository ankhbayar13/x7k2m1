@tool
extends EditorScript

const SUPPORTED_EXTENSIONS := [
	"png", "jpg", "jpeg", "webp", "svg", "tres", "res",
	"glb", "gltf", "obj", "fbx", "dae",
	"wav", "ogg", "mp3", "m4a",
	"ttf", "otf"
]
const SKIP_DIRS := [".git", ".github", "godot", "node_modules", "vendor", "dist", "build"]

var copied := 0
var skipped := 0
var failures: Array[String] = []

func _run() -> void:
	copied = 0
	skipped = 0
	failures.clear()
	var project_root := ProjectSettings.globalize_path("res://").trim_suffix("/")
	var source_root := project_root.get_base_dir()
	var destination_root := project_root.path_join("assets/imported_web")
	DirAccess.make_dir_recursive_absolute(destination_root)
	_copy_directory(source_root, destination_root, "")
	var report := {
		"source": source_root,
		"destination": "res://assets/imported_web",
		"copied_files": copied,
		"skipped_files": skipped,
		"failures": failures
	}
	var report_file := FileAccess.open("res://assets/import_report.json", FileAccess.WRITE)
	if report_file:
		report_file.store_string(JSON.stringify(report, "\t"))
	print("Web asset import complete: %d copied, %d skipped, %d failures." % [copied, skipped, failures.size()])
	if not failures.is_empty():
		push_warning("Some assets could not be copied. See res://assets/import_report.json")

func _copy_directory(source: String, destination: String, relative: String) -> void:
	var dir := DirAccess.open(source)
	if dir == null:
		failures.append("Cannot open: " + source)
		return
	DirAccess.make_dir_recursive_absolute(destination)
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		if entry == "." or entry == "..":
			entry = dir.get_next()
			continue
		var source_path := source.path_join(entry)
		var relative_path := relative.path_join(entry) if relative != "" else entry
		if dir.current_is_dir():
			if SKIP_DIRS.has(entry):
				entry = dir.get_next()
				continue
			_copy_directory(source_path, destination.path_join(entry), relative_path)
		else:
			var extension := entry.get_extension().to_lower()
			if SUPPORTED_EXTENSIONS.has(extension):
				var error := DirAccess.copy_absolute(source_path, destination.path_join(entry))
				if error == OK:
					copied += 1
				else:
					failures.append("%s (error %s)" % [relative_path, error])
			else:
				skipped += 1
		entry = dir.get_next()
	dir.list_dir_end()
