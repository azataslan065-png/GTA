class_name Tani extends Node
## Telefondaki kapanmayı bulan tanı; yalnız önceki açılış kapandıysa devreye girer (gerek). 12. sürümde suçluyu buldu: dunya.scn içindeki aynı adlı ikiz düğümler + motorun ekran okuyucu parçası. Şehri parça parça çizdirir; her parçadan önce adını diske yazar.
## Uygulama o parçada kapanırsa sonraki açılışta parça kapatılır ve sıradakine geçilir. Yeni APK'da kayıtlar sıfırlanır.
const SURUM := 14
const DOSYA := "user://tani.json"
const GOLGE := ["yol", "kaldirim", "cephe", "cati", "esya", "arac", "deniz", "kumsal", "yaprak", "kart", "huzme", "tepe", "pist", "cit", "kopuk", "kisi", "yaya", "demir", "yelken"]
const AD := {"gl_compatibility": "OpenGL", "mobile": "Vulkan", "forward_plus": "Vulkan+"}
const KURULUM := ["yeni binalar", "yeni araçlar", "yeni tekneler", "hayvanlar", "yeni insanlar"]
const SADE := "shader_type spatial;\nvoid fragment(){ALBEDO=vec3(.55);ROUGHNESS=.9;}"
const NEDEN := {1: "kendisi çıktı", 2: "sistem sonlandırdı", 3: "bellek yetmedi", 4: "uygulama hatası", 5: "çizim ya da motor çökmesi", 6: "yanıt vermedi", 10: "kullanıcı kapattı", 11: "kullanıcı durdurdu", 13: "diğer"}
static var _tut := [] # değiştirilen gölgelendiriciler önbellekte kalsın
var giris; var atla: Array = []; var onceki := ""; var no := 0; var top := 0; var bitti := false; var su := ""
var kayit := "" ## son gerçek kapanmanın özeti; kayıt okunurken kapanılsa bile kaybolmaz
var K := {} ## çizim yoluna göre: {atla, cokme}. Vulkan'da üçüncü kez kapanırsa sonraki açılış OpenGL ile olur.
const YOL_D := "user://cizim.cfg"
var yol := ""; var gerek := false
func oku() -> void:
	yol = RenderingServer.get_current_rendering_method(); if yol == "forward_plus": yol = "mobile"
	var k = JSON.parse_string(FileAccess.get_file_as_string(DOSYA)) if FileAccess.file_exists(DOSYA) else null; var sayi := 0
	if k is Dictionary and int(k.get("surum", 0)) == SURUM:
		K = k.get("K", {}); onceki = k.get("adim", ""); kayit = k.get("kayit", ""); var ey: String = k.get("yol", yol)
		var e: Dictionary = K.get_or_add(ey, {atla = [], cokme = 0})
		if onceki == "kapanma kaydı": e.atla.append("kapanma kaydı")
		elif onceki not in ["", "temiz"]:
			var b := onceki.get_slice(": ", 1)
			if (onceki.begins_with("çizim: ") or b in KURULUM) and b not in e.atla: e.atla.append(b)
			e.cokme = int(e.cokme) + 1; kayit = "Önceki açılış kapandı (%s): %s" % [AD.get(ey, ey), onceki]
			if "kapanma kaydı" not in e.atla:
				atla = e.atla; yaz("kapanma kaydı")
				for r in [_android(), _gunluk()]: if r is String: kayit += r
	else: _yol_sil()
	var t: Dictionary = K.get_or_add(yol, {atla = [], cokme = 0}); atla = t.atla; sayi = int(t.cokme); gerek = sayi > 0
	if yol == "mobile" and sayi >= 2: # bu da kapanırsa sıradaki açılış OpenGL
		var f := FileAccess.open(YOL_D, FileAccess.WRITE)
		if f: f.store_string("[rendering]\n\nrenderer/rendering_method=\"gl_compatibility\"\nrenderer/rendering_method.mobile=\"gl_compatibility\"\n"); f.close()
	yaz("açılış")
	for g in GOLGE: # bu telefonda kapanmaya yol açan gölgelendirici düz renge iner
		if "gölge " + g in atla: var s: Shader = load("res://golge/%s.gdshader" % g); s.code = SADE; _tut.append(s)
func _yol_sil() -> void:
	if FileAccess.file_exists(YOL_D): DirAccess.remove_absolute(YOL_D)
func yaz(a: String) -> void:
	su = a; var f := FileAccess.open(DOSYA, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({surum = SURUM, K = K, yol = yol, adim = a, kayit = kayit})); f.flush(); f.close()
func sifirla() -> void: gerek = false; atla = []; K = {}; kayit = ""; K[yol] = {atla = atla, cokme = 0}; _yol_sil(); yaz("temiz")
static func ekran_karti() -> String:
	return "%s · %s %s · Android %s · %s" % [RenderingServer.get_video_adapter_name(), AD.get(RenderingServer.get_current_rendering_method(), "?"), RenderingServer.get_video_adapter_api_version(), OS.get_version(), OS.get_model_name()]
func metin() -> String:
	var m := "%d. tanı · %s" % [SURUM, ekran_karti()]
	if kayit != "": m += "\n" + kayit
	if atla.size(): m += "\nKapalı parçalar: " + ", ".join(atla)
	if bitti: m += "\nŞehir açıldı, %d parça denendi." % no
	elif su.begins_with("çizim: "): m += "\nDeneniyor (%d): %s" % [no, su.trim_prefix("çizim: ")]
	return m
## Android'in kendi kaydı: önceki kapanmanın nedeni, bellek ve çökmedeki kitaplık adları
func _android() -> String:
	if OS.get_name() != "Android" or not Engine.has_singleton("AndroidRuntime"): return ""
	var et = Engine.get_singleton("AndroidRuntime").getActivity(); if et == null: return ""
	var y = et.getSystemService("activity"); if y == null: return ""
	var L = y.getHistoricalProcessExitReasons(et.getPackageName(), 0, 1); if L == null or int(L.size()) == 0: return ""
	var D = L.toArray(); var e = D[0] if D is Array and D.size() else L.get(0); if e == null: return ""
	var n := int(e.getReason()); var m := "\nAndroid: %s (%d/%d), bellek %d MB" % [NEDEN.get(n, "neden"), n, int(e.getStatus()), int(e.getRss()) / 1024]
	var d = e.getDescription(); if d != null and str(d) != "": m += ", " + str(d).left(90)
	if n == 5:
		var t = e.getTraceInputStream()
		if t != null:
			var b = t.readAllBytes()
			if b is PackedByteArray: m += "\n" + izler(b)
	return m
## Android'in çökme kaydı (tombstone, protobuf): çöken iş parçacığının çağrı yığını
static func _alan(b: PackedByteArray) -> Array: # [[no, değer ya da bayt dizisi]]
	var o := []; var i := [0]; var say := func() -> int:
		var v := 0; var k := 0
		while i[0] < b.size() and k < 64:
			var c: int = b[i[0]]; i[0] += 1; v |= (c & 127) << k; k += 7
			if c < 128: break
		return v
	while i[0] < b.size():
		var t: int = say.call(); var n := t >> 3
		match t & 7:
			0: o.append([n, say.call()])
			1: i[0] += 8
			5: i[0] += 4
			2:
				var u: int = say.call()
				if u < 0 or i[0] + u > b.size(): return o
				o.append([n, b.slice(i[0], i[0] + u)]); i[0] += u
			_: return o
	return o
static func izler(b: PackedByteArray) -> String:
	var A := _alan(b); var tid := -1; var bas := ""; var iz_ := []
	for a in A:
		if a[0] == 6 and a[1] is int: tid = a[1]
		elif a[0] == 10 and a[1] is PackedByteArray:
			for q in _alan(a[1]): if q[0] in [2, 4] and q[1] is PackedByteArray: bas += q[1].get_string_from_utf8() + " "
		elif a[0] == 14 and a[1] is PackedByteArray: bas += a[1].get_string_from_utf8().left(120)
	for a in A:
		if a[0] != 16 or not a[1] is PackedByteArray: continue
		var t := _alan(a[1]); if t.size() < 2 or not t[0][1] is int or t[0][1] != tid: continue
		for q in _alan(t[1][1]):
			if q[0] == 2 and q[1] is PackedByteArray: bas += " [" + q[1].get_string_from_utf8() + "]"
			if q[0] != 4 or iz_.size() >= 8: continue
			var f := ""; var d := ""
			for w in _alan(q[1]):
				if w[0] == 4 and w[1] is PackedByteArray: f = w[1].get_string_from_utf8().left(46)
				elif w[0] == 6 and w[1] is PackedByteArray: d = w[1].get_string_from_utf8().get_file()
			iz_.append((d + " " + f).strip_edges())
	return bas + "\n" + " < ".join(iz_)
func _gunluk() -> String: ## önceki açılışın günlüğündeki son hata satırı
	var d := DirAccess.open("user://logs"); if d == null: return ""
	var F := []
	for f in d.get_files():
		if f != "godot.log" and f.ends_with(".log"): F.append(f)
	F.sort(); if F.is_empty(): return ""
	var son := ""
	for l in FileAccess.get_file_as_string("user://logs/" + F[-1]).split("\n"):
		if l.contains("ERROR"): son = l.strip_edges()
	return "" if son == "" else "\nSon hata: " + son.left(150)
func _bekle(n := 4) -> void:
	for i in n: await get_tree().process_frame
## bir parçayı dene: kapalıysa yedek iş yapılır
func dene(ad: String, f: Callable, yedek := Callable()) -> void:
	no += 1
	if ad in atla:
		if yedek.is_valid(): yedek.call()
		return
	yaz("çizim: " + ad); if giris: giris.not_yenile()
	await _bekle(1); f.call(); await _bekle()
static func golgesi(g: GeometryInstance3D) -> String:
	var m: Material = g.material_override
	if m == null:
		var a: Mesh = g.mesh if g is MeshInstance3D else (g.multimesh.mesh if g is MultiMeshInstance3D and g.multimesh else null)
		if g is MeshInstance3D and a and a.get_surface_count() and g.get_surface_override_material(0): m = g.get_surface_override_material(0)
		elif a and a.get_surface_count(): m = a.surface_get_material(0)
	if m is ShaderMaterial and m.shader and m.shader.resource_path != "": return m.shader.resource_path.get_file().get_basename()
	return "standart"
static func soy(n: Node) -> void: ## kapanmaya yol açan parçanın çizimini tamamen kaldırır
	if n is MeshInstance3D: n.mesh = null
	elif n is MultiMeshInstance3D: n.multimesh = null
	elif n is GPUParticles3D or n is Label3D: n.visible = false
	for c in n.get_children(): soy(c)
## Giriş, ana sahneyi kurmadan önce: temel çizim ve tek tek gölgelendiriciler
func temel() -> void:
	if "--temelsiz" in OS.get_cmdline_user_args(): return
	var k := Node3D.new(); add_child(k); var c := Camera3D.new(); var w := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(.4, .5, .6); w.environment = e
	await dene("boş sahne", func(): k.add_child(c); c.current = true; k.add_child(w))
	var kutu := func(m: Material, x: float) -> MeshInstance3D: var b := MeshInstance3D.new(); var g := BoxMesh.new(); b.mesh = g; b.material_override = m; b.position = Vector3(x, 0, -6); k.add_child(b); return b
	await dene("düz kutu", func(): kutu.call(StandardMaterial3D.new(), -2.))
	await dene("güneş ve gölge", func(): var l := DirectionalLight3D.new(); l.shadow_enabled = true; l.directional_shadow_blend_splits = true; l.rotation = Vector3(-.8, .5, 0); k.add_child(l))
	await dene("gök", func(): var s := Sky.new(); var p := PanoramaSkyMaterial.new(); p.panorama = load("res://gok/gun.hdr"); s.sky_material = p; s.radiance_size = Sky.RADIANCE_SIZE_256; e.sky = s; e.background_mode = Environment.BG_SKY)
	await dene("ışıma ve sis", func(): e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.glow_enabled = true; e.fog_enabled = true; e.fog_aerial_perspective = .85; e.adjustment_enabled = true; e.adjustment_saturation = 1.18)
	get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	await dene("kenar yumuşatma", func(): get_viewport().msaa_3d = Viewport.MSAA_2X)
	for g in GOLGE:
		await dene("gölge " + g, func():
			var m := ShaderMaterial.new(); m.shader = load("res://golge/%s.gdshader" % g); var b: MeshInstance3D = kutu.call(m, 0.); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = b.mesh; mm.instance_count = 2
			for i in 2: mm.set_instance_transform(i, Transform3D(Basis(), Vector3(i * 2. - 1., 1.5, -6)))
			var x := MultiMeshInstance3D.new(); x.multimesh = mm; x.material_override = m; k.add_child(x))
	await dene("iskeletli insan", func(): var q := Kisi.yap(0); k.add_child(q); q.position = Vector3(0, -1, -4); q.renk(Insanlar.renk()); q.adim(.03, 1.))
	get_viewport().msaa_3d = Viewport.MSAA_DISABLED; k.queue_free(); await _bekle(2)
## ana sahne kuruldu ama henüz çizilmedi: parçaları ağaçtan çıkar, sırayla geri tak
var _D := {}; var _A := {}; var _ana
func ayir(ana) -> void:
	_ana = ana; ana.process_mode = Node.PROCESS_MODE_DISABLED
	if "gök" in atla: ana.cevre.background_mode = Environment.BG_COLOR; ana.cevre.background_color = Color(.45, .6, .8); ana.cevre.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; ana.cevre.ambient_light_color = Color(.7, .8, 1.); ana.cevre.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	if "güneş ve gölge" in atla: ana.gunes.shadow_enabled = false
	if "ışıma ve sis" in atla: ana.cevre.glow_enabled = false; ana.cevre.fog_enabled = false; ana.cevre.adjustment_enabled = false; ana.cevre.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	for c in ana.get_children():
		if c is Camera3D or c is Light3D or c is WorldEnvironment or c is CanvasLayer or not c is Node3D: continue
		if c.name == "Dunya":
			for g in c.find_children("*", "GeometryInstance3D", true, false):
				if g.find_children("*", "GeometryInstance3D", true, false).size(): continue # altı dolu düğüm yerinde kalır
				var a := "şehir " + golgesi(g); if not _D.has(a): _D[a] = []
				_D[a].append([g, g.get_parent()]); _ayir(g)
		else:
			var s: Script = c.get_script(); var a: String = s.resource_path.get_file().get_basename() if s else str(c.name)
			if not _A.has(a): _A[a] = []
			_A[a].append(c); _ayir(c)
## adı çakışan birkaç düğüm ağaçtan ayrılamıyor; onlar yerinde kalıp görünmez olur
func _ayir(n: Node3D) -> void:
	n.owner = null; var p := n.get_parent()
	if p.get_node_or_null(NodePath(n.name)) != n: n.set_meta("gizli", n.visible); n.visible = false; return
	p.remove_child(n)
func tak() -> void:
	await dene("kamera ve ışık", func(): pass)
	for a in _D: await dene(a, func(): _geri(_D[a]), func(): _geri(_D[a], true))
	for a in _A: await dene("oyun " + a, func(): _geri(_A[a]), func(): _geri(_A[a], true))
	await dene("hareket", func(): _ana.process_mode = Node.PROCESS_MODE_INHERIT, func(): _ana.process_mode = Node.PROCESS_MODE_INHERIT)
	bitti = true
	if yol == "mobile": _yol_sil()
	yaz("giriş ekranı"); _D.clear(); _A.clear()
func _geri(L: Array, soyulu := false) -> void:
	for x in L:
		var n: Node = x[0] if x is Array else x
		if soyulu: soy(n)
		if n.has_meta("gizli"): n.visible = n.get_meta("gizli"); n.remove_meta("gizli")
		else: (x[1] if x is Array else _ana).add_child(n)
