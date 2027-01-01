class_name Hud extends CanvasLayer
## Arayüz: emaye sokak levhası, gösterge, harita, dokunmatik düğmeler, ana menü ve ayarlar
const LAC := Color("0e2a47"); const EMA := Color("f3efe4"); const SARI := Color("f2b632"); const KIR := Color("d23b34"); const DEN := Color("1f8a8c")
var o; var dok := Dugme.new(); var sars := 0.; var kok := Control.new(); var ciz := Control.new(); var menu := Control.new(); var ileti := ""; var ilt := 0.; var F5: Font; var F7: Font; var dokun := false; var fps := true; var har := Harita.new(); var hm := Vector2(-999, -999)
func yaz(t: String) -> void: ileti = t; ilt = 3.5
func _ready() -> void:
	F5 = _yazi(500); F7 = _yazi(700); dokun = DisplayServer.is_touchscreen_available(); kok.set_anchors_preset(Control.PRESET_FULL_RECT); kok.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(kok); ciz.set_anchors_preset(Control.PRESET_FULL_RECT); ciz.mouse_filter = Control.MOUSE_FILTER_IGNORE; kok.add_child(ciz); ciz.draw.connect(_ciz); har.o = o; har.hud = self; dok.o = o; dok.hud = self; kok.add_child(dok); kok.add_child(har); _menu()
func _yazi(k: int) -> Font:
	var f: FontFile = load("res://yazi/barlow-condensed-latin-%d-normal.woff2" % k); f.fallbacks = [load("res://yazi/barlow-condensed-latin-ext-%d-normal.woff2" % k)]; return f
func _process(dt: float) -> void:
	ilt = maxf(0, ilt - dt); ciz.queue_redraw(); ciz.visible = o.basla and not menu.visible and not har.visible
	if o.basla and not menu.visible and Input.is_action_just_pressed("harita"):
		if har.visible: har.visible = false
		else: har.ac()
	if o.basla and (Input.is_action_just_pressed("menu") or dok.al("menu")):
		if har.visible: har.visible = false
		else: menu.visible = not menu.visible; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
func _input(e: InputEvent) -> void:
	if not o.basla or menu.visible or har.visible: return
	if (e is InputEventScreenTouch or e is InputEventMouseButton) and e.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and e.position.distance_to(hm) < 92: har.ac(); get_viewport().set_input_as_handled()
func _balon(p3: Vector3, t: String, sol: float) -> void:
	if t == "" or sol <= 0 or o.kam.is_position_behind(p3): return
	var m: float = o.kam.position.distance_to(p3); if m > 24: return
	var p: Vector2 = o.kam.unproject_position(p3); var b := int(clampf(30 - m * .7, 17, 26)); var g := F7.get_string_size(t, 0, -1, b); var r := Rect2(p - Vector2(g.x / 2 + 14, g.y + 26), Vector2(g.x + 28, g.y + 12)); var al := minf(1, sol * 3)
	var st := StyleBoxFlat.new(); st.bg_color = Color(EMA, .94 * al); st.set_corner_radius_all(9); ciz.draw_style_box(st, r); ciz.draw_colored_polygon([Vector2(p.x - 8, r.end.y - 1), Vector2(p.x + 8, r.end.y - 1), Vector2(p.x, r.end.y + 10)], Color(EMA, .94 * al)); ciz.draw_string(F7, r.position + Vector2(14, 6 + g.y * .78), t, 0, -1, b, Color(LAC, al))
func _t(p: Vector2, t: String, b: int, r: Color, f: Font = F7, hiza := HORIZONTAL_ALIGNMENT_LEFT, w := -1.) -> void: ciz.draw_string_outline(f, p, t, hiza, w, b, 5, Color(0, 0, 0, .45)); ciz.draw_string(f, p, t, hiza, w, b, r)
func _levha(p: Vector2, ust: String, alt: String) -> void:
	var w := maxf(F7.get_string_size(ust, 0, -1, 24).x, 90) + 30; var st := StyleBoxFlat.new(); st.bg_color = LAC; st.set_corner_radius_all(5); st.border_color = EMA; st.set_border_width_all(2); st.set_expand_margin_all(0); ciz.draw_style_box(st, Rect2(p, Vector2(w, 40))); ciz.draw_string(F7, p + Vector2(15, 29), ust, 0, -1, 24, EMA); _t(p + Vector2(4, 60), alt, 17, EMA, F5)
func _ciz() -> void:
	var s := ciz.size; var y: Vector3 = o.yer; var i := clampi(roundi(y.x / 64), 0, 15); var j := clampi(roundi(y.z / 64), 0, 15); var dx := absf(y.x - i * 64); var dz := absf(y.z - j * 64); var ad: String = o.plan.cadde[i] if dx < dz else o.plan.sokak[j]; if y.z < -10: ad = "Havaalanı"
	if y.x > 975: ad = "Halk Plajı" if y.z < 550 else "Marina"
	if o.icm.ic != "": ad = "Market"
	var R := 84.; var m := Vector2(s.x - R - 22, R + 22); hm = m; var wl := maxf(F7.get_string_size(ad, 0, -1, 24).x, 90) + 30; _levha(Vector2(m.x - R - 16 - wl, 24), ad, "%02d:%02d   ·   ₺%s" % [int(o.saat), int(fmod(o.saat, 1) * 60), str(o.para)])
	ciz.draw_circle(m + Vector2(0, 3), R + 6, Color(0, 0, 0, .3)); ciz.draw_circle(m, R + 5, EMA); var gor := 150. if not o.ucak else 330.; var k := R / gor; var P: PackedVector2Array = []; var UV: PackedVector2Array = []
	for q in 48: var a := q / 48. * TAU; var v := Vector2(cos(a), sin(a)); P.append(m + v * R); UV.append((Vector2(y.x + 60, y.z + 220) + v * gor) / Vector2(1260, 1240))
	ciz.draw_colored_polygon(P, Color.WHITE, UV, har.D)
	for u in o.plan.kurum: var q: Vector2 = Vector2(u.x - y.x, u.z - y.z) * k; if q.length() < R - 9: var K: Array = Harita.KU[u.ku]; ciz.draw_circle(m + q, 8.5, EMA); ciz.draw_circle(m + q, 7.2, Color(K[1])); ciz.draw_string(F7, m + q + Vector2(-10, 4), K[0], 1, 20, 12, EMA)
	for u in o.U: if u != o.ucak: var q: Vector2 = (Vector2(u.position.x - y.x, u.position.z - y.z) * k).limit_length(R - 7); ciz.draw_circle(m + q, 5.5, EMA); ciz.draw_circle(m + q, 4, DEN)
	for a in o.trafik.A: if a.ai.get("kovala", false): var q: Vector2 = (Vector2(a.position.x - y.x, a.position.z - y.z) * k).limit_length(R - 7); ciz.draw_circle(m + q, 6, KIR)
	if o.hedef != null: var q: Vector2 = ((o.hedef as Vector2) - Vector2(y.x, y.z)); if q.length() < 12: o.hedef = null; yaz("Hedefe vardın")
	if o.hedef != null: var q: Vector2 = ((o.hedef as Vector2) - Vector2(y.x, y.z)); ciz.draw_dashed_line(m, m + (q * k).limit_length(R - 8), Color(KIR, .8), 2.5, 6); ciz.draw_circle(m + (q * k).limit_length(R - 8), 7, EMA); ciz.draw_circle(m + (q * k).limit_length(R - 8), 5, KIR); _t(Vector2(m.x - 60, m.y + R + 28), "%d m" % int(q.length()), 19, EMA, F7, HORIZONTAL_ALIGNMENT_CENTER, 120)
	_t(m + Vector2(-6, -R + 16), "K", 15, LAC)
	var yn: float = o.arac.rotation.y if o.arac else (o.ucak.yon if o.ucak else o.bak); var f := Vector2(sin(yn), cos(yn)); var g := Vector2(-f.y, f.x); ciz.draw_colored_polygon([m + f * 11, m - f * 7 + g * 7, m - f * 3, m - f * 7 - g * 7], LAC)
	ciz.draw_arc(m, R + 2, PI / 2 - PI * o.can / 100, PI / 2 + PI * o.can / 100, 48, KIR if o.can < 35 else DEN, 5)
	if o.aranma: _t(Vector2(s.x / 2 - 100, 40), "ARANIYOR  " + "★".repeat(o.aranma), 26, KIR, F7, HORIZONTAL_ALIGNMENT_CENTER, 200)
	if o.arac or o.ucak:
		var v: float = absf(o.arac.v) if o.arac else o.ucak.h.length(); var p := Vector2(s.x - 40, s.y - 40) if not dokun else Vector2(s.x / 2 + 70, s.y - 26); _t(p - Vector2(200, 22), str(int(v * 3.6)), 64, EMA, F7, HORIZONTAL_ALIGNMENT_RIGHT, 140); _t(p - Vector2(54, 22), "km/s", 20, EMA, F5); _t(p - Vector2(300, -2), ("%s · yakıt %%%d" % [o.arac.ad, int(o.arac.yakit)] if o.arac.tip != "bisiklet" else o.arac.ad) if o.arac else (o.ucak.ad if o.ucak is Tekne else "%s · %d m · gaz %%%d" % [o.ucak.ad, int(o.ucak.position.y), int(o.ucak.gaz * 100)]), 20, EMA, F5, HORIZONTAL_ALIGNMENT_RIGHT, 300)
	var gv: Gorev = o.gorev
	if gv.ad != "":
		var st := StyleBoxFlat.new(); st.bg_color = Color(LAC, .82); st.set_corner_radius_all(8); st.border_width_left = 6; st.border_color = SARI; ciz.draw_style_box(st, Rect2(20, 92, 360, 92)); ciz.draw_string(F7, Vector2(40, 122), Gorev.ISLER[gv.ad], 0, -1, 24, SARI); ciz.draw_string(F5, Vector2(40, 148), gv.L[gv.i].y, 0, 330, 20, EMA)
		if gv.top > 0: ciz.draw_rect(Rect2(40, 162, 320, 7), Color(EMA, .2)); ciz.draw_rect(Rect2(40, 162, 320 * clampf(gv.sure / gv.top, 0, 1), 7), KIR if gv.sure < 20 else DEN); _t(Vector2(300, 122) if not dokun else Vector2(250, 122), "%d:%02d" % [int(gv.sure) / 60, int(gv.sure) % 60], 22, EMA)
	elif not dokun and gv.isi() != "": _t(Vector2(s.x / 2 - 300, s.y * .72), "G: işe başla (%s)" % Gorev.ISLER[gv.isi()], 24, SARI, F7, HORIZONTAL_ALIGNMENT_CENTER, 600)
	if gv.canta and not gv.secim: var q: Vector2 = (Vector2(gv.canta.position.x - y.x, gv.canta.position.z - y.z) * k).limit_length(R - 8); ciz.draw_circle(m + q, 9, EMA); ciz.draw_circle(m + q, 7.5, SARI); ciz.draw_string(F7, m + q + Vector2(-9, 5), "₺", 1, 18, 13, LAC)
	if ilt > 0: _t(Vector2(s.x / 2 - 300, s.y * .8), ileti, 26, Color(EMA, minf(1, ilt)), F7, HORIZONTAL_ALIGNMENT_CENTER, 600)
	if OS.has_feature("deneme"): _t(Vector2(s.x / 2 - 80, 18), "TEST SÜRÜMÜ", 16, SARI, F7, HORIZONTAL_ALIGNMENT_CENTER, 160)
	if fps: _t(Vector2(96, 30), "%d FPS" % Engine.get_frames_per_second(), 15, EMA, F5)
	for e in o.H:
		if e.st > 0 and e.ol <= 0: _balon(Vector3(e.x, e.y + (1.95 if e.mod != "yer" else .7), e.z), e.soz, e.st)
	_balon(o.yer + Vector3.UP * 1.95, o.tepki.ben_soz, o.tepki.ben_t)
	if not dokun and o.tepki.hedef: _t(Vector2(s.x / 2 - 300, s.y - 40), "1 Selam ver    2 Konuş    3 Laf at    E Vur", 22, EMA, F7, HORIZONTAL_ALIGNMENT_CENTER, 600)
func _menu() -> void:
	menu.set_anchors_preset(Control.PRESET_FULL_RECT); kok.add_child(menu); var z := TextureRect.new(); var g := GradientTexture2D.new(); g.gradient = Gradient.new(); g.gradient.colors = [Color(LAC, .92), Color(LAC, 0.)]; z.texture = g; z.set_anchors_preset(Control.PRESET_FULL_RECT); z.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; z.mouse_filter = Control.MOUSE_FILTER_IGNORE; z.anchor_right = .62; menu.add_child(z)
	var k := VBoxContainer.new(); k.position = Vector2(64, 48); k.add_theme_constant_override("separation", 6); menu.add_child(k); k.add_child(_l("YALIKENT", 84, EMA)); var ic := VBoxContainer.new(); ic.add_theme_constant_override("separation", 4)
	var ay := VBoxContainer.new(); ay.visible = false; ay.position = Vector2(400, 170); ay.add_theme_constant_override("separation", 14); menu.add_child(ay)
	k.add_child(_b("Devam et", func(): menu.visible = false)); k.add_child(_b("Harita", func(): menu.visible = false; har.ac())); k.add_child(_b("Ayarlar", func(): ay.visible = not ay.visible)); k.add_child(_b("Ana ekran", func(): o._kaydet(); menu.visible = false; o.giris.don() if o.giris else get_tree().quit())); ayp = ay; menu.visible = false
	_ayar_oku(); var sc := ScrollContainer.new(); sc.custom_minimum_size = Vector2(840, maxf(300, get_viewport().get_visible_rect().size.y - 200)); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; ay.add_child(sc); var iy := VBoxContainer.new(); iy.add_theme_constant_override("separation", 14); sc.add_child(iy)
	iy.add_child(_sec("Görüntü kalitesi", ["Düşük", "Orta", "Yüksek"], 1 if OS.has_feature("mobile") else 2, kalite, "kalite")); iy.add_child(_sec("Kenar yumuşatma", ["Kapalı", "Açık"], 1, func(i): get_viewport().msaa_3d = Viewport.MSAA_2X if i == 1 else Viewport.MSAA_DISABLED, "msaa")); iy.add_child(_sec("Kare hızı göstergesi", ["Kapalı", "Açık"], 1, func(i): fps = i == 1, "fps")); iy.add_child(_sec("Kare sınırı", ["30", "60", "Sınırsız"], 1, func(i): Engine.max_fps = [30, 60, 0][i], "sinir"))
	iy.add_child(_sec("Direksiyon", ["Simit", "Oklar"], 0, func(i): dok.oklu = i == 1, "direksiyon")); iy.add_child(_sec("Düğme boyu", ["Küçük", "Normal", "Büyük"], 1, func(i): dok.olcek = [.85, 1., 1.18][i], "dugme")); iy.add_child(_sec("Kamera hızı", ["Yavaş", "Normal", "Hızlı"], 1, func(i): o.kam_hiz = [.6, 1., 1.5][i], "kamera"))
	iy.add_child(_sec("Hava", ["Değişken", "Yağmurlu", "Hep açık"], 0, func(i): o.yagmur.ayar = ["oto", "acik", "kapali"][i], "hava")); iy.add_child(_sec("Gün süresi", ["24 dk", "48 dk", "96 dk"], 1, func(i): o.gun_hiz = [2., 1., .5][i], "gun"))
	iy.add_child(_sec("Ses", ["Kapalı", "Kısık", "Açık"], 2, func(i): AudioServer.set_bus_volume_db(0, [-80., -12., 0.][i]); AudioServer.set_bus_mute(0, i == 0), "ses"))
	if o.giris and o.giris.tani.metin() != "": # telefondaki kapanmayı bulmak için
		iy.add_child(_l(o.giris.tani.metin(), 22, EMA)); iy.add_child(_b("Kapatılan bölümleri geri aç", func(): o.giris.atlamayi_sifirla(); o.giris.iz("temiz")))
var ayp: Control; var pen: Control
func ayar_ac() -> void:
	if pen: ayp.reparent(menu, false); ayp.position = Vector2(400, 170); ayp.visible = false; pen.queue_free(); pen = null; return
	pen = ColorRect.new(); pen.color = Color(LAC, .96); pen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); o.giris.kok.add_child(pen); ayp.reparent(pen, false); ayp.position = Vector2(80, 130); ayp.visible = true; var l := _l("Ayarlar", 48, EMA); l.position = Vector2(80, 40); pen.add_child(l); var b := _b("Kapat", ayar_ac); b.position = Vector2(80, pen.get_viewport_rect().size.y - 90); pen.add_child(b)
func _l(t: String, b: int, r: Color) -> Label: var l := Label.new(); l.text = t; l.add_theme_font_override("font", F7); l.add_theme_font_size_override("font_size", b); l.add_theme_color_override("font_color", r); return l
func _b(t: String, f: Callable) -> Button:
	var b := Button.new(); b.text = t; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.custom_minimum_size = Vector2(280, 60); b.add_theme_font_override("font", F7); b.add_theme_font_size_override("font_size", 34); b.pressed.connect(f)
	for e in [["normal", Color(1, 1, 1, 0), EMA], ["hover", Color(EMA, .12), EMA], ["pressed", EMA, LAC], ["focus", Color(EMA, .08), EMA]]: var s := StyleBoxFlat.new(); s.bg_color = e[1]; s.content_margin_left = 14; s.set_corner_radius_all(5); b.add_theme_stylebox_override(e[0], s); b.add_theme_color_override("font_color" if e[0] == "normal" else "font_%s_color" % e[0], e[2])
	return b
## ayarlar kalıcıdır: user://ayar.json
var AYAR := {}
func _ayar_oku() -> void:
	if not FileAccess.file_exists("user://ayar.json"): return
	var a = JSON.parse_string(FileAccess.get_file_as_string("user://ayar.json"))
	if a is Dictionary: AYAR = a
func _ayar_yaz(k: String, i: int) -> void:
	AYAR[k] = i; var f := FileAccess.open("user://ayar.json", FileAccess.WRITE); if f: f.store_string(JSON.stringify(AYAR))
func _secildi(f: Callable, i: int, k: String) -> void:
	f.call(i)
	if k != "": _ayar_yaz(k, i)
func _sec(t: String, S: Array, ilk: int, f: Callable, k := "") -> Control:
	if k != "": ilk = clampi(int(AYAR.get(k, ilk)), 0, S.size() - 1)
	f.call(ilk)
	var v := VBoxContainer.new(); v.add_child(_l(t, 22, EMA)); var h := HBoxContainer.new(); v.add_child(h); var g := ButtonGroup.new()
	for i in S.size(): var b := _b(S[i], _secildi.bind(f, i, k)); b.toggle_mode = true; b.button_group = g; b.button_pressed = i == ilk; b.custom_minimum_size = Vector2(130, 52); b.alignment = HORIZONTAL_ALIGNMENT_CENTER; b.add_theme_font_size_override("font_size", 26); var s := StyleBoxFlat.new(); s.bg_color = Color(EMA, .14); s.set_corner_radius_all(5); b.add_theme_stylebox_override("normal", s); h.add_child(b)
	return v
func kalite(i: int) -> void:
	var c: Environment = o.cevre; var v := get_viewport(); v.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2 if i == 2 else Viewport.SCALING_3D_MODE_BILINEAR; v.scaling_3d_scale = [.55, .7, 1.][i]; v.use_taa = i == 1; c.ssr_enabled = i == 2; c.ssao_enabled = i > 0; c.ssil_enabled = i == 2 and not OS.has_feature("mobile"); o.gunes.directional_shadow_max_distance = [90, 160, 240][i]; RenderingServer.directional_shadow_atlas_set_size([1024, 2048, 4096][i], true)
