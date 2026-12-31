class_name Sakinler extends Node3D
## Model Üretme'nin 14 insanı (model/y/insanlar, Mixamo iskeleti) kendi yerlerinde: karakol önünde kelepçeleme,
## hastane önünde kalp masajı, büfede esnaf, parkta bankta oturan yaşlılar, kaldırımda yürüyenler, kumsalda plajcı.
## Hareketler insan/hareket_m.res (sinama/hareket_ters.gd); kalça konumu her türün boyuna ölçeklenir.
## Oyuncu uzaktayken gizlenir, hareketi durur; 240 m'den uzaktakiler bellekten atılır, 170 m'ye gelince yüklenir (7. APK telefonda bellek yüzünden kapandı).
const YUKLE := 170.
const AT := 240.
const REF_KALCA := .985719
const YURU_HIZ := 1.25
## [tür, kip, yer, dönüş, ek]; kip: dur (ek: sırayla oynanan klipler), yuru (ek: dönüş noktası), otur, sahne (ek: klip)
const YER := [
	["polis_erkek", "sahne", Vector3(300, .145, 488), 0., "kelepcele"], ["isci", "sahne", Vector3(300, .145, 488.62), 0., "kelepcele_supheli"],
	["polis_kadin", "dur", Vector3(746, .145, 682), PI * .1, ["dur", "telefon", "kolbagli", "bakin"]],
	["saglikci", "sahne", Vector3(607.4, .145, 239.6), PI / 2, "kalp_masaji"], ["doktor", "dur", Vector3(605.2, .145, 241.4), PI * .7, ["konus", "dinle", "dur"]],
	["itfaiyeci", "dur", Vector3(632, .145, -42.5), PI, ["dur", "kolbagli", "konus"]],
	["esnaf", "dur", Vector3(490.4, .145, 301.6), -PI / 4, ["dur", "konus", "kolbagli", "selam"]],
	["yasli_adam", "otur", Vector3(288, .145, 614.55), PI, null], ["yasli_kadin", "otur", Vector3(281.45, .145, 608), PI / 2, null],
	["plaj_erkek", "dur", Vector3(996, 0, 392), PI / 2, ["dur", "kolbagli", "bakin", "dur2"]],
	["turist", "yuru", Vector3(970.6, .145, 150), 0., Vector3(970.6, .145, 520)], ["kurye", "yuru", Vector3(203, .145, 181.95), 0., Vector3(245, .145, 181.95)],
	["is_adami", "yuru", Vector3(459, .145, 437.95), 0., Vector3(501, .145, 437.95)], ["is_kadini", "yuru", Vector3(523, .145, 501.95), 0., Vector3(565, .145, 501.95)]]
static var _kut := {}
var o; var S: Array = []; var hasta: Kisi
static func kutuphane(tur: String, kalca: float) -> AnimationLibrary:
	if _kut.has(tur): return _kut[tur]
	var M: AnimationLibrary = load("res://insan/hareket_m.res"); var L := AnimationLibrary.new(); var c := kalca / REF_KALCA
	for ad in M.get_animation_list():
		var A: Animation = M.get_animation(ad).duplicate(true)
		for t in A.get_track_count():
			if A.track_get_type(t) == Animation.TYPE_POSITION_3D and String(A.track_get_path(t)).ends_with(":Hips"):
				for k in A.track_get_key_count(t): A.track_set_key_value(t, k, A.track_get_key_value(t, k) * c)
		L.add_animation(ad, A)
	_kut[tur] = L; return L
var kapali := false ## telefonda bu bölüm kurulurken kapandıysa bir sonraki açılışta kurulmaz
func _ready() -> void:
	if kapali: return
	for e in YER:
		var p: Vector3 = e[2]
		if p.x > 960: p.y = maxf(Dogal.yer(p.x, p.z), .05)
		S.append({tur = e[0], kip = e[1], n = null, ap = null, ek = e[4], t = randf() * 5, i = 0, a = p, b = e[4] if e[1] == "yuru" else p, yon = 1, bek = 0., p = p, r = e[3]})
	hasta = Kisi.yap(0); add_child(hasta); hasta.renk(Insanlar.renk()); hasta.position = Vector3(608.3, .145, 239.1); hasta.rotation.y = PI; hasta.oyna("dus_on", false, 6., .01) # kalp masajı yapılan yaralı
func yuklu() -> int:
	return S.filter(func(h): return h.n != null).size()
func _kur(h: Dictionary) -> void:
	var n: Node3D = load("res://model/y/insanlar/%s.glb" % h.tur).instantiate(); add_child(n); n.position = h.p; n.rotation.y = h.r
	var sk: Skeleton3D = n.find_children("*", "Skeleton3D", true, false)[0]; var ap := AnimationPlayer.new(); sk.get_parent().add_child(ap)
	ap.add_animation_library("", kutuphane(h.tur, sk.get_bone_global_rest(sk.find_bone("Hips")).origin.y))
	for g in n.find_children("*", "MeshInstance3D", true, false): (g as MeshInstance3D).visibility_range_end = 150.
	h.n = n; h.ap = ap; h.bek = 0.
	match h.kip:
		"dur": ap.play(h.ek[h.i]); h.t = randf_range(5, 10)
		"otur": ap.play("bankta_otur"); ap.seek(randf_range(1.8, 3.5), true)
		"sahne": ap.play(h.ek); ap.seek(randf() * 1.5, true)
		"yuru": ap.play("yuru"); ap.speed_scale = YURU_HIZ / float(Kisi._olc.e.yuru.adim)
func _at(h: Dictionary) -> void:
	h.p = h.n.position; h.r = h.n.rotation.y; h.n.queue_free(); h.n = null; h.ap = null
func ilerle(dt: float) -> void:
	if kapali: return
	var p: Vector3 = o.yer
	for h in S:
		var q: Vector3 = h.n.position if h.n else h.p; var d := Vector2(q.x - p.x, q.z - p.z).length()
		if h.n == null:
			if d < YUKLE: _kur(h)
			else: continue
		elif d > AT:
			_at(h); continue
		var n: Node3D = h.n; var ap: AnimationPlayer = h.ap
		n.visible = d < 160.; ap.active = d < 90.
		if not ap.active: continue
		match h.kip:
			"dur": # birkaç saniyede bir başka bekleme hareketi
				h.t -= dt
				if h.t <= 0: h.i = (h.i + 1) % h.ek.size(); ap.play(h.ek[h.i], .4); h.t = randf_range(6, 11)
			"otur": # oturma bölümünde döner (kalkmaz)
				if ap.current_animation_position > 4.2: ap.seek(1.8, true)
			"sahne":
				if not ap.is_playing(): h.t -= dt
				if not ap.is_playing() and h.t <= 0: ap.play(h.ek); ap.seek(0, true); h.t = 1.2
			"yuru": # iki nokta arasında yürür, uçta durup bakınır
				if h.bek > 0:
					h.bek -= dt
					if h.bek <= 0: ap.play("yuru", .3); ap.speed_scale = YURU_HIZ / float(Kisi._olc.e.yuru.adim)
					continue
				var hd: Vector3 = h.b if h.yon > 0 else h.a; var v := hd - n.position; v.y = 0
				if v.length() < .2: h.yon = -h.yon; h.bek = randf_range(2, 5); ap.play(["dur", "telefon", "bakin"].pick_random(), .3); ap.speed_scale = 1.; continue
				n.position += v.normalized() * minf(v.length(), YURU_HIZ * dt); n.rotation.y = lerp_angle(n.rotation.y, atan2(v.x, v.z), 1 - exp(-dt * 6))
	var hd := Vector2(hasta.position.x - p.x, hasta.position.z - p.z).length(); hasta.visible = hd < 150.
	if hd < 60: hasta.adim(dt, 0)
