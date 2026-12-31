extends Control
## Açılış sırası: AZAT GAMES videosu → kapaklı giriş ekranı → oyun. Şehir video oynarken arkada yüklenir; video bitene kadar ekranda başka bir şey yok, yükleme yazısı ya da çubuğu gösterilmez (AZAT, 31.12).
const LAC := Color("0e2a47"); const EMA := Color("f3efe4"); const SARI := Color("f2b632")
var vid := VideoStreamPlayer.new(); var kap := TextureRect.new(); var kat := CanvasLayer.new(); var kok := Control.new(); var dug := VBoxContainer.new(); var cub := ProgressBar.new(); var yz := Label.new(); var ana; var asama := 0; var sure := 0.; var F: Font; var kay: Control
var atla: Array = [] ## önceki açılışlar bir bölüm kurulurken kapandıysa bu bölümler kurulmaz (user://atla.json)
var guvenli := false ## önceki açılış atlanamayan bir adımda kapandıysa: yeni bölümlerin hepsi kapalı, görüntü kalitesi düşük
var not_ := Label.new()
const ATLANIR := ["yeni binalar", "yeni araçlar", "yeni tekneler", "hayvanlar", "yeni insanlar"]
var onceki := "" ## önceki açılış kapandığında hangi adımdaydı (user://son_adim.txt); telefonda çökme olursa Ayarlar'da görünür
func _ready() -> void:
	if FileAccess.file_exists("user://son_adim.txt"): onceki = FileAccess.get_file_as_string("user://son_adim.txt").strip_edges()
	_atla_kur()
	iz("açılış videosu"); set_anchors_and_offsets_preset(PRESET_FULL_RECT); ResourceLoader.load_threaded_request("res://veri/dunya.scn", "", true); ResourceLoader.load_threaded_request("res://ana.tscn")
	F = load("res://yazi/barlow-condensed-latin-700-normal.woff2"); F.fallbacks = [load("res://yazi/barlow-condensed-latin-ext-700-normal.woff2")]
	kat.layer = 20; add_child(kat); kok.set_anchors_and_offsets_preset(PRESET_FULL_RECT); kat.add_child(kok)
	kap.texture = load("res://giris/kapak.webp"); kap.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; kap.stretch_mode = TextureRect.STRETCH_SCALE; kok.add_child(kap)
	var z := ColorRect.new(); z.name = "Mavi"; z.color = Color8(25, 112, 247); z.set_anchors_and_offsets_preset(PRESET_FULL_RECT); kok.add_child(z)
	vid.stream = load("res://giris/acilis.ogv"); vid.expand = true; z.add_child(vid); vid.finished.connect(_kapak); vid.play(); get_viewport().size_changed.connect(_boyut)
	cub.show_percentage = false; cub.max_value = 100; for e in [["background", Color(LAC, .75)], ["fill", SARI]]: var s := StyleBoxFlat.new(); s.bg_color = e[1]; s.set_corner_radius_all(4); cub.add_theme_stylebox_override(e[0], s)
	yz.add_theme_font_override("font", F); yz.add_theme_font_size_override("font_size", 26); yz.add_theme_color_override("font_color", EMA); yz.add_theme_color_override("font_outline_color", Color(0, 0, 0, .6)); yz.add_theme_constant_override("outline_size", 6); yz.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for c in [cub, yz, dug]: kok.add_child(c); c.visible = false
	dug.add_theme_constant_override("separation", 12); _dugme("Şehre çık", _basla, true); _dugme("Ayarlar", func(): ana.hud.ayar_ac()); _dugme("Kaynaklar", _kaynak); _dugme("Çıkış", func(): get_tree().quit()); _boyut()
	var nm := not_metni()
	if nm != "": # telefondaki kapanmayı bulmak için geçici tanı yazısı (yalnız önceki açılış kapandıysa)
		not_.text = nm; not_.add_theme_font_override("font", F); not_.add_theme_font_size_override("font_size", 22); not_.add_theme_color_override("font_color", EMA); not_.add_theme_color_override("font_outline_color", Color(0, 0, 0, .8)); not_.add_theme_constant_override("outline_size", 6); not_.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; kat.add_child(not_); _boyut()
	if "--cek-giris" in OS.get_cmdline_user_args(): _cek()
func _atla_kur() -> void:
	if FileAccess.file_exists("user://atla.json"):
		var a = JSON.parse_string(FileAccess.get_file_as_string("user://atla.json"))
		if a is Array: atla = a
	if onceki in ["", "temiz"]: return
	var b := onceki.trim_prefix("kuruluyor: ")
	if b in ATLANIR:
		if b not in atla: atla.append(b)
	else:
		guvenli = true
		for e in ATLANIR:
			if e not in atla: atla.append(e)
	var f := FileAccess.open("user://atla.json", FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(atla)); f.close()
func not_metni() -> String:
	if onceki in ["", "temiz"] and atla.is_empty(): return ""
	var m := ""
	if onceki not in ["", "temiz"]: m = "Önceki açılış %s kapandı. " % ("\"" + onceki.trim_prefix("kuruluyor: ") + "\" kurulurken" if onceki.begins_with("kuruluyor: ") else "\"" + onceki + "\" adımında")
	if atla.size(): m += "Bu açılışta kapalı: %s." % ", ".join(atla)
	if guvenli: m += " Görüntü kalitesi düşük."
	return m
func atlamayi_sifirla() -> void:
	atla = []; guvenli = false; DirAccess.remove_absolute("user://atla.json")
func iz(adim: String) -> void:
	var f := FileAccess.open("user://son_adim.txt", FileAccess.WRITE)
	if f: f.store_string(adim); f.close()
func _notification(n: int) -> void:
	if n == NOTIFICATION_APPLICATION_PAUSED or n == NOTIFICATION_WM_CLOSE_REQUEST: iz("temiz")
	elif n == NOTIFICATION_APPLICATION_RESUMED: iz("oyunda" if asama == 4 else "giriş ekranı")
func _boyut() -> void:
	var s := kok.get_viewport_rect().size; var v := 1920. / 840.; var w := minf(s.x, s.y * v); vid.size = Vector2(w, w / v); vid.position = (s - vid.size) / 2
	var o := maxf(s.x / 1920., s.y / 1080.); kap.size = Vector2(1920, 1080) * o; kap.position = Vector2((s.x - kap.size.x) / 2, minf(0, maxf(s.y - kap.size.y, -52 * o)))
	not_.position = Vector2(24, s.y - 96); not_.size = Vector2(minf(900, s.x - 420), 80)
	var g := 330.; dug.size = Vector2(g, 0); dug.position = Vector2(s.x - g - 70, s.y - 330); cub.size = Vector2(420, 12); cub.position = Vector2(s.x - 490, s.y - 60); yz.size = Vector2(420, 36); yz.position = Vector2(s.x - 490, s.y - 104)
func _dugme(t: String, f: Callable, ana_ := false) -> void:
	var b := Button.new(); b.text = t; b.custom_minimum_size = Vector2(330, 88 if ana_ else 54); b.add_theme_font_override("font", F); b.add_theme_font_size_override("font_size", 44 if ana_ else 27); b.pressed.connect(f)
	for e in [["normal", SARI if ana_ else Color(LAC, .86), LAC if ana_ else EMA], ["hover", SARI.lightened(.2) if ana_ else LAC.lightened(.12), LAC if ana_ else EMA], ["pressed", EMA, LAC], ["focus", Color(0, 0, 0, 0), EMA]]:
		var s := StyleBoxFlat.new(); s.bg_color = e[1]; s.set_corner_radius_all(8); if e[0] != "focus": s.border_color = EMA; s.set_border_width_all(2)
		b.add_theme_stylebox_override(e[0], s); if e[0] != "focus": b.add_theme_color_override("font_color" if e[0] == "normal" else "font_%s_color" % e[0], e[2])
	dug.add_child(b)
func _kapak() -> void:
	if asama: return
	asama = 1; vid.stop(); var z: ColorRect = kok.get_node("Mavi"); var t := create_tween(); t.tween_property(z, "modulate:a", 0., .45); t.tween_callback(z.queue_free)
func _process(dt: float) -> void:
	sure += dt; if asama == 0 and sure > 12: _kapak()
	if asama != 1: return
	var d := ResourceLoader.load_threaded_get_status("res://veri/dunya.scn")
	if d == ResourceLoader.THREAD_LOAD_LOADED: asama = 2; iz("şehir kuruluyor"); _kur()
	elif d == ResourceLoader.THREAD_LOAD_FAILED and not yz.visible: yz.text = "Şehir yüklenemedi. Uygulamayı kapatıp yeniden aç."; yz.visible = true
func _kur() -> void:
	await get_tree().process_frame
	ana = (ResourceLoader.load_threaded_get("res://ana.tscn") as PackedScene).instantiate(); ana.giris = self; add_child(ana)
	if guvenli: ana.hud.kalite(0); get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	for i in 5: iz("şehrin ilk çizimi %d/5" % (i + 1)); await get_tree().process_frame
	iz("giriş ekranı"); get_viewport().disable_3d = true; dug.visible = true; dug.modulate.a = 0; create_tween().tween_property(dug, "modulate:a", 1., .4); asama = 3; (dug.get_child(0) as Button).grab_focus()
func _basla() -> void:
	if asama != 3: return
	asama = 4; iz("oyunun ilk kareleri"); get_tree().create_timer(4.).timeout.connect(func(): if asama == 4: iz("oyunda")); get_viewport().disable_3d = false; ana.basla = true; dug.visible = false; var t := create_tween(); t.tween_interval(.12); t.tween_property(kok, "modulate:a", 0., .5); t.tween_callback(func(): kok.visible = false)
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
