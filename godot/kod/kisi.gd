class_name Kisi extends Node3D
## İskeletli insan: hıza göre yürüyüş-koşu-depar karışımı, tam gövde klipler ve üst gövde jestleri. Kareyi kendi ilerletir (adim).
static var _kit := {}; static var _olc: Dictionary
const HIZ := [1.25, 4.6, 7.2] # yürüme, koşu, depar karışım noktaları (m/sn)
var k := 0; var cins := "e"; var kok: Node3D; var S: Skeleton3D; var ag: MeshInstance3D; var T := AnimationTree.new(); var bas := -1; var boy := 1.
var _yuva := 0; var klip := ""; var _kal := 0.; var _tek := false; var _yur: AnimationNodeBlendSpace1D; var _K: Array[AnimationNodeAnimation] = []; var _J := AnimationNodeAnimation.new(); var bakis := 0.; var _bk := 0.; var faz := 0.; var _kol := 0.; const KOL := .17 # dururken kolları gövdeye yaklaştırma açısı (rad)
static func yap(k_: int) -> Kisi:
	var a := Kisi.new(); a.k = k_; a.cins = "e" if k_ % 2 == 0 else "k"
	if _olc.is_empty(): _olc = JSON.parse_string(FileAccess.get_file_as_string("res://insan/olcu.json"))
	if not _kit.has(a.cins): _kit[a.cins] = load("res://insan/hareket_%s.res" % a.cins)
	a.kok = load("res://insan/beden_%d.scn" % k_).instantiate(); a.add_child(a.kok); a.S = a.kok.get_node("S"); a.ag = a.S.get_node("M"); a._agac(); a.bas = a.S.find_bone("head"); return a
func _an(ad: String) -> AnimationNodeAnimation: var n := AnimationNodeAnimation.new(); n.animation = ad; return n
func _agac() -> void:
	var b := AnimationNodeBlendTree.new(); _yur = AnimationNodeBlendSpace1D.new(); _yur.min_space = 0; _yur.max_space = 3; _yur.sync = true
	var ks := "kos" if cins == "e" else "kos_k"
	_yur.add_blend_point(_an("yuru"), 1, -1, "y"); _yur.add_blend_point(_an(ks), 2, -1, "k"); _yur.add_blend_point(_an("depar"), 3, -1, "d")
	b.add_node("yur", _yur); b.add_node("hz", AnimationNodeTimeScale.new()); b.connect_node("hz", 0, "yur"); b.add_node("dur", _an("dur")); var bl := AnimationNodeBlend2.new(); b.add_node("yer", bl); b.connect_node("yer", 0, "dur"); b.connect_node("yer", 1, "hz")
	var g := AnimationNodeTransition.new(); g.input_count = 3; g.xfade_time = .2
	for i in 3: g.set_input_name(i, ["yer", "a", "b"][i]); g.set_input_reset(i, i > 0)
	b.add_node("gec", g); b.connect_node("gec", 0, "yer")
	for i in 2: var n := _an("dur"); _K.append(n); var ts := AnimationNodeTimeScale.new(); b.add_node("k%d" % i, n); b.add_node("ks%d" % i, ts); b.connect_node("ks%d" % i, 0, "k%d" % i); b.connect_node("gec", i + 1, "ks%d" % i)
	var os := AnimationNodeOneShot.new(); os.fadein_time = .18; os.fadeout_time = .3; os.filter_enabled = true
	for i in S.get_bone_count():
		var q := i; var ustte := false
		while q >= 0:
			if S.get_bone_name(q) == "spine_01": ustte = true
			q = S.get_bone_parent(q)
		if ustte: os.set_filter_path("S:" + S.get_bone_name(i), true)
	_J.animation = "selam"; b.add_node("jest", _J); b.add_node("os", os); b.connect_node("os", 0, "gec"); b.connect_node("os", 1, "jest"); b.connect_node("output", 0, "os")
	T.add_animation_library("", _kit[cins]); T.tree_root = b; T.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL; add_child(T); T.root_node = T.get_path_to(kok) if is_inside_tree() else NodePath("../Beden"); T.active = true
func renk(r: Array) -> void:
	var a := ["ust", "alt", "ten", "sac"]
	for i in 4: ag.set_instance_shader_parameter(a[i], Vector3(r[i][0], r[i][1], r[i][2]))
static func sure(c: String, ad: String) -> float: return _olc[c][ad].d
## tam gövde klip; tek=true ise bitince yürüyüşe döner
func oyna(ad: String, tek := true, hz := 1., gecis := .2) -> void:
	if klip == ad and not tek: return
	_yuva = 1 - _yuva; _K[_yuva].animation = ad; (T.tree_root.get_node("gec") as AnimationNodeTransition).xfade_time = gecis; T.set("parameters/ks%d/scale" % _yuva, hz); T.set("parameters/gec/transition_request", ["a", "b"][_yuva]); klip = ad; _tek = tek; _kal = sure(cins, ad) / hz - gecis if tek else 0.
func birak(gecis := .22) -> void:
	if klip == "": return
	klip = ""; (T.tree_root.get_node("gec") as AnimationNodeTransition).xfade_time = gecis; T.set("parameters/gec/transition_request", "yer")
func jest(ad: String) -> void: _J.animation = ad; T.set("parameters/os/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
func jest_dur() -> void: T.set("parameters/os/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)
func dur_klip(ad: String) -> void: (T.tree_root.get_node("dur") as AnimationNodeAnimation).animation = ad
func adim(dt: float, v: float) -> void:
	var o: Dictionary = _olc[cins]; var ks := "kos" if cins == "e" else "kos_k"; var p := 1.
	if v > HIZ[1]: p = 2. + clampf((v - HIZ[1]) / (HIZ[2] - HIZ[1]), 0, 1)
	elif v > HIZ[0]: p = 1. + (v - HIZ[0]) / (HIZ[1] - HIZ[0])
	var ad: Array = [float(o.yuru.adim) * 1.08, float(o[ks].adim) * (.86 if cins == "e" else 1.25), float(o.depar.adim)]; var L: float = lerpf(ad[0], ad[1], p - 1) if p < 2 else lerpf(ad[1], ad[2], p - 2)
	T.set("parameters/yur/blend_position", p); T.set("parameters/hz/scale", maxf(v, .25) / L); T.set("parameters/yer/blend_amount", smoothstep(.05, .75, v)); faz += v / L * dt
	if _tek and klip != "":
		_kal -= dt
		if _kal <= 0: birak(.28)
	T.advance(dt); _bk = lerpf(_bk, bakis, minf(1, dt * 6))
	var dk := (1. - smoothstep(.05, .75, v)) if klip == "" and not T.get("parameters/os/active") else 0.; _kol = lerpf(_kol, dk, minf(1, dt * 5))
	if _kol > .01: # dururken kollar gövdeye iner (bekleme klibinde kollar yana açık duruyordu)
		for e in [["upperarm_l", 1.], ["upperarm_r", -1.]]:
			var i := S.find_bone(e[0])
			if i < 0: continue
			var g := S.get_bone_global_pose(S.get_bone_parent(i)).basis.get_rotation_quaternion(); S.set_bone_pose_rotation(i, g.inverse() * Quaternion(Vector3.FORWARD, KOL * e[1] * _kol) * g * S.get_bone_pose_rotation(i))
	if absf(_bk) > .01: # başı çevir (dünya dikey ekseni çevresinde)
		for e in [["neck_01", .4], ["head", .6]]:
			var i := S.find_bone(e[0]); var g := S.get_bone_global_pose(S.get_bone_parent(i)).basis.get_rotation_quaternion(); S.set_bone_pose_rotation(i, g.inverse() * Quaternion(Vector3.UP, _bk * e[1]) * g * S.get_bone_pose_rotation(i))
