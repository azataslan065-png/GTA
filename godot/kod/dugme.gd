class_name Dugme extends Control
## Dokunmatik kumanda. Değerler her karede ekrandaki parmaklardan hesaplanır: parmak kalkınca hiçbir düğme basılı kalamaz.
const LAC := Color("0e2a47"); const EMA := Color("f3efe4"); const SARI := Color("f2b632"); const KIR := Color("d23b34"); const DEN := Color("1f8a8c")
var o; var hud; var par := {}; var tek := {}; var vites := 1; var simit := 0.; var oklu := false; var gazv := 0.; var frenv := 0.; var olcek := 1.; var titre := true
func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
func _notification(n: int) -> void:
	if n == NOTIFICATION_APPLICATION_FOCUS_OUT or n == NOTIFICATION_APPLICATION_PAUSED: temizle()
func temizle() -> void: par.clear(); tek.clear(); gazv = 0.; frenv = 0.
func bas(k: String) -> bool:
	for q in par.values():
		if q.k == k: return true
	return false
func al(k: String) -> bool:
	if tek.has(k): tek.erase(k); return true
	return false
func cubuk() -> Vector2:
	for q in par.values():
		if q.k == "cubuk":
			var v: Vector2 = (q.p - q.a).limit_length(80. * olcek) / (80. * olcek); return Vector2(v.x, -v.y) if v.length() > .1 else Vector2.ZERO
	return Vector2.ZERO
func yon() -> float:
	if oklu: return (1. if bas("sag") else 0.) - (1. if bas("sol") else 0.)
	return simit
## ad: [merkez, yarıçap, yazı, tür]  tür: "" yuvarlak, "pedal" dikdörtgen, "simit" direksiyon
func duzen() -> Dictionary:
	var s := size; var u := olcek
	var k := func(x: float, y: float) -> Vector2: return s - Vector2(x, y) * u
	var d := {menu = [Vector2(50, 50), 30., "≡", ""]}
	if o.arac:
		var a: Tasit = o.arac; var ped := a.tip == "bisiklet"
		d.gaz = [k.call(92, 118), 72. * u, "Pedal" if ped else "GAZ", "pedal"]; d.fren = [k.call(246, 104), 62. * u, "FREN", "pedal"]; d.vites = [k.call(92, 262), 44. * u, "İLERİ" if vites > 0 else "GERİ", ""]
		d.elfreni = [k.call(196, 246), 32. * u, "El fr.", "ince"]; d.korna = [k.call(276, 246), 32. * u, "Zil" if ped else "Korna", "ince"]; d.bin = [k.call(356, 246), 32. * u, "İn", "ince"]; d.kamera = [Vector2(s.x - 52 * u, 268), 30. * u, "Kam.", "ince"]
		if oklu: d.sol = [Vector2(112 * u, s.y - 124 * u), 74. * u, "◀", ""]; d.sag = [Vector2(290 * u, s.y - 124 * u), 74. * u, "▶", ""]
		else: d.simit = [Vector2(186 * u, s.y - 178 * u), 136. * u, "", "simit"]
	elif o.ucak is Tekne:
		d.gaz = [k.call(92, 118), 72. * u, "GAZ", "pedal"]; d.fren = [k.call(246, 104), 62. * u, "GERİ", "pedal"]; d.kamera = [Vector2(s.x - 52 * u, 268), 30. * u, "Kam.", "ince"]; d.korna = [k.call(276, 246), 32. * u, "Düdük", "ince"]
		if o.ucak.yerde: d.bin = [k.call(196, 246), 32. * u, "İn", "ince"]
		if oklu: d.sol = [Vector2(112 * u, s.y - 124 * u), 74. * u, "◀", ""]; d.sag = [Vector2(290 * u, s.y - 124 * u), 74. * u, "▶", ""]
		else: d.simit = [Vector2(186 * u, s.y - 178 * u), 136. * u, "", "simit"]
	elif o.ucak:
		var h: bool = o.ucak.tur > 0; d.gaz = [k.call(104, 250), 64. * u, "Yüksel" if h else "Gaz +", ""]; d.fren = [k.call(104, 100), 64. * u, "Alçal" if h else "Gaz −", ""]; d.kamera = [k.call(262, 90), 40. * u, "Kamera", ""]
		if o.ucak.yerde: d.bin = [k.call(250, 210), 46. * u, "İn", ""]
	else:
		d.kos = [k.call(100, 104), 66. * u, "KOŞ" if not o.suda else "HIZLI", ""]; d.zipla = [k.call(256, 92), 56. * u, "Zıpla", ""]
		if o.yakin_arac(): d.bin = [k.call(104, 262), 54. * u, "Bin", ""]
		if o.tepki.hedef:
			var n := ["selam", "konus", "laf", "vur"]; var y := ["Selam", "Konuş", "Laf at", "Vur"]
			for i in 4: d[n[i]] = [Vector2(s.x / 2 + (i - 1.5) * 138 * u, s.y - 46 * u), 27. * u, y[i], "kisa"]
	if o.garaj.yakin() and not o.garaj.panel: d.galeri = [Vector2(20 + 27 * 3.6 * u, 182), 27. * u, "Galeri", "hap"]
	if o.market.yakin() and not o.market.panel: d.market = [Vector2(20 + 27 * 3.6 * u, 182), 27. * u, "Kasa" if o.icm.ic == "market" else "Markete gir", "hap"]
	if o.gorev.isi() != "": d.isbas = [Vector2(20 + 27 * 3.6 * u, 118), 27. * u, "İşe başla", "hap"]
	elif o.gorev.ad != "": d.birak = [Vector2(352, 122), 24., "×", ""]
	if o.gorev.secim: d.kalsin = [Vector2(s.x / 2 - 170 * u, s.y * .62), 44. * u, "Bende kalsın", "hap"]; d.teslim = [Vector2(s.x / 2 + 170 * u, s.y * .62), 44. * u, "Polise ver", "hap"]
	return d
func _icinde(p: Vector2, q: Array) -> bool:
	if q[3] == "pedal": return Rect2(q[0] - Vector2(q[1], q[1] * 1.15) - Vector2(10, 10), Vector2(q[1], q[1] * 1.15) * 2 + Vector2(20, 20)).has_point(p)
	if q[3] == "hap": return absf(p.x - q[0].x) < q[1] * 3.6 and absf(p.y - q[0].y) < q[1] + 10
	if q[3] == "kisa": return absf(p.x - q[0].x) < q[1] * 2.5 and absf(p.y - q[0].y) < q[1] + 12
	return p.distance_to(q[0]) < q[1] + (34. if q[3] == "simit" else 12.)
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and not e.pressed: par.erase(e.index); return # bırakma her durumda işlenir
	if not o.basla or hud.menu.visible or hud.har.visible: return
	if e is InputEventScreenTouch:
		var p: Vector2 = e.position
		if p.distance_to(hud.hm) < 92: return
		var d := duzen(); var en := 1e9; var sec := ""
		for k in d:
			if _icinde(p, d[k]) and p.distance_to(d[k][0]) / d[k][1] < en: en = p.distance_to(d[k][0]) / d[k][1]; sec = k
		if sec != "":
			par[e.index] = {k = sec, a = p, p = p, s0 = simit}; tek[sec] = 6
			if sec == "vites": vites = -vites
			if titre and sec != "simit": Input.vibrate_handheld(12)
		elif p.x < size.x * .42 and not o.arac and not o.ucak is Tekne: par[e.index] = {k = "cubuk", a = p, p = p}
		else: par[e.index] = {k = "bak", a = p, p = p}
	elif e is InputEventScreenDrag and par.has(e.index):
		var q: Dictionary = par[e.index]; q.p = e.position
		if q.k == "bak": o.dondur(e.relative * .005)
		elif q.k == "sol" or q.k == "sag":
			var d := duzen(); var y: String = "sag" if q.k == "sol" else "sol"
			if d.has(y) and _icinde(q.p, d[y]): q.k = y
		elif q.k == "simit":
			var m: Vector2 = duzen().get("simit", [q.a])[0]; var a0: Vector2 = q.p - e.relative - m; var a1: Vector2 = q.p - m
			if a0.length() > 18 and a1.length() > 18: simit = clampf(simit + angle_difference(a0.angle(), a1.angle()) / 1.7, -1, 1)
func _process(dt: float) -> void:
	if not o.basla or hud.menu.visible or hud.har.visible:
		if par.size(): temizle()
	gazv = move_toward(gazv, 1. if bas("gaz") else 0., dt * (4. if bas("gaz") else 8.)); frenv = move_toward(frenv, 1. if bas("fren") else 0., dt * 7)
	if not bas("simit"): simit = move_toward(simit, 0, dt * 4.5)
	if o.arac == null: vites = 1
	for k in tek.keys(): # alınmayan basış 6 kare sonra düşer
		tek[k] -= 1
		if tek[k] <= 0: tek.erase(k)
	visible = hud.dokun and hud.ciz.visible; queue_redraw()
func _yz(p: Vector2, t: String, b: int, r: Color) -> void: draw_string(hud.F7, p + Vector2(-80, b * .35), t, HORIZONTAL_ALIGNMENT_CENTER, 160, b, r)
func _draw() -> void:
	var d := duzen()
	for k in d:
		var q: Array = d[k]; var m: Vector2 = q[0]; var r: float = q[1]; var b := bas(k)
		if q[3] == "simit": _simit(m, r); continue
		var zem := Color(EMA, .92) if b else Color(LAC, .6); var yaz := LAC if b else EMA
		if q[3] == "pedal":
			var st := StyleBoxFlat.new(); st.bg_color = zem; st.set_corner_radius_all(int(r * .26)); st.border_color = DEN if k == "gaz" else KIR; st.set_border_width_all(4); var bo := Vector2(r, r * 1.15) * (.95 if b else 1.); draw_style_box(st, Rect2(m - bo, bo * 2))
			for i in 4: draw_line(m + Vector2(-r * .55, r * (.15 + i * .22)), m + Vector2(r * .55, r * (.15 + i * .22)), Color(yaz, .35), 5)
			_yz(m - Vector2(0, r * .35), q[2], int(r * .42), yaz)
		elif q[3] == "kisa":
			var st := StyleBoxFlat.new(); st.bg_color = zem; st.set_corner_radius_all(int(r)); st.border_color = KIR if k == "vur" else Color(EMA, .7); st.set_border_width_all(2); draw_style_box(st, Rect2(m - Vector2(r * 2.35, r), Vector2(r * 4.7, r * 2))); _yz(m, q[2], int(r * .95), yaz)
		elif q[3] == "ince": draw_circle(m, r, Color(zem, zem.a * (.75 if not b else 1.))); draw_arc(m, r, 0, TAU, 40, Color(EMA, .45), 2, true); _yz(m, q[2], int(clampf(r * .62, 17, 30)), yaz)
		elif q[3] == "hap":
			var st := StyleBoxFlat.new(); st.bg_color = SARI if not b else EMA; st.set_corner_radius_all(int(r)); st.border_color = EMA; st.set_border_width_all(3); draw_style_box(st, Rect2(m - Vector2(r * 3.6, r), Vector2(r * 7.2, r * 2))); draw_string(hud.F7, m + Vector2(-r * 3.6, r * .32), q[2], HORIZONTAL_ALIGNMENT_CENTER, r * 7.2, int(r * .86), LAC)
		else:
			draw_circle(m, r, zem); draw_arc(m, r, 0, TAU, 48, SARI if k == "vites" and vites < 0 else Color(EMA, .8), 3, true); _yz(m, q[2], int(clampf(r * (.66 if q[2].length() < 6 else .5), 21, 58)), yaz)
			if k == "vites": _yz(m - Vector2(0, r * .55), "▲" if vites > 0 else "", 15, yaz); _yz(m + Vector2(0, r * .55), "▼" if vites < 0 else "", 15, yaz)
	if not o.arac and not o.ucak is Tekne:
		var v := false
		for q in par.values():
			if q.k == "cubuk": v = true; draw_circle(q.a, 80 * olcek, Color(LAC, .35)); draw_arc(q.a, 80 * olcek, 0, TAU, 48, Color(EMA, .5), 3, true); draw_circle(q.a + (q.p - q.a).limit_length(80 * olcek), 34 * olcek, Color(EMA, .7))
		if not v: var m := Vector2(170, size.y - 160); draw_arc(m, 80 * olcek, 0, TAU, 48, Color(EMA, .28), 3, true); draw_circle(m, 34 * olcek, Color(EMA, .22))
func _simit(m: Vector2, r: float) -> void:
	var b := bas("simit"); draw_circle(m, r * 1.02, Color(LAC, .28)); draw_arc(m, r * .9, 0, TAU, 64, Color(LAC, .85), r * .2, true); draw_arc(m, r * .9, 0, TAU, 64, Color(EMA, .95 if b else .7), r * .13, true); var a := simit * 1.7
	for q in [0., PI, PI / 2]: var y := Vector2.from_angle(a + q); draw_line(m + y * r * .2, m + y * r * .84, Color(LAC, .8), r * .17, true); draw_line(m + y * r * .2, m + y * r * .84, Color(EMA, .8), r * .1, true)
	draw_circle(m, r * .27, Color(EMA, .85)); draw_circle(m, r * .19, LAC); var u := Vector2.from_angle(a - PI / 2); draw_line(m + u * r * .84, m + u * r * .97, SARI, r * .09)
