class_name Trafik extends Node3D
## Şeritte akan araçlar: kırmızıda durur, önündekini izler, kavşakta yay çizer. Polis kovalar.
const C := 64.; const SR := 2.8; const YON := [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
var A: Array[Tasit] = []; var park: Array[Tasit] = []; var oyun
static func isik(i: int, j: int, z: bool) -> int:
	var p := fmod(Time.get_ticks_msec() / 1000. + (13. if (i + j) % 2 else 0.), 26.); if z: p = fmod(p + 13, 26.)
	return 0 if p < 10 else (1 if p < 12 else 2)
static func serit(d: Vector2i) -> Vector2: return Vector2(-d.y, d.x) * SR
var eski := false ## yeni araç modelleri kapalıyken eski türler kullanılır
func kur(n: int, o) -> void:
	oyun = o; var T := ["hatchback", "hatchback", "sedan", "sedan", "kompakt", "station", "minivan", "suv", "pikap", "taksi", "taksi", "sehir_otobusu", "arazi", "tanker", "kasaraba", "modern_ambulans", "dolmus", "cop_kamyonu"]
	if eski: T = T.map(func(x): return {sehir_otobusu = "otobus", modern_ambulans = "ambulans", dolmus = "taksi", cop_kamyonu = "tanker"}.get(x, x))
	for i in n: var a := Tasit.yap(T[i % T.size()]); add_child(a); A.append(a); dog(a, i % 3 == 0)
	for i in 4: var a := Tasit.yap("polis"); add_child(a); a.visible = false; a.ai = {polis = true, on = false}; A.append(a)
func dog(a: Tasit, yakin := false) -> void:
	for q in 20:
		var p: Vector3 = oyun.yer; var d: Vector2i = YON.pick_random(); var i := clampi(roundi(p.x / C) + randi_range(-4, 4), 1, 14); var j := clampi(roundi(p.z / C) + randi_range(-4, 4), 1, 14); var s := serit(d); var x := Vector2(i, j) * C + s - Vector2(d) * randf_range(14, 48)
		if x.distance_to(Vector2(p.x, p.z)) < (30. if yakin else 90.): continue
		var bos := true
		for b in A: if b != a and b.visible and Vector2(b.position.x, b.position.z).distance_to(x) < 11: bos = false
		if not bos: continue
		var po = a.ai.get("polis", false); a.ai = {on = true, i = i, j = j, d = d, sp = randf_range(9, 14), polis = po}; a.position = Vector3(x.x, 0, x.y); a.rotation.y = atan2(d.x, d.y); a.v = 5; a.visible = true; return
func ilerle(dt: float) -> void:
	var p: Vector3 = oyun.yer
	for a in A:
		if a == oyun.arac or not a.ai.get("on", false) or a.surucu: continue
		var x := Vector2(a.position.x, a.position.z)
		if a.ai.get("kovala", false): _kovala(a, dt); a.gorsel(dt); continue
		if x.distance_to(Vector2(p.x, p.z)) > 330: 
			if a.ai.polis: a.ai.on = false; a.visible = false; continue
			dog(a); continue
		if a.hp <= 0: a.v = move_toward(a.v, 0, dt * 8); a.gorsel(dt); continue
		var on := Vector2(sin(a.rotation.y), cos(a.rotation.y)); var hedef: float = a.ai.sp * (1. if a.kutle < 2 else .75); var bak := 5. + a.boy / 2 + a.v * a.v / 13.
		for b in A: if b != a and b.visible: hedef = _onu(hedef, x, on, bak, b.position, a.boy / 2 + b.boy / 2 + 1.8)
		for b in oyun.H: if b.on: hedef = _onu(hedef, x, on, bak, Vector3(b.x, 0, b.z), a.boy / 2 + 2.2, 1.7)
		if oyun.arac == null: hedef = _onu(hedef, x, on, bak, p, a.boy / 2 + 2.4, 1.7)
		if a.ai.has("yay"):
			var y: Dictionary = a.ai.yay; hedef = minf(hedef, y.hiz); y.s += a.v * dt / y.L; var t := minf(y.s, 1.); var n: Vector2 = y.a.lerp(y.b, t).lerp(y.b.lerp(y.c, t), t); var tg: Vector2 = y.a.lerp(y.b, t).direction_to(y.b.lerp(y.c, t)); a.position.x = n.x; a.position.z = n.y; var ya := atan2(tg.x, tg.y); a.kir = lerpf(a.kir, clampf(angle_difference(a.rotation.y, ya) * 14, -.5, .5), dt * 6); a.rotation.y = ya
			if y.s >= 1: a.ai.i += y.d.x; a.ai.j += y.d.y; a.ai.d = y.d; a.ai.erase("yay")
		else:
			var d: Vector2i = a.ai.d; var m := Vector2(a.ai.i, a.ai.j) * C; var kal := (m - x).dot(Vector2(d)); a.kir = lerpf(a.kir, 0, dt * 6)
			var dur := kal - 12.6 - a.boy / 2
			if dur > -1.5 and dur < bak and isik(a.ai.i, a.ai.j, d.y != 0) != 0: hedef = minf(hedef, maxf(0, dur * .7))
			if kal < 9:
				var L := YON.filter(func(q): return q != -d and a.ai.i + q.x > 0 and a.ai.j + q.y > 0 and a.ai.i + q.x < 15 and a.ai.j + q.y < 15); var q: Vector2i = d if d in L and randf() < .55 else (L.pick_random() if L.size() else -d); var son := m + serit(q) + Vector2(q) * 9; var kes := m + serit(d) + (serit(q) if q != d else Vector2.ZERO)
				if q == d: kes = (x + son) / 2
				a.ai.yay = {a = x, b = kes, c = son, d = q, s = 0., L = x.distance_to(kes) * .55 + kes.distance_to(son) * .55 + x.distance_to(son) * .45, hiz = 30. if q == d else 6.}
			else: var s := serit(d); var e := (m + s - x); var yan := e - Vector2(d) * e.dot(Vector2(d)); a.position.x += yan.x * minf(1, dt * 2) + d.x * a.v * dt; a.position.z += yan.y * minf(1, dt * 2) + d.y * a.v * dt
		var on_v := a.v; a.v = move_toward(a.v, hedef, dt * (3.2 if hedef > a.v else 8.)); a.fren = hedef < on_v - .6; a.egil = lerpf(a.egil, clampf((on_v - a.v) / dt * .005, -.03, .03), dt * 5); a.gorsel(dt)
func _onu(h: float, x: Vector2, on: Vector2, bak: float, q: Vector3, pay: float, en := 1.5) -> float:
	var e := Vector2(q.x, q.z) - x; var il := e.dot(on); if il <= 0 or il > bak + pay: return h
	if absf(e.cross(on)) > en: return h
	return minf(h, maxf(0, (il - pay) * .8))
func _kovala(a: Tasit, dt: float) -> void:
	var p: Vector3 = oyun.yer; var e := Vector2(p.x - a.position.x, p.z - a.position.z); var m := e.length(); var X := Vector2(a.position.x, a.position.z); var h := Vector2(p.x, p.z)
	if absf(e.x) > 12 and absf(e.y) > 12: # ızgarada kal: önce uzak ekseni yoldan kapat
		var yx := roundf(a.position.x / C) * C; var yz := roundf(a.position.z / C) * C
		h = Vector2(p.x, yz) if absf(a.position.z - yz) < 8 else Vector2(yx, p.z)
	var ya := atan2(h.x - X.x, h.y - X.y); var f := angle_difference(a.rotation.y, ya); a.kir = clampf(f, -.5, .5); a.rotation.y += clampf(f, -2.2 * dt, 2.2 * dt); a.v = move_toward(a.v, clampf(m * 1.4, 0, 30) * (1. if absf(f) < .6 else .45), 12 * dt)
	var n := a.position + Vector3(sin(a.rotation.y), 0, cos(a.rotation.y)) * a.v * dt; var t: Vector3 = oyun.it(n, 1.1)
	if t.distance_to(n) > .02: a.v *= .6
	t.x = clampf(t.x, 2, 1015); t.z = clampf(t.z, -195 if t.x > 60 and t.x < 955 else 2, 958); if Dogal.kum(t.z) < .02: t.x = minf(t.x, 974) # polis de karada kalır, denize girmez
	a.position = t; if m < 6 and not oyun.ucak and not oyun.suda: oyun.can -= (6. if oyun.arac else 14.) * dt # teknedeki ya da yüzen oyuncuya yetişemez
	if m > 260: a.ai.on = false; a.ai.kovala = false; a.visible = false
func polis(seviye: int) -> void:
	var n := 0
	for a in A: if a.ai.get("polis", false):
		if a.ai.on: n += 1; a.ai.kovala = seviye > 0; continue
		if n < seviye: dog(a); a.ai.kovala = true; n += 1
