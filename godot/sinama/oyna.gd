extends Node
## Sınama: tuşlara basar gibi oynar ve ölçer
var o; var iyi := 0; var kotu := 0
func b(ad: String, k: bool, ek = "") -> void:
	print(("GEÇTİ " if k else "KALDI ") + ad + "  " + str(ek))
	if k: iyi += 1
	else: kotu += 1
func bas(t: Array, sn: float) -> void:
	for x in t: Input.action_press(x)
	var s := 0.; while s < sn: await get_tree().process_frame; s += 1. / 60
	for x in t: Input.action_release(x)
func tt(i: int, p: Vector2, d: bool) -> void:
	var e := InputEventScreenTouch.new(); e.index = i; e.position = get_viewport().get_final_transform() * p; e.pressed = d; Input.parse_input_event(e); Input.flush_buffered_events()
func dg(k: String) -> Vector2: return o.hud.dok.duzen().get(k, [Vector2(-900, -900)])[0]
func tut(L: Array, sn: float) -> void:
	for i in L.size(): tt(i, dg(L[i]), true)
	await bas([], sn)
	for i in L.size(): tt(i, Vector2(700, 300), false)
	await get_tree().process_frame
func dokunma() -> void:
	o.hud.dokun = true; for x in o.trafik.A: x.visible = false; x.ai.on = false
	for e in o.H: e.ol = 99.
	o.yer = Vector3(448, 0, 448); o.yaw = 0.; await bas([], 2.)
	await tut(["zipla"], .15); var tepe := 0.; var son := 0
	for i in 150:
		await get_tree().process_frame; tepe = maxf(tepe, o.yer.y)
		if o.yer.y > .3: son = i
	b("dokun: zıpla bir kez zıplatır", tepe > .5 and son < 70, [tepe, son]); await tut(["zipla"], .1); var t2 := 0.
	for i in 40: await get_tree().process_frame; t2 = maxf(t2, o.yer.y)
	b("dokun: ikinci kez de zıplar", t2 > .5, t2); await bas([], 1.); await tut(["kos"], .2); b("dokun: bırakınca koş kapanır", not o.hud.dok.bas("kos"))
	tt(0, dg("zipla"), true); o.hud.menu.visible = true; await bas([], .1); tt(0, dg("zipla"), false); o.hud.menu.visible = false; await bas([], .1); b("dokun: menü açılınca düğme takılmaz", o.hud.dok.par.is_empty())
	var p: Vector3 = o.yer; tt(3, Vector2(170, 600), true); var e := InputEventScreenDrag.new(); e.index = 3; e.position = get_viewport().get_final_transform() * Vector2(170, 500); e.relative = Vector2(0, -100); Input.parse_input_event(e); await bas([], 1.); tt(3, Vector2(170, 500), false); b("dokun: çubuk ileri yürütür", o.yer.z - p.z > 2, o.yer.z - p.z)
	for tip in Tasit.TIP:
		var a := Tasit.yap(tip); o.trafik.add_child(a); o.trafik.park.append(a); a.position = Vector3(445.2, 0, 60); o.yer = a.position + Vector3(a.en / 2 + .6, 0, 0); await bas([], .1); await tut(["bin"], .1); var bin: bool = o.arac == a; var z0 := a.position.z; await tut(["gaz"], 2.); var il := a.position.z - z0; var v0: float = a.v; await bas([], .3); await tut(["fren"], 2.5); var du := absf(a.v)
		await tut(["vites"], .1); z0 = a.position.z; await tut(["gaz"], 1.5); var ge := a.position.z - z0; await tut(["fren"], 1.); await tut(["vites"], .1); b("dokun: %s bin/gaz/fren/geri" % a.ad, bin and il > 4 and du < .3 and ge < -1.5, [bin, snappedf(il, .1), snappedf(v0, .1), snappedf(du, .1), snappedf(ge, .1), o.hud.dok.vites, a.hp, o.can, o.arac == a])
		if tip == "sedan":
			for oklu in [true]:
				o.hud.dok.oklu = oklu; a.v = 8; var r0 := a.rotation.y; var q := a.position; await tut(["sag"], .8); b("dokun: sağ ok sağa döndürür", sagda(q, a.position + Vector3(sin(a.rotation.y), 0, cos(a.rotation.y)) * 9, r0) > .5); o.hud.dok.oklu = false; a.v = 0
			var m := dg("simit"); tt(5, m + Vector2(0, -100), true); var g := InputEventScreenDrag.new(); g.index = 5; g.position = get_viewport().get_final_transform() * (m + Vector2(85, -50)); g.relative = Vector2(85, 50) * get_viewport().get_final_transform().get_scale(); Input.parse_input_event(g); await get_tree().process_frame; await get_tree().process_frame; b("dokun: direksiyon sağa çevrilir", o.hud.dok.simit > .3, o.hud.dok.simit); tt(5, m, false); await bas([], .5); b("dokun: direksiyon bırakınca ortalanır", absf(o.hud.dok.simit) < .01)
		await bas([], .1); a.v = 0; await tut(["bin"], .1); b("dokun: %s iner" % a.ad, o.arac == null); o.trafik.park.erase(a); a.queue_free()
	# tepkiler
	for huy in Tepki.HUY:
		var h: Dictionary = o.H[0]
		for x in ["selam", "laf", "vur"]:
			o.can = 100; o.aranma = 0; o.yer = Vector3(448, 0, 448); o.bak = 0; for y in o.H: y.ol = 99.
			h.ol = 0.; o._yaya_koy(h); h.ci = 7; h.cj = 7; h.u = 20.; h.hz = .01; await bas([], .2); Tepki.kur(h); h.huy = huy; o.yer = Vector3(h.x, .145, h.z - 1.2); o.bak = 0; await bas([], .1); var hd: bool = o.tepki.hedef == h; await tut([x], .1); var soz := ""; var mod := {}
			for i in 240:
				await get_tree().process_frame; if h.st > 0 and soz == "": soz = h.soz
				mod[h.mod] = 1
			b("tepki: %s insana %s" % [huy, x], hd and soz != "" and mod.size() > 1, [soz, mod.keys()])
	o.yer = Vector3(977, .3, 655); o.yaw = PI / 2; await bas(["ileri"], 6.); b("iskelede yürünür", o.yer.x > 985 and absf(o.yer.y - .38) < .05, o.yer); o.yer = Vector3(1000, -2, 657.2); await bas([], 1.); await tut(["zipla"], .1); b("sudan iskeleye çıkılır", o.yer.y > .3, o.yer); o.yer = Vector3(977.5, -2, 600); await bas([], .8); await tut(["zipla"], .1); b("sudan rıhtıma çıkılır", o.yer.y > .1, o.yer)
	o.yer = Vector3(1070, -2, 300); o.yaw = PI / 2; await bas(["ileri"], 1.5); b("denizde yüzer", o.suda and o.ben.klip in ["yuz_kulac", "yuz_kurbaga"], [o.ben.klip, o.yer.y]); await bas([], 2.); b("suda bekler", o.ben.klip == "su_dur"); o.yer = Vector3(448, 0, 448); await bas([], 1.); b("karada yürüyüşe döner", o.ben.klip == "" and not o.suda, o.ben.klip)
	# Gemini tur 1: araç çarpması bir kez sayılır; teknede bayılan araçtan ayrılır; kaçan ışınlanmaz
	var ca := Tasit.yap("sedan"); o.trafik.add_child(ca); o.trafik.park.append(ca); o.yer = Vector3(448, 0, 60); o.can = 100; ca.position = o.yer - Vector3(0, 0, ca.boy / 2 + .1); ca.v = 8.; await bas([], .3); b("denetim: çarpma bir kez hasar verir", o.can > 70 and o.can < 100, o.can); o.trafik.park.erase(ca); ca.queue_free()
	var kh: Dictionary = o.H[0]; kh.ol = 0.; o._yaya_koy(kh); o._yaya_yer(kh); var k0 := Vector2(kh.x, kh.z); o.tepki.kac(kh, 3.); o._yaya_yer(kh); b("denetim: kaçan yerinden sıçramaz", k0.distance_to(Vector2(kh.x, kh.z)) < .05, k0.distance_to(Vector2(kh.x, kh.z))); kh.ol = 99.
	o.ucak = o.U.filter(func(q): return q is Tekne)[0]; o.can = 0; await bas([], .2); b("denetim: teknede bayılınca iner", o.ucak == null); o.olum = .01; await bas([], .3); b("denetim: hastanede uyanır", o.can > 90 and o.olum <= 0, o.can); o.yer = Vector3(448, 0, 448)
	# Gemini tur 2: duran yaya kaçınca gerçekten uzaklaşır; bayılana vurulmaz, ₺150 bir kez kesilir; kurtarılacak yüzücü dalgayla yüzeyde kalır
	for y in o.H: y.ol = 99.
	var kc: Dictionary = o.H[1]; kc.ol = 0.; o._yaya_koy(kc); kc.ci = 7; kc.cj = 7; kc.u = 20.; kc.hz = .01; Tepki.kur(kc); o._yaya_yer(kc); kc.v = 0.; o.yer = Vector3(kc.x, .145, kc.z - 1.2); var kd0: float = o.tepki.uzak(kc); o.tepki.kac(kc, 4.); await bas([], 1.5); b("denetim2: duran yaya kaçınca uzaklaşır", o.tepki.uzak(kc) > kd0 + 3 and kc.v > 3, [snappedf(kd0, .1), snappedf(o.tepki.uzak(kc), .1), snappedf(kc.v, .1)])
	kc.ol = 0.; o._yaya_koy(kc); kc.ci = 7; kc.cj = 7; kc.u = 20.; kc.hz = .01; Tepki.kur(kc); o._yaya_yer(kc); o.yer = Vector3(kc.x, .145, kc.z - 1.); o.can = 100; o.aranma = 0; o.para = 1000; o.tepki.kavga(kc); kc.vt = 0.; await bas([], .6); var vurdu: bool = o.can < 100
	o.can = 1; o.tepki.kavga(kc); kc.vt = 0.; await bas([], .5); var cb: float = o.can; var ob: bool = o.olum > 0; o.darbe(9); await bas([], 1.5); b("denetim2: bayılana vurulmaz, kavga biter", vurdu and ob and o.can == cb and kc.mod != "kavga", [vurdu, ob, cb, o.can, kc.mod]); o.olum = .01; await bas([], .3); b("denetim2: tedavi bir kez ₺150", o.para == 850 and o.olum <= 0, o.para); kc.ol = 99.
	var gv = o.gorev; var gt = o.U.filter(func(q): return q is Tekne)[0]; gv.ad = "sahilguvenlik"; gv.arac = gt; gv.L = [{p = Vector2(1150, 420), ne = "al", y = "Yüzücüyü tekneye al"}]; gv.i = 0; gv.top = 0; gv.ayri = 0.; gv._adim(); var yk := 0.
	for i in 90: await get_tree().process_frame; yk = maxf(yk, absf(gv.yolcu.position.y - (Gorev.YUZER_Y + Tekne.dalga(gv.yolcu.position.x, gv.yolcu.position.z))))
	b("denetim2: yüzücü dalgayla yüzeyde kalır", gv.yolcu.visible and yk < .02, snappedf(yk, .001)); gv.seri = 0; gv.bitir("")
	o.yer = Vector3(448, 0, 448); await bas([], 1.); var kd: float = o.ben._kol; await bas(["ileri"], 1.); b("denetim2: dururken kollar iner, yürürken serbest", kd > .8 and o.ben._kol < .1, [snappedf(kd, .01), snappedf(o.ben._kol, .01)])
	b("denetim2: telefonda kenar yumuşatma açık", ProjectSettings.get_setting("rendering/anti_aliasing/quality/msaa_3d.mobile", 0) >= 1)
	o.yer = Vector3(300, 0, -5); o.yaw = PI; await bas(["ileri"], 3.); b("çitten geçilmez (yaya)", o.yer.z > -9.2, o.yer); o.yer = Vector3(448, 0, -4); o.yaw = PI; await bas(["ileri"], 3.); b("havaalanı girişinden geçilir", o.yer.z < -12, o.yer)
	o.yer = Vector3(448, 0, -58); o.yaw = PI; await bas(["ileri"], 2.); b("bagaj arabasının içinden geçilmez", o.yer.z > -62.4, o.yer)
	# süs hayvanları (3b): karga yaklaşınca kaçar, ördek su yüzeyinde kalır, köpek kaldırımda yürür, bina içine girmez
	var hv = o.hayvan; o.yer = Vector3(448, 0, 448); await bas([], .2); var kg: Dictionary = hv.K.filter(func(q): return q.tur == "karga")[0]; hv.koy(kg); kg.bek = 0.; var kp: Vector3 = kg.n.position; o.yer = kp + Vector3(2.5, 0, 0); o.yer.y = 0; await bas([], 1.); b("hayvan: karga yaklaşınca havalanır", kg.kac > 0 or kg.n.position.distance_to(kp) > 3, [kg.kac, snappedf(kg.n.position.distance_to(kp), .1)])
	# yeni hayvanlar (4. adım): martı süzülür, rıhtım martısı yaklaşınca uçar, köpek havlar, kedi kaçar
	var mt: Array = hv.K.filter(func(q): return q.tur == "marti"); var mtv: bool = mt.size() > 0 and mt.all(func(q): return q.ap != null and q.ap.is_playing() and q.n.position.y > 5)
	b("hayvan: martılar denizin üstünde kendi hareketiyle süzülür", mtv, mt.size())
	var rm: Dictionary = hv.K.filter(func(q): return q.tur == "rmarti")[0]; o.yer = Vector3(960, .145, 700); await bas([], .1); hv.koy(rm); rm.bek = 0.; var rp: Vector3 = rm.n.position; o.yer = rp + Vector3(-2.5, 0, 0); o.yer.y = .145; await bas([], 1.)
	b("hayvan: rıhtım martısı yaklaşınca kanat çırpıp uçar", rm.kac > 0 and rm.ap.current_animation in ["flap"] and rm.n.position.y > 1, [snappedf(rm.kac, .1), rm.ap.current_animation])
	o.yer = Vector3(448, 0, 448); await bas([], .1); var kb: Dictionary = hv.K.filter(func(q): return q.tur == "kopek")[0]; hv.koy(kb); kb.bek = 5.; await bas([], .1); o.yer = kb.n.position + Vector3(1.5, 0, 0); o.yer.y = 0; await bas([], .3)
	b("hayvan: köpek yakından geçince havlar", kb.ap.current_animation == "bark", kb.ap.current_animation)
	o.yer = Vector3(448, 0, 448); await bas([], .1); var kd_: Dictionary = hv.K.filter(func(q): return q.tur == "kedi")[0]; hv.koy(kd_); kd_.bek = 9.; var kc0: Vector3 = kd_.n.position; o.yer = kc0 + Vector3(1.2, 0, 0); o.yer.y = 0; await bas([], .8)
	b("hayvan: kedi çok yaklaşınca koşarak kaçar", kd_.ap.current_animation == "run" and kd_.n.position.distance_to(kc0) > 1.5, [kd_.ap.current_animation, snappedf(kd_.n.position.distance_to(kc0), .1)])
	o.yer = Vector3(975.4, .145, 700); var od: Dictionary = hv.K.filter(func(q): return q.tur == "ordek")[0]; od.n.position = Vector3(990, -1.1, 705); var su := 0.; for i in 60: await get_tree().process_frame; su = maxf(su, absf(od.n.position.y - (-1.18 + Tekne.dalga(od.n.position.x, od.n.position.z))))
	b("hayvan: ördek dalgayla yüzer, karaya çıkmaz", su < .02 and od.n.position.x > 978, [snappedf(su, .001), snappedf(od.n.position.x, .1)])
	o.yer = Vector3(448, 0, 448); var kk: Dictionary = hv.K.filter(func(q): return q.tur == "kopek")[0]; hv.koy(kk); kk.bek = -1.; var k0p: Vector3 = kk.n.position; var ic := 0.; for i in 120: await get_tree().process_frame; ic = maxf(ic, o.it(Vector3(kk.n.position.x, 0, kk.n.position.z), .2).distance_to(Vector3(kk.n.position.x, 0, kk.n.position.z)))
	b("hayvan: köpek kaldırımda yürür, binaya girmez", kk.n.position.distance_to(k0p) > 1.5 and ic < .01, [snappedf(kk.n.position.distance_to(k0p), .1), snappedf(ic, .01)])
	# polis denize girmez, teknedeki oyuncunun canını götürmez (ara sıra kalan "tekne iner" sınamasının nedeni)
	var pt: Tekne = o.U.filter(func(q): return q is Tekne)[0]; o.can = 100; o.yer = pt.position + Vector3(-pt.en / 2 - 2, 0, 0).rotated(Vector3.UP, pt.yon); o._bin(); pt.position = Vector3(990, pt.su, 617); o.aranma = 3; o.trafik.polis(3); var pk: Tasit = null
	for x in o.trafik.A: if x.ai.get("kovala", false): pk = x; break
	if pk: pk.position = Vector3(972, 0, 617); await bas([], 4.); b("polis denize girmez, teknedekinin canı gitmez", pk.position.x <= 974.01 and o.can > 95 and o.ucak == pt, [snappedf(pk.position.x, .1), snappedf(o.can, .1)])
	else: b("polis denize girmez (polis aracı çıkmadı)", false)
	o.aranma = 0; o.trafik.polis(0); pt.v = 0; pt.yerde = true; o._bin(); pt.position = Vector3(979.2, pt.su, 672); o.can = 100
	# Nöbetçi'nin bulduğu: rıhtım dibinde yüzerken kamera rıhtımın içine giriyordu
	var kot := 9.; var kyer := Vector3.ZERO
	for kx in [976.8, 977.1, 977.4]:
		for kp_ in [.0, .25, .5]:
			o.yer = Vector3(kx, -1.5, 640.4); o.yaw = PI / 2; o.pitch = kp_; o.serbest = 0.; await bas([], .6); var kcm: Vector3 = o.kam.global_position; var fz: float = kcm.y - o.zemin(kcm.x, kcm.z)
			if fz < kot: kot = fz; kyer = kcm
	b("kamera rıhtım dibinde yerin altına girmez", kot > -.15 or kyer.y >= -.2, [kyer, snappedf(kot, .01)]); o.yer = Vector3(448, 0, 448)
	# yakıt ve tamirci (3. adım)
	var ya := Tasit.yap("sedan"); o.trafik.add_child(ya); o.trafik.park.append(ya); ya.position = Vector3(445.2, 0, 60); ya.rotation.y = 0; o.yer = ya.position + Vector3(ya.en / 2 + .6, 0, 0); o._bin(); ya.yakit = .4; await bas(["ileri"], 3.); var bit: bool = ya.yakit <= 0; ya.v = 0.; await bas(["ileri"], 2.); b("yakıt biter, bitince araç gitmez", bit and absf(ya.v) < .5, [snappedf(ya.yakit, .01), snappedf(ya.v, .1)])
	var pp: Vector2 = o.servis.P[0]; var yy := Vector3(pp.x + 3.2, 0, pp.y); yy = o.it(yy, 1.2); ya.position = yy; ya.v = 0; ya.yakit = 20.; o.para = 1000; o.aranma = 0; await bas([], 1.); var ydk: bool = o.ben.visible and o.ben.klip == "yakit_doldur"; b("pompada sürücü inip depoyu doldurur (yakıt doldurma hareketi)", ydk, [o.ben.visible, o.ben.klip]); await bas([], 3.5); b("benzinlikte depo dolar, ücret alınır", ya.yakit >= 99.5 and o.para == 880, [snappedf(ya.yakit, .1), o.para, yy])
	var tp: Vector2 = o.servis.T[0]; var ty := Vector3.ZERO; for k in 24: ty = Vector3(tp.x + cos(k * .26) * 9, 0, tp.y + sin(k * .26) * 9); if o.it(ty, 1.2).distance_to(ty) < .01: break
	ya.position = ty; ya.v = 0; ya.hp = 50.; o.para = 1000; o.aranma = 2; o.trafik.polis(2); await bas([], .5); b("tamirci onarır, boyayıp aranmayı siler", ya.hp == 100. and o.aranma == 0 and o.para == 550, [ya.hp, o.aranma, o.para, ty])
	ya.v = 0; o._bin(); o.trafik.park.erase(ya); ya.queue_free(); o.para = 500
	# yağmur (3. adım): açılınca yağar ve yol ıslanır, kapanınca diner ve yol kurur
	var yg = o.yagmur; var sa0: float = o.saat; o.saat = 14.; yg.ayar = "acik"; yg.siddet = .9; yg.islak = .9; await bas([], .3); o._hava(); b("yağmur: yağar, yol ıslak, gök kapanır", yg.P.emitting and yg.islak > .8 and o._g == "kapali", [yg.P.emitting, o._g])
	yg.ayar = "kapali"; yg.siddet = 0.; await bas([], .3); var ik: float = yg.islak; yg.islak = 0.; await bas([], .2); b("yağmur: diner, yol yavaş kurur", not yg.P.emitting and ik > .8 and yg.islak < .01, [yg.P.emitting, snappedf(ik, .01)]); yg.ayar = "oto"; o.saat = sa0; o._hava()
	# galeri ve garaj (3. adım): araç alınır, boyanır, güçlendirilir, kayda girer
	var gr = o.garaj; o.yer = Vector3(gr.yer.x, 0, gr.yer.y + 6); o.yer = o.it(o.yer, .5); o.para = 10000; await bas([], .2); var gy: bool = gr.yakin() and o.hud.dok.duzen().has("galeri"); await tut(["galeri"], .1); var pa: bool = gr.panel != null
	gr.satin_al("sedan"); var ba = gr.benim; b("galeri: düğme çıkar, araç alınır", gy and pa and ba != null and o.para == 10000 - gr.fiyat("sedan"), [gy, pa, o.para])
	if ba:
		o.yer = ba.position + Vector3(0, 0, ba.en / 2 + .6).rotated(Vector3.UP, ba.rotation.y); o._bin(); await bas([], .2); var a0: float = ba.acc; var c0: Color = ba.renk_; var p0: int = o.para; gr.ac(); gr._ode(gr.MOTOR[0], func(): gr.guclendir(ba, 1, 0); return ""); gr._ode(gr.BOYA, func(): ba.boya(Color(.1, .5, .2)); return ""); gr.kapat()
		b("garaj: motor güçlenir, araç boyanır, ücret alınır", ba.guc == 1 and ba.acc > a0 and ba.renk_ != c0 and o.para == p0 - gr.MOTOR[0] - gr.BOYA, [ba.guc, snappedf(ba.acc, .1), o.para])
		var gk: Dictionary = gr.kayit(); b("garaj: kendi aracın kayda girer", gk.get("tip") == "sedan" and gk.get("guc") == 1 and absf(gk.renk[1] - .5) < .01, gk)
		ba.v = 0; o._bin(); await bas([], .1); o.trafik.park.erase(ba); ba.queue_free(); gr.benim = null
	o.para = 500
	# market ve çanta (3. adım), kayıt geri yükleme
	var mk = o.market; var mp: Vector2 = mk.Y[0]; o.yer = o.it(Vector3(mp.x, 0, mp.y + 8), .5); o.para = 1000; o.can = 50; mk.canta = {ilkyardim = 0, bidon = 0}; await bas([], .2); var my: bool = mk.yakin() and o.hud.dok.duzen().has("market")
	mk.al("sandvic"); mk.al("ilkyardim"); mk.al("bidon"); b("market: düğme çıkar, yiyecek can verir, çantaya girer", my and o.can >= 90 and o.can < 91 and mk.canta.ilkyardim == 1 and mk.canta.bidon == 1 and o.para == 730, [my, o.can, mk.canta, o.para])
	o.can = 10; await bas([], .2); b("çanta: can azalınca ilk yardım kendiliğinden", o.can >= 99.9 and mk.canta.ilkyardim == 0, [o.can, mk.canta])
	var mb := Tasit.yap("sedan"); o.trafik.add_child(mb); o.trafik.park.append(mb); mb.position = Vector3(445.2, 0, 60); o.yer = mb.position + Vector3(mb.en / 2 + .6, 0, 0); o._bin(); mb.yakit = 0.; await bas([], .2); b("çanta: yakıt bitince bidon kendiliğinden", mb.yakit == 30. and mk.canta.bidon == 0, [mb.yakit, mk.canta])
	mb.v = 0; o._bin(); o.trafik.park.erase(mb); mb.queue_free()
	mk.canta = {ilkyardim = 2, bidon = 1}; o.para = 4321; o.garaj.koy("suv", Color(.2, .3, .4), 2, 1); o._kaydet(); o.garaj.benim.queue_free(); o.trafik.park.erase(o.garaj.benim); o.garaj.benim = null; mk.canta = {ilkyardim = 0, bidon = 0}; o.para = 0; o._yukle(); var gb = o.garaj.benim
	b("kayıt: para, çanta ve kendi araç geri gelir", o.para == 4321 and mk.canta.ilkyardim == 2 and gb != null and gb.tip == "suv" and gb.guc == 2 and gb.tut == 1, [o.para, mk.canta, gb.tip if gb else null])
	if gb: o.trafik.park.erase(gb); gb.queue_free(); o.garaj.benim = null
	mk.canta = {ilkyardim = 0, bidon = 0}; o.para = 500; o.can = 100; o._kaydet()
	# ayarlar kalıcı: seçilen değer uygulanır ve dosyaya yazılır
	var hu = o.hud; var ay0: Dictionary = hu.AYAR.duplicate(); hu._secildi(func(i): o.yagmur.ayar = ["oto", "acik", "kapali"][i], 2, "hava"); hu._secildi(func(i): o.kam_hiz = [.6, 1., 1.5][i], 2, "kamera"); hu.AYAR = {}; hu._ayar_oku()
	b("ayarlar: seçilir, kaydedilir, geri okunur", o.yagmur.ayar == "kapali" and o.kam_hiz == 1.5 and int(hu.AYAR.get("hava", -1)) == 2 and int(hu.AYAR.get("kamera", -1)) == 2, hu.AYAR)
	hu.AYAR = ay0; hu._ayar_yaz("hava", int(ay0.get("hava", 0))); hu._ayar_yaz("kamera", int(ay0.get("kamera", 1))); o.yagmur.ayar = "oto"; o.kam_hiz = 1.
	# iç mekân: markete girilir, kasada panel açılır, raflar ve duvar geçilmez, kapıdan çıkılır
	var im = o.icm; var mq: Vector2 = o.market.Y[0]; o.yer = o.it(Vector3(mq.x, 0, mq.y + 8), .5); var dis: Vector3 = o.yer; await bas([], .2); await tut(["market"], .1); var girdi: bool = im.ic == "market" and o.yer.distance_to(Icmekan.O) < 6
	o.yer = Vector3(im.kasa.x, .145, im.kasa.y - 1.3); o.para = 100; await bas([], .2); await tut(["market"], .1); var kpn: bool = o.market.panel != null; o.market.kapat()
	o.yer = Icmekan.O + Vector3(-2.8, .145, 2.); o.yaw = PI / 2; await bas(["ileri"], 2.); var rf: bool = o.yer.x < Icmekan.O.x - 2.8 + .1 or o.yer.x > Icmekan.O.x - 1.4 + .4
	o.yer = Icmekan.O + Vector3(-5, .145, 0); o.yaw = -PI / 2; await bas(["ileri"], 3.); var dv: bool = o.yer.x > Icmekan.O.x - Icmekan.G
	b("iç mekân: girilir, kasada panel açılır, raf ve duvar geçilmez", girdi and kpn and dv and o.zemin(o.yer.x, o.yer.z) == .145, [girdi, kpn, rf, dv, o.yer])
	o.yer = Icmekan.O + Vector3(0, .145, Icmekan.D - 1.5); o.yaw = 0.
	for q in 40:
		await bas(["ileri"], .05)
		if im.ic == "": break
	var cikti: bool = im.ic == "" and o.yer.distance_to(dis) < 6.; var cy: Vector3 = o.yer; var ci: String = im.ic
	if im.ic != "": im.cik()
	b("iç mekân: kapıdan çıkılır, dışarıda kalınan yere dönülür", cikti, [ci, cy])
	o.para = 500
	var cs := Tasit.yap("sedan"); o.trafik.add_child(cs); o.trafik.park.append(cs); cs.position = Vector3(300, 0, -2); cs.rotation.y = PI; o.yer = cs.position + Vector3(cs.en / 2 + .6, 0, 0); o._bin(); await bas(["ileri"], 3.); b("çitten geçilmez (araç)", o.arac == cs and cs.position.z > -9.5, cs.position); cs.v = 0; o._bin(); o.trafik.park.erase(cs); cs.queue_free()
	for e2 in o.H: e2.ol = .01
	o.can = 100; o.aranma = 0
func isler() -> void:
	for u in o.U:
		if not u is Tekne: continue
		o.can = 100; o.hud.dokun = true; o.yer = u.position + Vector3(-u.en / 2 - 2, 0, 0).rotated(Vector3.UP, u.yon); o._bin(); var z0: Vector3 = u.position; u.position.x += 60; z0 = u.position; await tut(["gaz"], 9.); var yl: float = z0.distance_to(u.position); var r0: float = u.yon; await bas(["sag", "ileri"], 3.); b("tekne: %s yürür, sağa döner" % u.ad, o.ucak == u and yl > 7 and angle_difference(r0, u.yon) < -.02, [snappedf(yl, .1), snappedf(u.v, .1), snappedf(angle_difference(r0, u.yon), .01)])
		u.yon = -PI / 2; await bas(["ileri"], 25.); b("tekne: %s karaya çıkmaz" % u.ad, u.position.x > 976, u.position); u.v = 0; u.yerde = true; o._bin(); b("tekne: %s iner" % u.ad, o.ucak == null, o.yer); u.position = Vector3(1300 + o.U.find(u) * 60, u.su, -300)
	# yeni tekneler (4. adım): jetskide sürücü görünür, sürat teknesinin pervanesi döner
	var js: Tekne = o.U.filter(func(q): return q is Tekne and q.tip == "jetski")[0]; js.position = Vector3(1300, js.su, -260); o.yer = js.position + Vector3(-1.5, 0, 0); o._bin(); await bas([], .3); var jg: bool = o.ucak == js and o.ben.visible and o.ben.global_position.distance_to(js.global_position) < 1.5; js.v = 0; js.yerde = true; o._bin()
	b("tekne: jetskide sürücü görünür ve üstünde oturur", jg, [o.ucak == js, snappedf(o.ben.global_position.distance_to(js.global_position), .01)])
	var st: Tekne = o.U.filter(func(q): return q is Tekne and q.tip == "surat_teknesi")[0]; var pb: Basis = st.perv[0].transform.basis; st.v = 8.; st.uc(.1, 0., 0., 0., 0., func(_a): return false); b("tekne: sürat teknesinin pervanesi döner", st.perv.size() == 1 and not st.perv[0].transform.basis.is_equal_approx(pb), st.perv.size()); st.v = 0.
	# yeni hareketler (4. adım): iki kütüphanede de var; binme, inme, suya giriş, durup jest, teslim olma
	var hy := []
	for f in DirAccess.get_files_at("res://model/y/hareketler"):
		if f.ends_with(".glb"):
			for c in ["e", "k"]: if not (load("res://insan/hareket_%s.res" % c) as AnimationLibrary).has_animation(f.get_basename()) or not Kisi._olc[c].has(f.get_basename()): hy.append([c, f])
	b("hareket: 20 yeni hareket bizim iskelete aktarılmış", hy.is_empty(), hy)
	var bn := Tasit.yap("sedan"); o.trafik.add_child(bn); o.trafik.park.append(bn); bn.position = Vector3(445.2, 0, 60); bn.rotation.y = 0.; o.yer = bn.position + Vector3(bn.en / 2 + .6, 0, 0); o._bin(); await bas([], .3); var bk: Array = [o.ben.visible, o.ben.klip]; await bas([], 1.); var gz: bool = not o.ben.visible
	bn.v = 0; o._bin(); await bas([], .1); b("araç: binerken binme, inerken inme hareketi", bk == [true, "arabaya_bin"] and gz and o.ben.klip == "arabadan_in", [bk, gz, o.ben.klip]); o.trafik.park.erase(bn); bn.queue_free(); await bas([], 1.2)
	o.yer = Vector3(973.8, .145, 712); o.yaw = PI / 2; o.bak = PI / 2; var sk := []; for q in 70:
		await bas(["ileri"], 1. / 60)
		if not o.ben.klip in sk: sk.append(o.ben.klip)
	b("su: rıhtımdan suya girerken atlama hareketi", sk.any(func(q): return q in ["suya_atla", "dalis", "yuzustu"]) and o.suda, sk)
	o.yer = Vector3(448, 0, 448); await bas([], .3); var jy = null; var j0 = null
	for e in o.H: if e.mod == "" and e.ol <= 0: j0 = e; break
	if j0:
		for q in 8:
			o.yer = Vector3(j0.x + 2.5, .145, j0.z); await bas([], .25)
			if j0.get("kisi") and j0.mod == "": jy = j0; break
	if jy: o.tepki.bekle(jy); await bas([], .6)
	b("yaya: ara sıra durup telefona bakar ya da kollarını bağlar", jy != null and jy.kisi != null and jy.kisi.klip in ["telefon", "mesaj", "kolbagli", "bakin", "dinle"] and jy.v < .5, [jy.kisi.klip if jy and jy.kisi else "", jy.v if jy else -1.])
	if jy: jy.mt = 0.
	var pc: Tasit = o.trafik.A.filter(func(c): return c.ai.get("polis", false))[0]; o.yer = Vector3(448, .145, 448); pc.visible = true; pc.position = o.yer + Vector3(4, 0, 0); pc.v = 0.; o.aranma = 2; o.para = 1000; await bas([], 2.2)
	b("polis: aranırken polis yanında durursan teslim olursun", o.aranma == 0 and o.para == 760 and o.ben.klip == "teslim_ol", [o.aranma, o.para, o.ben.klip]); pc.visible = false; pc.ai.on = false; o.para = 500; await bas([], 1.)
	# yeni insanlar (4. adım): 14 tür yerinde; yakındayken hareket eder, yürüyen yürür, oturan kalkmaz, uzakta durur
	var sk4 = o.sakin; var tr4 := {}; for h in sk4.S: tr4[h.tur] = true
	o.yer = Vector3(100, .145, 900); await bas([], .3); var bos4: int = sk4.yuklu() # uzaktakiler belleğe yüklenmez
	var yy4: Dictionary = sk4.S.filter(func(h): return h.kip == "yuru")[0]; o.yer = yy4.p + Vector3(0, 0, 4); await bas([], .2); var y04: Vector3 = yy4.n.position; var ot4: Dictionary = sk4.S.filter(func(h): return h.kip == "otur")[0]
	await bas([], 1.5); var yu4: float = yy4.n.position.distance_to(y04); var ca4: bool = yy4.ap.is_playing() and yy4.ap.current_animation in ["yuru", "dur", "telefon", "bakin"]
	o.yer = ot4.p + Vector3(0, 0, 4); await bas([], 3.); var ok4: bool = ot4.ap.current_animation == "bankta_otur" and ot4.ap.current_animation_position < 4.3
	var ot4n: Node3D = ot4.n; o.yer = ot4.p + Vector3(0, 0, 120); await bas([], .2); var uz4: bool = not ot4.ap.active
	o.yer = Vector3(100, .145, 900); await bas([], .3); uz4 = uz4 and ot4.n == null and not is_instance_valid(ot4n) and sk4.yuklu() <= bos4
	o.yer = ot4.p + Vector3(0, 0, 4); await bas([], .3); uz4 = uz4 and ot4.n != null and ot4.ap.current_animation == "bankta_otur"
	b("insan: 14 yeni insan yerinde, yürüyen yürür, bankta oturan kalkmaz, uzakta durur, çok uzaktakiler bellekten atılır ve dönünce gelir", tr4.size() == 14 and bos4 == 0 and yu4 > .8 and ca4 and ok4 and uz4, [tr4.size(), bos4, snappedf(yu4, .1), ca4, ok4, uz4])
	# APK'ya girmeyen dosyaya bağlı sahne kalmasın (6. APK'da dunya.scn, dışarıda bırakılan kargokutu.glb yüzünden yüklenemedi)
	var cf4 := ConfigFile.new(); cf4.load("res://export_presets.cfg"); var dis4: PackedStringArray = []
	for f4 in str(cf4.get_value("preset.0", "exclude_filter", "")).split(","):
		if f4.strip_edges() != "":
			dis4.append(f4.strip_edges())
	var bak4 := ["res://veri/dunya.scn", "res://ana.tscn", "res://giris.tscn"]; var gor4 := {}; var eks4 := []
	var rx4 := RegEx.create_from_string("\"(res://[^\"%]+\\.(glb|tscn|scn|res|webp|png|jpg|ogv|wav|ogg|tres))\""); var da4 := DirAccess.open("res://kod")
	for g4 in da4.get_files():
		if g4.ends_with(".gd"):
			for m4 in rx4.search_all(FileAccess.get_file_as_string("res://kod/" + g4)):
				bak4.append(m4.get_string(1))
			for m4 in RegEx.create_from_string("\"res://([a-z0-9_/]+)/%s\\.([a-z0-9]+)\"").search_all(FileAccess.get_file_as_string("res://kod/" + g4)):
				if m4.get_string(1) != "model": # model/%s türleri aşağıda tek tek eklenir
					for f4 in DirAccess.get_files_at("res://" + m4.get_string(1)):
						if f4.get_extension() == m4.get_string(2): bak4.append("res://%s/%s" % [m4.get_string(1), f4])
			for m4 in RegEx.create_from_string("_model\\(\"([a-z0-9_/]+)\"").search_all(FileAccess.get_file_as_string("res://kod/" + g4)):
				bak4.append("res://model/%s.glb" % m4.get_string(1))
			for m4 in RegEx.create_from_string("_ekle\\(\"[a-z]+\", \"([a-z0-9_/]+)\"").search_all(FileAccess.get_file_as_string("res://kod/" + g4)):
				bak4.append("res://%s.glb" % m4.get_string(1))
	for t4 in Tasit.TIP.keys() + Ucak.TIP.keys() + Tekne.DTIP.keys():
		bak4.append("res://model/%s.glb" % t4)
	while bak4.size():
		var y4: String = bak4.pop_back()
		if gor4.has(y4): continue
		gor4[y4] = true; var r4 := y4.trim_prefix("res://")
		for f4 in dis4:
			if r4.matchn(f4) or y4.matchn(f4): eks4.append(r4 + " <- " + f4)
		if ResourceLoader.exists(y4):
			for d4 in ResourceLoader.get_dependencies(y4):
				bak4.append(d4.get_slice("::", d4.get_slice_count("::") - 1))
	b("apk: oyunun yüklediği hiçbir dosya APK dışında bırakılmamış", eks4.is_empty() and gor4.size() > 200, [gor4.size(), eks4.slice(0, 4)])
	# yeni yapılar (4. adım): hangar, terminal, fener ve büfenin içine yürünmez
	var yi := []
	for e in Ayrinti.YAPI:
		if not Ayrinti.OLCU.has(e[0]): continue
		var yp: Vector3 = Ayrinti.yapi_yer(e); var ic: Vector3 = o.it(Vector3(yp.x, 0, yp.z), .3)
		if Vector2(ic.x - yp.x, ic.z - yp.z).length() < .2: yi.append(e[0])
	b("yapı: yeni binaların ve eşyaların içine girilmez", yi.is_empty(), yi)
	# yeni araçlar (4. adım): kurulur, tekerleri ayrı, yere basar, döner
	var yk4 := []
	for g in Tasit.YENI:
		var a := Tasit.yap(g); o.add_child(a); var alt := 9.; for t in a.teker: alt = minf(alt, t.position.y - a.r)
		var t0: Basis = a.teker[0].transform.basis if a.teker.size() else Basis(); a.v = 6; a.gorsel(.1); var dn4: bool = a.teker.size() > 0 and not a.teker[0].transform.basis.is_equal_approx(t0)
		if a.teker.size() < 2 or absf(alt) > .06 or not dn4 or a.boy < 1.5: yk4.append([g, a.teker.size(), snappedf(alt, .01), dn4])
		a.queue_free()
	b("araç: 10 yeni araç kurulur, tekerleri yere basar ve döner", yk4.is_empty(), yk4)
	for g in ["taksi", "ambulans", "otobus", "tanker", "mopet", "bisiklet", "modern_ambulans", "sehir_otobusu", "dolmus", "kurye_motoru", "itfaiye", "cop_kamyonu", "cekici", "tir"]:
		var a := Tasit.yap(g); o.trafik.add_child(a); o.trafik.park.append(a); a.position = Vector3(445.2, 0, 60); o.yer = a.position + Vector3(a.en / 2 + .6, 0, 0); o._bin(); await bas([], .1); await tut(["isbas"], .1); var bs: bool = o.gorev.ad == Gorev.KAR.get(g, g); var p0: int = o.para; var n := 0; var yg4: bool = o.gorev.yangin != null; var ck := false
		while o.gorev.ad != "" and n < 14:
			var h: Vector2 = o.gorev.L[o.gorev.i].p; a.position = Vector3(h.x, 0, h.y); a.v = 0; n += 1; await bas([], 4.6 if g == "itfaiye" else 2.2)
			if o.gorev.bozuk and o.gorev.bozuk.ai.get("cekili", false): ck = o.gorev.bozuk.global_position.distance_to(a.global_position) < a.boy
		var ek := true
		if g == "itfaiye": ek = yg4 and o.gorev.yangin == null
		if g == "cekici": ek = ck and o.gorev.bozuk == null
		b("iş: %s biter ve öder" % a.ad, bs and o.para > p0 and ek, [n, o.para - p0, ek]); a.v = 0; o._bin(); o.trafik.park.erase(a); a.queue_free()
	o.yer = Vector3(448, 0.145, 448); o.gorev.canta_t = .1; await bas([], .4); var ct = o.gorev.canta; b("çanta belirir", ct != null)
	if ct: o.yer = ct.position; await bas([], .3); var pp: int = o.para; await tut(["teslim"], .1); b("çanta teslim edilir", o.para > pp and o.gorev.canta == null)
	o.can = 100; o.aranma = 0
func sagda(p0: Vector3, p1: Vector3, y: float) -> float: return (p1 - p0).dot(Vector3(-cos(y), 0, sin(y)))
func _ready() -> void:
	o = load("res://ana.tscn").instantiate(); add_child(o); await get_tree().process_frame; o.basla = true; o.hud.menu.visible = false
	for y in [0., 1.2, PI, -2.]:
		for x in o.trafik.A: x.visible = false; x.ai.on = false
		o.yer = Vector3(448, 0, 448); o.yaw = y; o.can = 100; var p: Vector3 = o.yer; await bas(["ileri"], .8); b("yaya ileri", (o.yer - p).dot(Vector3(sin(y), 0, cos(y))) > .8); o.yaw = y; p = o.yer; await bas(["sag"], .8); b("yaya sağ", sagda(p, o.yer, y) > .5, sagda(p, o.yer, y))
	o.yer = Vector3(902.4, 0, 402); await get_tree().process_frame; o._bin(); b("arabaya bin", o.arac != null)
	var a = o.arac; a.position = Vector3(954, 0, 80); a.rotation.y = 0; o.serbest = 0; var p1: Vector3 = a.position; await bas(["ileri"], 3.); b("araç ileri gider", a.position.z > p1.z + 25, a.v); var r0: float = a.rotation.y; p1 = a.position; await bas(["ileri", "sag"], .7); b("sağ tuşu sağa döndürür", sagda(p1, a.position, r0) > .3, sagda(p1, a.position, r0)); r0 = a.rotation.y; p1 = a.position; await bas(["ileri", "sol"], .9); b("sol tuşu sola döndürür", sagda(p1, a.position, r0) < -.2); await bas(["fren"], 2.5); b("fren durdurur / geri", a.v < 1, a.v); a.v = 0; o._bin(); b("arabadan in", o.arac == null)
	a.rotation.y = -PI / 2; o.yer = a.position + Vector3(1.5, 0, 0); o._bin(); a.position = Vector3(920, 0, 448); a.rotation.y = PI; await bas(["ileri"], 6.); b("binanın içinden geçmez", o.it(a.position, .5).distance_to(a.position) < .3); a.v = 0; o._bin()
	await isler()
	for u in o.U:
		if u is Tekne: continue
		o.can = 100; o.yer = u.position + Vector3(2, 0, 0); o._bin(); if o.ucak != u: b(u.ad + " binilir", false); continue
		u.position = Vector3(120, 0, -118); u.yon = PI / 2; var y0: float = u.position.y
		if u.tur == 0: await bas(["gaz"], 9.); await bas(["gaz", "ileri"], 3.)
		else: await bas(["gaz"], 3.); await bas(["ileri"], 3.)
		b(u.ad + " havalanır", u.position.y > y0 + 4, u.position.y); var d0: float = u.yon; var q: Vector3 = u.position; await bas(["sag"], 2.); b(u.ad + " sağa döner", sagda(q, u.position + Vector3(sin(u.yon), 0, cos(u.yon)) * 20, d0) > 0); u.position.y = o.zemin(u.position.x, u.position.z); u.yerde = true; u.h = Vector3.ZERO; u.gaz = 0; o._bin()
	await dokunma()
	for x in o.trafik.A: if not x.ai.get("polis", false): o.trafik.dog(x)
	o.yer = Vector3(480, 0, 480); var don := {}; for x in o.trafik.A: if x.visible: don[x] = x.position
	await bas([], 40.); var hr := 0; var cak := 0; for x in don: if is_instance_valid(x) and x.position.distance_to(don[x]) > 5: hr += 1
	for x in o.trafik.A: for z in o.trafik.A: if x != z and x.visible and z.visible and x.position.distance_to(z.position) < 2.: cak += 1
	# aynı adlı ikiz düğüm telefonda ekran okuyucu parçasını çökertip oyunu kapatıyordu (6.–12. APK)
	var iki := []
	for dg in get_tree().root.find_children("*", "", true, false):
		if dg.get_parent().get_node_or_null(NodePath(dg.name)) != dg: iki.append(str(dg.name))
	b("düğüm ağacında aynı adlı ikiz yok, ekran okuyucu parçası kapalı", iki.is_empty() and ProjectSettings.get_setting("accessibility/general/accessibility_support") == 2, iki.slice(0, 6))
	b("trafik akıyor", hr > don.size() * .7, "%d/%d" % [hr, don.size()]); b("araçlar iç içe değil", cak == 0, cak); print("SONUÇ ", iyi, " geçti, ", kotu, " kaldı"); get_tree().quit()
