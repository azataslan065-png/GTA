class_name Dogal extends Node3D
## Deniz, kumsal, ağaçlar, direkler
var plan: Dictionary
static func kum(z: float) -> float: return smoothstep(-50., 70., z) * (1. - smoothstep(536., 554., z))
static func kiyi(z: float) -> float: return 976.5 + kum(z) * (44. + 7. * sin(z * .013 + 1.) + 4. * sin(z * .041))
static func iskele(x: float, z: float, pay := 0.) -> bool:
	return x > 975. and x < 1022.6 + pay and minf(minf(absf(z - 615), absf(z - 655)), minf(absf(z - 695), absf(z - 735))) < 1.25 + pay
static func yer(x: float, z: float) -> float:
	if x > 967.5:
		var k := kum(z); var D := kiyi(z)
		if k < .02: return .145 if x < 976.5 else -6.
		var t := (x - 974.5) / (D - 974.5)
		return .145 if t <= 0 else (.145 - 1.295 * (t * t * .55 + t * .45) if t < 1 else maxf(-9, -1.15 - (x - D) * .085 - maxf(0, x - D - 20) * .08))
	var l := Vector2(absf(fposmod(x, 64) - 32), absf(fposmod(z, 64) - 32))
	return .145 if maxf(l.x, l.y) < 24.5 and x > 0 and z > 0 and z < 960 else 0.
func kur(p: Dictionary) -> void:
	plan = p; _deniz(); _agac(); _direk()
func _deniz() -> void:
	var n := FastNoiseLite.new(); n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; n.frequency = .018; n.fractal_octaves = 4
	var t := NoiseTexture2D.new(); t.noise = n; t.seamless = true; t.as_normal_map = true; t.bump_strength = 6; t.width = 512; t.height = 512; t.generate_mipmaps = true
	var m := ShaderMaterial.new(); m.shader = load("res://golge/deniz.gdshader"); m.set_shader_parameter("n1", t)
	for e in [[Vector2(420, 1500), Vector2(1170, 480), 210, 750], [Vector2(6000, 9000), Vector2(4380, 480), 40, 60], [Vector2(420, 3750), Vector2(1170, -2145), 12, 90], [Vector2(420, 3750), Vector2(1170, 3105), 12, 90]]:
		var g := PlaneMesh.new(); g.size = e[0]; g.subdivide_width = e[2]; g.subdivide_depth = e[3]
		var o := MeshInstance3D.new(); o.mesh = g; o.material_override = m; o.position = Vector3(e[1].x, -1.15, e[1].y); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o)
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var X: Array[float] = [967.45, 970., 972.5, 974.5, 976.48, 976.52]; var x := 978.
	while x < 1110: X.append(x); x += 2. if x < 1045 else 9.
	var Z: Array[float] = []; var z := -3000.
	while z < 4000: Z.append(z); z += 3. if z > -80 and z < 580 else (20. if z > -200 and z < 1100 else 150.)
	for c in Z: for b in X: s.add_vertex(Vector3(b, yer(b, c), c))
	for j in Z.size() - 1: for i in X.size() - 1:
		var a := j * X.size() + i
		for v in [a, a + 1, a + X.size(), a + 1, a + X.size() + 1, a + X.size()]: s.add_index(v)
	s.generate_normals(); var o := MeshInstance3D.new(); o.mesh = s.commit(); var k := ShaderMaterial.new(); k.shader = load("res://golge/kumsal.gdshader")
	for e in [["kr", "coast_sand_01_r"], ["kn", "coast_sand_01_n"], ["tr", "concrete_pavers_r"]]: k.set_shader_parameter(e[0], load("res://doku/%s.webp" % e[1]))
	o.material_override = k; add_child(o)
static func aglar(yol: String) -> Array:
	var s: Node = load(yol).instantiate(); var L := []
	for m in s.find_children("*", "MeshInstance3D", true, false):
		var x := Transform3D.IDENTITY; var q: Node = m
		while q is Node3D: x = q.transform * x; q = q.get_parent()
		L.append([m.mesh, x])
	s.free(); return L
## [Transform3D, Color] listesinden tek seferde tampon (hazır sahneye kaydedilebilsin)
static func coklu(g: Mesh, L: Array) -> MultiMesh:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = g; mm.instance_count = L.size(); var B := PackedFloat32Array()
	for e in L: var t: Transform3D = e[0]; var c: Color = e[1]; B.append_array([t.basis.x.x, t.basis.y.x, t.basis.z.x, t.origin.x, t.basis.x.y, t.basis.y.y, t.basis.z.y, t.origin.y, t.basis.x.z, t.basis.y.z, t.basis.z.z, t.origin.z, c.r, c.g, c.b, c.a])
	mm.buffer = B; return mm
## aynı modelden çok sayıda: 128 m'lik karelere bölünür, uzakta silinir
func cok(yol: String, yer_: Array, menzil: float, ozel := Callable(), golge := true) -> void:
	var L := aglar(yol); var K := {}
	for e in yer_:
		var k := Vector2i(int(e[0].origin.x / 64), int(e[0].origin.z / 64))
		if not K.has(k): K[k] = []
		K[k].append(e)
	for k in K: for a in L:
		var mer := Vector3((k.x + .5) * 64, 0, (k.y + .5) * 64); var mm := coklu(a[0], K[k].map(func(e): return [Transform3D(e[0].basis, e[0].origin - mer) * a[1], e[1]]))
		var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.position = mer; o.visibility_range_end = menzil; o.visibility_range_end_margin = 20
		if not golge: o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if ozel.is_valid(): ozel.call(o, a[0])
		add_child(o)
func _agac() -> void:
	var T := [[], []]
	for a in plan.agac: T[int(a[4])].append([Transform3D(Basis(Vector3.UP, a[3]).scaled(Vector3.ONE * a[2]), Vector3(a[0], .1, a[1])), Color(a[5], a[6], a[7])])
	for i in 2:
		var yol: String = ["res://model/genis1.glb", "res://model/genis2.glb"][i]; var h := 0.
		for a in aglar(yol): h = maxf(h, (a[1] * a[0].get_aabb()).end.y)
		var k: float = [7.6, 8.4][i] / h
		for e in T[i]: e[0] = e[0] * Transform3D(Basis().scaled(Vector3.ONE * k), Vector3.ZERO)
		_kart(i, T[i], k); cok(yol, T[i], 78, _yaprak)
	var P := []
	for a in plan.palm: P.append([Transform3D(Basis(Vector3.UP, a[3]).scaled(Vector3.ONE * a[2] * .8), Vector3(a[0], .1, a[1])), Color.WHITE])
	cok("res://model/palmiye.glb", P, 700)
func _kart(i: int, L: Array, k: float) -> void:
	var m := ShaderMaterial.new(); m.shader = load("res://golge/kart.gdshader"); m.set_shader_parameter("t", load("res://doku/kart%d.png" % i)); m.set_shader_parameter("boy", [10.1, 12.1][i]); m.set_shader_parameter("alt", [1.2, 1.78][i]); var K := {}; var q := QuadMesh.new(); q.size = Vector2.ONE; q.custom_aabb = AABB(Vector3(-7, -2, -7), Vector3(14, 14, 14))
	for e in L:
		var c := Vector2i(int(e[0].origin.x / 64), int(e[0].origin.z / 64))
		if not K.has(c): K[c] = []
		K[c].append(e)
	for c in K:
		var mer := Vector3((c.x + .5) * 64, 0, (c.y + .5) * 64); var mm := coklu(q, K[c].map(func(e): return [Transform3D(e[0].basis.scaled(Vector3.ONE / k), e[0].origin - mer), e[1]]))
		var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.position = mer; o.material_override = m; o.visibility_range_begin = 74; o.visibility_range_end = 1500; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o)
var _ym := {}
func _yaprak(o: MultiMeshInstance3D, g: Mesh) -> void:
	for i in g.get_surface_count():
		var m := g.surface_get_material(i) as BaseMaterial3D
		if m and m.resource_name.begins_with("Yaprak"):
			if not _ym.has(m): var y := ShaderMaterial.new(); y.shader = load("res://golge/yaprak.gdshader"); y.set_shader_parameter("t", m.albedo_texture); _ym[m] = y
			g.surface_set_material(i, _ym[m])
func _direk() -> void:
	var s := SurfaceTool.new(); var b := CylinderMesh.new(); b.top_radius = .055; b.bottom_radius = .1; b.height = 8.4; b.radial_segments = 10; var k := BoxMesh.new(); k.size = Vector3(.07, .07, 1.9); var kf := BoxMesh.new(); kf.size = Vector3(.26, .1, .62)
	s.append_from(b, 0, Transform3D(Basis(), Vector3(0, 4.2, 0))); s.append_from(k, 0, Transform3D(Basis(Vector3.RIGHT, -.14), Vector3(0, 8.5, .9))); s.append_from(kf, 0, Transform3D(Basis(), Vector3(0, 8.62, 2)))
	var g := s.commit(); var m := StandardMaterial3D.new(); m.albedo_color = Color(.42, .43, .45); m.metallic = .5; m.roughness = .5; g.surface_set_material(0, m)
	var D := []
	for d in plan.direk: D.append([Transform3D(Basis(Vector3.UP, d[2]), Vector3(d[0], .1, d[1])), Color.WHITE])
	var K := {}
	for e in D:
		var c := Vector2i(int(e[0].origin.x / 128), int(e[0].origin.z / 128))
		if not K.has(c): K[c] = []
		K[c].append(e)
	for c in K:
		var mer := Vector3((c.x + .5) * 128, 0, (c.y + .5) * 128); var o := MultiMeshInstance3D.new(); o.multimesh = coklu(g, K[c].map(func(e): return [Transform3D(e[0].basis, e[0].origin - mer), e[1]])); o.position = mer; o.visibility_range_end = 420; add_child(o)
		var q := PlaneMesh.new(); q.size = Vector2(17, 17); var f := PlaneMesh.new(); f.size = Vector2(.24, .6)
		for w in [[q, 0, .06, 330.], [f, 2, 8.46, 420.]]:
			var hm := ShaderMaterial.new(); hm.shader = load("res://golge/huzme.gdshader"); hm.set_shader_parameter("tur", w[1]); var z := MultiMeshInstance3D.new(); z.multimesh = coklu(w[0], K[c].map(func(e): return [Transform3D(e[0].basis, e[0].origin - mer + e[0].basis * Vector3(0, w[2], 2)), e[1]])); z.material_override = hm; z.position = mer; z.visibility_range_end = w[3]; z.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(z)
