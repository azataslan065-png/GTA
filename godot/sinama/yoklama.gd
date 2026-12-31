extends SceneTree
func _init() -> void:
	for d in ["binalar", "esyalar"]:
		for f in DirAccess.get_files_at("res://model/y/" + d):
			if not f.ends_with(".glb"): continue
			var s: Node3D = load("res://model/y/%s/%s" % [d, f]).instantiate(); var k := AABB(); var ilk := true; var ad := []
			for m in s.find_children("*", "MeshInstance3D", true, false):
				var b: AABB = Tasit._yerel(m, s) * (m as MeshInstance3D).mesh.get_aabb(); k = b if ilk else k.merge(b); ilk = false; ad.append(String(m.name))
			print(f, " ", (k.position * 100).round() / 100, " boyut ", (k.size * 100).round() / 100, "  ", ",".join(ad.slice(0, 8)))
			s.free()
	quit()
