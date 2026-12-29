class_name Ses extends Node
## Motor, pervane, jet, deniz, şehir, siren döngüleri ve kısa sesler
var o; var L := {}; var adm := 0.
func _ready() -> void:
	for a in ["motor", "pervane", "jet", "deniz", "sehir", "siren", "yagmur"]: var p := AudioStreamPlayer.new(); var w: AudioStreamWAV = load("res://ses/%s.wav" % a); w.loop_mode = AudioStreamWAV.LOOP_FORWARD; w.loop_end = int(w.data.size() / 2); p.stream = w; p.volume_db = -80; add_child(p); L[a] = p
func cal(a: String, db := -8., hz := 1.) -> void: var p := AudioStreamPlayer.new(); p.stream = load("res://ses/%s.wav" % a); p.volume_db = db; p.pitch_scale = hz; add_child(p); p.finished.connect(p.queue_free); p.play()
func _h(a: String, g: float, hz: float, dt: float) -> void: var p: AudioStreamPlayer = L[a]; var h := linear_to_db(maxf(g, .0001)); p.volume_db = lerpf(p.volume_db, h, minf(1, dt * 5)); p.pitch_scale = clampf(lerpf(p.pitch_scale, hz, minf(1, dt * 8)), .2, 4.); if p.volume_db > -55 and not p.playing: p.play(); 
func _process(dt: float) -> void:
	var b: bool = o.basla; var a: Tasit = o.arac; var u: Ucak = o.ucak; var v := absf(a.v) if a else 0.
	_h("motor", (.20 + minf(v / 90, .2)) if b and a and a.tip != "bisiklet" else ((.16 + minf(u.gaz * .3, .3)) if b and u is Tekne and u.tip in ["sahilguvenlik", "romorkor", "yukgemisi"] else 0.), (.8 + fmod(v, 13) / 13. * .75 + v / 60. + (u.gaz * .5 - .25 if u is Tekne else 0.)) * (1.5 if a and a.iki else 1.), dt); _h("pervane", .4 * u.devir if b and u and u.tur < 2 and u.tip != "roketucak" else 0., .75 + (u.gaz * .5 if u else 0.) + (.2 if u and u.tur == 1 else 0.), dt); _h("jet", .28 if b and u and (u.tur == 2 or u.tip == "roketucak") else 0., .7 + (u.h.length() / 160 if u else 0.), dt)
	_h("deniz", clampf(1 - absf(o.yer.x - 1010) / 130, 0, 1) * .45 if b else 0., 1., dt); _h("sehir", clampf((960 - o.yer.x) / 200 + .2, .1, 1) * .22 * clampf(1 - o.yer.y / 120, 0, 1) if b else 0., 1., dt)
	var y := 999.; for t in o.trafik.A: if t.ai.get("kovala", false): y = minf(y, t.position.distance_to(o.yer))
	_h("yagmur", o.yagmur.siddet * (.5 if o.arac else .32) if o.yagmur else 0., 1., dt)
	_h("siren", clampf(1 - y / 160, 0, 1) * .22 if b else 0., 1., dt)
	if b and not a and not u and o.yer.y < 2 and o.hiz > .4: adm += o.hiz * dt; if adm > (.75 if o.hiz < 3 else 1.5): adm = 0; cal("adim", -20, randf_range(.85, 1.15))
