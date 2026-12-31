extends SceneTree
## Model Üretme hareketlerini (Mixamo iskeleti, model/y/hareketler) bizim iskelete aktarır ve
## insan/hareket_e.res, hareket_k.res kütüphanelerine ekler; olcu.json'a süreleri yazar.
## Yöntem: dünya uzayında dönüş farkı. G_hedef = D * Q * G_hedef_dinlenme, D = G_kaynak * G_kaynak_dinlenme⁻¹,
## Q hedef kemiğin dinlenme yönünü kaynağınkine çevirir (iki iskelet de aynı A duruşunda, Q küçük kalır).
const ESLE := {Hips = "pelvis", Spine = "spine_01", Spine1 = "spine_02", Spine2 = "spine_03", Neck = "neck_01", Head = "head"}
const YAN := {Shoulder = "clavicle", Arm = "upperarm", ForeArm = "lowerarm", Hand = "hand", UpLeg = "thigh", Leg = "calf", Foot = "foot", ToeBase = "ball"}
const PARMAK := {Thumb = "thumb", Index = "index", Middle = "middle", Ring = "ring", Pinky = "pinky"}
const DONGU := ["bankta_otur", "panik_kosu", "bisiklet", "direksiyon_sag", "direksiyon_sol"]
const FPS := 30.
func _esle() -> Dictionary:
	var E := ESLE.duplicate()
	for s in [["Left", "l"], ["Right", "r"]]:
		for k in YAN: E[s[0] + k] = "%s_%s" % [YAN[k], s[1]]
		for k in PARMAK: for i in 3: E["%sHand%s%d" % [s[0], k, i + 1]] = "%s_0%d_%s" % [PARMAK[k], i + 1, s[1]]
	return E
func _glob(S: Skeleton3D, k: int) -> Transform3D:
	var t := S.get_bone_pose(k); var q := S.get_bone_parent(k)
	while q >= 0: t = S.get_bone_pose(q) * t; q = S.get_bone_parent(q)
	return t
func _init() -> void:
	var E := _esle(); var olcu: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://insan/olcu.json"))
	var D := DirAccess.get_files_at("res://model/y/hareketler"); var ozet := []
	for cins in [["e", 0], ["k", 1]]:
		var hb: Node3D = load("res://insan/beden_%d.scn" % cins[1]).instantiate(); var S: Skeleton3D = hb.get_node("S"); var L: AnimationLibrary = load("res://insan/hareket_%s.res" % cins[0])
		var pel := S.find_bone("pelvis"); var ust := S.get_bone_global_rest(S.get_bone_parent(pel))
		for f in D:
			if not f.ends_with(".glb"): continue
			var ad := f.get_basename(); var sc: Node3D = load("res://model/y/hareketler/" + f).instantiate(); var K: Skeleton3D = null
			for q in sc.find_children("*", "Skeleton3D", true, false): if not String(q.get_parent().name).begins_with("arka") and q.find_bone("Hips") >= 0 and (K == null or not String(sc.get_path_to(q)).contains("arka")): K = q
			var ap: AnimationPlayer = sc.find_children("*", "AnimationPlayer", true, false)[0]; var A: Animation = ap.get_animation(ap.get_animation_list()[0]); var kp := String(sc.get_path_to(K))
			# kaynak izleri: kemik -> iz
			var iz := {}
			for t in A.get_track_count():
				var p := String(A.track_get_path(t)); if p.get_slice(":", 0) != kp: continue
				var b := K.find_bone(p.get_slice(":", 1)); if b >= 0: iz[[b, A.track_get_type(t)]] = t
			# eşleşen kemikler, hedefte ebeveynden önce gelecek sırada
			var cift := []
			for sn in E: var a := K.find_bone(sn); var b := S.find_bone(E[sn]); if a >= 0 and b >= 0: cift.append([a, b])
			cift.sort_custom(func(x, y): return x[1] < y[1])
			var hk := {}; for c in cift: hk[c[1]] = c[0]
			# dinlenme yön düzeltmesi Q (ilk eşleşen çocuğa doğru)
			var Qs := {}
			for c in cift:
				var cc = null; for d in cift: if S.get_bone_parent(d[1]) == c[1]: cc = d; break
				var q := Quaternion.IDENTITY
				if cc != null:
					var dt := (S.get_bone_global_rest(cc[1]).origin - S.get_bone_global_rest(c[1]).origin).normalized(); var ds := (K.get_bone_global_rest(cc[0]).origin - K.get_bone_global_rest(c[0]).origin).normalized()
					if dt.length() > .5 and ds.length() > .5: q = Quaternion(dt, ds)
				Qs[c[1]] = Basis(q)
			var n := maxi(1, int(ceil(A.length * FPS))); var R := {}; var P: Array[Vector3] = []; for c in cift: R[c[1]] = []
			var kh := K.find_bone("Hips"); var s: float = S.get_bone_global_rest(pel).origin.y / K.get_bone_global_rest(kh).origin.y
			for i in n + 1:
				var t := minf(A.length * i / n, A.length)
				for k in K.get_bone_count():
					K.set_bone_pose_rotation(k, A.rotation_track_interpolate(iz[[k, Animation.TYPE_ROTATION_3D]], t) if iz.has([k, Animation.TYPE_ROTATION_3D]) else K.get_bone_rest(k).basis.get_rotation_quaternion())
					K.set_bone_pose_position(k, A.position_track_interpolate(iz[[k, Animation.TYPE_POSITION_3D]], t) if iz.has([k, Animation.TYPE_POSITION_3D]) else K.get_bone_rest(k).origin)
				var G := {} # hedef iskelet uzayında güncel dönüşler
				for b in S.get_bone_count():
					var pb := S.get_bone_parent(b); var ub: Basis = G[pb] if pb >= 0 else Basis()
					if hk.has(b):
						var a: int = hk[b]; var Dd: Basis = _glob(K, a).basis.orthonormalized() * K.get_bone_global_rest(a).basis.orthonormalized().inverse()
						G[b] = Dd * Qs[b] * S.get_bone_global_rest(b).basis.orthonormalized(); R[b].append((ub.inverse() * G[b]).get_rotation_quaternion())
					else: G[b] = ub * S.get_bone_rest(b).basis.orthonormalized()
				var hp := _glob(K, kh).origin; P.append(ust.affine_inverse() * (S.get_bone_global_rest(pel).origin + (hp - K.get_bone_global_rest(kh).origin) * s))
			var Y := Animation.new(); Y.length = A.length; Y.loop_mode = Animation.LOOP_LINEAR if ad in DONGU else Animation.LOOP_NONE
			for b in R:
				var t := Y.add_track(Animation.TYPE_ROTATION_3D); Y.track_set_path(t, "S:" + S.get_bone_name(b)); var on: Quaternion = R[b][0]
				for i in n + 1:
					var q: Quaternion = R[b][i]
					if q.dot(on) < 0: q = -q
					on = q; Y.rotation_track_insert_key(t, Y.length * i / n, q)
			var t2 := Y.add_track(Animation.TYPE_POSITION_3D); Y.track_set_path(t2, "S:pelvis"); for i in n + 1: Y.position_track_insert_key(t2, Y.length * i / n, P[i])
			Y.optimize(.001, .004); if L.has_animation(ad): L.remove_animation(ad)
			L.add_animation(ad, Y); var son: Vector3 = (P[n] - P[0]) * 1.; olcu[cins[0]][ad] = {d = snappedf(A.length, .001), hiz = 0., adim = 0., son = [snappedf(son.x, .01), snappedf(son.y, .01), snappedf(son.z, .01)]}
			if cins[0] == "e": ozet.append("%s %.1fs %d kemik" % [ad, A.length, cift.size()])
			sc.free()
		print(cins[0], " kayıt ", ResourceSaver.save(L, "res://insan/hareket_%s.res" % cins[0], ResourceSaver.FLAG_COMPRESS)); hb.free()
	var fo := FileAccess.open("res://insan/olcu.json", FileAccess.WRITE); fo.store_string(JSON.stringify(olcu)); fo.close(); print("AKTAR ", ", ".join(ozet)); quit()
