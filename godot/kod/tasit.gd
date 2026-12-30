class_name Tasit extends Node3D
## Tek araç: sivil gövde (boyanır, tekeri döner) ya da hazır model. Yön: ileri = +Z
const TIP := {
	kompakt = ["Kompakt", 15, 33, 1.05, .85, 9000], hatchback = ["Hatchback", 19, 37, 1.05, .95, 14000], sedan = ["Sedan", 21, 41, 1.1, 1., 19000], station = ["Station", 19, 39, 1.04, 1.05, 17500], minivan = ["Minivan", 14, 32, .88, 1.3, 16000], suv = ["SUV", 19, 38, .98, 1.25, 26000], arazi = ["Arazi aracı", 17, 33, 1., 1.2, 22000], pikap = ["Pikap", 16, 34, .92, 1.35, 21000],
	taksi = ["Taksi", 20, 39, 1.08, 1., 0, "sedan", 3, Color(.80, .47, .03)], polis = ["Polis aracı", 25, 46, 1.16, 1.05, 0, "sedan", 1, Color(.86, .87, .88)], ambulans = ["Ambulans", 19, 39, .95, 1.4, 0, "minivan", 2, Color(.88, .88, .87)],
	otobus = ["Belediye otobüsü", 9, 24, .72, 3.2, 0], tanker = ["Tanker", 8, 23, .7, 3.4, 0], kasaraba = ["Kas arabası", 28, 52, 1.02, 1.15, 48000], kirmizispor = ["Spor araba", 33, 62, 1.32, .9, 95000], gumusspor = ["Lüks kupe", 29, 57, 1.2, 1.15, 78000],
	motosiklet = ["Motosiklet", 29, 50, 1.15, .42, 12000], uzunyol = ["Uzun yol motosikleti", 25, 46, 1.05, .5, 16500], mopet = ["Mopet", 11, 19, 1.05, .35, 3500], bisiklet = ["Bisiklet", 6, 10.5, 1.1, .2, 900],
	itfaiye = ["İtfaiye aracı", 13, 30, .8, 3., 0], cop_kamyonu = ["Çöp kamyonu", 9, 22, .72, 3.3, 0], modern_ambulans = ["Ambulans", 20, 40, .96, 1.5, 0], sehir_otobusu = ["Şehir otobüsü", 9, 25, .72, 3.4, 0], dolmus = ["Dolmuş", 15, 34, .9, 1.5, 0],
	cekici = ["Çekici", 13, 31, .85, 2.6, 0], tir = ["Tır", 8, 26, .66, 4., 0], ustu_acik = ["Üstü açık araba", 30, 58, 1.25, 1., 62000], polis_motoru = ["Polis motoru", 30, 52, 1.18, .45, 0], kurye_motoru = ["Kurye motoru", 19, 36, 1.1, .38, 7000]}
## Model Üretme araçları (model/y/araclar): tekerler ayrı düğüm, ön +Z, birim metre
const YENI := ["itfaiye", "cop_kamyonu", "modern_ambulans", "sehir_otobusu", "dolmus", "cekici", "tir", "ustu_acik", "polis_motoru", "kurye_motoru"]
const IKI := ["motosiklet", "uzunyol", "mopet", "bisiklet", "polis_motoru", "kurye_motoru"]
const OTUR := {motosiklet = Vector3(0, -.12, -.22), uzunyol = Vector3(0, -.22, -.3), mopet = Vector3(0, -.2, -.14), bisiklet = Vector3(0, -.03, -.28), polis_motoru = Vector3(0, -.12, -.22), kurye_motoru = Vector3(0, -.12, -.22), ustu_acik = Vector3(.4, .05, -.25)}
## üstü açık: sürücü görünür, direksiyon başında oturur
const ACIK := ["ustu_acik"]
const BOYA := [Color(.6, .61, .63), Color(.045, .047, .052), Color(.88, .88, .87), Color(.88, .88, .87), Color(.2, .21, .23), Color(.3, .31, .33), Color(.4, .035, .03), Color(.035, .075, .2), Color(.05, .1, .075), Color(.33, .27, .19), Color(.1, .17, .27), Color(.3, .055, .045)]
static var _bil: Dictionary; static var _mal := {}; static var _gol: ShaderMaterial; static var _huz: ShaderMaterial
var tip := ""; var ad := ""; var acc := 0.; var top := 0.; var tutus := 1.; var kutle := 1.; var iki := false; var boy := 4.; var en := 1.8; var yuk := 1.4
var v := 0.; var kir := 0.; var hp := 100.; var yakit := 100.; var guc := 0; var tut := 0; var benim := false; var renk_ := Color.WHITE; var fren := false; var yat := 0.; var egil := 0.; var surucu := false; var govde: Node3D; var teker: Array[Node3D] = []; var r := .3; var siren: Array[MeshInstance3D] = []; var ai := {}
## gövdeyi yeniden boyar (tamircide)
func boya(c: Color) -> void:
	for m in govde.find_children("*", "MeshInstance3D", true, false):
		var e = m.get_instance_shader_parameter("boya")
		if e is Color: c.a = e.a; m.set_instance_shader_parameter("boya", c); renk_ = c
static func yap(t: String, renk = null) -> Tasit:
	var a := Tasit.new(); a.tip = t; var T: Array = TIP[t]; a.ad = T[0]; a.acc = T[1]; a.top = T[2]; a.tutus = T[3]; a.kutle = T[4]; a.iki = t in IKI
	if _bil.is_empty(): _bil = JSON.parse_string(FileAccess.get_file_as_string("res://veri/arac.json"))
	var g: String = T[6] if T.size() > 6 else t; a.govde = Node3D.new(); a.add_child(a.govde)
	if _bil.has(g):
		var b = _bil[g]; a.boy = b.boy; a.en = b.en; a.yuk = b.yuk; a.r = b.teker[0][1]
		if not _mal.has(g): var m := ShaderMaterial.new(); m.shader = load("res://golge/arac.gdshader"); m.set_shader_parameter("d", load("res://doku/arac_%s.webp" % g)); _mal[g] = m
		var s: Node3D = load("res://model/arac_%s.glb" % g).instantiate(); a.govde.add_child(s); var c: Color = T[8] if T.size() > 8 else (renk if renk != null else BOYA.pick_random()); c.a = (T[7] if T.size() > 7 else 0) / 4.; a.renk_ = c
		for m in s.find_children("*", "MeshInstance3D", true, false):
			m.material_override = _mal[g]; m.set_instance_shader_parameter("boya", c)
			if m.name.begins_with("teker"): m.owner = null; m.get_parent().remove_child(m); a.add_child(m); a.teker.append(m)
		a._donat(t)
	elif t in YENI: a._yeni(t)
	else:
		var s: Node3D = load("res://model/%s.glb" % t).instantiate(); a.govde.add_child(s); var k := AABB()
		for m in s.find_children("*", "MeshInstance3D", true, false): k = k.merge(m.mesh.get_aabb()); m.lod_bias = 6.
		a.boy = k.size.z; a.en = .7 if a.iki else k.size.x; a.yuk = k.size.y
	if _gol == null:
		_gol = ShaderMaterial.new(); _gol.shader = Shader.new(); _gol.shader.code = "shader_type spatial;render_mode unshaded,blend_mix,depth_draw_never,shadows_disabled,fog_disabled;void fragment(){vec2 q=abs(UV*2.-1.);ALBEDO=vec3(0.);ALPHA=(1.-smoothstep(.55,1.,q.x))*(1.-smoothstep(.72,1.,q.y))*.88;}"
	var y := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(a.en * (.7 if a.iki else 1.22), a.boy * 1.08); y.mesh = p; y.position.y = .018; y.material_override = _gol; y.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; a.add_child(y)
	if t != "bisiklet":
		if _huz == null: _huz = ShaderMaterial.new(); _huz.shader = load("res://golge/huzme.gdshader"); _huz.set_shader_parameter("tur", 1)
		var h := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(7, 17); h.mesh = q; h.rotation.y = PI; h.position = Vector3(0, .05, a.boy / 2 + 8.2); h.material_override = _huz; h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; h.name = "Huzme"; a.add_child(h)
	return a
## düğümün kök sahneye göre dönüşümü
static func _yerel(m: Node3D, kok: Node3D) -> Transform3D:
	var tr := m.transform; var p := m.get_parent()
	while p and p != kok: tr = (p as Node3D).transform * tr; p = p.get_parent()
	return tr
## Model Üretme aracını kurar: ölçüyü düğüm dönüşümleriyle alır, ortalar, tekerleri ayırır (dönsün diye)
func _yeni(t: String) -> void:
	var s: Node3D = load("res://model/y/araclar/%s.glb" % t).instantiate(); govde.add_child(s); var k := AABB(); var ilk := true; var tk: Array[MeshInstance3D] = []
	for m in s.find_children("*", "MeshInstance3D", true, false):
		var b: AABB = _yerel(m, s) * (m as MeshInstance3D).mesh.get_aabb(); k = b if ilk else k.merge(b); ilk = false
		if "teker" in String(m.name): tk.append(m)
	var c := k.get_center(); c.y = 0; s.position = -c; boy = k.size.z; en = .7 if iki else k.size.x; yuk = k.size.y
	for m in tk:
		var tr := _yerel(m, s); tr.origin -= c; m.owner = null; m.get_parent().remove_child(m); add_child(m); m.transform = tr; teker.append(m); r = m.mesh.get_aabb().size.y / 2
	_donat(t)
func _donat(t: String) -> void:
	if t == "polis" or t == "ambulans":
		for i in 2:
			var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(.5, .12, .26); m.mesh = b; m.position = Vector3(-.3 + i * .6, yuk + .06, -.1 if t == "polis" else .8); var q := StandardMaterial3D.new(); q.albedo_color = Color(.5, .01, .01) if i == 0 else Color(.01, .04, .6); q.emission_enabled = true; q.emission = q.albedo_color * 2; q.emission_energy_multiplier = 0; m.material_override = q; govde.add_child(m); siren.append(m)
		for s in [-1, 1]:
			var y := Label3D.new(); y.text = "POLİS" if t == "polis" else "AMBULANS"; y.font_size = 40; y.pixel_size = .005; y.outline_size = 0; y.modulate = Color.WHITE if t == "polis" else Color(.7, .05, .03); y.shaded = true; y.double_sided = false; y.position = Vector3(s * (en / 2 - .015), .68 if t == "polis" else 1.12, 0 if t == "polis" else -.75); y.rotation.y = s * PI / 2; govde.add_child(y)
	elif t == "taksi":
		var y := Label3D.new(); y.text = "TAKSİ"; y.font_size = 40; y.pixel_size = .004; y.modulate = Color(.1, .08, .02); y.position = Vector3(0, yuk + .1, .06); var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(.6, .18, .1); m.mesh = b; m.position = Vector3(0, yuk + .1, 0); var q := StandardMaterial3D.new(); q.albedo_color = Color(.95, .85, .5); m.material_override = q; govde.add_child(m); govde.add_child(y)
func gorsel(dt: float) -> void:
	var don := v * dt / r
	for t in teker: t.rotation.y = kir if t.position.z > 0 else 0.; t.rotate_object_local(Vector3.RIGHT, don); 
	govde.rotation.z = (-yat * 6. if iki else yat); govde.rotation.x = egil
	if siren.size(): 
		var a := sin(Time.get_ticks_msec() * .012) > 0
		siren[0].material_override.emission_energy_multiplier = 9. if a and ai.get("kovala", false) else .3; siren[1].material_override.emission_energy_multiplier = 9. if not a and ai.get("kovala", false) else .3
	for m in govde.get_child(0).find_children("govde*", "MeshInstance3D", true, false): m.set_instance_shader_parameter("durum", Vector2(1. if fren else 0., 1.))
