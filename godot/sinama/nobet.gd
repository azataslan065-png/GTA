extends Node
## NÖBETÇİ: rastgele tuşlara basarak uzun uzun oynar; kuralları her karede dener. Oyunu bilen sınama (oyna.gd) beklenen işi, bu ise beklenmeyeni arar.
## godot --headless --fixed-fps 60 --path godot res://sinama/nobet.tscn   (NS = saniye, TOHUM = rastgelelik)
var o; var R := RandomNumberGenerator.new(); var hata := {}; var kare := 0; var gez := {}
const T := ["ileri", "geri", "sol", "sag", "gaz", "fren", "zipla", "elfreni"]
func yaz(ad: String, ek) -> void:
	hata[ad] = int(hata.get(ad, 0)) + 1
	if hata[ad] == 1: print("NOBET ", ad, " ", ek, " yer=", o.yer.snappedf(.1), " arac=", o.arac.ad if o.arac else "-", " ucak=", o.ucak.ad if o.ucak else "-", " sn=", kare / 60)
func denetle() -> void:
	kare += 1; var p: Vector3 = o.yer; var k: Vector3 = o.kam.global_position
	if not (p.is_finite() and k.is_finite()): yaz("konum gecersiz", [p, k]); return
	var z: float = o.zemin(p.x, p.z)
	if not o.ucak and p.y < minf(z, 0.) - 3.: yaz("yerin altina dustu", [p.y, z])
	if not o.ucak and not o.arac and o.olum <= 0 and p.y < 5. and p.distance_to(o.it(p, .2)) > .45: yaz("oyuncu binanin icinde", p.distance_to(o.it(p, .2)))
	if k.y < o.zemin(k.x, k.z) - .15 and k.y < -.2: yaz("kamera yerin altinda", k)
	if not o.kam.global_basis.is_finite(): yaz("kamera yonu gecersiz", 0)
	if o.can > 100.01 or o.para < 0: yaz("can ya da para gecersiz", [o.can, o.para])
	if o.olum > 6.: yaz("bayilma bitmiyor", o.olum)
	if o.arac and (not is_finite(o.arac.v) or absf(o.arac.v) > 90.): yaz("arac hizi sacma", o.arac.v)
	if o.icm.ic != "" and (o.arac or o.ucak or p.distance_to(Icmekan.O) > 12.): yaz("ic mekan durumu tutarsiz", [o.icm.ic, p])
	if o.arac and o.arac.yakit < -0.01: yaz("yakit eksiye dustu", o.arac.yakit)
	if o.icm.ic != "": gez["market içi"] = true
	gez["araçta" if o.arac else ("uçakta/teknede" if o.ucak else ("suda" if o.suda else "yaya"))] = true
func _ready() -> void:
	R.seed = int(OS.get_environment("TOHUM")) if OS.has_environment("TOHUM") else 7; seed(R.seed)
	o = load("res://ana.tscn").instantiate(); add_child(o); await get_tree().process_frame; o.basla = true; o.hud.menu.visible = false
	var sn := int(OS.get_environment("NS")) if OS.has_environment("NS") else 600; var bay := 0.; var son: Vector3 = o.yer; var yol := 0.; var kalk := Vector3.ZERO
	while kare < sn * 60:
		if R.randf() < .4 and not o.arac and not o.ucak:   # yeni yer: bazen bir aracın / uçanın / teknenin yanı
			var L: Array = o.trafik.A.filter(func(a): return is_instance_valid(a) and a.visible and not a.ai.get("polis", false)) if R.randf() < .7 else o.U
			if L.size() > 0: var u: Node3D = L[R.randi() % L.size()]; o.yer = u.position + u.global_basis.x.normalized() * ((u.en if "en" in u else 2.) / 2. + .7) + Vector3(0, .15, 0); Input.action_press("bin"); await get_tree().process_frame; Input.action_release("bin"); await get_tree().process_frame
		elif o.ucak and bay > 15.:   # yerine indirilip inilir (rastgele tuşla iniş olmaz), sonra başka araca geçilir
			var uu = o.ucak; uu.position = kalk; uu.h = Vector3.ZERO; uu.gaz = 0.
			uu.yerde = true; o._bin(); await get_tree().process_frame; bay = 0.
			if o.ucak: yaz("ucandan inilemiyor", uu.ad); o.ucak = null
		elif R.randf() < .1 and (o.arac or o.ucak): Input.action_press("bin"); await get_tree().process_frame; Input.action_release("bin"); await get_tree().process_frame
		elif R.randf() < .1: Input.action_press("kamera"); await get_tree().process_frame; Input.action_release("kamera")
		elif R.randf() < .06 and not o.arac and not o.ucak and o.olum <= 0:   # dükkân: markete girip gez, galeri ya da benzinliğe uğra
			var sec := R.randi() % 3
			if sec == 0: var mp: Vector2 = o.market.Y[R.randi() % o.market.Y.size()]; o.yer = o.it(Vector3(mp.x, 0, mp.y + 8), .5); await get_tree().process_frame; Input.action_press("galeri"); await get_tree().process_frame; Input.action_release("galeri"); if o.icm.ic == "": yaz("markete girilemiyor", mp)
			elif sec == 1: o.yer = o.it(Vector3(o.garaj.yer.x, 0, o.garaj.yer.y + 6), .5); await get_tree().process_frame; if not o.garaj.yakin(): yaz("galeri yakin degil", o.yer)
			else: var pp: Vector2 = o.servis.P[R.randi() % o.servis.P.size()]; o.yer = o.it(Vector3(pp.x + 3, 0, pp.y), .8)
		o.yaw += R.randf_range(-1.5, 1.5) if not o.arac else 0.
		var B := []; for t in T: if R.randf() < (.6 if t in ["ileri", "gaz"] else .18): B.append(t); Input.action_press(t)
		if o.ucak and bay == 0.: kalk = o.ucak.position
		var bas0: Vector3 = o.yer
		for i in R.randi_range(20, 240): await get_tree().process_frame; denetle(); bay = bay + 1. / 60 if o.ucak else 0.; yol += minf(5., o.yer.distance_to(son)); son = o.yer
		for t in B: Input.action_release(t)
		if o.arac and o.yer.distance_to(bas0) < 1.5: Input.action_press("bin"); await get_tree().process_frame; Input.action_release("bin"); await get_tree().process_frame   # duvara dayanıp kalan araçtan in, gezmeye devam
	if gez.size() < 3 or not gez.has("araçta"): yaz("arac, ucan ya da yaya denenemedi", gez.keys())
	if yol < sn * .5: yaz("yeterince oynanmadi", yol)   # boşa "temiz" demesin
	for x in hata.keys(): if hata[x] < 6 and x.begins_with("kamera yerin"): hata.erase(x)   # tek karelik geçiş sayılmaz
	print("NOBET SONUÇ kare=", kare, " yol=", int(yol), " m, denenen=", gez.keys(), " hata=", hata.size(), " ", hata); get_tree().quit()
