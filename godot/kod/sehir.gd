class_name Sehir extends Node3D
## Şehri plan dosyasından kurar: yol, adalar, cepheler, çatılar. Her ada ayrı parça: görünmeyen çizilmez.
const HUCRE := 64.0
const YOL := 15.0
const N := 15
const KY := 0.145
var plan: Dictionary

func kur() -> void:
	plan = JSON.parse_string(FileAccess.get_file_as_string("res://veri/sehir.json"))
	_yol(); _adalar(); _binalar()

func _mal(yol: String, d := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load(yol)
	for k in d: m.set_shader_parameter(k, load("res://doku/%s.webp" % d[k]) if d[k] is String else d[k])
	return m

func _yol() -> void:
	var p := PlaneMesh.new(); p.size = Vector2(HUCRE * N + YOL, HUCRE * N + YOL)
	var o := MeshInstance3D.new(); o.mesh = p; o.position = Vector3(480, 0, 480)
	o.material_override = _mal("res://golge/yol.gdshader", {ar = "clean_asphalt_r", an = "clean_asphalt_n", ap = "clean_asphalt_p", br = "asphalt_02_r"})
	add_child(o)

func _adalar() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var H := (HUCRE - YOL) / 2.0; var R := 4.5; var cev: Array[Vector2] = []
	for k in 4:
		for i in 9:
			var a := (k + i / 8.0) * PI / 2.0; var m := Vector2([1, -1, -1, 1][k], [1, 1, -1, -1][k]) * (H - R)
			cev.append(m + Vector2(cos(a), sin(a)) * R)
	for i in N: for j in N:
		var c := Vector2((i + .5) * HUCRE, (j + .5) * HUCRE)
		for q in cev.size():
			var a := cev[q] + c; var b := cev[(q + 1) % cev.size()] + c
			var A := Vector3(a.x, KY, a.y); var B := Vector3(b.x, KY, b.y); var O := Vector3(c.x, KY, c.y)
			st.set_normal(Vector3.UP); st.set_tangent(Plane(1, 0, 0, 1))
			for v in [O, A, B]: st.add_vertex(v)
			var n := Vector3((a + b).x / 2 - c.x, 0, (a + b).y / 2 - c.y).normalized(); st.set_normal(n)
			for v in [A, A - Vector3(0, KY, 0), B, B, A - Vector3(0, KY, 0), B - Vector3(0, KY, 0)]: st.add_vertex(v)
	var o := MeshInstance3D.new(); o.mesh = st.commit()
	var m := _mal("res://golge/kaldirim.gdshader", {kr = "concrete_pavers_r", kn = "concrete_pavers_n", br = "concrete_pavement_r", cr = "leafy_grass_r", cn = "leafy_grass_n"})
	m.set_shader_parameter("sinif", load("res://doku/zemin_sinif.png")); o.material_override = m; add_child(o)

func _binalar() -> void:
	var cep := _mal("res://golge/cephe.gdshader"); var cat := _mal("res://golge/cati.gdshader"); var ada := {}
	var L: Array = plan.bina + JSON.parse_string(FileAccess.get_file_as_string("res://esya/ek.json")).uzak
	for i in L.size():
		var b = L[i]; var bol := 256. if b.has("uzak") else HUCRE; var k := Vector2i(floori(b.x / bol) + (1000 if b.has("uzak") else 0), floori(b.z / bol))
		if not ada.has(k): ada[k] = []
		ada[k].append([i, b])
	for k in ada:
		var c := SurfaceTool.new(); c.begin(Mesh.PRIMITIVE_TRIANGLES); c.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
		var t := SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES)
		for e in ada[k]: _bina(c, t, e[1], e[0])
		var g := c.commit(); t.commit(g); g.surface_set_material(0, cep); g.surface_set_material(1, cat)
		var o := MeshInstance3D.new(); o.mesh = g; add_child(o); if k.x > 500: o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _bina(c: SurfaceTool, t: SurfaceTool, b: Dictionary, i: int) -> void:
	var r := RandomNumberGenerator.new(); r.seed = i * 31 + 7
	var H: float = b.h; var W: float = b.w; var D: float = b.d; var tip: float = b.tip; var kir: bool = b.kirma
	var to := r.randf(); var pr := 0.0 if kir else (.5 if tip == 1 else .9); var duk := not b.has("uzak") and (tip == 1 or r.randf() < (.45 if tip == 3 else .6))
	var dr := Color(b.d_[0], b.d_[1], b.d_[2]) if b.has("d_") else Color.WHITE
	var o := Vector3(b.x, 0, b.z)
	for y in 4:
		var n: Vector3 = [Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(-1, 0, 0)][y]
		var gen := D if y % 2 else W; var der := W if y % 2 else D; var T := Vector3.UP.cross(n)
		var nb := maxf(1, round(gen / (5.4 if tip == 1 else 3.3))); var nf := maxf(1, round((H - 3.6) / 3.05) + 1)
		c.set_normal(n); c.set_color(dr); c.set_uv2(Vector2(gen, H)); c.set_custom(0, Color(tip + (.2 if duk else .0), to + y * .13, nb, nf))
		var S := o + n * der / 2
		for q in [[0, 0], [1, 1], [1, 0], [0, 0], [0, 1], [1, 1]]:
			var v: float = -.3 if q[1] == 0 else H + pr
			c.set_uv(Vector2(q[0] * gen, v)); c.add_vertex(S + T * (q[0] - .5) * gen + Vector3(0, v, 0))
	var ck := Color(b.c_[0], b.c_[1], b.c_[2]); t.set_color(ck)
	if not kir:
		t.set_uv2(Vector2.ZERO); _kare(t, o + Vector3(-W / 2, H, -D / 2), Vector3(W, 0, 0), Vector3(0, 0, D), Vector3.UP)
		t.set_color(dr * .92)
		for s in [-1, 1]:
			_kutu(t, o + Vector3(s * (W / 2 - .11), H + pr / 2, 0), Vector3(.22, pr, D)); _kutu(t, o + Vector3(0, H + pr / 2, s * (D / 2 - .11)), Vector3(W, pr, .22))
		_kutu(t, o + Vector3(r.randf_range(-.15, .15) * W, H + 1.35, r.randf_range(-.15, .15) * D), Vector3(minf(5, W * .32), 2.7, minf(4, D * .32)))
	else:
		t.set_uv2(Vector2(1, 0)); var w := W / 2 + .55; var d := D / 2 + .55; var m := minf(w, d); var h := m * .52; var a := w - m; var e := d - m
		var U := [o + Vector3(-a, H + h, -e), o + Vector3(a, H + h, e)]; var K := [o + Vector3(-w, H, -d), o + Vector3(w, H, -d), o + Vector3(w, H, d), o + Vector3(-w, H, d)]
		var yz := [[K[0], K[1], U[1], U[0]], [K[2], K[3], U[0], U[1]], [K[1], K[2], U[1]], [K[3], K[0], U[0]]] if w > d else [[K[1], K[2], U[1], U[0]], [K[3], K[0], U[0], U[1]], [K[0], K[1], U[0]], [K[2], K[3], U[1]]]
		for f in yz: _cok(t, f)
		t.set_uv2(Vector2.ZERO); t.set_color(dr * .8); _cok(t, [K[0], K[3], K[2], K[1]], Vector3.DOWN)

func _cok(t: SurfaceTool, f: Array, yon := Vector3.UP) -> void:
	var n: Vector3 = (f[1] - f[0]).cross(f[2] - f[0]).normalized(); var ters := n.dot(yon) < 0
	t.set_normal(-n if ters else n)
	for i in range(1, f.size() - 1):
		for v in ([f[0], f[i], f[i + 1]] if ters else [f[0], f[i + 1], f[i]]): t.add_vertex(v)
func _kare(t: SurfaceTool, p: Vector3, u: Vector3, v: Vector3, n: Vector3) -> void: _cok(t, [p, p + u, p + u + v, p + v], n)
func _kutu(t: SurfaceTool, m: Vector3, s: Vector3) -> void:
	for n in [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.BACK, Vector3.FORWARD]:
		var a := Vector3(n.y, n.z, n.x).abs(); var b := Vector3(n.z, n.x, n.y).abs()
		_kare(t, m + n * s / 2 - a * s / 2 - b * s / 2, a * s, b * s, n)
