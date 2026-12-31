class_name Gorev extends Node3D
## İşler: taksi, ambulans, otobüs hattı, tanker, kurye, deniz devriyesi, yangın, çöp, çekici, tır; yaya para çantası. Hedef ışığı, süre, ödeme.
const ISLER := {taksi = "Taksi", ambulans = "Ambulans", otobus = "Otobüs hattı", tanker = "Yakıt dağıtımı", mopet = "Kurye", bisiklet = "Kurye", motosiklet = "Kurye", sahilguvenlik = "Deniz devriyesi", itfaiye = "Yangın söndürme", cop_kamyonu = "Çöp toplama", cekici = "Çekici", tir = "Tır taşımacılığı"}
## yeni araçların yaptığı iş (aynı işin yeni modeli)
const KAR := {modern_ambulans = "ambulans", sehir_otobusu = "otobus", dolmus = "taksi", kurye_motoru = "motosiklet"}
var o; var ad := ""; var L: Array = []; var i := 0; var sure := 0.; var top := 1.; var pay := 0; var bek := 0.; var arac; var seri := 0
const YUZER_Y := -2.54
var isik := MeshInstance3D.new(); var hal := MeshInstance3D.new(); var yangin: Node3D; var konteyner: Node3D; var bozuk: Tasit; var yolcu: Kisi; var canta: Node3D; var canta_t := 25.; var secim := false; var hp0 := 100.; var ayri := 0.
func _ready() -> void:
	for m in [isik, hal]:
		var c := CylinderMesh.new(); c.top_radius = 1.; c.bottom_radius = 1.; c.height = 1.; c.cap_top = false; c.cap_bottom = false; c.radial_segments = 40; m.mesh = c; var s := ShaderMaterial.new(); s.shader = Shader.new(); s.shader.code = "shader_type spatial;render_mode unshaded,blend_mix,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;uniform vec3 r:source_color=vec3(.95,.71,.2);uniform float u=1.;void fragment(){ALBEDO=r;ALPHA=u*pow(clamp(UV.y*2.,0.,1.),2.)*.7;}"; m.material_override = s; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.visible = false; add_child(m)
	yolcu = Kisi.yap(1); add_child(yolcu); yolcu.visible = false; yolcu.dur_klip("dur2")
static func on(k: Dictionary) -> Vector2: return Vector2(k.x, (k.j + 1) * 64 - 5.2)
func kurumlar(ku: String) -> Array: return o.plan.kurum.filter(func(q): return q.ku == ku)
func yakin(ku: String) -> Vector2:
	var L_ := kurumlar(ku).map(func(q): return on(q)); var b := Vector2(o.yer.x, o.yer.z); L_.sort_custom(func(a, c): return a.distance_to(b) < c.distance_to(b)); return L_[0]
func nokta(mn: float, mx: float) -> Vector2: ## yol kenarı
	var b := Vector2(o.yer.x, o.yer.z); var p := b
	for q in 60:
		p = Vector2(randi_range(1, 14) * 64 + [-5.2, 5.2].pick_random(), randi_range(1, 13) * 64 + 32 + randf_range(-10, 10))
		if p.distance_to(b) > mn and p.distance_to(b) < mx: break
	return p
func isi() -> String: ## bulunduğu araçla yapılabilecek iş
	if ad != "": return ""
	if o.arac:
		var t: String = KAR.get(o.arac.tip, o.arac.tip)
		if ISLER.has(t): return t
	if o.ucak is Tekne and o.ucak.tip == "sahilguvenlik": return "sahilguvenlik"
	return ""
func basla(t := "") -> void:
	if t == "": t = isi()
	if t == "": return
	ad = t; i = 0; bek = 0; arac = o.arac if o.arac else o.ucak; hp0 = o.arac.hp if o.arac else 100.; L = []; var A := func(p: Vector2, y: String, ne := "dur"): L.append({p = p, y = y, ne = ne})
	match t:
		"taksi": var a := nokta(70, 260); A.call(a, "Müşteriyi al", "al"); A.call(_uzak(a, 220, 560), "Müşteriyi bırak", "birak"); sure = 0
		"ambulans": var a := nokta(120, 420); A.call(a, "Hastaya yetiş", "al"); A.call(yakin("hastane"), "Hastayı hastaneye götür", "birak"); sure = 35 + (a.distance_to(Vector2(o.yer.x, o.yer.z)) + a.distance_to(L[1].p)) / 9.
		"otobus":
			var x: int = [3, 11].pick_random()
			for j in range(1, 11, 2): A.call(Vector2(x * 64 + 5.4, j * 64 + 24), "%d. durak: dur ve yolcu al" % ((j + 1) / 2))
			sure = 300
		"tanker":
			A.call(Vector2(890.8, 848), "Limanda yakıt yükle")
			for k in kurumlar("benzinlik"): A.call(on(k), "Benzinliğe yakıt boşalt")
			sure = 420
		"mopet", "bisiklet", "motosiklet":
			A.call(yakin("market"), "Marketten paketleri al")
			for q in 4: A.call(_uzak(L[-1].p, 90, 260), "%d. paketi teslim et" % (q + 1))
			sure = 210 if t != "bisiklet" else 330
		"itfaiye": var a := nokta(120, 420); A.call(a, "Yangına yetiş, aracı yanaştırıp söndür", "sondur"); sure = 40 + a.distance_to(Vector2(o.yer.x, o.yer.z)) / 9.; _yangin(a)
		"cop_kamyonu":
			A.call(nokta(30, 160), "Çöp konteynerini boşalt", "cop")
			for q in 4: A.call(_uzak(L[-1].p, 40, 150), "Çöp konteynerini boşalt", "cop")
			A.call(Vector2(890.8, 848), "Çöpü limandaki aktarma alanına dök")
			sure = 330
		"cekici": var a := nokta(90, 360); A.call(a, "Arızalı aracı yükle", "yukle"); A.call(yakin("tamirci"), "Aracı tamirciye bırak", "indir"); sure = 60 + (a.distance_to(Vector2(o.yer.x, o.yer.z)) + a.distance_to(L[1].p)) / 8.; _bozuk(a)
		"tir": A.call(Vector2(890.8, 848), "Limanda konteyneri yükle"); A.call(_uzak(Vector2(890.8, 848), 450, 900), "Yükü teslim et"); sure = 360
		"sahilguvenlik":
			var z := clampf(o.yer.z, 0, 900)
			for q in 5: z = clampf(z + [-1, 1].pick_random() * randf_range(130, 260), -150, 1100); A.call(Vector2(randf_range(1120, 1420), z), ["Kontrol noktasından geç", "Yüzücüyü tekneye al"][int(q % 2 == 1)], "gec" if q % 2 == 0 else "al")
			sure = 260
	top = sure; pay = 0; _adim(); o.ses.cal("tik", -4, 1.3)
## yol kenarında yanan ateş ve duman
func _yangin(p: Vector2) -> void:
	yangin = Node3D.new(); add_child(yangin); var ky := signf(fposmod(p.x + 32, 64) - 32); yangin.position = Vector3(p.x + 4.2 * ky, .15, p.y)
	for d in 2:
		var g := GPUParticles3D.new(); var m := ParticleProcessMaterial.new(); m.direction = Vector3.UP; m.spread = 12; m.initial_velocity_min = 2. if d == 0 else 1.2; m.initial_velocity_max = 3.8 if d == 0 else 2.4; m.gravity = Vector3(0, 1.2 if d == 0 else .6, 0); m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; m.emission_sphere_radius = 1.1
		m.scale_min = .9 if d == 0 else 1.6; m.scale_max = 1.8 if d == 0 else 3.6; var c := Gradient.new(); c.set_color(0, Color(1, .6, .12, 1) if d == 0 else Color(.1, .09, .09, .85)); c.add_point(.45, Color(.95, .25, .03, .85) if d == 0 else Color(.16, .15, .15, .6)); c.set_color(2, Color(.5, .06, .01, 0) if d == 0 else Color(.3, .29, .28, 0)); var gt := GradientTexture1D.new(); gt.gradient = c; m.color_ramp = gt
		g.process_material = m; g.amount = 70 if d == 0 else 45; g.lifetime = 1.2 if d == 0 else 4.; var q := QuadMesh.new(); q.size = Vector2(.9, 1.2) if d == 0 else Vector2(1.6, 1.6); var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.vertex_color_use_as_albedo = true; s.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		var gr := GradientTexture2D.new(); var gg := Gradient.new(); gg.set_color(0, Color(1, 1, 1, 1)); gg.set_color(1, Color(1, 1, 1, 0)); gr.gradient = gg; gr.fill = GradientTexture2D.FILL_RADIAL; gr.fill_from = Vector2(.5, .5); gr.fill_to = Vector2(.5, 0); s.albedo_texture = gr; q.material = s; g.draw_pass_1 = q; g.position.y = 0. if d == 0 else 1.5; g.visibility_aabb = AABB(Vector3(-4, -1, -4), Vector3(8, 14, 8)); yangin.add_child(g)
	var l := OmniLight3D.new(); l.light_color = Color(1, .55, .2); l.light_energy = 3.; l.omni_range = 9.; l.position.y = 1.2; yangin.add_child(l)
## çöp konteyneri bir sonraki durağın kaldırımında
func _konteyner(p: Vector2) -> void:
	if konteyner == null: konteyner = load("res://model/y/esyalar/cop_konteyneri.glb").instantiate(); add_child(konteyner)
	var ky := signf(fposmod(p.x + 32, 64) - 32); konteyner.visible = true; konteyner.position = Vector3(p.x + 3.4 * ky, .145, p.y); konteyner.rotation.y = PI / 2 * ky
## yol kenarında arızalı araç (dörtlüleri yanar gibi kaputu açık beklemez, sadece durur)
func _bozuk(p: Vector2) -> void:
	bozuk = Tasit.yap(["sedan", "hatchback", "kompakt", "station"].pick_random()); add_child(bozuk); var ky := signf(fposmod(p.x + 32, 64) - 32); bozuk.position = Vector3(p.x + 1.6 * ky, 0, p.y + 7); bozuk.ai = {}
func _uzak(a: Vector2, mn: float, mx: float) -> Vector2:
	var p := a
	for q in 80:
		p = nokta(0, 4000)
		if p.distance_to(a) > mn and p.distance_to(a) < mx: break
	return p
func _adim() -> void:
	var s: Dictionary = L[i]; o.hedef = s.p; o.hud.yaz(s.y); yolcu.visible = false
	if ad == "otobus": # durakta oturan yolcu
		yolcu.visible = true; yolcu.renk(Insanlar.renk()); yolcu.position = Vector3(s.p.x + 4.3, .145, s.p.y); yolcu.rotation.y = -PI / 2; yolcu.oyna("otur", false, 1., .01)
	if s.ne == "cop": _konteyner(s.p)
	elif konteyner: konteyner.visible = false
	if s.ne == "al":
		var deniz: bool = ad == "sahilguvenlik"; yolcu.visible = true; yolcu.renk(Insanlar.renk()); var ky := signf(fposmod(s.p.x + 32, 64) - 32); yolcu.position = Vector3(s.p.x + (3.6 * ky if not deniz else 4.), .145 if not deniz else YUZER_Y + Tekne.dalga(s.p.x + 4., s.p.y), s.p.y); yolcu.rotation.y = -PI / 2 * ky; yolcu.oyna("yuz" if deniz else ("imdat" if ad != "ambulans" else "yarali"), false)
func bitir(t: String, para := 0) -> void:
	ad = ""; L = []; o.hedef = null; yolcu.visible = false; o.para += para; o.hud.yaz(t); o._kaydet()
	if yangin: yangin.queue_free(); yangin = null
	if konteyner: konteyner.visible = false
	if bozuk: bozuk.queue_free(); bozuk = null
func ilerle(dt: float) -> void:
	_canta(dt); var s = null
	if ad != "":
		if (o.arac if o.arac else o.ucak) != arac:
			ayri += dt
			if ayri > 20: bitir("Araçtan uzak kaldın, iş iptal"); seri = 0; return
			if fmod(ayri, 5) < dt: o.hud.yaz("Araca dön: %d sn" % int(20 - ayri))
		else:
			ayri = 0.; s = L[i]; var b := Vector2(o.yer.x, o.yer.z); var m: float = b.distance_to(s.p); var deniz: bool = ad == "sahilguvenlik"; var hz: float = absf(arac.v); o.hedef = s.p if m > 12 else null
			if m < (24. if deniz else 8.) and (s.ne == "gec" or hz < (3. if deniz else 1.2)):
				bek += dt
				if bek > {gec = 0., sondur = 4., cop = 2., yukle = 1.6}.get(s.ne, 1.1): bek = 0; _tamam(s)
				if s.ne == "sondur" and yangin: yangin.scale = Vector3.ONE * maxf(.15, 1. - bek / 4.) # söndükçe küçülür
			else: bek = 0
		if ad != "" and top > 0:
			sure -= dt
			if sure <= 0: seri = 0; bitir("Süre doldu, iş kaçtı")
	if bozuk and bozuk.ai.get("cekili", false) and arac is Tasit: bozuk.global_transform = arac.global_transform * Transform3D(Basis(), Vector3(0, 1.02, -arac.boy * .2)) # çekicinin kasasında
	isik.visible = ad != ""; hal.visible = false
	if ad != "":
		var p: Vector2 = L[i].p; var y := -1.2 if ad == "sahilguvenlik" else .02; var r := 12. if ad == "sahilguvenlik" else 4.2; isik.position = Vector3(p.x, y + 1.1, p.y); isik.scale = Vector3(r, 2.2, r)
	if yolcu.visible:
		if ad == "sahilguvenlik": yolcu.position.y = YUZER_Y + Tekne.dalga(yolcu.position.x, yolcu.position.z) # dalgayla iner kalkar, oyuncunun su_dur yüksekliği
		yolcu.adim(dt, 0)
func _tamam(s: Dictionary) -> void:
	var yol := 0.
	if i > 0: yol = L[i].p.distance_to(L[i - 1].p)
	pay += int(yol * {taksi = .55, ambulans = .8, otobus = .35, tanker = .5, mopet = .5, bisiklet = .8, motosiklet = .45, sahilguvenlik = .5, itfaiye = .9, cop_kamyonu = .5, cekici = .7, tir = .45}[ad]) + {sondur = 120, cop = 15}.get(s.ne, 20); o.ses.cal("kapi" if s.ne != "gec" else "tik", -6); i += 1
	if s.ne == "sondur" and yangin: yangin.queue_free(); yangin = null
	if s.ne == "yukle" and bozuk: bozuk.ai = {cekili = true}
	if i < L.size(): _adim(); return
	seri += 1; var hasar := clampf((hp0 - (arac.hp if arac is Tasit else 100.)) / 100., 0, .6); var bah := int(pay * .1 * mini(seri - 1, 5)); var son := int(pay * (1. - hasar)) + bah; var t := ad
	bitir("%s tamam: ₺%d%s" % [ISLER[t], son, "  (seri %d)" % seri if seri > 1 else ""], son)
func _canta(dt: float) -> void: ## yaya olayı: sahipsiz para çantası
	if secim: return
	if canta == null:
		if o.arac or o.ucak or o.suda or o.yer.x > 960 or o.yer.z < 0 or o.icm.ic != "": return
		canta_t -= dt
		if canta_t <= 0:
			var e := {ci = clampi(int(o.yer.x / 64) + [-1, 1].pick_random(), 0, 14), cj = clampi(int(o.yer.z / 64) + randi_range(-1, 1), 0, 14), u = randf() * 176, yn = 1}; o._yaya_yer(e); canta = load("res://model/paracanta.glb").instantiate(); add_child(canta); canta.position = Vector3(e.x, .16, e.z); canta.rotation.y = randf() * TAU; o.hud.yaz("Yakında sahipsiz bir çanta var, haritada ₺ işareti")
		return
	var m := Vector2(canta.position.x - o.yer.x, canta.position.z - o.yer.z).length(); hal.visible = true; hal.position = canta.position + Vector3.UP * .5; hal.scale = Vector3(.8, 1., .8)
	if m > 220: canta.queue_free(); canta = null; canta_t = 60
	elif m < 1.3 and not o.arac and not o.ucak: secim = true; o.ben.oyna("tikla", true, 1.6); o.hud.yaz("Çanta para dolu. Ne yapacaksın?")
func sec(k: int) -> void: ## 1: sende kalsın, 2: karakola teslim
	if not secim: return
	secim = false; canta.queue_free(); canta = null; canta_t = 150
	if k == 1: o.para += 1200; o.sucla(2, "₺1200 cebinde, ama biri polisi aradı"); o.ben.jest("gul"); o.jest_t = 1.8; return
	o.para += 350; o.hud.yaz("Çantayı polise bildirdin: ₺350 ödül"); o.aranma = 0; o.trafik.polis(0); o._kaydet(); o.ben.jest("sevin"); o.jest_t = 2.2
	for e in o.H: # yakındakiler alkışlar
		if e.get("kisi") and e.mod == "" and Vector2(e.x - o.yer.x, e.z - o.yer.z).length() < 16: o.tepki._mod(e, "tepki", 2.6); o.tepki._jest(e, "alkis", 2.5)
