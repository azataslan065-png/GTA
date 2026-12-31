extends SceneTree
func _init() -> void:
	var M: AnimationLibrary = load("res://insan/hareket_m.res")
	for ad in ["kalp_masaji", "kelepcele", "dur", "bankta_otur"]:
		var A: Animation = M.get_animation(ad)
		for t in A.get_track_count():
			if A.track_get_type(t) == Animation.TYPE_POSITION_3D: print(ad, " ", A.track_get_path(t), " ", A.track_get_key_value(t, 0), " ", A.track_get_key_value(t, A.track_get_key_count(t) - 1), " n=", A.track_get_key_count(t))
	var s: Node3D = load("res://model/y/hareketler/kalp_masaji.glb").instantiate(); for q in s.find_children("*", "Node3D", true, false): if not q is MeshInstance3D: print(s.get_path_to(q), " ", q.transform.origin, " ", q.scale)
	quit()
