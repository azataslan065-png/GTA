extends SceneTree
func _init() -> void:
	for f in DirAccess.get_files_at("res://model/y/insanlar"):
		if not f.ends_with(".glb"): continue
		var s: Node3D = load("res://model/y/insanlar/" + f).instantiate(); var sk: Skeleton3D = s.find_children("*", "Skeleton3D", true, false)[0]
		var ms := s.find_children("*", "MeshInstance3D", true, false); var ap = s.find_children("*", "AnimationPlayer", true, false)
		print(f, " sk=", s.get_path_to(sk), " ad=", sk.name, " kemik=", sk.get_bone_count(), " mesh=", ms.size(), " ap=", ap.size(), " kalca=", sk.get_bone_global_rest(sk.find_bone("Hips")).origin, " el=", sk.get_bone_global_rest(sk.find_bone("LeftHand")).origin)
		s.free()
	quit()
