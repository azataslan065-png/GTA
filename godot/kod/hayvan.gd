class_name Hayvanlar extends Node3D
## Hayvanlar. Kendi hareketi olanlar (Model Üretme, model/y/hayvanlar): martı (süzülür, kanat çırpar, rıhtımda yürür),
## güvercin (kaldırımda yürür, gagalar, yaklaşınca havalanır), sokak köpeği (yürür, oturur, havlar), sokak kedisi (oturur, uzanır, gerinir, kaçar).
## Hareketsiz eski modeller: ördek (dalgada yüzer), rıhtımda beyaz kartal, papağan, yüksekte süzülen kartal. Uzaklaşan oyuncunun çevresine yeniden konur.
const UZAK := 170.
const DONGU := ["glide", "flap", "walk", "idle", "peck", "fly", "run", "sit_idle", "lie_idle", "bark"]
var o; var K: Array = [] # her biri {tur, n: Node3D, ap: AnimationPlayer, ...}
var kapali := false ## telefonda bu bölüm kurulurken kapandıysa bir sonraki açılışta kurulmaz
func _ready() -> void:
	if kapali: return
	var m := OS.has_feature("mobile")
	_ekle("kartal", "model/ucankartal", 1.)
	for i in (5 if m else 7): _ekle("marti", "model/y/hayvanlar/marti", 1.)
	for i in (3 if m else 4): _ekle("rmarti", "model/y/hayvanlar/marti", 1.)
	for i in (6 if m else 9): _ekle("karga", "model/y/hayvanlar/guvercin", 1.)
	for i in (5 if m else 8): _ekle("ordek", "model/ordek", 1.)
	_ekle("tunek", "model/beyazkartal", .6)
	for i in 2: _ekle("papagan", "model/papagan", .7)
	for i in (3 if m else 4): _ekle("kopek", "model/y/hayvanlar/sokak_kopegi", 1.)
	for i in (3 if m else 4): _ekle("kedi", "model/y/hayvanlar/sokak_kedisi", 1.)
func _ekle(tur: String, model: String, b: float) -> void:
	var n: Node3D = load("res://%s.glb" % model).instantiate(); n.scale = Vector3.ONE * b; add_child(n)
	for g in n.find_children("*", "GeometryInstance3D", true, false): (g as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if tur in ["kartal", "marti"] else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var ap: AnimationPlayer = n.get_node_or_null("AnimationPlayer")
	if ap:
		for a in ap.get_animation_list():
			if String(a) in DONGU: ap.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	var h := {tur = tur, n = n, ap = ap, t = randf() * 100, kac = 0., bek = 0., ci = 0, cj = 0, u = 0., yn = 1, x = 0., z = 0., a_ = 0., ev = "idle"}; K.append(h); koy(h)
## hayvanın hareketini oynatır (modelde yoksa bir şey yapmaz)
func oyn(h: Dictionary, ad: String, hz := 1.) -> void:
	var ap: AnimationPlayer = h.ap
	if ap == null or not ap.has_animation(ad): return
	if ap.current_animation != ad: ap.play(ad, .3)
	ap.speed_scale = hz
func _kaldirim(h: Dictionary, p: Vector3) -> void:
	for q in 10:
		h.ci = clampi(int(p.x / o.C) + randi_range(-1, 1), 0, 14); h.cj = clampi(int(p.z / o.C) + randi_range(-1, 1), 0, 14); h.u = randf() * 176; h.yn = [1, -1].pick_random(); o._yaya_yer(h)
		if Vector2(h.x - p.x, h.z - p.z).length() > 18 or q == 9: break
## hayvanı oyuncunun çevresinde yerine koyar
func koy(h: Dictionary) -> void:
	var p: Vector3 = o.yer; h.kac = 0.; h.n.visible = true
	match h.tur:
		"kartal": h.m = Vector2(p.x + randf_range(-80, 80), p.z + randf_range(-80, 80)); h.r = randf_range(70, 110); h.h = randf_range(55, 75); h.w = randf_range(.06, .1) * [1, -1].pick_random()
		"marti": h.m = Vector2(clampf(p.x + randf_range(-40, 90), 900, 1150), clampf(p.z + randf_range(-90, 90), 450, 950)); h.r = randf_range(14, 40); h.h = randf_range(9, 22); h.w = randf_range(.2, .35) * [1, -1].pick_random(); oyn(h, "glide")
		"rmarti": var z := clampf(p.z + randf_range(-40, 40), 560., 950.); h.n.position = Vector3(randf_range(970.5, 974.8), .145, z); h.n.rotation = Vector3(0, randf() * TAU, 0); h.bek = randf_range(1, 6); oyn(h, "idle")
		"karga", "kopek", "kedi", "papagan":
			_kaldirim(h, p); h.n.position = Vector3(h.x, .145, h.z); h.n.rotation = Vector3(0, h.a_ + randf_range(-1, 1) * (0. if h.tur == "kopek" else 1.), 0)
			oyn(h, {karga = "peck", kopek = "walk", kedi = "sit_idle", papagan = "idle"}[h.tur])
		"ordek": var z := clampf(p.z + randf_range(-60, 60), 560., 950.); h.n.position = Vector3(980 + randf_range(2, 14), -1.15, z); h.n.rotation.y = randf() * TAU
		"tunek": var z := clampf(p.z + randf_range(-60, 60), 560., 950.); h.n.position = Vector3(975.0, .145, z); h.n.rotation.y = -PI / 2 + randf_range(-.6, .6) # rıhtım kenarında denize bakar
## yaklaşınca havalanıp uçar, 3 sn sonra başka yere konar
func _uc(h: Dictionary, dt: float, p: Vector3) -> void:
	var n: Node3D = h.n; var d := Vector2(n.position.x - p.x, n.position.z - p.z)
	if h.kac <= 0 and d.length() < (4.5 if not o.arac else 9.) and h.bek <= 0:
		h.kac = .01; h.kd = d.normalized() if d.length() > .01 else Vector2(1, 0); n.rotation.y = atan2(h.kd.x, h.kd.y); oyn(h, "take_off" if h.tur == "karga" else "flap", 1.4)
	if h.kac > 0:
		h.kac += dt; n.position += Vector3(h.kd.x, .9 + h.kac * .4, h.kd.y) * dt * 7.
		if h.kac > .6: oyn(h, "fly" if h.tur == "karga" else "flap", 1.2)
		if h.ap == null: n.rotation.x = -.5; n.rotation.z = sin(h.t * 28) * .25 # modelde hareket yoksa titreyerek
		if h.kac > 3.: koy(h); h.bek = 2.; n.rotation = Vector3(0, n.rotation.y, 0)
func _yuru(n: Node3D, dt: float, hz: float) -> void: n.position += Vector3(sin(n.rotation.y), 0, cos(n.rotation.y)) * dt * hz
func ilerle(dt: float) -> void:
	var p: Vector3 = o.yer
	for h in K:
		var n: Node3D = h.n; h.t += dt
		if Vector2(n.position.x - p.x, n.position.z - p.z).length() > UZAK and not h.tur in ["kartal", "marti"]: koy(h); continue
		match h.tur:
			"kartal", "marti": # geniş daireler çizerek süzülür, dönüşe yatar; martı ara ara kanat çırpar
				if Vector2(h.m.x - p.x, h.m.y - p.z).length() > 230: koy(h)
				var a: float = h.t * h.w; n.position = Vector3(h.m.x + cos(a) * h.r, h.h + sin(h.t * .3) * 3., h.m.y + sin(a) * h.r); n.rotation = Vector3(0, -a + (PI if h.w > 0 else 0.), -signf(h.w) * .32)
				if h.tur == "marti": oyn(h, "flap" if fmod(h.t + h.r, 9.) < 1.6 else "glide")
			"rmarti": # rıhtımda yürür ya da durur; yaklaşınca kanat çırpıp uçar
				h.bek -= dt; _uc(h, dt, p)
				if h.kac <= 0:
					if h.bek < -randf_range(2, 4): h.bek = randf_range(2, 6)
					if h.bek <= 0:
						oyn(h, "walk"); _yuru(n, dt, .35); n.position.x = clampf(n.position.x, 970.5, 974.9)
					else: oyn(h, "idle")
			"karga", "papagan": # güvercin: gagalar, yürür; yaklaşınca havalanır
				_uc(h, dt, p)
				if h.kac <= 0:
					h.bek = maxf(0, h.bek - dt)
					if h.ap == null:
						var gaga: float = maxf(0, sin(h.t * 2.3 + h.u)); n.rotation.x = gaga * gaga * .2
					elif fmod(h.t + h.u, 6.) < 2.:
						oyn(h, "walk"); _yuru(n, dt, .3)
					else: oyn(h, "peck" if h.tur == "karga" else "idle")
			"kopek": # kaldırımda yürür, durup oturur ya da koklar; oyuncu yakından geçerse havlar
				h.bek -= dt
				if h.bek < -randf_range(6, 12): h.bek = randf_range(1.5, 3.); h.ev = "sit_idle" if randf() < .5 else "idle"
				var v: float = 0. if h.bek > 0 else 1.25; h.u += h.yn * v * dt; o._yaya_yer(h)
				var hedef: Vector3 = Vector3(h.x, .145, h.z) + Vector3(cos(h.a_), 0, -sin(h.a_)) * .5 * h.yn
				n.position = n.position.lerp(hedef, minf(1, dt * 6)); n.rotation.y = lerp_angle(n.rotation.y, h.a_, 1 - exp(-dt * 5)); n.position.y = .145
				var yak: bool = Vector2(n.position.x - p.x, n.position.z - p.z).length() < 3.5 and not o.arac
				if v > 0: oyn(h, "walk")
				elif yak: oyn(h, "bark")
				else: oyn(h, h.ev)
			"kedi": # oturur, uzanır, gerinir; oyuncu çok yaklaşınca koşarak kaçar
				var d := Vector2(n.position.x - p.x, n.position.z - p.z)
				if h.kac <= 0 and d.length() < 2.5: h.kac = .01; h.kd = d.normalized() if d.length() > .01 else Vector2(1, 0); n.rotation.y = atan2(h.kd.x, h.kd.y)
				if h.kac > 0:
					h.kac += dt; oyn(h, "run", 1.2); var q: Vector3 = n.position + Vector3(h.kd.x, 0, h.kd.y) * dt * 4.5; var it: Vector3 = o.it(q, .2)
					if it.distance_to(q) > .01: h.kd = h.kd.rotated(PI / 2) # duvara gelince yön değiştir
					n.position = Vector3(it.x, .145, it.z); n.rotation.y = atan2(h.kd.x, h.kd.y)
					if h.kac > 2.5: h.kac = 0.; h.bek = 0.
				else:
					h.bek -= dt
					if h.bek <= 0: h.bek = randf_range(5, 12); h.ev = ["sit_idle", "lie_idle", "idle", "stretch"].pick_random()
					oyn(h, h.ev)
			"ordek": # dalgayla iner kalkar, yavaşça kürek çeker; tekne ya da oyuncu yaklaşınca açılır
				var d := Vector2(n.position.x - p.x, n.position.z - p.z); var it: Vector3 = Vector3(sin(n.rotation.y), 0, cos(n.rotation.y)) * .35
				if d.length() < 6: it = Vector3(d.x, 0, d.y).normalized() * 1.6; n.rotation.y = lerp_angle(n.rotation.y, atan2(d.x, d.y), 1 - exp(-dt * 4))
				else: n.rotation.y += sin(h.t * .4 + h.u) * dt * .3
				n.position += it * dt; n.position.x = maxf(n.position.x, 978.5); n.position.y = -1.18 + Tekne.dalga(n.position.x, n.position.z); n.rotation.z = Tekne.dalga(n.position.x + 1, n.position.z) - Tekne.dalga(n.position.x - 1, n.position.z)
			"tunek": n.rotation.y += sin(h.t * .7 + h.u) * dt * .4 # başını çevirir gibi
