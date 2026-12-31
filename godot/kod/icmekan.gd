class_name Icmekan extends Node3D
## İç mekân: market içi. Şehrin dışında, uzakta kurulu bir oda; marketin önünde "Markete gir" ile girilir,
## kapıdan yürüyerek çıkılır. İçeride raflar, dolaplar, kasa ve kasiyer var; kasada alışveriş paneli açılır.
## İçerideyken şehirdeki yaya, trafik ve hayvanlar bekletilir (ana.gd).
const O := Vector3(-1500, 0, 400) # oda merkezi
const G := 7.; const D := 5.; const Y := 3.4 # yarı genişlik, yarı derinlik, yükseklik
var o; var ic := ""; var _dis := Vector3.ZERO; var _bak := 0.; var kasa := Vector2(O.x + 4.5, O.z + 1.4); var kasiyer: Kisi
func _ready() -> void:
	var m := StandardMaterial3D.new(); m.albedo_color = Color(.86, .85, .82); m.roughness = .8; var U := []
	var zm := StandardMaterial3D.new(); zm.albedo_color = Color(.72, .70, .66); zm.roughness = .35; zm.uv1_scale = Vector3(14, 10, 1)
	var tm := StandardMaterial3D.new(); tm.albedo_color = Color(.55, .16, .12); tm.roughness = .6
	_kutu(Vector3(G * 2, .15, D * 2), O + Vector3(0, .07, 0), zm, false) # zemin
	_kutu(Vector3(G * 2, .2, D * 2), O + Vector3(0, Y + .1, 0), m, false) # tavan
	for e in [[Vector3(G * 2, Y, .2), Vector3(0, Y / 2, -D)], [Vector3(.2, Y, D * 2), Vector3(-G, Y / 2, 0)], [Vector3(.2, Y, D * 2), Vector3(G, Y / 2, 0)], [Vector3(G - 1., Y, .2), Vector3(-(G + 1.) / 2, Y / 2, D)], [Vector3(G - 1., Y, .2), Vector3((G + 1.) / 2, Y / 2, D)], [Vector3(2., Y - 2.4, .2), Vector3(0, 2.4 + (Y - 2.4) / 2, D)]]:
		_kutu(e[0], O + e[1], m, e[1].y < 2)
	var kp := MeshInstance3D.new(); var kq := QuadMesh.new(); kq.size = Vector2(2, 2.4); kp.mesh = kq; var km := StandardMaterial3D.new(); km.albedo_color = Color(.9, .95, 1., .25); km.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; km.emission_enabled = true; km.emission = Color(.8, .88, 1.); km.emission_energy_multiplier = .6; kp.material_override = km; kp.position = O + Vector3(0, 1.2, D + .02); add_child(kp) # kapı aydınlığı
	for rx in [-4.2, -1.4, 1.4]: # raf sıraları: sırt sırta iki raf
		for k in 3:
			for s in [-1, 1]: _model("raf", O + Vector3(rx + s * .19, .145, -2.6 + k * 1.46), PI / 2 * s)
		o.iz_ekle({x = O.x + rx - .4, z = O.z - 3.35, w = .8, d = 4.4, h = 2.})
		for s in [-1, 1]: for kat in [.035, .505, .985, 1.455]: for q in 17: U.append([Vector3(rx + s * .2, kat + .145, -3.2 + q * .23 + randf_range(-.02, .02)), Vector3(randf_range(.14, .24), randf_range(.15, .32), randf_range(.12, .19))]) # raf katları: modelden ölçüldü
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = BoxMesh.new(); mm.instance_count = U.size() # raftaki ürünler
	var R := [Color(.85, .2, .15), Color(.95, .75, .15), Color(.2, .5, .85), Color(.2, .65, .3), Color(.92, .9, .85), Color(.6, .3, .6), Color(.95, .5, .2)]
	for i in U.size(): var e: Array = U[i]; mm.set_instance_transform(i, Transform3D(Basis().scaled(e[1]), O + e[0] + Vector3(0, e[1].y / 2, 0))); mm.set_instance_color(i, R.pick_random() * randf_range(.85, 1.1))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; var um := StandardMaterial3D.new(); um.vertex_color_use_as_albedo = true; um.roughness = .55; mi.material_override = um; add_child(mi)
	for k in 13: _model("buzdolabi", O + Vector3(-5.9 + k * .9, .145, -D + .5), 0.)
	o.iz_ekle({x = O.x - G, z = O.z - D, w = G * 2, d = .9, h = 2.})
	_kutu(Vector3(2.4, .95, .7), Vector3(kasa.x, .145 + .475, kasa.y), tm, true); _model("kasa", Vector3(kasa.x - .5, 1.1, kasa.y), PI)
	kasiyer = Kisi.yap(1); add_child(kasiyer); kasiyer.dur_klip("dur2"); kasiyer.position = Vector3(kasa.x, .145, kasa.y + .8); kasiyer.rotation.y = PI
	_model("otomat", O + Vector3(-5.6, .145, D - .55), PI); o.iz_ekle({x = O.x - 6.2, z = O.z + D - .95, w = 1.2, d = .9, h = 2.})
	for p in [Vector3(-6.4, .145, D - 1.8), Vector3(6.4, .145, -D + 1.4)]: _model("bitki", O + p, 0.)
	_model("y/esyalar/market_dolabi", O + Vector3(6.45, .145, -1.2), -PI / 2); o.iz_ekle({x = O.x + 5.9, z = O.z - 2.2, w = 1.1, d = 2., h = 2.}) # içecek dolabı (Model Üretme)
	_model("y/esyalar/ilk_yardim", Vector3(kasa.x + .75, 1.1, kasa.y - .05), PI); _model("y/esyalar/benzin_bidonu", Vector3(kasa.x + 1.55, .145, kasa.y - .55), -.4) # çantaya giren ürünler kasada
	for x in [-4., 0., 4.]: var l := OmniLight3D.new(); l.position = O + Vector3(x, Y - .3, 0); l.omni_range = 8.; l.light_energy = 1.3; l.light_color = Color(1, .96, .9); l.shadow_enabled = false; add_child(l)
	var y := Label3D.new(); y.text = "MARKET"; y.font_size = 96; y.pixel_size = .01; y.modulate = Color(.95, .3, .2); y.position = O + Vector3(0, 2.75, -D + .12); add_child(y)
	visible = false
func _kutu(s: Vector3, p: Vector3, m: Material, carp: bool) -> void:
	var k := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = s; k.mesh = b; k.material_override = m; k.position = p; add_child(k)
	if carp: o.iz_ekle({x = p.x - s.x / 2, z = p.z - s.z / 2, w = s.x, d = s.z, h = p.y + s.y / 2})
func _model(ad: String, p: Vector3, a: float) -> void: var n: Node3D = load("res://model/%s.glb" % ad).instantiate(); n.position = p; n.rotation.y = a; add_child(n)
func gir() -> void:
	if ic != "": return
	_dis = o.yer; _bak = o.bak; ic = "market"; visible = true; o.yer = O + Vector3(0, .145, D - 2.2); o.bak = PI; o.yaw = PI; o.kam.position = O + Vector3(0, 2.2, D - .5); o.ses.cal("kapi", -8); o.hud.yaz("Markettesin. Kasaya git, alışveriş yap")
func cik() -> void:
	if ic == "": return
	ic = ""; visible = false; o.yer = _dis; o.bak = _bak + PI; o.yaw = o.bak; o.ses.cal("kapi", -8)
func ilerle(_dt: float) -> void:
	if ic == "": return
	if o.yer.distance_to(O) > 30: ic = ""; visible = false; return # oyuncu başka yolla dışarı alındıysa iç mekân kapanır
	kasiyer.adim(_dt, 0); var r := Vector2(o.yer.x - kasiyer.position.x, o.yer.z - kasiyer.position.z); kasiyer.bakis = clampf(angle_difference(kasiyer.rotation.y, atan2(r.x, r.y)), -1.2, 1.2) if r.length() < 6 else 0.
	if o.yer.z > O.z + D - .45 and absf(o.yer.x - O.x) < 1.1: cik() # kapıdan çıkış
