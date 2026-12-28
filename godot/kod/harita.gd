class_name Harita extends Control
## Büyük harita: sürükle, yakınlaştır, dokunup hedef koy. Kurumlar, binilebilir araçlar, mahalle ve cadde adları.
const LAC := Color("0e2a47"); const EMA := Color("f3efe4"); const SARI := Color("f2b632"); const KIR := Color("d23b34"); const DEN := Color("1f8a8c")
const KU := {hastane = ["H", "c9302c", "Hastane"], karakol = ["P", "1f4fa3", "Polis"], okul = ["O", "c77716", "Okul"], itfaiye = ["İ", "b3261e", "İtfaiye"], benzinlik = ["Y", "0a6f6c", "Benzinlik"], cami = ["C", "3d7a53", "Cami"], market = ["M", "8a3fa0", "Market"], banka = ["₺", "2c6e49", "Banka"], galeri = ["G", "30343b", "Oto galeri"], tamirci = ["T", "a86a12", "Tamirci"], belediye = ["B", "6a4a2c", "Belediye"], helikopter = ["H", "1f8a8c", "Heliport"]}
const MAH := {"MERKEZ": Vector2(480, 352), "ESKİ YALI": Vector2(128, 736), "KUZEY MAH.": Vector2(190, 160), "BAHÇELİEVLER": Vector2(230, 480), "KORDON": Vector2(864, 256), "TERSANE": Vector2(700, 700), "GÜNEY MAH.": Vector2(480, 864), "LİMAN": Vector2(900, 864), "HALK PLAJI": Vector2(1010, 300), "MARİNA": Vector2(1040, 700), "HAVAALANI": Vector2(505, -160)}
var o; var hud; var D: Texture2D; var mer := Vector2(480, 480); var olc := 1.; var bas_ := Vector2.ZERO; var sur := false; var P := {}; var suz := true
func _ready() -> void: D = load("res://doku/harita.webp"); set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP; visible = false
func ac() -> void: visible = true; size = get_viewport_rect().size; mer = Vector2(o.yer.x, o.yer.z); olc = maxf(size.y / 620., .9); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; queue_redraw()
func ek(d: Vector2) -> Vector2: return size / 2 + (d - mer) * olc
func dun(e: Vector2) -> Vector2: return mer + (e - size / 2) / olc
func _yak(k: float, p: Vector2) -> void: var a := dun(p); olc = clampf(olc * k, .5, 5.); mer += a - dun(p); _sinir()
func _sinir() -> void: mer = mer.clamp(Vector2(0, -160), Vector2(1100, 960)); queue_redraw()
func _kapat() -> Rect2: return Rect2(size.x - 84, 20, 64, 64)
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: _yak(1.15, e.position)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: _yak(1 / 1.15, e.position)
		elif e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed: bas_ = e.position; sur = true
			else:
				sur = false
				if e.position.distance_to(bas_) < 9: _dokun(e.position)
	elif e is InputEventMouseMotion and sur and P.size() < 2: mer -= e.relative / olc; _sinir()
func _input(e: InputEvent) -> void:
	if not visible: return
	if e is InputEventScreenTouch:
		if e.pressed: P[e.index] = e.position
		else: P.erase(e.index)
	if e is InputEventScreenDrag and P.has(e.index):
		if P.size() == 2: var k := P.keys(); var a: float = P[k[0]].distance_to(P[k[1]]); P[e.index] = e.position; var b: float = P[k[0]].distance_to(P[k[1]]); if a > 10: _yak(b / a, (P[k[0]] + P[k[1]]) / 2); bas_ = Vector2(-99, -99)
		P[e.index] = e.position
func _dokun(p: Vector2) -> void:
	if _kapat().has_point(p): visible = false; return
	var d := dun(p); if o.hedef != null and ek(o.hedef).distance_to(p) < 26: o.hedef = null
	else: o.hedef = d; hud.yaz("Hedef kondu")
	queue_redraw()
func _process(_d) -> void: if visible: queue_redraw()
func _y(p: Vector2, t: String, b: int, r: Color, ko := Color(1, 1, 1, .8), f: Font = null) -> void:
	f = hud.F7 if f == null else f; var w := f.get_string_size(t, 0, -1, b).x; draw_string_outline(f, p - Vector2(w / 2, -b * .35), t, 0, -1, b, 5, ko); draw_string(f, p - Vector2(w / 2, -b * .35), t, 0, -1, b, r)
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("7fb8cf")); draw_rect(Rect2(ek(Vector2(-3000, -3000)), Vector2(3967, 7000) * olc), Color("dfe3d3")); draw_texture_rect(D, Rect2(ek(Vector2(-60, -220)), Vector2(1260, 1240) * olc), false)
	for i in 16:
		if olc < 1.25 and i % 3: continue
		var x := ek(Vector2(i * 64, 0)).x; if x > 20 and x < size.x - 20: draw_set_transform(Vector2(x + 5, clampf(ek(Vector2(0, 32)).y, 330, size.y - 40)), -PI / 2); draw_string(hud.F5, Vector2.ZERO, o.plan.cadde[i], 0, -1, 15, Color("6b6a60")); draw_set_transform(Vector2.ZERO)
		var y := ek(Vector2(0, i * 64)).y; if y > 100 and y < size.y - 20: draw_string(hud.F5, Vector2(maxf(ek(Vector2(12, 0)).x, 300), y + 5), o.plan.sokak[i], 0, -1, 15, Color("6b6a60"))
	for m in MAH: _y(ek(MAH[m]), m, int(clampf(17 * olc, 17, 30)), Color(LAC, .8), Color(1, 1, 1, .55))
	for k in o.plan.kurum: _simge(ek(Vector2(k.x, k.z)), KU[k.ku], olc > 1.7)
	for u in o.U:
		if u == o.ucak: continue
		var p := ek(Vector2(u.position.x, u.position.z)); _simge(p, ["⚓" if u is Tekne else "✈", "1f8a8c", u.ad], olc > 1.3)
	for a in o.trafik.park:
		if a != o.arac and Gorev.ISLER.has(a.tip): _simge(ek(Vector2(a.position.x, a.position.z)), ["İş", "f2b632", Gorev.ISLER[a.tip]], olc > 1.3)
	for a in o.trafik.A: if a.ai.get("kovala", false): draw_circle(ek(Vector2(a.position.x, a.position.z)), 7, KIR)
	var b := ek(Vector2(o.yer.x, o.yer.z))
	if o.hedef != null: var h := ek(o.hedef); draw_dashed_line(b, h, Color(KIR, .8), 3, 10); draw_circle(h, 13, EMA); draw_circle(h, 9, KIR); _y(h + Vector2(0, -26), "%d m" % int(o.hedef.distance_to(Vector2(o.yer.x, o.yer.z))), 20, KIR)
	var yn: float = o.arac.rotation.y if o.arac else (o.ucak.yon if o.ucak else o.bak); var f := Vector2(sin(yn), cos(yn)); var g := Vector2(-f.y, f.x); draw_circle(b, 19, Color(EMA, .95)); draw_colored_polygon([b + f * 15, b - f * 10 + g * 10, b - f * 4, b - f * 10 - g * 10], LAC)
	var st := StyleBoxFlat.new(); st.bg_color = LAC; st.set_corner_radius_all(6); st.border_color = EMA; st.set_border_width_all(2); draw_style_box(st, Rect2(20, 20, 250, 64)); draw_string(hud.F7, Vector2(38, 63), "Yalıkent", 0, -1, 36, EMA); draw_style_box(st, _kapat()); draw_string(hud.F7, _kapat().position + Vector2(0, 45), "×", 1, 64, 40, EMA)
	var lh := 25.; var n := KU.size() + 1; var kt := Rect2(20, 96, 250, minf(n * lh + 24, size.y - 180)); draw_style_box(st, kt); var i := 0
	for k in KU: var p := kt.position + Vector2(24, 24 + i * lh); if p.y > kt.end.y - 8: break
	i = 0
	for k in KU:
		var p := kt.position + Vector2(26, 25 + i * lh); i += 1; if p.y > kt.end.y - 10: break
		draw_circle(p, 10, EMA); draw_circle(p, 8.6, Color(KU[k][1])); draw_string(hud.F7, p + Vector2(-10, 5), KU[k][0], 1, 20, 14, EMA); draw_string(hud.F5, p + Vector2(20, 6), KU[k][2], 0, -1, 19, EMA)
	var o1 := 100. * olc; var q := Vector2(size.x - 40 - o1, size.y - 34); draw_line(q, q + Vector2(o1, 0), LAC, 4); _y(q + Vector2(o1 / 2, -14), "100 m", 17, LAC); _y(Vector2(size.x - 52, 118), "K ▲", 20, LAC); _y(Vector2(size.x / 2, size.y - 26), "Dokun: hedef koy    Sürükle: gez    İki parmak: yakınlaş", 18, LAC)
func _simge(p: Vector2, k: Array, ad: bool) -> void:
	if p.x < -40 or p.y < -40 or p.x > size.x + 40 or p.y > size.y + 40: return
	draw_circle(p, 14, EMA); draw_circle(p, 12, Color(k[1])); draw_string(hud.F7, p + Vector2(-14, 7), k[0], 1, 28, 19, EMA); if ad: _y(p + Vector2(0, 24), k[2], 16, Color(k[1]))
