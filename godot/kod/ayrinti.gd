class_name Ayrinti extends Node3D
## Sokak eşyası, balkon, tabela, kurum yapıları, tepeler ve çevre mahalle (veriler res://esya)
const AY := {GezBalkon = [0, 170., .8, 0., 0], GezBalkonDemir = [2, 150., .7, .1, 0], GezKlima = [0, 70., .55, 0., 0], GezIsitici = [0, 150., .35, .2, 0], Konteyner = [1, 500., .62, .1, 1], Semsiye = [3, 330., .9, 0., 1], SemsiyeDirek = [0, 150., .4, .4, 0], Sezlong = [0, 170., .8, 0., 0], Baba = [0, 140., .5, .3, 0], IsikDirek = [0, 170., .5, .2, 1], Isik = [5, 230., .3, 0., 0], YapiTas = [0, 0., .86, 0., 1], YapiMetal = [0, 0., .55, .15, 1], YapiCam = [6, 0., .06, 0., 0], KurumTabela = [7, 0., .45, 0., 0], TabelaKasa = [0, 0., .5, .2, 0], GezEsya = [8, 40., .7, .3, 0], GezEsya2 = [8, 40., .7, .3, 0], GezEsya3 = [8, 80., .7, .2, 1], GezEsya4 = [8, 60., .7, .2, 0], GezEsya5 = [8, 60., .7, .2, 0], GezEsya6 = [8, 60., .7, .2, 0], GezEsya7 = [8, 60., .7, .2, 0], GezTente = [3, 170., .9, 0., 1], GezTabela = [4, 190., .45, 0., 0]}
func kur() -> void:
	var sh := load("res://golge/esya.gdshader")
	for e in JSON.parse_string(FileAccess.get_file_as_string("res://esya/liste.json")):
		var L := Dogal.aglar("res://esya/%s.glb" % e.ad); var g: Mesh = L[0][0]
		if e.ad == "Tepe": var k := ShaderMaterial.new(); k.shader = load("res://golge/tepe.gdshader"); _tek(g, k, false); continue
		if not AY.has(e.ad): continue
		var a: Array = AY[e.ad]; var m := ShaderMaterial.new(); m.shader = sh if a[0] != 2 else load("res://golge/demir.gdshader"); m.set_shader_parameter("tur", a[0]); m.set_shader_parameter("pur", a[2]); m.set_shader_parameter("met", a[3])
		var em := g.surface_get_material(0) as BaseMaterial3D
		if a[0] == 4: m.set_shader_parameter("t", load("res://doku/tabela.webp"))
		elif em and em.albedo_texture: m.set_shader_parameter("t", em.albedo_texture)
		if e.n == 0: _tek(g, m, a[4] == 1); continue
		var B := FileAccess.get_file_as_bytes("res://esya/%s.bin" % e.ad).to_float32_array()
		for p in e.p:
			var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = g; mm.instance_count = int(p[3]); mm.buffer = B.slice(int(p[2]) * 20, int(p[2] + p[3]) * 20)
			var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = m; o.position = Vector3((p[0] + .5) * 96, 0, (p[1] + .5) * 96); o.visibility_range_end = a[1] + 60; o.visibility_range_end_margin = 10
			if a[4] == 0: o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(o)
	var ek = JSON.parse_string(FileAccess.get_file_as_string("res://esya/ek.json"))
	for e in ek.pompa: _model("pompa", Vector3(e.x, .2, e.z), e.a)
	for e in ek.vinc: _model("vinc", Vector3(e.x, .1, e.z), e.a, 0.)
	for e in ek.bariyer: _model("bariyer", Vector3(e.x, .14, e.z), e.a)
	for e in ek.forklift: _model("forklift", Vector3(e.x, .14, e.z), e.a)
	var plan = JSON.parse_string(FileAccess.get_file_as_string("res://veri/sehir.json"))
	for i in plan.park.size():
		var p = plan.park[i]
		for q in 4: var a := q * PI / 2; _model("bank", Vector3(p.x + sin(a) * 6.4, .145, p.z + cos(a) * 6.4), a + PI)
	for j in range(1, 15, 2): for i in [3, 11]: _model("durak", Vector3(i * 64 + 9.4, .145, j * 64 + 24), -PI / 2)
	_alan(); var z := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(7000, 9000); z.mesh = pm; z.position = Vector3(967 - 3500, -.35, 480); var zm := ShaderMaterial.new(); zm.shader = load("res://golge/tepe.gdshader"); z.material_override = zm; z.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(z)
const KIYI := 976.5
func _alan() -> void: # havaalanı
	var o := MeshInstance3D.new(); var g := PlaneMesh.new(); g.size = Vector2(920, 192); o.mesh = g; o.position = Vector3(507, .0, -103.5); var m := ShaderMaterial.new(); m.shader = load("res://golge/pist.gdshader"); m.set_shader_parameter("ar", load("res://doku/asphalt_02_r.webp")); m.set_shader_parameter("cr", load("res://doku/leafy_grass_r.webp")); m.set_shader_parameter("sr", load("res://doku/sparse_grass_r.webp")); m.set_shader_parameter("cn", load("res://doku/leafy_grass_n.webp")); m.set_shader_parameter("an", load("res://doku/asphalt_02_n.webp")); o.material_override = m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o)
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var k := func(b: Vector3, p: Vector3, c: Color): var x := BoxMesh.new(); x.size = b; var d := x.get_mesh_arrays(); var I: PackedInt32Array = d[Mesh.ARRAY_INDEX]; s.set_color(c); for i in I: s.set_normal(d[Mesh.ARRAY_NORMAL][i]); s.add_vertex(d[Mesh.ARRAY_VERTEX][i] + p)
	for q in 19: k.call(Vector3(.12, .9, .12), Vector3(105 + q * 45, .45, -100), Color(.9, .7, .1)); k.call(Vector3(.12, .9, .12), Vector3(105 + q * 45, .45, -136), Color(.9, .7, .1))
	var mm := ShaderMaterial.new(); mm.shader = load("res://golge/esya.gdshader"); mm.set_shader_parameter("tur", 0); mm.set_shader_parameter("pur", .6); _tek(s.commit(), mm, true)
	_cit(); _apron() # Model Üretme yapıları şehre pişirilmez, oyun açılırken ayrı bölüm olarak kurulur (yapilar)
	var l := Label3D.new(); l.text = "YALIKENT HAVAALANI"; l.font = load("res://yazi/barlow-condensed-latin-700-normal.woff2"); l.font_size = 160; l.pixel_size = .012; l.outline_size = 0; l.modulate = Color(.95, .93, .87); l.position = Vector3(470, 8.6, -26.5); add_child(l)
## Model Üretme yapıları ve eşyaları (model/y): [ad, yer, dönüş, menzil]. Yükseklik kumsalda Dogal.yer ile. Çarpışma: yapi_kutu()
const YAPI := [["binalar/hangar", Vector3(470, 0, -40), PI, 0.], ["binalar/havaalani_terminali", Vector3(560, 0, -36), PI, 0.], ["binalar/kontrol_kulesi", Vector3(602, 0, -34), PI, 0.], ["binalar/itfaiye_binasi", Vector3(632, 0, -33), PI, 400.], ["binalar/tamirhane", Vector3(428, 0, -32), PI, 300.],
	["esyalar/arac_lifti", Vector3(428, 0, -41), PI, 120.], ["esyalar/lastik_rafi", Vector3(421.5, 0, -27.5), PI, 90.],
	["binalar/vapur_iskelesi", Vector3(1004, 0, 524), PI / 2, 600.], ["binalar/deniz_feneri", Vector3(1018, 0, 496), 0., 0.], ["binalar/cankurtaran_kulesi", Vector3(1010, 0, 430), PI / 2, 350.], ["binalar/plaj_bari", Vector3(990, 0, 380), PI / 2, 300.],
	["esyalar/atm", Vector3(486, .145, 423.6), 0., 70.], ["esyalar/meyve_tezgahi", Vector3(242, .145, 163.4), 0., 80.], ["esyalar/bufe", Vector3(492, .145, 300), -PI / 4, 120.], ["esyalar/simit_arabasi", Vector3(468, .145, 300), PI / 4, 80.],
	["esyalar/cay_masasi", Vector3(494.5, .145, 304.5), 0., 60.], ["esyalar/cay_masasi", Vector3(497.5, .145, 302), PI / 2, 60.], ["esyalar/cay_masasi", Vector3(299, .145, 620), PI / 3, 60.], ["esyalar/bufe", Vector3(300, .145, 616), PI, 120.],
	["esyalar/trafik_konisi", Vector3(458, 0, -56), 0., 70.], ["esyalar/trafik_konisi", Vector3(464, 0, -56.5), 0., 70.], ["esyalar/trafik_konisi", Vector3(476, 0, -56.5), 0., 70.], ["esyalar/trafik_konisi", Vector3(482, 0, -56), 0., 70.]]
## yapıların yerel ölçüsü: [en x, derinlik z, en küçük x, en küçük z] (model/y, düğüm dönüşümleriyle ölçüldü)
const OLCU := {"binalar/hangar": [29.12, 26.93, -14.56, -13.34], "binalar/havaalani_terminali": [46.5, 24.32, -23.25, -11.06], "binalar/kontrol_kulesi": [13.44, 11.09, -5.54, -5.54], "binalar/itfaiye_binasi": [17.11, 13.52, -7.31, -6.12], "binalar/tamirhane": [12.56, 10.48, -6.28, -4.98],
	"binalar/vapur_iskelesi": [26., 18.66, -13., -9.46], "binalar/deniz_feneri": [7.5, 8.2, -3.75, -3.75], "binalar/cankurtaran_kulesi": [4.36, 6.49, -1.9, -2.25], "binalar/plaj_bari": [8.3, 6.7, -4.15, -3.35],
	"esyalar/atm": [.89, .81, -.44, -.4], "esyalar/meyve_tezgahi": [2.64, 1.52, -1.32, -.6], "esyalar/bufe": [3.36, 3.53, -1.68, -1.4], "esyalar/simit_arabasi": [1.6, 1.25, -.8, -.68], "esyalar/arac_lifti": [3.88, 1.98, -1.9, -.99], "esyalar/lastik_rafi": [2.59, .65, -1.3, -.32]}
static func yapi_yer(e: Array) -> Vector3:
	var p: Vector3 = e[1]; if p.x > 960: p.y = maxf(Dogal.yer(p.x, p.z), .05) # kumsalda
	return p
## yapıların çarpışma kutuları (dönüş 90 derecenin katı); hangar ve kule kapısı açık bırakılmaz, kutu bütün
static func yapi_kutu() -> Array:
	var L := []
	for e in YAPI:
		if not OLCU.has(e[0]): continue
		var o: Array = OLCU[e[0]]; var p := yapi_yer(e); var a := AABB()
		for c in [Vector3(o[2], 0, o[3]), Vector3(o[2] + o[0], 0, o[3] + o[1]), Vector3(o[2], 0, o[3] + o[1]), Vector3(o[2] + o[0], 0, o[3])]:
			var w: Vector3 = Basis(Vector3.UP, e[2]) * c + p; a = AABB(w, Vector3.ZERO) if a.size == Vector3.ZERO and a.position == Vector3.ZERO else a.expand(w)
		L.append({x = a.position.x, z = a.position.z, w = a.size.x, d = a.size.z, h = 3.})
	return L
## Telefonda şehir kurulurken kapanma (7.-9. APK) yeni yapılarda mı diye ayrı bölüm: ana.gd "yeni binalar"
static func yapilar(k: Node3D) -> void:
	for e in YAPI:
		for g in Dogal.aglar("res://model/y/%s.glb" % e[0]):
			var o := MeshInstance3D.new(); o.mesh = g[0]; o.transform = Transform3D(Basis(Vector3.UP, e[2]), yapi_yer(e)) * g[1]
			if e[3] > 0: o.visibility_range_end = e[3]
			k.add_child(o)
## apron eşyaları: bagaj arabaları, kargo kutuları, forklift, dubalar. Çarpışma: apron_kutu()
const APRON := {araba = [Vector3(444, 0, -63), Vector3(448, 0, -63), Vector3(452, 0, -63), Vector3(642, 0, -64)], kutu = [Vector3(505, 0, -62), Vector3(506.1, 0, -62), Vector3(505.5, .874, -62), Vector3(505, 0, -63.1), Vector3(530, 0, -60)], forklift = [Vector3(509, 0, -61.5)]}
static func apron_kutu() -> Array:
	var L := []
	for p in APRON.araba: L.append({x = p.x - 1.3, z = p.z - .7, w = 2.6, d = 1.4, h = 1.2})
	for p in APRON.kutu: if p.y == 0: L.append({x = p.x - .5, z = p.z - .5, w = 1., d = 1., h = 1.75})
	for p in APRON.forklift: L.append({x = p.x - .5, z = p.z - 1.6, w = 1., d = 3.1, h = 2.1})
	return L
func _apron() -> void:
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var k := func(b: Vector3, p: Vector3, c: Color): var x := BoxMesh.new(); x.size = b; var d := x.get_mesh_arrays(); var I: PackedInt32Array = d[Mesh.ARRAY_INDEX]; s.set_color(c); for i in I: s.set_normal(d[Mesh.ARRAY_NORMAL][i]); s.add_vertex(d[Mesh.ARRAY_VERTEX][i] + p)
	var V := [Color(.12, .2, .45), Color(.45, .1, .1), Color(.1, .1, .1), Color(.35, .3, .2), Color(.2, .35, .25)]; var n := 0
	for p in APRON.araba: # bagaj arabası: kasa, dört teker, çeki demiri, bavullar
		k.call(Vector3(2.6, .12, 1.4), p + Vector3(0, .42, 0), Color(.30, .32, .34)); k.call(Vector3(2.6, .5, .06), p + Vector3(0, .72, .68), Color(.30, .32, .34)); k.call(Vector3(2.6, .5, .06), p + Vector3(0, .72, -.68), Color(.30, .32, .34)); k.call(Vector3(.9, .05, .05), p + Vector3(1.75, .35, 0), Color(.2, .2, .2))
		for q in [Vector3(1, .18, .6), Vector3(1, .18, -.6), Vector3(-1, .18, .6), Vector3(-1, .18, -.6)]: k.call(Vector3(.36, .36, .12), p + q, Color(.05, .05, .05))
		for i in 4: n += 1; k.call(Vector3(.55, .7 if i % 2 else .55, .32), p + Vector3(-.9 + i * .6, .83 + (.07 if i % 2 else 0.), 0), V[n % V.size()])
	for x in [330., 355., 382., 412., 590., 620.]: for d in [-1, 1]: var c := Vector3(x + d * 3.5, 0, -66); k.call(Vector3(.36, .04, .36), c + Vector3(0, .02, 0), Color(.9, .35, .05)); k.call(Vector3(.22, .5, .22), c + Vector3(0, .29, 0), Color(.95, .4, .05)); k.call(Vector3(.23, .1, .23), c + Vector3(0, .36, 0), Color(.92, .92, .9)) # duba
	var mm := ShaderMaterial.new(); mm.shader = load("res://golge/esya.gdshader"); mm.set_shader_parameter("tur", 0); mm.set_shader_parameter("pur", .6); _tek(s.commit(), mm, true)
	for p in APRON.kutu: var b: Node3D = load("res://model/kargokutu.glb").instantiate(); b.position = p; b.rotation.y = randf_range(-.1, .1); add_child(b)
	for p in APRON.forklift: var f: Node3D = load("res://model/forklift.glb").instantiate(); f.position = p; f.rotation.y = PI * .5; add_child(f)
func _tek(g: Mesh, m: Material, golge: bool) -> void:
	var o := MeshInstance3D.new(); o.mesh = g; o.material_override = m; if not golge: o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(o)
func _model(ad: String, p: Vector3, a: float, menzil := 130.) -> void:
	for e in Dogal.aglar("res://model/%s.glb" % ad):
		var o := MeshInstance3D.new(); o.mesh = e[0]; o.transform = Transform3D(Basis(Vector3.UP, a), p) * e[1]
		if menzil > 0: o.visibility_range_end = menzil
		add_child(o)
const CIT := [[Vector3(50, 0, -9), Vector3(436, 0, -9)], [Vector3(460, 0, -9), Vector3(966, 0, -9)], [Vector3(49, 0, -9), Vector3(49, 0, -198)], [Vector3(49, 0, -198), Vector3(966, 0, -198)]]
## çit çarpışma kutuları (ana.gd iz ızgarasına girer): 12 cm kalınlık, 2,3 m boy
static func cit_kutu() -> Array:
	var L := []
	for q in CIT: var a: Vector3 = q[0]; var b: Vector3 = q[1]; L.append({x = minf(a.x, b.x) - .06, z = minf(a.z, b.z) - .06, w = absf(b.x - a.x) + .12, d = absf(b.z - a.z) + .12, h = 2.3})
	return L
func _cit() -> void: ## havaalanı tel çiti: yol girişi (x 436–460) açık
	var N := []; var D := []
	for q in CIT:
		var n := int(q[0].distance_to(q[1]) / 3.); var a := atan2(q[1].x - q[0].x, q[1].z - q[0].z) - PI / 2
		for i in n: var p: Vector3 = q[0].lerp(q[1], (i + .5) / n); N.append([Transform3D(Basis(Vector3.UP, a), p + Vector3.UP * 1.15), Color.WHITE]); D.append([Transform3D(Basis(), q[0].lerp(q[1], float(i) / n) + Vector3.UP * 1.2), Color.WHITE])
	var g := QuadMesh.new(); g.size = Vector2(3.02, 2.1); var m := ShaderMaterial.new(); m.shader = load("res://golge/cit.gdshader"); var c := CylinderMesh.new(); c.top_radius = .035; c.bottom_radius = .035; c.height = 2.4; c.radial_segments = 6; var mt := StandardMaterial3D.new(); mt.albedo_color = Color(.5, .52, .53); mt.metallic = .4; mt.roughness = .55
	for e in [[g, N, m, 220.], [c, D, mt, 160.]]:
		for k in range(0, e[1].size(), 60):
			var L: Array = e[1].slice(k, k + 60); var o: Vector3 = L[L.size() / 2][0].origin; var x := MultiMeshInstance3D.new(); x.multimesh = Dogal.coklu(e[0], L.map(func(t): return [Transform3D(t[0].basis, t[0].origin - o), t[1]])); x.position = o; x.material_override = e[2]; x.visibility_range_end = e[3] + 90; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(x)
