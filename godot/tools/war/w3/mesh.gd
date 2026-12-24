extends SceneTree
# mesh.gd : /tmp/w3/models.bin (float corners, colours, triangles) -> map/meshes.bin: small ready surfaces, packed
func _init() -> void:
	var J: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("/tmp/w3/models.json")); var b := FileAccess.get_file_as_bytes("/tmp/w3/models.bin"); var o := 0; var out := []
	for m in J.models:
		var nv := int(m.nv); var ni := int(m.ni); var f := b.slice(o, o + nv * 12).to_float32_array(); o += nv * 12; var c := b.slice(o, o + nv * 4); o += nv * 4; var ix := b.slice(o, o + ni * 4).to_int32_array(); o += ni * 4
		var V := PackedVector3Array(); var C := PackedColorArray(); V.resize(nv); C.resize(nv)
		for i in nv: V[i] = (Vector3(f[i * 3], f[i * 3 + 1], f[i * 3 + 2]) * 16).round() / 16; C[i] = Color8(c[i * 4] & 252, c[i * 4 + 1] & 252, c[i * 4 + 2] & 252, c[i * 4 + 3])
		for i in range(0, ni, 3): var q := ix[i + 1]; ix[i + 1] = ix[i + 2]; ix[i + 2] = q
		var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_COLOR] = C; A[Mesh.ARRAY_INDEX] = ix
		var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES); out.append(am.get("_surfaces"))
	var raw := var_to_bytes(out); var z := raw.compress(FileAccess.COMPRESSION_GZIP); var w := FileAccess.open("/tmp/god/wdata/map/meshes.gz", FileAccess.WRITE); w.store_32(raw.size()); w.store_buffer(z); w.close()
	print("models ", out.size(), " raw ", raw.size(), " packed ", z.size(), " ", str(out[0]).left(200)); quit()
