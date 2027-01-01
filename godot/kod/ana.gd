extends Node3D
## Yalıkent — oyun akışı: yaya, araç, uçak; çarpışma, kamera, saat, polis, kayıt
const C := 64.
var plan: Dictionary; var kam := Camera3D.new(); var gunes := DirectionalLight3D.new(); var cevre := Environment.new(); var trafik: Trafik; var ins: Insanlar; var hud: Hud; var gok: PanoramaSkyMaterial
var yer := Vector3(904, .145, 420); var hiz := 0.; var bak := 0.; var yaw := PI * .5; var pitch := .12; var dusey := 0.; var arac: Tasit; var ucak: Ucak; var can := 100.; var para := 500; var aranma := 0; var suc := 0.; var saat := 10.5; var ben: Kisi; var H: Array = []; var U: Array[Ucak] = []; var serbest := 0.; var iz := {}; var basla := false; var ks := 0.; var hedef = null; var giris = null; var ses: Ses; var tepki: Tepki; var gorev: Gorev; var suda := false; var olum := 0.; var bak_hedef := 0.; var bak_t := 0.; var jest_t := 0.; var carp_t := 0.; var halka: MeshInstance3D; var kop_v := 0.; var havuz: Array[Kisi] = []; var kamera := 0; var _hava_k := false; var binis_t := 0.; var binis_ad := ""; var atla_t := 0.; var teslim_t := 0.; var sakin: Sakinler; var hayvan: Hayvanlar; var servis: Servis; var yagmur: Yagmur; var garaj: Garaj; var market: Market; var icm: Icmekan
## Telefonda kapanmayı bulmak için: her kurulum adımı giriş ekranına yazılır; önceki açılış bir adımda kapandıysa o adım bu açılışta atlanır (Giris.atla).
var atla: Array = []
func _adim(ad: String) -> void:
	if giris: giris.iz(ad)
func _ready() -> void:
	if giris: atla = giris.atla
	randomize(); plan = JSON.parse_string(FileAccess.get_file_as_string("res://veri/sehir.json")); _tuslar(); _isik()
	_adim("kuruluyor: şehir"); add_child((load("res://veri/dunya.scn") as PackedScene).instantiate());
	_adim("kuruluyor: yeni binalar")
	if "yeni binalar" not in atla:
		var yb := Node3D.new(); yb.name = "YeniYapilar"; add_child(yb); Ayrinti.yapilar(yb)
	_adim("kuruluyor: şehir eşyaları"); ins = Insanlar.new(); add_child(ins)
	for b in plan.kutu + JSON.parse_string(FileAccess.get_file_as_string("res://esya/ek.json")).engel + Ayrinti.cit_kutu() + Ayrinti.apron_kutu() + ([] if "yeni binalar" in atla else Ayrinti.yapi_kutu()): for i in range(floori(b.x / 16), floori((b.x + b.w) / 16) + 1): for j in range(floori(b.z / 16), floori((b.z + b.d) / 16) + 1):
		var k := Vector2i(i, j)
		if not iz.has(k): iz[k] = []
		iz[k].append(b)
	for i in 44: H.append({on = true, x = 0., y = .145, z = 0., a = 0., kare = randf() * 16, dur = 0., poz = 0., b = randf_range(.94, 1.06), k = i % 4, r = Insanlar.renk(), hz = randf_range(1.1, 1.5), ol = 0., korku = 0.}); Tepki.kur(H[i]); _yaya_koy(H[i], true)
	ben = Kisi.yap(0); add_child(ben); ben.dur_klip("dur2"); ben.renk([[.03, .04, .06], [.05, .08, .16], [1., 1., 1.], [.02, .014, .01]]); tepki = Tepki.new(); tepki.o = self; add_child(tepki)
	for i in (12 if OS.has_feature("mobile") else 16): var q := Kisi.yap(i % 4); add_child(q); q.visible = false; q.dur_klip("dur2"); havuz.append(q)
	_adim("kuruluyor: trafik"); trafik = Trafik.new(); trafik.eski = "yeni araçlar" in atla; add_child(trafik); trafik.kur(18 if OS.has_feature("mobile") else 26, self)
	for e in [["kirmizispor", 911, 402], ["motosiklet", 911, 409], ["gumusspor", 953, 440], ["uzunyol", 911, 413], ["sedan", 953, 400]]: var a := Tasit.yap(e[0]); add_child(a); a.position = Vector3(e[1], 0 if e[1] > 900 and e[1] < 904 else 0, e[2]); trafik.park.append(a); a.position.x = 902.4 if e[1] == 911 else 953.6; _far(a, false)
	for e in [["pervaneli", 330, -48, PI], ["ciftkanat", 355, -48, PI], ["roketucak", 382, -48, PI], ["yolcuucagi", 412, -48, PI], ["helikopter", 422, 229, 0.], ["uzaygemisi", 590, -52, PI], ["uzayavcisi", 620, -52, PI]]: var u := Ucak.yap(e[0]); add_child(u); u.position = Vector3(e[1], Dogal.yer(e[1], e[2]) + .02, e[2]); u.yon = e[3]; u.rotation.y = u.yon; U.append(u)
	_adim("kuruluyor: yeni tekneler")
	for e in [["sandal", 979.2, 672, PI], ["sahilguvenlik", 981.5, 640, 0.], ["romorkor", 984, 762, 0.], ["yelkenli", 1070, 700, .6], ["yukgemisi", 1010.5, 860, PI]] + ([] if "yeni tekneler" in atla else [["jetski", 979.8, 716, 0.], ["surat_teknesi", 981.5, 612, 0.], ["balikci_teknesi", 984.5, 800, 0.], ["yat", 1032, 760, 0.], ["vapur", 1048, 560, 0.]]): var u := Tekne.yap_(e[0]); add_child(u); u.position = Vector3(e[1], u.su, e[2]); u.yon = e[3]; U.append(u)
	_adim("kuruluyor: yeni araçlar")
	for e in [["taksi", 484, 441.8, PI / 2], ["tanker", 676, 121.8, PI / 2], ["mopet", 868, 313.6, PI / 2], ["bisiklet", 903.6, 392, 0.]] + ([] if "yeni araçlar" in atla else [["modern_ambulans", 612, 249.8, PI / 2], ["sehir_otobusu", 548, 505.8, PI / 2], ["tir", 740, 121.8, PI / 2], ["dolmus", 356, 377.8, PI / 2], ["ustu_acik", 953.6, 420, 0.], ["itfaiye", 428, 697.8, PI / 2], ["polis_motoru", 298, 505.8, PI / 2], ["polis_motoru", 746, 697.8, PI / 2], ["cekici", 110, 569.8, PI / 2], ["kurye_motoru", 490, 185.8, PI / 2], ["cop_kamyonu", 528, 505.8, PI / 2]]): var a := Tasit.yap(e[0]); add_child(a); a.position = Vector3(e[1], 0, e[2]); a.rotation.y = e[3]; trafik.park.append(a); _far(a, false)
	gorev = Gorev.new(); gorev.o = self; add_child(gorev); _adim("kuruluyor: hayvanlar"); hayvan = Hayvanlar.new(); hayvan.o = self; hayvan.kapali = "hayvanlar" in atla; add_child(hayvan); servis = Servis.new(); servis.o = self; add_child(servis); yagmur = Yagmur.new(); yagmur.o = self; add_child(yagmur); garaj = Garaj.new(); garaj.o = self; add_child(garaj); market = Market.new(); market.o = self; add_child(market); icm = Icmekan.new(); icm.o = self; add_child(icm); _adim("kuruluyor: yeni insanlar"); sakin = Sakinler.new(); sakin.o = self; sakin.kapali = "yeni insanlar" in atla; add_child(sakin); _adim("kuruluyor: son ayarlar")
	kam.near = .12; kam.far = 6000; kam.fov = 60; add_child(kam); kam.current = true; _adim("kuruluyor: ekran ve menü"); hud = Hud.new(); hud.o = self; add_child(hud); _adim("kuruluyor: ses"); ses = Ses.new(); ses.o = self; add_child(ses); _adim("kuruluyor: kayıt yükleme"); _yukle(); _adim("kuruluyor: hava ve gök"); _hava(); _adim("kuruluyor: bitti")
	var a := OS.get_cmdline_user_args()
	if a.size() and a[0].begins_with("["): _cek(a[0])
## çarpışma kutusu ekler (16 m ızgara)
func iz_ekle(b: Dictionary) -> void:
	for i in range(floori(b.x / 16), floori((b.x + b.w) / 16) + 1):
		for j in range(floori(b.z / 16), floori((b.z + b.d) / 16) + 1):
			var k := Vector2i(i, j)
			if not iz.has(k): iz[k] = []
			iz[k].append(b)
func _tuslar() -> void:
	for e in {ileri = KEY_W, geri = KEY_S, sol = KEY_A, sag = KEY_D, gaz = KEY_SHIFT, fren = KEY_SPACE, bin = KEY_F, kamera = KEY_V, menu = KEY_ESCAPE, saat = KEY_T, harita = KEY_M, selam = KEY_1, konus = KEY_2, laf = KEY_3, vur = KEY_E, korna = KEY_H, elfreni = KEY_ALT, isbas = KEY_G, galeri = KEY_K}.keys():
		var k = {ileri = KEY_W, geri = KEY_S, sol = KEY_A, sag = KEY_D, gaz = KEY_SHIFT, fren = KEY_SPACE, bin = KEY_F, kamera = KEY_V, menu = KEY_ESCAPE, saat = KEY_T, harita = KEY_M, selam = KEY_1, konus = KEY_2, laf = KEY_3, vur = KEY_E, korna = KEY_H, elfreni = KEY_ALT, isbas = KEY_G, galeri = KEY_K}[e]; InputMap.add_action(e, .2); var q := InputEventKey.new(); q.physical_keycode = k; InputMap.action_add_event(e, q)
	InputMap.add_action("zipla"); var zq := InputEventKey.new(); zq.physical_keycode = KEY_SPACE; InputMap.action_add_event("zipla", zq)
	for e in [["ileri", 1, -1], ["geri", 1, 1], ["sol", 0, -1], ["sag", 0, 1], ["gaz", 5, 1], ["fren", 4, 1]]: var q := InputEventJoypadMotion.new(); q.axis = e[1]; q.axis_value = e[2]; InputMap.action_add_event(e[0], q)
	for e in [["bin", 0], ["kamera", 5], ["menu", 6], ["zipla", 1], ["vur", 2], ["selam", 11], ["laf", 14], ["konus", 13], ["korna", 7]]: var q := InputEventJoypadButton.new(); q.button_index = e[1]; InputMap.action_add_event(e[0], q)
func _isik() -> void:
	gok = PanoramaSkyMaterial.new(); gok.panorama = load("res://gok/gun.hdr"); var s := Sky.new(); s.sky_material = gok; s.radiance_size = Sky.RADIANCE_SIZE_256; var c := cevre; c.background_mode = Environment.BG_SKY; c.sky = s; c.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; c.ambient_light_energy = 1.45; c.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	c.tonemap_mode = Environment.TONE_MAPPER_AGX; c.ssao_enabled = true; c.ssao_radius = 1.6; c.ssao_intensity = 2.; c.ssil_enabled = not OS.has_feature("mobile"); c.ssr_enabled = true; c.ssr_max_steps = 40; c.glow_enabled = true; c.glow_intensity = .45; c.glow_bloom = .03; c.glow_hdr_threshold = 1.3; c.glow_hdr_luminance_cap = 3.; c.fog_enabled = true; c.fog_aerial_perspective = .85; c.fog_sky_affect = 0; c.adjustment_enabled = true; c.adjustment_saturation = 1.18; c.adjustment_contrast = 1.08
	var w := WorldEnvironment.new(); w.environment = c; add_child(w); gunes.shadow_enabled = true; gunes.directional_shadow_max_distance = 240; gunes.directional_shadow_split_1 = .06; gunes.directional_shadow_split_2 = .18; gunes.directional_shadow_split_3 = .45; gunes.directional_shadow_blend_splits = true; gunes.light_angular_distance = .5; gunes.shadow_bias = .04; gunes.shadow_normal_bias = 1.2; add_child(gunes)
var _g := ""
func _hava() -> void:
	var f := saat; var g := "gece" if f < 5 or f > 20.3 else ("aksam" if f < 7 or f > 18.2 else "gun"); var gy := g if yagmur == null or yagmur.siddet < .35 or g == "gece" else "kapali"; if gy != _g: _g = gy; gok.panorama = load("res://gok/%s.hdr" % gy)
	var e := sin(clampf((f - 5.6) / 13.6, 0, 1) * PI); var el := maxf(e * 56, 12); var az := deg_to_rad(110 - (f - 5.6) / 13.6 * 200.); gunes.rotation = Vector3(-deg_to_rad(el), az, 0); var gc: bool = g == "gece"; gunes.light_color = Color(.55, .66, 1.) if gc else Color(1, lerpf(.62, .96, clampf(e * 2, 0, 1)), lerpf(.36, .88, clampf(e * 2, 0, 1))); gunes.light_energy = .12 if gc else lerpf(.5, 2.9, clampf(e * 1.6, 0, 1))
	var gz := g == "gun"; cevre.adjustment_contrast = 1.06 if gz else 1.08; cevre.adjustment_saturation = 1.15 if gz else 1.18; cevre.ambient_light_color = Color(.92, .93, .92); cevre.ambient_light_sky_contribution = .84 if gz else 1.; cevre.ambient_light_energy = 1.42 if gz else 1.45 # gündüz gölgesi lacivert değil, sıcak gri
	RenderingServer.global_shader_parameter_set("ufuk", {gun = Color(.47, .515, .58), aksam = Color(.60, .50, .56), gece = Color(.10, .12, .17)}[g] if gy != "kapali" else Color(.52, .55, .58))
	cevre.sky_rotation = Vector3(0, az - 0.6, 0); cevre.tonemap_exposure = {gun = 1.18, aksam = .58, gece = 1.35}[g]; cevre.fog_density = {gun = .00045, aksam = .0006, gece = .0009}[g] + (yagmur.siddet * .0022 if yagmur else 0.); if yagmur: gunes.light_energy *= 1. - .72 * yagmur.siddet; RenderingServer.global_shader_parameter_set("gece", {gun = 0., aksam = .7, gece = 1.}[g])
func zemin(x: float, z: float) -> float:
	if icm and icm.ic != "": return .145
	return .38 if yer.y > -.6 and Dogal.iskele(x, z) else Dogal.yer(x, z)
func it(p: Vector3, r: float) -> Vector3:
	for i in range(floori((p.x - r) / 16), floori((p.x + r) / 16) + 1): for j in range(floori((p.z - r) / 16), floori((p.z + r) / 16) + 1):
		for b in iz.get(Vector2i(i, j), []):
			if p.y > b.h + 1: continue
			var n := Vector2(clampf(p.x, b.x, b.x + b.w), clampf(p.z, b.z, b.z + b.d)); var e := Vector2(p.x, p.z) - n; var m := e.length()
			if m >= r: continue
			if m > .001: p.x = n.x + e.x / m * r; p.z = n.y + e.y / m * r
			else:
				var s := [p.x - b.x, b.x + b.w - p.x, p.z - b.z, b.z + b.d - p.z]; var k := s.find(s.min())
				if k == 0: p.x = b.x - r
				elif k == 1: p.x = b.x + b.w + r
				elif k == 2: p.z = b.z - r
				else: p.z = b.z + b.d + r
	return p
func _yaya_koy(e: Dictionary, ilk := false) -> void:
	for q in 12:
		e.ci = clampi(int(yer.x / C) + randi_range(-2, 2), 0, 14); e.cj = clampi(int(yer.z / C) + randi_range(-2, 2), 0, 14); e.u = randf() * 176; e.yn = [1, -1].pick_random(); _yaya_yer(e); if ilk or Vector2(e.x - yer.x, e.z - yer.z).length() > 45: break
	e.ol = 0.; e.poz = 0.; e.korku = 0.; e.sx = 0.; e.sz = 0.; e.y = .145; e.erase("fx")
func _yaya_yer(e: Dictionary) -> void:
	const L := 43.9; var u := fposmod(e.u, L * 4); var k := int(u / L); var t := fmod(u, L); var o := Vector2(e.ci * C + 10.05, e.cj * C + 10.05); var p: Vector2 = [Vector2(t, 0), Vector2(L, t), Vector2(L - t, L), Vector2(0, L - t)][k] + o; e.x = p.x; e.z = p.y; e.a_ = [PI / 2, 0., -PI / 2, PI][k] + (0. if e.yn > 0 else PI)
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: dondur(e.relative * .0025)
	if e is InputEventMouseButton and e.pressed and basla and not OS.has_feature("mobile"): Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
var kam_hiz := 1.; var gun_hiz := 1.
func dondur(v: Vector2) -> void: v *= kam_hiz; yaw -= v.x; pitch = clampf(pitch + v.y, -.5, 1.1); serbest = 1.4
func _process(dt: float) -> void:
	dt = minf(dt, .05); ks += dt; Ucak.zaman += dt; RenderingServer.global_shader_parameter_set("zaman", Ucak.zaman)
	for u in U:
		if u is Tekne and u != ucak and u.position.distance_to(yer) < 400: u.v = move_toward(u.v, 0, dt * 2); u.duzelt(dt)
	if basla: _oyna(dt)
	if icm.ic == "": _yayalar(dt); hayvan.ilerle(dt); trafik.ilerle(dt); sakin.ilerle(dt) # içerideyken şehir bekler
	yagmur.ilerle(dt); icm.ilerle(dt); _kamera(dt); saat = fmod(saat + dt / 120. * gun_hiz * (60. if Input.is_action_pressed("saat") else 1.), 24.); if Engine.get_process_frames() % 20 == 0: _hava()
func _oyna(dt: float) -> void:
	var dk: Dugme = hud.dok; var g := Vector2(Input.get_axis("sol", "sag"), Input.get_axis("geri", "ileri")); var gz := Input.get_action_strength("gaz"); var fr := Input.get_action_strength("fren")
	if olum > 0:
		olum -= dt; ben.position = yer; ben.adim(dt, 0)
		if olum <= 0: _diril()
		return
	if Input.is_action_just_pressed("bin") or dk.al("bin"): _bin()
	if Input.is_action_just_pressed("kamera") or dk.al("kamera"): kamera = (kamera + 1) % 3; hud.yaz(["Arkadan kamera", "Uzak kamera", "Kaput kamerası"][kamera])
	if ucak:
		_uc(dt, (g + (dk.cubuk() if not ucak is Tekne else Vector2(dk.yon(), 0))).limit_length(1), maxf(gz, dk.gazv), maxf(fr, dk.frenv))
		ben.visible = ucak is Tekne and Tekne.BINEK.has(ucak.tip)
		if ben.visible: ben.global_transform = ucak.global_transform * Transform3D(Basis(), Tekne.BINEK[ucak.tip]); ben.kok.rotation = Vector3.ZERO; ben.oyna("motor", false, 1., .15); ben.adim(dt, 0)
	elif arac: _sur(dt, clampf(g.x + dk.yon(), -1, 1), maxf(maxf(gz, g.y), dk.gazv if dk.vites > 0 else 0.), maxf(fr, dk.frenv), maxf(-g.y, dk.gazv if dk.vites < 0 else 0.), Input.is_action_pressed("elfreni") or dk.bas("elfreni"))
	else: _yuru(dt, (g + dk.cubuk()).limit_length(1), gz > .3 or dk.bas("kos"), Input.is_action_just_pressed("zipla") or dk.al("zipla"))
	_kopuk(dt); tepki.ilerle(dt); gorev.ilerle(dt); servis.ilerle(dt); garaj.ilerle(dt); market.ilerle(dt); jest_t -= dt
	if Input.is_action_just_pressed("isbas") or dk.al("isbas"): gorev.basla()
	if dk.al("birak"): gorev.seri = 0; gorev.bitir("İş bırakıldı")
	if dk.al("kalsin") or (gorev.secim and Input.is_action_just_pressed("selam")): gorev.sec(1)
	if dk.al("teslim") or (gorev.secim and Input.is_action_just_pressed("konus")): gorev.sec(2)
	if jest_t <= 0 and jest_t + dt > 0: ben.jest_dur()
	if aranma > 0:
		suc += dt
		if suc > 24: suc = 0; aranma -= 1; hud.yaz("Baskı azalıyor" if aranma else "Temizsin"); trafik.polis(aranma)
	if can <= 0: _ol()
	else: can = minf(100, can + dt * .5)
	if Engine.get_process_frames() % 900 == 0: _kaydet()
func _ol() -> void:
	if arac: _in()
	if ucak: # teknede ya da uçakta bayılınca araçtan ayrılır
		if ucak is Tekne: ucak.v = 0.
		ucak = null
	olum = 4.2; ben.visible = true; ben.oyna("dus_geri", false, 1.3, .12); hud.yaz("Bayıldın, hastaneye götürülüyorsun")
func _diril() -> void:
	can = 100; aranma = 0; trafik.polis(0); para = maxi(0, para - 150); ben.birak(.01)
	for u in plan.kurum:
		if u.ku == "hastane": yer = it(Vector3(u.x, .145, u.z), 1.2); break
	hud.yaz("Hastaneden çıktın. Tedavi ₺150")
func darbe(n: float) -> void:
	if olum > 0: return # baygınken darbe sayılmaz
	can -= n; hud.sars = .5; ben.jest("darbe"); jest_t = .4; ses.cal("carp", -14, 1.5)
func _yumruk() -> void: ben.oyna(["yumruk", "yumruk2"].pick_random(), true, 1.35, .1)
func sucla(n: int, t: String) -> void: aranma = mini(5, aranma + n); suc = 0; trafik.polis(aranma); hud.yaz(t)
func yakin_arac() -> bool:
	for a in trafik.A + trafik.park:
		if a.visible and a.position.distance_to(yer) < a.boy / 2 + 1.9: return true
	for u in U:
		if _uzakta(u) < (5. if u is Tekne else 3.): return true
	return false
func _kopuk(dt: float) -> void: ## yüzücünün çevresinde dalgayla oynayan köpük halkası
	if halka == null:
		halka = MeshInstance3D.new(); var g := PlaneMesh.new(); g.size = Vector2(3.4, 3.4); g.subdivide_depth = 5; g.subdivide_width = 5; halka.mesh = g; var m := ShaderMaterial.new(); m.shader = load("res://golge/kopuk.gdshader"); halka.material_override = m; halka.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(halka)
	halka.visible = suda and not ucak and not arac
	if halka.visible: halka.position = Vector3(yer.x, -1.1, yer.z); halka.rotation.y = bak; kop_v = lerpf(kop_v, clampf(hiz / 1.2, 0, 1), minf(1, dt * 3)); halka.material_override.set_shader_parameter("v", kop_v)
func _uzakta(u: Ucak) -> float: ## gövdeye yatay uzaklık
	if not u is Tekne: return u.position.distance_to(yer) - u.boy * .5
	var l: Vector3 = Vector3(yer.x - u.position.x, 0, yer.z - u.position.z).rotated(Vector3.UP, -u.yon); return Vector2(maxf(0, absf(l.x) - u.en / 2), maxf(0, absf(l.z) - u.boy / 2)).length()
func _yuru(dt: float, g: Vector2, kos: bool, zipla: bool) -> void:
	var once := suda; var tb := zemin(yer.x, yer.z); suda = yer.x > 967 and tb < (-2.2 if suda else -2.35); var m := g.length(); var h := 0.; atla_t -= dt
	if suda and not once: # suya giriş: yüksekten yüzüstü, koşarak dalış, yürüyerek atlama
		var ga := "yuzustu" if yer.y > .5 else ("dalis" if hiz > 3.5 else "suya_atla"); ben.oyna(ga, true, 1.6, .08); atla_t = Kisi.sure(ben.cins, ga) / 1.6 * .8
	if m > .06: h = (1.5 if kos else .95) * (1. if m > .5 else .7) * 1.15 if suda else (7. if kos else (lerpf(.7, 1.6, m / .6) if m < .6 else lerpf(1.6, 4.3, (m - .6) / .4)))
	if ben._tek and ben.klip in ["yumruk", "yumruk2"]: h *= .25
	if ben.klip in ["arabadan_in", "motordan_in", "sudan_cik", "teslim_ol"] and m > .3: ben.birak(.25) # yürümeye başlayınca iniş hareketi kesilir
	if aranma > 0 and not suda and m < .1: # aranırken polis yanındayken durursan teslim olursun
		var pl := trafik.A.any(func(c): return c.visible and c.ai.get("polis", false) and c.position.distance_to(yer) < 6.)
		teslim_t = teslim_t + dt if pl else 0.
		if teslim_t > 1.5: teslim_t = 0.; var ce := mini(para, 120 * aranma); para -= ce; aranma = 0; trafik.polis(0); ben.oyna("teslim_ol", true, 1.2, .2); hud.yaz("Teslim oldun, ceza ₺%d" % ce); _kaydet()
	else: teslim_t = 0.
	if suda and zipla and Dogal.iskele(yer.x, yer.z, 1.6): yer = Vector3(clampf(yer.x, 976, 1022), .38, [615., 655., 695., 735.].reduce(func(a, b): return a if absf(a - yer.z) < absf(b - yer.z) else b)); suda = false; ben.oyna("sudan_cik", true, 2.4, .08); hud.yaz("İskeleye çıktın"); return
	if suda and zipla and yer.x < 979.5 and Dogal.kum(yer.z) < .02 and yer.z > 550: yer = Vector3(975.6, .145, yer.z); suda = false; ben.oyna("sudan_cik", true, 2.4, .08); hud.yaz("Rıhtıma çıktın"); return
	hiz = move_toward(hiz, h, dt * (7. if h > hiz else 11.)) if not suda else lerpf(hiz, h, 1 - exp(-dt * 2.5)); var on := bak
	if m > .06: var y := yaw + atan2(-g.x, g.y); bak = lerp_angle(bak, y, 1 - exp(-dt * (4. if suda else lerpf(11, 6.5, clampf(hiz / 7, 0, 1)))))
	elif bak_t > 0: bak_t -= dt; bak = lerp_angle(bak, bak_hedef, 1 - exp(-dt * 12))
	var don := angle_difference(on, bak) / maxf(dt, .001); var p := yer + Vector3(sin(bak), 0, cos(bak)) * hiz * dt; p = it(p, .42)
	for a in trafik.A + trafik.park:
		if a.visible: p = _aractan(p, a, .4)
	if icm.ic == "": p.x = clampf(p.x, 2, 1160); p.z = clampf(p.z, -195 if p.x > 60 and p.x < 955 else 2, 958)
	var z := zemin(p.x, p.z)
	if suda:
		dusey = 0; _hava_k = false; p.y = lerpf(p.y, lerpf(-2.54, -1.55, clampf(hiz / .7, 0, 1)) + Tekne.dalga(p.x, p.z), 1 - exp(-dt * 9)); if atla_t <= 0: ben.oyna(("yuz_kulac" if kos else "yuz_kurbaga") if hiz > .35 else "su_dur", false, 1.25 if kos else .9, .4)
	else:
		z = maxf(z, -2.4); var yerde := p.y <= z + .03
		if zipla and yerde and not ben.klip in ["yumruk", "yumruk2", "tikla"]: dusey = 4.5; yerde = false; _hava_k = true; ben.oyna("kosuzipla" if hiz > 4. else "hava", hiz > 4., 1.15, .13); ses.cal("adim", -16, .8)
		if not yerde or dusey > 0:
			dusey -= 13 * dt; p.y += dusey * dt
			if p.y < z - .7 or (dusey < -5 and not _hava_k): _hava_k = true; ben.oyna("hava", false, 1., .2)
			if dusey < -9 and ben.klip != "dusus": ben.oyna("dusus", false, 1., .3) # uzun düşüş
			if p.y <= z:
				p.y = z
				if _hava_k:
					_hava_k = false; ses.cal("adim", -10, .7)
					if hiz < 1.5: ben.oyna("in", true, 2.1, .08)
					else: ben.birak(.18)
				dusey = 0
		else:
			p.y = lerpf(yer.y, z, minf(1, dt * 14)) if z > yer.y - .25 else yer.y; dusey = 0
			if ben.klip in ["yuz_kulac", "yuz_kurbaga", "su_dur", "dusus"] or (ben.klip == "hava" and not _hava_k): ben.birak(.35)
	yer = p; ben.visible = true; ben.position = p; ben.rotation.y = bak; ben.kok.rotation.z = lerpf(ben.kok.rotation.z, clampf(don * hiz * .011, -.2, .2) if not suda else 0., 1 - exp(-dt * 8)); ben.kok.rotation.x = lerpf(ben.kok.rotation.x, -.22 if ben.klip in ["yuz_kulac", "yuz_kurbaga"] else 0., 1 - exp(-dt * 5)); ben.kok.position = ben.kok.position.lerp(Vector3.ZERO, minf(1, dt * 10)); ben.adim(dt, hiz)
func _aractan(p: Vector3, a: Node3D, r: float) -> Vector3:
	var l: Vector3 = a.to_local(p); var en: float = a.en / 2 + r; var by: float = a.boy / 2 + r; if absf(l.x) > en or absf(l.z) > by or l.y > 1.6: return p
	if en - absf(l.x) < by - absf(l.z): l.x = signf(l.x) * en
	else: l.z = signf(l.z) * by
	var q: Vector3 = a.to_global(l); q.y = p.y
	if absf(a.v) > 4 and ks > carp_t: carp_t = ks + .9; darbe(minf(absf(a.v) * 1.8, 60.)); hud.yaz("Araç çarptı")
	return q
func _sur(dt: float, gx: float, i: float, b: float, geri: float, ef: bool) -> void:
	var a := arac; var on := a.v; var hs := clampf(a.hp / 100, .35, 1)
	if Servis.yakitsiz(a): i = 0.; geri = geri if a.v > .4 else 0. # yakıt bitince gaz ve geri vites çalışmaz, fren çalışır
	if i > .05: a.v += a.acc * hs * i * (1. - clampf(a.v / a.top, 0, 1)) * dt * (2.2 if a.v < 0 else 1.)
	if b > .05: a.v = move_toward(a.v, 0, 24 * b * dt)
	if geri > .05: a.v = move_toward(a.v, 0, 22 * geri * dt) if a.v > .4 else maxf(-9, a.v - 7 * geri * dt)
	if ef: a.v = move_toward(a.v, 0, 13 * dt)
	if i < .05 and b < .05 and geri < .05: a.v *= exp(-dt * .45)
	a.kir = lerpf(a.kir, -gx * lerpf(.55, .13, clampf(absf(a.v) / 32, 0, 1)) * (1.5 if ef else 1.), 1 - exp(-dt * 9)); var don := a.v / (a.boy * .60) * tan(a.kir); var tt := 9.5 * a.tutus * (1.35 if ef else 1.); don = clampf(don, -tt / maxf(absf(a.v), 1), tt / maxf(absf(a.v), 1)); a.rotation.y += don * dt
	if Input.is_action_just_pressed("korna") or hud.dok.al("korna"): ses.cal("korna" if a.tip != "bisiklet" else "tik", -9, 1.25 if a.iki else (.7 if a.kutle > 2 else 1.)); tepki.korna()
	a.yat = lerpf(a.yat, clampf(don * a.v * .0045, -.09, .09), dt * 6); a.egil = lerpf(a.egil, clampf((on - a.v) / dt * .0035, -.04, .04), dt * 6); a.fren = b > .1 or ef or (geri > .1 and a.v > .4)
	var f := Vector3(sin(a.rotation.y), 0, cos(a.rotation.y)); var p := a.position + f * a.v * dt; var it_ := Vector3.ZERO
	for k in [.38, -.38]: var q: Vector3 = p + f * a.boy * k; it_ += it(q, a.en * .52) - q
	if it_.length() > .004: _carp(absf(a.v)); a.v *= -.22 if absf(it_.normalized().dot(f)) > .6 else .92; p += it_
	for c in trafik.A + trafik.park: if c != a and c.visible and c.position.distance_to(p) < (a.boy + c.boy) / 2 + .2:
		var e: Vector3 = p - c.position; e.y = 0; var l: Vector3 = c.to_local(p); if absf(l.x) < (a.en + c.en) / 2 and absf(l.z) < (a.boy + c.boy) / 2 - .3: _carp(absf(a.v - c.v) * .7); p += e.normalized() * .12; c.v = lerpf(c.v, a.v, .4); a.v *= .55; c.hp -= absf(a.v) * 2
	for e in H: _yaya_carp(e, a, p)
	p.x = clampf(p.x, 2, 1015); p.z = clampf(p.z, -195 if p.x > 60 and p.x < 955 else 2, 958); if Dogal.kum(p.z) < .02: p.x = minf(p.x, 974)
	p.y = lerpf(a.position.y, maxf(zemin(p.x, p.z), -1.6), minf(1, dt * 9)); a.position = p; yer = p; a.gorsel(dt); servis.tuket(a, dt)
	ben.visible = a.iki or a.tip in Tasit.ACIK
	ben.kok.rotation.x = 0.
	if binis_t > 0: # binerken kapının yanında binme hareketi
		binis_t -= dt
		if absf(a.v) > 1.5: binis_t = 0.
		else: ben.visible = true; ben.global_transform = a.global_transform * Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(.55, 0, -.1) if a.iki else Vector3(a.en / 2 + .35, 0, a.boy * .12)); ben.kok.rotation.z = 0; ben.adim(dt, 0); return
	if servis._durum == "yakit" and not a.iki: # pompada: sürücü inip depoyu doldurur
		ben.visible = true; ben.global_transform = a.global_transform * Transform3D(Basis(Vector3.UP, PI / 2), Vector3(-(a.en / 2 + .55), 0, -a.boy * .25)); ben.kok.rotation.z = 0; ben.oyna("yakit_doldur", false, 1., .2); ben.adim(dt, 0); return
	if a.iki: ben.global_transform = a.govde.global_transform * Transform3D(Basis(), Tasit.OTUR[a.tip]); ben.kok.rotation.z = 0; ben.oyna("bisiklet" if a.tip == "bisiklet" and absf(a.v) > .6 else "motor", false, 1., .2); ben.adim(dt, 0)
	elif ben.visible: ben.global_transform = a.govde.global_transform * Transform3D(Basis(), Tasit.OTUR[a.tip]); ben.kok.rotation.z = 0; ben.oyna("direksiyon_sol" if a.kir > .12 else ("direksiyon_sag" if a.kir < -.12 else "sur"), false, 1., .25); ben.adim(dt, 0)
func _yaya_carp(e: Dictionary, a: Tasit, p: Vector3) -> void:
	if e.ol > 0 or e.mod == "yer": return
	var m := Vector2(e.x - p.x, e.z - p.z).length(); if m > a.boy / 2 + 2.5 or absf(a.v) < 3: return
	var l: Vector3 = a.to_local(Vector3(e.x, a.position.y, e.z))
	if absf(l.x) < a.en / 2 + .3 and absf(l.z) < a.boy / 2 + .3:
		e.ol = 14.; e.fx = sin(a.rotation.y) * a.v * .55; e.fz = cos(a.rotation.y) * a.v * .55; e.kl = "araba_carpmasi" if absf(a.v) > 9. else "carpisma"; e.poz = 3.; e.a = a.rotation.y + PI; a.v *= .75; ses.cal("carp", -9, .8); sucla(1, "Yayaya çarptın, aranıyorsun")
		if e.get("kisi"): e.kisi.oyna(e.kl, false, 1.3, .05)
	elif absf(a.v) > 7 and absf(l.x) < a.en / 2 + 1.6 and absf(l.z) < a.boy / 2 + 1: tepki.araba(e)
func _carp(s: float) -> void:
	if s < 5: return
	ses.cal("carp", -14 + minf(s * .4, 12), randf_range(.8, 1.1))
	arac.hp -= s * 1.3 / arac.kutle; can -= s * .45; hud.sars = minf(1, s / 25); if can < 1: can = 1
func _uc(dt: float, g: Vector2, gz: float, fr: float) -> void:
	var u := ucak; u.uc(dt, gz - fr, g.x, g.y, zemin(u.position.x, u.position.z) if u.position.x < 1015 or Dogal.kum(u.position.z) < .02 else maxf(zemin(u.position.x, u.position.z), -.9), func(p): return it(p, 2.).distance_to(p) > .01); yer = u.position
func _bin() -> void:
	if ucak:
		if not ucak.yerde: hud.yaz("Önce yere in"); return
		if ucak is Tekne:
			var p: Vector3 = ucak.position + Vector3(-cos(ucak.yon), 0, sin(ucak.yon)) * (ucak.en / 2 + 1.)
			if ucak.position.x < 992 + ucak.en / 2 and Dogal.kum(ucak.position.z) < .02: p = Vector3(974.8, .145, clampf(ucak.position.z, 560, 955))
			yer = p; yer.y = .145 if p.x < 976 else -1.8; ucak.v = 0; ucak = null; ben.birak(.2); return
		yer = ucak.position + Vector3(-cos(ucak.yon), 0, sin(ucak.yon)) * (ucak.boy * .3 + 2); ucak = null; return
	if arac:
		if absf(arac.v) > 4: hud.yaz("Önce yavaşla"); return
		_in(); return
	var en := 1e9; var n = null
	for a in trafik.A + trafik.park: if a.visible: var m: float = a.position.distance_to(yer); if m < a.boy / 2 + 1.9 and m < en: en = m; n = a
	for u in U:
		var m := _uzakta(u)
		if m < (5. if u is Tekne else 3.) and m < en: en = m; n = u
	if n: ses.cal("kapi", -8)
	if n is Tasit:
		arac = n; n.surucu = true; _far(n, true); bak = n.rotation.y; yaw = bak; hud.yaz(n.ad); binis_ad = "motora_bin" if n.iki else "arabaya_bin"; binis_t = .9; ben.oyna(binis_ad, true, Kisi.sure(ben.cins, binis_ad) / 1., .05)
		if n.ai.get("polis", false): aranma = maxi(aranma, 2); trafik.polis(2)
	elif n is Ucak:
		if n is Tekne: hud.yaz(n.ad)
		ucak = n; yaw = n.yon; hud.yaz(n.ad)
func _far(a: Node, b: bool) -> void:
	if a.has_node("Huzme"): a.get_node("Huzme").visible = b
func _in() -> void:
	_far(arac, false)
	yer = it(arac.position + Vector3(cos(arac.rotation.y), 0, -sin(arac.rotation.y)) * (arac.en / 2 + .8), .45); arac.surucu = false; arac.v = 0; arac.ai = {on = false, polis = false}; if arac in trafik.A: trafik.A.erase(arac); trafik.park.append(arac); var y := Tasit.yap(["sedan", "hatchback", "suv", "kompakt"].pick_random()); trafik.add_child(y); trafik.A.append(y); trafik.dog(y)
	var ik: bool = arac.iki; bak = arac.rotation.y + PI / 2; arac = null; binis_t = 0.; ben.visible = true; ben.position = yer; ben.rotation.y = bak; ben.oyna("motordan_in" if ik else "arabadan_in", true, 2.4, .05)
func _yayalar(dt: float) -> void:
	for e in H:
		if e.ol > 0:
			e.ol -= dt; e.v = 0.
			if e.has("fx"): var q := it(Vector3(e.x + e.fx * dt, 0, e.z + e.fz * dt), .4); e.x = q.x; e.z = q.z; var s := exp(-dt * 3.2); e.fx *= s; e.fz *= s
			if e.ol <= 0: _yaya_birak(e); _yaya_koy(e); Tepki.kur(e)
			continue
		var d := Vector2(e.x - yer.x, e.z - yer.z).length()
		if d > 150: _yaya_birak(e); _yaya_koy(e); Tepki.kur(e); continue
		if tepki.kisi(e, dt): _yaya_yer(e); e.x += e.sx; e.z += e.sz; e.y = maxf(zemin(e.x, e.z), -1.); continue
		if e.mod == "" and d < 70 and randf() < dt / 45.: tepki.bekle(e) # ara sıra durup telefona bakar, kollarını bağlar...
		e.korku = maxf(0, e.korku - dt); var h: float = 5. if e.mod == "kac" else (e.hz * (2.6 if e.korku > 0 else 1.)); e.v = move_toward(e.v, h, dt * 5); e.u += e.yn * e.v * dt; _yaya_yer(e)
		var sp := Vector2(e.sx, e.sz); sp = sp.move_toward(Vector2.ZERO, dt * 1.3); e.sx = sp.x; e.sz = sp.y; e.x += e.sx; e.z += e.sz; e.a = lerp_angle(e.a, e.a_, 1 - exp(-dt * 5)); e.dur = 0.; e.kare += ins.adim(e.k, e.v * dt * (1. if e.v < 2.4 else .65))
	# yakındakiler iskeletli, uzaktakiler hafif çizilir
	var kp := kam.position; var L := []; var bos := havuz.filter(func(q): return not q.visible); var kare := Engine.get_process_frames()
	for e in H:
		var m := Vector2(e.x - kp.x, e.z - kp.z).length()
		if e.get("kisi"):
			if m > 30: _yaya_birak(e)
		elif m < 25 and bos.size():
			for q in bos:
				if q.k == e.k: e.kisi = q; bos.erase(q); q.visible = true; q.renk(e.r); q.scale = Vector3.ONE * e.b; q.birak(.01); q.jest_dur(); q.position = Vector3(e.x, e.y, e.z); break
			if e.get("kisi") and (e.ol > 0 or e.mod == "yer"): e.kisi.oyna("dus_on", false, 4., .01)
			elif e.get("kisi") and e.mod == "bekle": e.kisi.oyna(e.kl, false, 1., .01)
		if e.get("kisi"):
			var q: Kisi = e.kisi; q.position = q.position.lerp(Vector3(e.x, e.y, e.z), minf(1, dt * 14)) if q.position.distance_to(Vector3(e.x, e.y, e.z)) < 2 else Vector3(e.x, e.y, e.z); q.rotation.y = e.a; q.bakis = clampf(angle_difference(e.a, atan2(yer.x - e.x, yer.z - e.z)), -1.1, 1.1) if (m < 9 and e.mod != "kac" and e.ol <= 0 and (e.mod != "" or e.k % 2 == 0)) and absf(angle_difference(e.a, atan2(yer.x - e.x, yer.z - e.z))) < 1.7 else 0.
			if e.mod == "kac" and e.ol <= 0 and not q.klip in ["panik_kosu", "depar2"]: q.oyna("depar2" if e.huy == "korkak" else "panik_kosu", false, 1.15, .25) # kaçan yaya panikle koşar
			elif e.mod != "kac" and q.klip in ["panik_kosu", "depar2"]: q.birak(.3)
			if m < 13: q.adim(dt, e.v)
			elif (kare + e.k) % 2 == 0: q.adim(dt * 2, e.v)
		else: L.append(e)
	ins.yaz(L, kp)
	_leke()
## ayak altı temas gölgesi: gölgede bile kişi yere basar
var _lk: MultiMesh
func _leke() -> void:
	if _lk == null:
		var p := PlaneMesh.new(); p.size = Vector2(1.05, .85); _lk = MultiMesh.new(); _lk.transform_format = MultiMesh.TRANSFORM_3D; _lk.mesh = p; _lk.instance_count = 40
		var q := ShaderMaterial.new(); q.shader = Shader.new(); q.shader.code = "shader_type spatial;render_mode unshaded,blend_mix,depth_draw_never,shadows_disabled,fog_disabled;void fragment(){float r=length(UV*2.-1.);ALBEDO=vec3(.01,.012,.016);ALPHA=pow(1.-min(r,1.),1.5)*.62;}"
		var d := MultiMeshInstance3D.new(); d.multimesh = _lk; d.material_override = q; d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; d.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(1700, 600, 1500)); add_child(d)
	var n := 0
	if ben.visible and not suda and arac == null and ucak == null and yer.y - zemin(yer.x, yer.z) < .6: var zy := zemin(yer.x, yer.z); _lk.set_instance_transform(0, Transform3D(Basis(), Vector3(yer.x, zy + .025, yer.z))); n = 1
	for e in H:
		if n >= 40: break
		if e.ol <= 0 and Vector2(e.x - yer.x, e.z - yer.z).length_squared() < 900.: _lk.set_instance_transform(n, Transform3D(Basis(), Vector3(e.x, e.y + .025, e.z))); n += 1
	_lk.visible_instance_count = n
func _yaya_birak(e: Dictionary) -> void:
	if e.get("kisi"): e.kisi.visible = false; e.kisi = null
func _kamera(dt: float) -> void:
	if not basla and not _cekim and giris == null: var a := ks * .03; kam.look_at_from_position(Vector3(1080 + sin(a) * 50, 34 + sin(a * 2) * 5, 300 + cos(a) * 160), Vector3(900, 8, 330)); return
	if _cekim: return
	serbest = maxf(0, serbest - dt); var h := 1.5; var m := 4.2; if arac: m = arac.boy * .75 + 4 + arac.v * .05; h = arac.yuk + .35
	elif not ucak: h = 1.5 if not suda else .95 - yer.y - 1.5; m = 3.9 + clampf(hiz / 7, 0, 1) * .9
	if ucak: m = ucak.boy * (.9 if not ucak is Tekne or ucak.boy < 25 else .75) + 7; h = 3.5 if not ucak is Tekne else clampf(ucak.boy * .22, 2.2, 14)
	if kamera == 1: m *= 1.7
	if kamera == 2 and not arac and not ucak: m = 2.1; h = 1.62
	if (arac or ucak) and serbest <= 0: yaw = lerp_angle(yaw, (arac.rotation.y + (PI if arac.v < -1.5 else 0.)) if arac else ucak.yon, 1 - exp(-dt * 3)); pitch = lerpf(pitch, .16 if arac else .2, dt * 2)
	var o := yer + Vector3.UP * h; var y := Vector3(sin(yaw) * cos(pitch), -sin(pitch), cos(yaw) * cos(pitch)); var k := m
	for q in range(1, 9): var p := o - y * m * q / 8.; if it(p, .35).distance_to(p) > .01 or p.y < zemin(p.x, p.z) + .2: k = m * (q - 1) / 8. + .15; break
	if kamera == 2 and (arac or ucak):
		var b: Node3D = arac if arac else ucak; var ki: Vector3 = b.to_global(Vector3(0, b.yuk * .82 if arac else 1.9, b.boy * (.16 if arac else .5) + (.3 if arac and arac.iki else 0.))); kam.position = ki; var ys := (yaw - (arac.rotation.y if arac else ucak.yon)) if serbest > 0 else 0.; kam.look_at(ki + b.global_basis.z.rotated(Vector3.UP, ys) * 6 + Vector3(randf() - .5, randf() - .5, 0) * hud.sars * .2); hud.sars = maxf(0, hud.sars - dt * 2); kam.fov = 66; return
	var hp_ := o - y * maxf(k, .6)
	if suda and not ucak: hp_.y = maxf(maxf(hp_.y, -.5 + Tekne.dalga(hp_.x, hp_.z)), zemin(hp_.x, hp_.z) + .3); o.y = maxf(o.y, -.9) # rıhtım duvarının dibinde yüzerken kamera duvarın içine girmesin
	if icm.ic != "": hp_ = Vector3(clampf(hp_.x, Icmekan.O.x - Icmekan.G + .3, Icmekan.O.x + Icmekan.G - .3), clampf(hp_.y, .6, Icmekan.Y - .25), clampf(hp_.z, Icmekan.O.z - Icmekan.D + .3, Icmekan.O.z + Icmekan.D - .3)) # kamera odanın içinde kalır
	kam.position = kam.position.lerp(hp_, 1 - exp(-dt * 16)) if kam.position.distance_to(hp_) < 25 else hp_; hud.sars = maxf(0, hud.sars - dt * 2); kam.look_at(o + y * 6 + Vector3(randf() - .5, randf() - .5, 0) * hud.sars * .25); kam.fov = lerpf(kam.fov, 60 + (clampf(absf(arac.v) / 45, 0, 1) * 14 if arac else 0.), dt * 3)
func _kaydet() -> void:
	var f := FileAccess.open("user://kayit.json", FileAccess.WRITE); if f: f.store_string(JSON.stringify({para = para, saat = saat, x = yer.x, z = yer.z, arac = garaj.kayit() if garaj else {}, canta = market.canta if market else {}}))
func _yukle() -> void:
	if not FileAccess.file_exists("user://kayit.json"): return
	var k = JSON.parse_string(FileAccess.get_file_as_string("user://kayit.json"))
	if not k is Dictionary: return
	para = int(k.para); saat = k.saat
	if k.get("arac") is Dictionary: garaj.yukle(k.arac)
	if k.get("canta") is Dictionary:
		for c in market.canta: market.canta[c] = int(k.canta.get(c, 0))
var _cekim := false
func _cek(l: String) -> void:
	for o in JSON.parse_string(l):
		if o.has("s"): saat = o.s; _hava()
		if o.has("yer"): yer = Vector3(o.yer[0], 0, o.yer[1])
		if o.has("kod"): var s := GDScript.new(); s.source_code = "extends RefCounted\nfunc f(o):\n\t" + o.kod; s.reload(); s.new().f(self)
		_cekim = o.has("p"); if _cekim: kam.look_at_from_position(Vector3(o.p[0], o.p[1], o.p[2]), Vector3(o.b[0], o.b[1], o.b[2]))
		for i in int(o.get("n", 14)): await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("/tmp/k_%s.jpg" % o.ad, .92)
		print(o.ad, " çizim ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " üçgen ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " yer ", yer)
	get_tree().quit()
