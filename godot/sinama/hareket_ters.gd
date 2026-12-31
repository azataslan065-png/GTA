extends SceneTree
## Bizim iskeletteki klipleri (insan/hareket_e.res) Model Üretme insanlarının Mixamo iskeletine aktarır,
## Mixamo kaynaklı yeni hareketleri de iz yolunu değiştirerek ekler. Çıktı: insan/hareket_m.res,
## iz yolları "Skeleton3D:<kemik>", kalça yüksekliği başvuru iskeletinde (yalikent hareketleri, 0,986 m).
## Oyunda her insan türü için kalça konumu kendi boyuna ölçeklenir (kod/sakin.gd).
const BIZ := ["dur", "dur2", "yuru", "konus", "telefon", "kolbagli", "dinle", "selam", "evet", "gul", "alkis", "sevin", "bakin", "tartis"]
const DIS := ["bankta_otur", "kalp_masaji", "kelepcele", "kelepcele_supheli", "teslim_ol", "panik_kosu", "yakit_doldur"]
const DONGU := ["dur", "dur2", "yuru", "konus", "telefon", "kolbagli", "dinle", "bankta_otur", "kalp_masaji", "panik_kosu", "bakin", "tartis", "gul"]
const FPS := 30.
func _glob(S: Skeleton3D, k: int) -> Transform3D:
	var t := S.get_bone_pose(k); var q := S.get_bone_parent(k)
	while q >= 0: t = S.get_bone_pose(q) * t; q = S.get_bone_parent(q)
	return t
func _init() -> void:
	var E: Dictionary = _esle()
	var ref: Node3D = load("res://model/y/hareketler/arabaya_bin.glb").instantiate(); var K: Skeleton3D = ref.find_children("*", "Skeleton3D", true, false)[0]
	var hb: Node3D = load("res://insan/beden_0.scn").instantiate(); var S: Skeleton3D = hb.get_node("S"); var L0: AnimationLibrary = load("res://insan/hareket_e.res")
	var M := AnimationLibrary.new(); var kh := K.find_bone("Hips"); var pel := S.find_bone("pelvis")
	# hedef (Mixamo) -> kaynak (bizim) eşlemesi, hedefte ebeveyn önce
	var cift := []; for sn in E: var a := K.find_bone(sn); var b := S.find_bone(E[sn]); if a >= 0 and b >= 0: cift.append([a, b])
	var hk := {}; for c in cift: hk[c[0]] = c[1]
	var Qs := {}
	for c in cift:
		var cc = null; for d in cift: if K.get_bone_parent(d[0]) == c[0]: cc = d; break
		var q := Quaternion.IDENTITY
		if cc != null:
			var dt := (K.get_bone_global_rest(cc[0]).origin - K.get_bone_global_rest(c[0]).origin).normalized(); var ds := (S.get_bone_global_rest(cc[1]).origin - S.get_bone_global_rest(c[1]).origin).normalized()
			if dt.length() > .5 and ds.length() > .5: q = Quaternion(dt, ds)
		Qs[c[0]] = Basis(q)
	var s: float = K.get_bone_global_rest(kh).origin.y / S.get_bone_global_rest(pel).origin.y
	for ad in BIZ:
		var A: Animation = L0.get_animation(ad); var iz := {}
		for t in A.get_track_count(): var b := S.find_bone(String(A.track_get_path(t)).get_slice(":", 1)); if b >= 0: iz[[b, A.track_get_type(t)]] = t
		var n := maxi(1, int(ceil(A.length * FPS))); var R := {}; var P: Array[Vector3] = []; for c in cift: R[c[0]] = []
		for i in n + 1:
			var t := minf(A.length * i / n, A.length)
			for k in S.get_bone_count():
				S.set_bone_pose_rotation(k, A.rotation_track_interpolate(iz[[k, Animation.TYPE_ROTATION_3D]], t) if iz.has([k, Animation.TYPE_ROTATION_3D]) else S.get_bone_rest(k).basis.get_rotation_quaternion())
				S.set_bone_pose_position(k, A.position_track_interpolate(iz[[k, Animation.TYPE_POSITION_3D]], t) if iz.has([k, Animation.TYPE_POSITION_3D]) else S.get_bone_rest(k).origin)
			var G := {}
			for b in K.get_bone_count():
				var pb := K.get_bone_parent(b); var ub: Basis = G[pb] if pb >= 0 else Basis()
				if hk.has(b):
					var a: int = hk[b]; var Dd: Basis = _glob(S, a).basis.orthonormalized() * S.get_bone_global_rest(a).basis.orthonormalized().inverse()
					G[b] = Dd * Qs[b] * K.get_bone_global_rest(b).basis.orthonormalized(); R[b].append((ub.inverse() * G[b]).get_rotation_quaternion())
				else: G[b] = ub * K.get_bone_rest(b).basis.orthonormalized()
			var hp := _glob(S, pel).origin; P.append(K.get_bone_global_rest(kh).origin + (hp - S.get_bone_global_rest(pel).origin) * s)
		var Y := Animation.new(); Y.length = A.length; Y.loop_mode = Animation.LOOP_LINEAR if ad in DONGU else Animation.LOOP_NONE
		for b in R:
			var t := Y.add_track(Animation.TYPE_ROTATION_3D); Y.track_set_path(t, "Skeleton3D:" + K.get_bone_name(b)); var on: Quaternion = R[b][0]
			for i in n + 1:
				var q: Quaternion = R[b][i]
				if q.dot(on) < 0: q = -q
				on = q; Y.rotation_track_insert_key(t, Y.length * i / n, q)
		var t2 := Y.add_track(Animation.TYPE_POSITION_3D); Y.track_set_path(t2, "Skeleton3D:Hips"); for i in n + 1: Y.position_track_insert_key(t2, Y.length * i / n, P[i])
		Y.optimize(.001, .004); M.add_animation(ad, Y)
	for ad in DIS:
		var sc: Node3D = load("res://model/y/hareketler/%s.glb" % ad).instantiate(); var ap: AnimationPlayer = sc.find_children("*", "AnimationPlayer", true, false)[0]; var A: Animation = ap.get_animation(ap.get_animation_list()[0]).duplicate(true)
		for t in range(A.get_track_count() - 1, -1, -1):
			var p := String(A.track_get_path(t)); var on := p.get_slice(":", 0)
			if on.contains("arka") or not on.ends_with("Skeleton3D"): A.remove_track(t); continue
			A.track_set_path(t, "Skeleton3D:" + p.get_slice(":", 1))
		A.loop_mode = Animation.LOOP_LINEAR if ad in DONGU else Animation.LOOP_NONE; M.add_animation(ad, A); sc.free()
	print("M kayıt ", ResourceSaver.save(M, "res://insan/hareket_m.res", ResourceSaver.FLAG_COMPRESS), " ", M.get_animation_list().size(), " klip"); quit()
const ESLE := {Hips = "pelvis", Spine = "spine_01", Spine1 = "spine_02", Spine2 = "spine_03", Neck = "neck_01", Head = "head"}
const YAN := {Shoulder = "clavicle", Arm = "upperarm", ForeArm = "lowerarm", Hand = "hand", UpLeg = "thigh", Leg = "calf", Foot = "foot", ToeBase = "ball"}
const PARMAK := {Thumb = "thumb", Index = "index", Middle = "middle", Ring = "ring", Pinky = "pinky"}
func _esle() -> Dictionary:
	var E := ESLE.duplicate()
	for q in [["Left", "l"], ["Right", "r"]]:
		for k in YAN: E[q[0] + k] = "%s_%s" % [YAN[k], q[1]]
		for k in PARMAK: for i in 3: E["%sHand%s%d" % [q[0], k, i + 1]] = "%s_0%d_%s" % [PARMAK[k], i + 1, q[1]]
	return E
