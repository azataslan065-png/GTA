class_name Tepki extends Node
## İnsanlarla karşılıklı tepki: huyuna göre selam alır, konuşur, terslenir, kavga eder, kaçar. Tanıklar da karışır.
const HUY := ["nazik", "sinirli", "korkak", "neseli"]
const SOZ := {
	selam = {nazik = ["Selam, kolay gelsin.", "Merhaba!", "İyi günler."], sinirli = ["Tanışıyor muyuz?", "Ne var?"], korkak = ["Şey... merhaba.", "Bana mı dedin?"], neseli = ["Oo, selam!", "Naber ya!", "Selam dostum!"]},
	konus = {nazik = ["Sahile inen yol şu tarafta, denizi görürsün.", "Havaalanı şehrin kuzeyinde.", "Marinada akşam yürüyüşü güzel olur."], sinirli = ["İşim var, uzatma.", "Trafik yine berbat, sinirim tepemde."], korkak = ["Buralarda polis çok, dikkat et.", "Gece dışarı çıkmıyorum ben."], neseli = ["Hava şahane, tam denizlik!", "Heliporttaki helikopteri gördün mü?", "Bir çay içsek keşke."]},
	laf = {nazik = ["Ayıp oluyor ama.", "Sana yakıştıramadım."], sinirli = ["Sen kime diyorsun!", "Gel bakalım buraya!"], korkak = ["Tamam tamam, gidiyorum!", "Bela istemiyorum."], neseli = ["Kahvaltı yapmadın galiba.", "Güldürdün beni."]},
	vur = {nazik = ["Ah! Ne yapıyorsun!"], sinirli = ["Şimdi yandın!", "Bunu sen istedin!"], korkak = ["İmdat!", "Yardım edin!"], neseli = ["Deli misin sen!"]},
	carp = {nazik = ["Pardon.", "Dikkat etsene."], sinirli = ["Önüne baksana!", "Kör müsün!"], korkak = ["Ay!", "Özür dilerim..."], neseli = ["Hop, yavaş!"]},
	araba = {nazik = ["Yavaş!"], sinirli = ["Ehliyeti kim verdi sana!"], korkak = ["Aman!"], neseli = ["Vay, az kaldı!"]}, tanik = {nazik = ["Bırak adamı!", "Polis çağırıyorum!"], sinirli = ["Ayıp be!"], korkak = ["Kavga var, kaçın!"], neseli = ["Yapma ya!"]}, korna = {nazik = ["Tamam, geçiyorum."], sinirli = ["Çalıp durma şunu!"], korkak = ["Ay, ödüm koptu!"], neseli = ["Selam sana da!"]}}
const BEN := {selam = ["Selam!", "Merhaba!"], konus = ["Ne var ne yok?", "Buralarda ne yapılır?"], laf = ["Çekil önümden!", "Ne bakıyorsun?"]}
var o; var hedef = null; var ben_soz := ""; var ben_t := 0.; var _bek := 0.; var _vurus := 0.
static func kur(e: Dictionary) -> void: e.huy = HUY[[0, 0, 0, 1, 1, 2, 2, 3, 3].pick_random()]; e.mod = ""; e.mt = 0.; e.cn = 3; e.soz = ""; e.st = 0.; e.v = 0.; e.sx = 0.; e.sz = 0.; e.gec = 0.; e.bek = 0.; e.kl = ""
func soyle(e: Dictionary, konu: String) -> void: e.soz = (SOZ[konu][e.huy] as Array).pick_random(); e.st = 2.8
func uzak(e: Dictionary) -> float: return Vector2(e.x - o.yer.x, e.z - o.yer.z).length()
func _jest(e: Dictionary, ad: String, sn := 2.) -> void:
	if e.get("kisi"): e.kisi.jest(ad); e.jt = sn
func _mod(e: Dictionary, m: String, sn: float) -> void: e.mod = m; e.mt = sn
func kac(e: Dictionary, sn := 9.) -> void:
	_mod(e, "kac", sn); e.korku = sn; var a: float = e.x; var c: float = e.z; var d0 := uzak(e); var u0: float = e.u; e.u += e.yn * 1.5; o._yaya_yer(e)
	if uzak(e) < d0: e.yn = -e.yn
	e.u = u0; e.x = a; e.z = c
func ilerle(dt: float) -> void:
	ben_t = maxf(0, ben_t - dt); _bek = maxf(0, _bek - dt); hedef = null
	if o.arac or o.ucak or o.suda or o.olum > 0: return
	var en := 3.4; var on := Vector2(sin(o.bak), cos(o.bak))
	for e in o.H:
		if e.ol > 0 or e.mod == "yer": continue
		var m := uzak(e); if m > 3.4: continue
		var yn := Vector2(e.x - o.yer.x, e.z - o.yer.z).normalized().dot(on); var p := m - yn * 1.2
		if p < en and (yn > -.2 or m < 1.4): en = p; hedef = e
		if m < .62: # omuz çarpması
			var it := Vector2(e.x - o.yer.x, e.z - o.yer.z).normalized() * (.62 - m); e.sx += it.x; e.sz += it.y
			if o.hiz > 2.2 and e.bek <= 0:
				e.bek = 3.; soyle(e, "carp"); _jest(e, "darbe2", .5)
				if e.huy == "sinirli" and randf() < .35: kavga(e)
	for k in ["selam", "konus", "laf", "vur"]:
		if Input.is_action_just_pressed(k) or o.hud.dok.al(k): yap(k)
func yap(k: String) -> void:
	if _bek > 0: return
	var e = hedef; _bek = .75 if k == "vur" else 1.1; var b: Kisi = o.ben
	if e: o.bak_hedef = atan2(e.x - o.yer.x, e.z - o.yer.z); o.bak_t = .5
	if k == "vur":
		o._yumruk()
		if e == null: return
	else:
		b.jest({selam = "selam", konus = "konus", laf = "kizdir"}[k]); o.jest_t = 1.7; ben_soz = BEN[k].pick_random(); ben_t = 1.8
		if e == null: return
	await get_tree().create_timer(.32 if k == "vur" else .9).timeout
	if not is_instance_valid(o) or e.ol > 0 or uzak(e) > 6: return
	if k == "vur":
		if uzak(e) > 1.9: return
		vuruldu(e); return
	if e.mod in ["kavga", "kac", "yer"]: return
	soyle(e, k); _mod(e, "tepki", 2.6)
	match k:
		"selam": _jest(e, "selam" if e.huy != "sinirli" else "omuz", 1.8)
		"konus": _mod(e, "tepki", 3.6); _jest(e, ["konus", "gul", "evet"].pick_random() if e.huy != "sinirli" else "red", 3.)
		"laf":
			e.gec += 1
			if e.huy == "sinirli":
				_jest(e, "kizdir", 1.5); await get_tree().create_timer(1.3).timeout
				if e.mod == "tepki": kavga(e)
			elif e.huy == "korkak": _jest(e, "kork", .9); await get_tree().create_timer(.8).timeout; kac(e, 6.)
			elif e.gec >= 3: kac(e, 4.)
			else: _jest(e, "gul" if e.huy == "neseli" else "tartis", 2.2)
func vuruldu(e: Dictionary) -> void:
	o.ses.cal("carp", -14, 1.7); e.cn -= 1; soyle(e, "vur"); e.sx += sin(o.bak) * .25; e.sz += cos(o.bak) * .25
	if e.cn <= 0:
		_mod(e, "yer", 7.); e.kl = ""
		if e.get("kisi"): e.kisi.oyna("dus_on", false, 1.2, .1)
		o.sucla(1, "Birini yere serdin, aranıyorsun")
	else:
		_jest(e, "darbe", .45)
		if e.huy == "sinirli" or (e.huy == "neseli" and randf() < .4): kavga(e)
		else: _mod(e, "tepki", .5); e.sonra = "kac"
	for t in o.H:
		if t == e or t.ol > 0 or t.mod != "": continue
		var m := Vector2(t.x - e.x, t.z - e.z).length()
		if m < 13 and randf() < .75:
			soyle(t, "tanik")
			if t.huy == "sinirli" and randf() < .3: kavga(t)
			elif t.huy == "korkak" or randf() < .4: kac(t, 7.)
			else: _mod(t, "tepki", 3.); _jest(t, "imdat" if randf() < .4 else "kizdir", 2.)
## yaya bir süre durup jest yapar (telefon, mesaj, kol bağlama, etrafa bakınma, dinleme)
func bekle(e: Dictionary) -> void:
	_mod(e, "bekle", randf_range(4, 8)); e.kl = ["telefon", "mesaj", "kolbagli", "bakin", "dinle"].pick_random()
	if e.get("kisi"): e.kisi.oyna(e.kl, false, 1., .35)
func kavga(e: Dictionary) -> void: _mod(e, "kavga", 14.); e.vt = .6
## bir kişinin tepki hâlindeki hareketi; true: yolundan ayrı
func kisi(e: Dictionary, dt: float) -> bool:
	e.st = maxf(0, e.st - dt); e.bek = maxf(0, e.bek - dt)
	if e.get("jt", 0.) > 0:
		e.jt -= dt
		if e.jt <= 0 and e.get("kisi"): e.kisi.jest_dur()
	if e.mod == "": return false
	if e.mod != "bekle" and e.get("kisi") and e.kisi.klip in ["telefon", "mesaj", "kolbagli", "bakin", "dinle"]: e.kisi.birak(.3)
	e.mt -= dt; var y := atan2(o.yer.x - e.x, o.yer.z - e.z); var m := uzak(e)
	match e.mod:
		"tepki":
			e.a = lerp_angle(e.a, y, minf(1, dt * 7)); e.v = move_toward(e.v, 0, dt * 8)
			if e.mt <= 0:
				e.mod = ""
				if e.get("sonra", "") == "kac": e.sonra = ""; kac(e)
			return true
		"kavga":
			if o.olum > 0: # bayılana vurulmaz; kavga biter
				e.mod = ""; return false
			e.a = lerp_angle(e.a, y, minf(1, dt * 8)); e.vt = e.get("vt", .5) - dt
			if m > 1.15: e.v = move_toward(e.v, 4.2 if m > 3 else 1.6, dt * 9)
			else: e.v = move_toward(e.v, 0, dt * 14)
			e.sx += sin(e.a) * e.v * dt; e.sz += cos(e.a) * e.v * dt
			if m < 1.5 and e.vt <= 0 and not o.arac and not o.ucak:
				e.vt = randf_range(1.2, 1.9)
				if e.get("kisi"): e.kisi.oyna(["yumruk", "yumruk2", "tekme"].pick_random(), true, 1.25, .1)
				get_tree().create_timer(.35).timeout.connect(func(): if e.mod == "kavga" and uzak(e) < 1.7 and not o.arac and not o.ucak and o.olum <= 0: o.darbe(9))
			if e.get("kisi") and e.kisi.klip == "" and m < 4: e.kisi.oyna("gard", false, 1., .2) # yumruk arası gard
			if e.mt <= 0 or m > 22:
				e.mod = ""; soyle(e, "laf")
				if e.get("kisi"): e.kisi.birak(.3)
			return true
		"yer":
			e.v = 0.
			if e.mt < 1.6 and e.kl != "kalk":
				e.kl = "kalk"
				if e.get("kisi"): e.kisi.oyna("kalk", true, 1., .25)
			if e.mt <= 0: e.kl = ""; e.cn = 2; kac(e, 12.)
			return true
		"kac":
			if e.mt <= 0: e.mod = ""
		"bekle":
			e.v = move_toward(e.v, 0, dt * 6)
			if e.mt <= 0:
				e.mod = ""
				if e.get("kisi"): e.kisi.birak(.35)
			return true
	return false
func korna() -> void:
	for e in o.H:
		if e.ol > 0 or e.mod != "" or uzak(e) > 14 or e.bek > 0: continue
		var on := Vector2(sin(o.arac.rotation.y), cos(o.arac.rotation.y)); if Vector2(e.x - o.yer.x, e.z - o.yer.z).normalized().dot(on) < .5: continue
		e.bek = 5.; soyle(e, "korna"); _mod(e, "tepki", 1.2); _jest(e, "kizdir" if e.huy == "sinirli" else "savun", 1.)
func araba(e: Dictionary) -> void: ## araç dibinden hızla geçti
	if e.bek > 0 or e.mod != "": return
	e.bek = 6.; soyle(e, "araba")
	if e.get("kisi"): e.kisi.oyna("sicra", true, 1.3, .1)
	_mod(e, "tepki", .8); e.sonra = "kac" if e.huy == "korkak" else ""
