extends SceneTree
## kaynak/cikti/insan/ham_* → insan/beden_k.scn (iskelet+ağ) ve insan/hareket_e|k.res. Çalıştır: godot --headless --path godot -s sinama/insan_pisir.gd
const AD := {"idle-a": "dur", "idle-subtle": "dur2", "walk-relaxed": "yuru", "walk-female": "yuru", "jog": "kos", "run-female": "kos_k", "sprint": "depar", "cmu-09_01": "depar2", "walk-backwards": "geri", "jump-start": "zipla", "jump-air": "hava", "jump-land": "in", "jump-running": "kosuzipla", "freefall": "dusus", "swim-idle": "su_dur", "swim-2": "yuz", "swim-fwd": "yuz_kurbaga", "cmu-126_10": "yuz_kulac", "driving": "sur", "mount-idle": "motor", "sitting-idle": "otur", "greeting": "selam", "insult": "kizdir", "reject": "red", "head-nod": "evet", "cheer-two-arms": "sevin", "clapping": "alkis", "idle-talking": "konus", "idle-listening": "dinle", "idle-talkingphone": "telefon", "idle-foldarms": "kolbagli", "punch-jab": "yumruk", "punch-cross": "yumruk2", "kick-front": "tekme", "fighting-idle": "gard", "hit-chest": "darbe", "hit-head": "darbe2", "hit-knockback": "savrul", "death-a": "dus_geri", "death-b": "dus_on", "laytoidle": "kalk", "cmu-79_73": "kork", "cmu-111_25": "omuz", "cmu-139_01": "bakin", "cmu-80_48": "tartis", "cmu-90_16": "yuzustu", "texting-walk": "mesaj", "interact": "tikla", "dodge-back": "sicra", "idle-hurt": "yarali", "defend": "savun", "cmu-13_14": "gul", "help-two-arms": "imdat"}
const DONGU := ["dur", "dur2", "yuru", "kos", "kos_k", "depar", "depar2", "geri", "hava", "dusus", "su_dur", "yuz", "yuz_kurbaga", "yuz_kulac", "sur", "motor", "otur", "konus", "dinle", "telefon", "kolbagli", "gard", "mesaj", "yarali", "bakin", "tartis", "gul", "imdat", "sevin", "alkis"]
const ADIM := ["yuru", "kos", "kos_k", "depar", "depar2", "geri", "mesaj"]
const KOK := "res://../kaynak/cikti/insan/"
func _tr(m: Array) -> Transform3D: return Transform3D(Basis(Vector3(m[0], m[1], m[2]), Vector3(m[4], m[5], m[6]), Vector3(m[8], m[9], m[10])), Vector3(m[12], m[13], m[14]))
func _init() -> void:
	var olcu := {}
	for k in 4:
		var j = JSON.parse_string(FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://") + "../kaynak/cikti/insan/ham_%d.json" % k)); var b := FileAccess.get_file_as_bytes(ProjectSettings.globalize_path("res://") + "../kaynak/cikti/insan/ham_%d.bin" % k)
		var S := Skeleton3D.new(); S.name = "S"
		for r in j.rest: S.add_bone(r.ad)
		for i in j.rest.size():
			if j.rest[i].j >= 0: S.set_bone_parent(i, int(j.rest[i].j))
			S.set_bone_rest(i, _tr(j.rest[i].m))
		S.reset_bone_poses(); var ses := j.V as int; var o := 0; var al := func(n): var x := b.slice(o_[0], o_[0] + n * 4); o_[0] += n * 4; return x
		o_[0] = o; var V: int = j.V; var p: PackedFloat32Array = al.call(V * 3).to_float32_array(); var u: PackedFloat32Array = al.call(V * 2).to_float32_array(); var c: PackedFloat32Array = al.call(V * 4).to_float32_array(); var I: PackedInt32Array = al.call(int(j.I)).to_int32_array(); var bi: PackedInt32Array = al.call(V * 4).to_int32_array(); var bw: PackedFloat32Array = al.call(V * 4).to_float32_array()
		var P: PackedVector3Array; var U: PackedVector2Array; var C: PackedColorArray; var ym := 0.; var N := {}; var ka: PackedStringArray
		for i in V:
			P.append(Vector3(p[i * 3], p[i * 3 + 1], p[i * 3 + 2])); U.append(Vector2(u[i * 2], u[i * 2 + 1])); C.append(Color(minf(c[i * 4], 1), minf(c[i * 4 + 1], 1), minf(c[i * 4 + 2], 1), c[i * 4 + 3] / 8.)); ym = maxf(ym, P[i].y); ka.append("%d_%d_%d_%d" % [c[i * 4 + 3], roundi(P[i].x * 2e4), roundi(P[i].y * 2e4), roundi(P[i].z * 2e4)]); N[ka[i]] = Vector3.ZERO
			var t := bw[i * 4] + bw[i * 4 + 1] + bw[i * 4 + 2] + bw[i * 4 + 3]
			for q in 4: bw[i * 4 + q] /= t
		for i in range(0, I.size(), 3):
			var n := (P[I[i + 1]] - P[I[i]]).cross(P[I[i + 2]] - P[I[i]])
			for q in 3: N[ka[I[i + q]]] += n
			var t := I[i + 1]; I[i + 1] = I[i + 2]; I[i + 2] = t
		var Nn: PackedVector3Array; var K0: PackedFloat32Array
		for i in V: Nn.append((N[ka[i]] as Vector3).normalized()); K0.append_array([P[i].x, P[i].y, P[i].z, 0.])
		var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = P; A[Mesh.ARRAY_NORMAL] = Nn; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_COLOR] = C; A[Mesh.ARRAY_BONES] = bi; A[Mesh.ARRAY_WEIGHTS] = bw; A[Mesh.ARRAY_INDEX] = I; A[Mesh.ARRAY_CUSTOM0] = K0
		var g := ArrayMesh.new(); g.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); var m := ShaderMaterial.new(); m.shader = load("res://golge/kisi.gdshader"); m.set_shader_parameter("yT", load("res://doku/beden_%d.webp" % k)); g.surface_set_material(0, m)
		var kok := Node3D.new(); kok.name = "Beden"; kok.add_child(S); S.owner = kok; var y := MeshInstance3D.new(); y.name = "M"; y.mesh = g; S.add_child(y); y.owner = kok; y.skin = S.create_skin_from_rest_transforms(); y.custom_aabb = AABB(Vector3(-1.2, -.6, -1.2), Vector3(2.4, 2.8, 2.4)); y.skeleton = NodePath(".."); var ps := PackedScene.new(); ps.pack(kok); print("beden ", k, " kayıt ", ResourceSaver.save(ps, "res://insan/beden_%d.scn" % k, ResourceSaver.FLAG_COMPRESS), " boy ", snappedf(ym, .01))
		if j.klip.size(): olcu["e" if k == 0 else "k"] = _klip(j, S, "e" if k == 0 else "k")
	var f := FileAccess.open("res://insan/olcu.json", FileAccess.WRITE); f.store_string(JSON.stringify(olcu)); f.close(); quit()
var o_ := [0]
func _klip(j, S: Skeleton3D, cins: String) -> Dictionary:
	var L := AnimationLibrary.new(); var olc := {}; var pel := S.find_bone("pelvis")
	for ham in j.klip:
		if not AD.has(ham): continue
		var ad: String = AD[ham]; if ad == "yuru" and cins == "e" and ham != "walk-relaxed": continue
		var kl = j.klip[ham]; var Q := {}; var pt: Array; var pv: PackedFloat32Array; var d: float = kl.d; var FPS := 30.; var n := int(ceil(d * FPS)); var don: bool = ad in DONGU
		for t in kl.t:
			var a: String = t.ad; var v := Marshalls.base64_to_raw(t.v).to_float32_array(); var kem := S.find_bone(a.get_slice(".", 0)); if kem < 0: continue
			if a.ends_with("quaternion"): Q[kem] = [t.t, v]
			elif kem == pel: pt = t.t; pv = v
		# eşit aralıklı örnekle
		var R := {}; var PP: Array[Vector3] = []
		for kem in Q: R[kem] = []; for i in n + 1: R[kem].append(_q(Q[kem][0], Q[kem][1], minf(d * i / n, d)))
		for i in n + 1: PP.append(_p(pt, pv, minf(d * i / n, d)) if pt.size() else S.get_bone_rest(pel).origin)
		# yere göre: kök düğümün uzayında yatay kayma (kemik üstü dönüş dahil)
		var ust := S.get_bone_global_rest(S.get_bone_parent(pel)); var G: Array[Vector3] = []
		for q in PP: G.append(ust * q)
		if don:
			var ka := G[n] - G[0]; ka.y = 0; for i in n + 1: G[i] -= ka * i / n
		var o := Vector3.ZERO; for i in n: o += G[i] / n
		var hr := S.get_bone_global_rest(pel).origin
		if ad in ADIM or (don and ad in ["yuz", "yuz_kulac", "yuz_kurbaga", "su_dur", "dur", "dur2"]): for i in n + 1: G[i] -= Vector3(o.x - hr.x, 0, o.z - hr.z)
		var bas := 0; var hiz := 0.
		if ad in ADIM:
			# sol ayağın en önde olduğu an = faz 0; basış hızı
			var ly := []; var ry := []
			for i in n: _poz(S, R, G, ust, pel, i); ly.append(_glob(S, S.find_bone("ball_l")).origin); ry.append(_glob(S, S.find_bone("ball_r")).origin)
			var mz := -9.
			for i in n:
				if ly[i].z - ry[i].z > mz:
					mz = ly[i].z - ry[i].z; bas = i
			var hh := []
			for F in [ly, ry]:
				var mn := 9.; for q in F: mn = minf(mn, q.y)
				for i in n:
					if F[i].y < mn + .035: hh.append(-(F[(i + 1) % n].z - F[i].z) * n / d)
			hh.sort(); hiz = hh[hh.size() / 2] if hh.size() else 0.
		var A := Animation.new(); A.length = 1. if ad in ADIM and ad != "mesaj" else d; A.loop_mode = Animation.LOOP_LINEAR if don else Animation.LOOP_NONE; var uz := A.length
		for kem in R:
			var t := A.add_track(Animation.TYPE_ROTATION_3D); A.track_set_path(t, "S:" + S.get_bone_name(kem)); var sab := true; for q in R[kem]: if absf((q as Quaternion).dot(R[kem][0])) < .99996: sab = false; break
			if sab: A.rotation_track_insert_key(t, 0, R[kem][0]); continue
			var on: Quaternion = R[kem][bas]
			for i in n + 1:
				var q: Quaternion = R[kem][(i + bas) % n] if don else R[kem][i]; if q.dot(on) < 0: q = -q
				on = q; A.rotation_track_insert_key(t, uz * i / n, q)
		var t2 := A.add_track(Animation.TYPE_POSITION_3D); A.track_set_path(t2, "S:pelvis"); for i in n + 1: A.position_track_insert_key(t2, uz * i / n, ust.affine_inverse() * (G[(i + bas) % n] if don else G[i]))
		A.optimize(.001, .004); L.add_animation(ad, A); olc[ad] = {d = snappedf(d, .001), hiz = snappedf(hiz, .01), adim = snappedf(hiz * d, .01), son = [snappedf(G[n].x - G[0].x, .01), snappedf(G[n].y - G[0].y, .01), snappedf(G[n].z - G[0].z, .01)]}
	print(cins, " ", ResourceSaver.save(L, "res://insan/hareket_%s.res" % cins, ResourceSaver.FLAG_COMPRESS), " ", olc.keys().filter(func(q): return olc[q].hiz != 0).map(func(q): return [q, olc[q].hiz, olc[q].adim])); return olc
func _poz(S: Skeleton3D, R: Dictionary, G: Array, ust: Transform3D, pel: int, i: int) -> void:
	for kem in R: S.set_bone_pose_rotation(kem, R[kem][i])
	S.set_bone_pose_position(pel, ust.affine_inverse() * G[i])
func _yer(T: Array, z: float) -> Array:
	if T.size() < 2: return [0, 0, 0.]
	var i := 0; while i < T.size() - 2 and T[i + 1] < z: i += 1
	return [i, i + 1, clampf((z - T[i]) / maxf(T[i + 1] - T[i], 1e-6), 0, 1)]
func _q(T: Array, v: PackedFloat32Array, z: float) -> Quaternion:
	var e := _yer(T, z); var a: int = e[0] * 4; var b: int = e[1] * 4; return Quaternion(v[a], v[a + 1], v[a + 2], v[a + 3]).normalized().slerp(Quaternion(v[b], v[b + 1], v[b + 2], v[b + 3]).normalized(), e[2]).normalized()
func _p(T: Array, v: PackedFloat32Array, z: float) -> Vector3:
	var e := _yer(T, z); var a: int = e[0] * 3; var b: int = e[1] * 3; return Vector3(v[a], v[a + 1], v[a + 2]).lerp(Vector3(v[b], v[b + 1], v[b + 2]), e[2])
func _glob(S: Skeleton3D, k: int) -> Transform3D:
	var t := S.get_bone_pose(k); var q := S.get_bone_parent(k)
	while q >= 0: t = S.get_bone_pose(q) * t; q = S.get_bone_parent(q)
	return t
