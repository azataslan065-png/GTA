class_name Hayvanlar extends Node3D
## Süs hayvanları: gökte süzülen kartallar, kaldırımda karga, sahilde ördek, direkte beyaz kartal, parkta papağan, kaldırımda gezen köpekler.
## Modellerde hareket yok; kanat ve adım yerine gövde salınımı kullanılır. Hepsi oyuncunun çevresinde dolaşır, uzaklaşan yeniden konur.
const UZAK := 170.
var o; var K: Array = [] # her biri {tur, n: Node3D, ...}
func _ready() -> void:
	var m := OS.has_feature("mobile")
	for i in 3: _ekle("kartal", "ucankartal", 1.)
	for i in (6 if m else 9): _ekle("karga", "karga", 1.)
	for i in (5 if m else 8): _ekle("ordek", "ordek", 1.)
	for i in 2: _ekle("tunek", "beyazkartal", .8)
	for i in 2: _ekle("papagan", "papagan", .7)
	for i in (3 if m else 4): _ekle("kopek", ["labrador", "shiba"][i % 2], 1.)
func _ekle(tur: String, model: String, b: float) -> void:
	var n: Node3D = load("res://model/%s.glb" % model).instantiate(); n.scale = Vector3.ONE * b; add_child(n)
	for g in n.find_children("*", "GeometryInstance3D", true, false): (g as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if tur == "kartal" else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var h := {tur = tur, n = n, t = randf() * 100, kac = 0., bek = 0., ci = 0, cj = 0, u = 0., yn = 1, x = 0., z = 0., a_ = 0.}; K.append(h); koy(h)
## hayvanı oyuncunun çevresinde yerine koyar
func koy(h: Dictionary) -> void:
	var p: Vector3 = o.yer; h.kac = 0.; h.n.visible = true
	match h.tur:
		"kartal": h.m = Vector2(p.x + randf_range(-80, 80), p.z + randf_range(-80, 80)); h.r = randf_range(45, 110); h.h = randf_range(38, 70); h.w = randf_range(.08, .14) * [1, -1].pick_random()
		"karga", "kopek", "papagan":
			for q in 10:
				h.ci = clampi(int(p.x / o.C) + randi_range(-1, 1), 0, 14); h.cj = clampi(int(p.z / o.C) + randi_range(-1, 1), 0, 14); h.u = randf() * 176; h.yn = [1, -1].pick_random(); o._yaya_yer(h)
				if Vector2(h.x - p.x, h.z - p.z).length() > 18 or q == 9: break
			h.n.position = Vector3(h.x, .145, h.z); h.n.rotation = Vector3(0, h.a_ + randf_range(-1, 1) * (0. if h.tur == "kopek" else 1.), 0)
		"ordek": var z := clampf(p.z + randf_range(-60, 60), 560., 950.); h.n.position = Vector3(980 + randf_range(2, 14), -1.15, z); h.n.rotation.y = randf() * TAU
		"tunek": var z := clampf(p.z + randf_range(-60, 60), 560., 950.); h.n.position = Vector3(975.0, .145, z); h.n.rotation.y = -PI / 2 + randf_range(-.6, .6) # rıhtım kenarında denize bakar
func ilerle(dt: float) -> void:
	var p: Vector3 = o.yer
	for h in K:
		var n: Node3D = h.n; h.t += dt
		if Vector2(n.position.x - p.x, n.position.z - p.z).length() > UZAK and h.tur != "kartal": koy(h); continue
		match h.tur:
			"kartal": # geniş daireler çizerek süzülür, dönüşe yatar
				if Vector2(h.m.x - p.x, h.m.y - p.z).length() > 220: koy(h)
				var a: float = h.t * h.w; n.position = Vector3(h.m.x + cos(a) * h.r, h.h + sin(h.t * .3) * 3., h.m.y + sin(a) * h.r); n.rotation = Vector3(0, -a + (PI if h.w > 0 else 0.), -signf(h.w) * .32)
			"karga", "papagan": # yaklaşınca havalanıp uzaklaşır, sonra başka yerde konar
				var d := Vector2(n.position.x - p.x, n.position.z - p.z)
				if h.kac <= 0 and d.length() < (4.5 if not o.arac else 9.) and h.bek <= 0: h.kac = .01; h.kd = d.normalized() if d.length() > .01 else Vector2(1, 0); n.rotation.y = atan2(h.kd.x, h.kd.y)
				if h.kac > 0:
					h.kac += dt; n.position += Vector3(h.kd.x, .9 + h.kac * .4, h.kd.y) * dt * 7.; n.rotation.x = -.5; n.rotation.z = sin(h.t * 28) * .25 # kanat çırpar gibi titrer
					if h.kac > 3.: koy(h); h.bek = 2.; n.rotation = Vector3(0, n.rotation.y, 0)
				else:
					h.bek = maxf(0, h.bek - dt); var gaga: float = maxf(0, sin(h.t * 2.3 + h.u)) ; n.rotation.x = gaga * gaga * .55 * (1. if h.tur == "karga" else .2) # yere gagalar
			"kopek": # kaldırımda yürür, ara ara durup koklar; oyuncuya yaklaşmaz
				h.bek -= dt
				if h.bek < -randf_range(6, 12): h.bek = randf_range(1.5, 3.)
				var v: float = 0. if h.bek > 0 else 1.25; h.u += h.yn * v * dt; o._yaya_yer(h)
				var hedef: Vector3 = Vector3(h.x, .145, h.z) + Vector3(cos(h.a_), 0, -sin(h.a_)) * .5 * h.yn
				n.position = n.position.lerp(hedef, minf(1, dt * 6)); n.rotation.y = lerp_angle(n.rotation.y, h.a_, 1 - exp(-dt * 5))
				n.position.y = .145 + absf(sin(h.t * 9.)) * .035 * v; n.rotation.z = sin(h.t * 9.) * .05 * v; n.rotation.x = (.18 if v == 0 else 0.) # yürürken salınır, dururken burnu yere
			"ordek": # dalgayla iner kalkar, yavaşça kürek çeker; tekne ya da oyuncu yaklaşınca açılır
				var d := Vector2(n.position.x - p.x, n.position.z - p.z); var it: Vector3 = Vector3(sin(n.rotation.y), 0, cos(n.rotation.y)) * .35
				if d.length() < 6: it = Vector3(d.x, 0, d.y).normalized() * 1.6; n.rotation.y = lerp_angle(n.rotation.y, atan2(d.x, d.y), 1 - exp(-dt * 4))
				else: n.rotation.y += sin(h.t * .4 + h.u) * dt * .3
				n.position += it * dt; n.position.x = maxf(n.position.x, 978.5); n.position.y = -1.18 + Tekne.dalga(n.position.x, n.position.z); n.rotation.z = Tekne.dalga(n.position.x + 1, n.position.z) - Tekne.dalga(n.position.x - 1, n.position.z)
			"tunek": n.rotation.y += sin(h.t * .7 + h.u) * dt * .4 # başını çevirir gibi
