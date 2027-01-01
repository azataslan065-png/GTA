extends Control
## Açılış sırası: AZAT GAMES videosu → kapaklı giriş ekranı → oyun. Şehir video oynarken arkada yüklenir; video bitene kadar ekranda başka bir şey yok, yükleme yazısı ya da çubuğu gösterilmez (AZAT, 31.12).
const LAC := Color("0e2a47"); const EMA := Color("f3efe4"); const SARI := Color("f2b632")
var vid := VideoStreamPlayer.new(); var kap := TextureRect.new(); var kat := CanvasLayer.new(); var kok := Control.new(); var dug := VBoxContainer.new(); var cub := ProgressBar.new(); var yz := Label.new(); var ana; var asama := 0; var sure := 0.; var F: Font; var kay: Control
var atla: Array = [] ## önceki açılışlar bir bölüm kurulurken kapandıysa bu bölümler kurulmaz (user://atla.json)
var not_ := Label.new(); var tani := Tani.new()
var son_iz := ""; var onceki := "" ## önceki açılış kapandığında hangi adımdaydı (user://son_adim.txt); telefonda çökme olursa Ayarlar'da görünür
func _ready() -> void:
	tani.giris = self; add_child(tani); tani.oku(); atla = tani.atla; onceki = tani.onceki
	iz("açılış videosu"); set_anchors_and_offsets_preset(PRESET_FULL_RECT); ResourceLoader.load_threaded_request("res://veri/dunya.scn"); ResourceLoader.load_threaded_request("res://ana.tscn")
	F = load("res://yazi/barlow-condensed-latin-700-normal.woff2"); F.fallbacks = [load("res://yazi/barlow-condensed-latin-ext-700-normal.woff2")]
	kat.layer = 20; add_child(kat); kok.set_anchors_and_offsets_preset(PRESET_FULL_RECT); kat.add_child(kok)
	kap.texture = load("res://giris/kapak.webp"); kap.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; kap.stretch_mode = TextureRect.STRETCH_SCALE; kok.add_child(kap)
	var z := ColorRect.new(); z.name = "Mavi"; z.color = Color8(25, 112, 247); z.set_anchors_and_offsets_preset(PRESET_FULL_RECT); kok.add_child(z)
	vid.stream = load("res://giris/acilis.ogv"); vid.expand = true; z.add_child(vid); vid.finished.connect(_kapak); vid.play(); get_viewport().size_changed.connect(_boyut)
	cub.show_percentage = false; cub.max_value = 100; for e in [["background", Color(LAC, .75)], ["fill", SARI]]: var s := StyleBoxFlat.new(); s.bg_color = e[1]; s.set_corner_radius_all(4); cub.add_theme_stylebox_override(e[0], s)
	yz.add_theme_font_override("font", F); yz.add_theme_font_size_override("font_size", 26); yz.add_theme_color_override("font_color", EMA); yz.add_theme_color_override("font_outline_color", Color(0, 0, 0, .6)); yz.add_theme_constant_override("outline_size", 6); yz.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for c in [cub, yz, dug]: kok.add_child(c); c.visible = false
	dug.add_theme_constant_override("separation", 12); _dugme("Şehre çık", _basla, true); _dugme("Ayarlar", func(): ana.hud.ayar_ac()); _dugme("Kaynaklar", _kaynak); _dugme("Çıkış", func(): get_tree().quit()); _boyut()
	not_.visible = false; not_.add_theme_font_override("font", F); not_.add_theme_font_size_override("font_size", 21); not_.add_theme_color_override("font_color", EMA); not_.add_theme_color_override("font_outline_color", Color(0, 0, 0, .85)); not_.add_theme_constant_override("outline_size", 7); not_.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; not_.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM; kat.add_child(not_); _boyut() # geçici tanı yazısı, video bitince görünür
	if "--cek-giris" in OS.get_cmdline_user_args(): _cek()
func not_yenile() -> void: not_.text = tani.metin()
func atlamayi_sifirla() -> void: atla = []; tani.sifirla()
func iz(adim: String) -> void: tani.yaz(adim)
func _notification(n: int) -> void:
	if n == NOTIFICATION_APPLICATION_PAUSED or n == NOTIFICATION_WM_CLOSE_REQUEST: son_iz = tani.su if tani.su != "temiz" else son_iz; iz("temiz")
	elif n == NOTIFICATION_APPLICATION_RESUMED and son_iz != "": iz(son_iz)
func _boyut() -> void:
	var s := kok.get_viewport_rect().size; var v := 1920. / 840.; var w := minf(s.x, s.y * v); vid.size = Vector2(w, w / v); vid.position = (s - vid.size) / 2
	var o := maxf(s.x / 1920., s.y / 1080.); kap.size = Vector2(1920, 1080) * o; kap.position = Vector2((s.x - kap.size.x) / 2, minf(0, maxf(s.y - kap.size.y, -52 * o)))
	not_.position = Vector2(24, s.y - 290); not_.size = Vector2(minf(1100, s.x - 440), 270)
	var g := 330.; dug.size = Vector2(g, 0); dug.position = Vector2(s.x - g - 70, s.y - 330); cub.size = Vector2(420, 12); cub.position = Vector2(s.x - 490, s.y - 26); yz.size = Vector2(420, 36); yz.position = Vector2(s.x - 490, s.y - 64)
func _dugme(t: String, f: Callable, ana_ := false) -> void:
	var b := Button.new(); b.text = t; b.custom_minimum_size = Vector2(330, 88 if ana_ else 54); b.add_theme_font_override("font", F); b.add_theme_font_size_override("font_size", 44 if ana_ else 27); b.pressed.connect(f)
	for e in [["normal", SARI if ana_ else Color(LAC, .86), LAC if ana_ else EMA], ["hover", SARI.lightened(.2) if ana_ else LAC.lightened(.12), LAC if ana_ else EMA], ["pressed", EMA, LAC], ["focus", Color(0, 0, 0, 0), EMA]]:
		var s := StyleBoxFlat.new(); s.bg_color = e[1]; s.set_corner_radius_all(8); if e[0] != "focus": s.border_color = EMA; s.set_border_width_all(2)
		b.add_theme_stylebox_override(e[0], s); if e[0] != "focus": b.add_theme_color_override("font_color" if e[0] == "normal" else "font_%s_color" % e[0], e[2])
	dug.add_child(b)
func _kapak() -> void:
	if asama: return
	asama = 1; not_.visible = tani.gerek or tani.kayit != ""; not_yenile(); vid.stop(); var z: ColorRect = kok.get_node("Mavi"); var t := create_tween(); t.tween_property(z, "modulate:a", 0., .45); t.tween_callback(z.queue_free)
func _process(dt: float) -> void:
	sure += dt; if asama == 0 and sure > 12: _kapak()
	if asama != 1: return
	var d := ResourceLoader.load_threaded_get_status("res://veri/dunya.scn")
	if d == ResourceLoader.THREAD_LOAD_LOADED: asama = 2; iz("şehir kuruluyor"); _kur()
	elif d == ResourceLoader.THREAD_LOAD_FAILED and not yz.visible: yz.text = "Şehir yüklenemedi. Uygulamayı kapatıp yeniden aç."; yz.visible = true
func _kur() -> void:
	await get_tree().process_frame
	if tani.gerek: await tani.temel(); iz("şehir kuruluyor"); not_yenile() # önceki açılış kapandı: parça parça aç
	get_viewport().disable_3d = true; await get_tree().process_frame
	ana = (ResourceLoader.load_threaded_get("res://ana.tscn") as PackedScene).instantiate(); ana.giris = self; add_child(ana)
	if tani.gerek: tani.ayir(ana); get_viewport().msaa_3d = Viewport.MSAA_DISABLED; get_viewport().disable_3d = false; await tani.tak(); not_yenile()
	else:
		get_viewport().disable_3d = false
		for i in 5: iz("şehrin ilk çizimi %d/5" % (i + 1)); await get_tree().process_frame
	iz("giriş ekranı"); dug.visible = true; dug.modulate.a = 0; create_tween().tween_property(dug, "modulate:a", 1., .4); asama = 3; (dug.get_child(0) as Button).grab_focus()
	if tani.gerek: get_viewport().disable_3d = true
	else: _isit()
## Kapağın arkasında ısınma: çizim programları ilk kullanımda arkada derlenir ve o sırada oyun yarı hızda akar (13. APK: ilk açılışta 30-40 sn 30 FPS).
## Şehir, sahil, havaalanı ve gece kapak ekranındayken çizdirilir; akıcılık yerleşince ya da 45 saniyede biter. Düğmeler bu sırada da çalışır.
const YERLER := [[Vector3(904, 3, 420), Vector3(960, 1, 420), 10.5], [Vector3(960, 6, 640), Vector3(1000, 0, 700), 10.5], [Vector3(500, 4, -40), Vector3(520, 1, -75), 10.5], [Vector3(612, 5, 262), Vector3(560, 1, 240), 22.], [Vector3(930, 5, 430), Vector3(1000, 0, 480), 22.]]
var isiniyor := false
func _isit() -> void:
	isiniyor = true; var sa: float = ana.saat; var k := Camera3D.new(); k.near = .12; k.far = 6000.; k.fov = 60.; ana.add_child(k); k.current = true
	for e in YERLER:
		k.look_at_from_position(e[0], e[1]); ana.saat = e[2]; ana._hava()
		for i in 4:
			if asama == 3: await get_tree().process_frame
	ana.kam.current = true; k.queue_free(); ana.saat = sa; ana._hava(); var t := 0.; var iyi := 0.; var ort := .016
	while asama == 3 and t < 45. and iyi < 1.5:
		await get_tree().process_frame; var dt := get_process_delta_time(); t += dt; ort = lerpf(ort, dt, .08); iyi = iyi + dt if ort < .021 else 0.
		if t > 1.5 and not cub.visible and iyi < 1.: cub.visible = true; yz.visible = true; yz.text = "İlk açılış hazırlığı"
		cub.value = maxf(cub.value, 100. * (1. - exp(-t / 14.)))
	cub.visible = false; yz.visible = false; isiniyor = false
	if asama == 3: get_viewport().disable_3d = true
func _basla() -> void:
	if asama != 3: return
	asama = 4; not_.visible = false; cub.visible = false; yz.visible = false; iz("oyunun ilk kareleri"); get_tree().create_timer(4.).timeout.connect(func(): if asama == 4: iz("oyunda")); get_viewport().disable_3d = false; ana.basla = true; dug.visible = false; var t := create_tween(); t.tween_interval(.12); t.tween_property(kok, "modulate:a", 0., .5); t.tween_callback(func(): kok.visible = false)
func don() -> void: ana.basla = false; kok.visible = true; kok.modulate.a = 1; dug.visible = true; dug.modulate.a = 1; asama = 3; get_viewport().disable_3d = true
func _kaynak() -> void:
	if kay: kay.queue_free(); kay = null; return
	kay = ColorRect.new(); kay.color = Color(LAC, .97); kay.set_anchors_and_offsets_preset(PRESET_FULL_RECT); kok.add_child(kay); var s := ScrollContainer.new(); s.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 40); s.offset_top = 90; kay.add_child(s); var m := "Oyun motoru: Godot Engine 4.8 (MIT)\nYazı: Barlow Condensed, Jeremy Tribby (SIL OFL)\nGök, doku ve bitkiler: Poly Haven, ambientCG (CC0)\nSivil araç gövdeleri: Generic passenger car pack, Comrade1280 (CC BY 4.0)\n\nHazır modeller (Sketchfab), sadeleştirilip yeniden boyutlandırıldı:\n"
	for e in JSON.parse_string(FileAccess.get_file_as_string("res://veri/kaynaklar.json")): m += "%s: %s (%s)  %s\n" % [e[1], e[2], "CC BY 4.0" if e[3] == "by" else "CC0", e[4]]
	var l := Label.new(); l.text = m; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.size_flags_horizontal = SIZE_EXPAND_FILL; l.add_theme_font_override("font", F); l.add_theme_font_size_override("font_size", 21); l.add_theme_color_override("font_color", EMA); s.add_child(l)
	var b := Button.new(); b.text = "Kapat"; b.add_theme_font_override("font", F); b.add_theme_font_size_override("font_size", 28); b.position = Vector2(40, 24); b.custom_minimum_size = Vector2(140, 52); b.pressed.connect(_kaynak); kay.add_child(b)
func _cek() -> void:
	var k := func(ad): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("/tmp/k_%s.jpg" % ad, .92); print(ad, " çizim ", snappedf(sure, .1), " aşama ", asama)
	await get_tree().create_timer(4.).timeout; await k.call("g1"); while asama < 2: await get_tree().process_frame
	await k.call("g2"); while asama < 3: await get_tree().process_frame
	await get_tree().create_timer(1.).timeout; await k.call("g3"); _basla(); for i in 12: await RenderingServer.frame_post_draw
	await k.call("g4"); get_tree().quit()
