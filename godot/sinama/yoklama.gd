extends SceneTree
func _say(p: String) -> int:
	var s: Node3D = load(p).instantiate(); var n := 0
	for m in s.find_children("*", "MeshInstance3D", true, false):
		var me: Mesh = (m as MeshInstance3D).mesh
		for i in me.get_surface_count(): n += me.surface_get_array_index_len(i) / 3 if me.surface_get_array_index_len(i) > 0 else me.surface_get_array_len(i) / 3
	s.free(); return n
func _init() -> void:
	for p in ["res://model/otobus.glb", "res://model/arac_minivan.glb", "res://model/tanker.glb", "res://model/motosiklet.glb"]: print(p.get_file(), " ", _say(p))
	for d in ["araclar", "tekneler", "binalar", "esyalar", "insanlar", "hayvanlar"]:
		for f in DirAccess.get_files_at("res://model/y/" + d):
			if f.ends_with(".glb"): print(d, "/", f, " ", _say("res://model/y/%s/%s" % [d, f]))
	quit()
