class_name Garaj extends Node
## Oto galeri ve garaj: galerinin önünde durunca "Galeri" düğmesi çıkar (klavye K).
## Araç satın alınır (kendi aracın kayda girer, açılışta galerinin önünde bekler), aracın boyanır, motoru ve tutuşu güçlendirilir.
const FIYAT_BOL := 4 # TIP fiyatının dörtte biri
const BOYA := 300; const MOTOR := [900, 1600, 2600]; const TUTUS := [600, 1100, 1800]
var o; var yer := Vector2(672, 416); var panel: Control; var benim: Tasit = null
func yakin() -> bool:
	var p: Vector3 = o.arac.position if o.arac else o.yer
	return not o.ucak and Vector2(p.x, p.z).distance_to(yer) < 20. and (o.arac == null or absf(o.arac.v) < 1.)
func ilerle(_dt: float) -> void:
	if panel and not yakin(): kapat()
	if not panel and yakin() and (Input.is_action_just_pressed("galeri") or o.hud.dok.al("galeri")): ac()
func fiyat(t: String) -> int: return int(Tasit.TIP[t][5]) / FIYAT_BOL
func satilik() -> Array: return Tasit.TIP.keys().filter(func(t): return Tasit.TIP[t].size() > 5 and int(Tasit.TIP[t][5]) > 0)
func ac() -> void:
	var h = o.hud; panel = ColorRect.new(); (panel as ColorRect).color = Color(h.LAC, .9); panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); h.kok.add_child(panel)
	var k := VBoxContainer.new(); k.position = Vector2(60, 36); k.add_theme_constant_override("separation", 10); panel.add_child(k)
	k.add_child(h._l("Oto galeri  ·  ₺%d" % o.para, 44, h.EMA))
	var a: Tasit = o.arac
	if a and a.tip in satilik():
		k.add_child(h._l("%s  ·  motor %d/3  ·  tutuş %d/3" % [a.ad, a.guc, a.tut], 24, h.EMA)); var r := HBoxContainer.new(); r.add_theme_constant_override("separation", 10); k.add_child(r)
		r.add_child(_d("Boya  ₺%d" % BOYA, func(): _ode(BOYA, func(): a.boya(Tasit.BOYA.pick_random()); return "Araç boyandı")))
		if a.guc < 3: r.add_child(_d("Motor +1  ₺%d" % MOTOR[a.guc], func(): _ode(MOTOR[a.guc], func(): guclendir(a, 1, 0); return "Motor güçlendi")))
		if a.tut < 3: r.add_child(_d("Tutuş +1  ₺%d" % TUTUS[a.tut], func(): _ode(TUTUS[a.tut], func(): guclendir(a, 0, 1); return "Tutuş arttı")))
	k.add_child(h._l("Satılık araçlar", 26, h.EMA)); var g := GridContainer.new(); g.columns = 3; g.add_theme_constant_override("h_separation", 10); g.add_theme_constant_override("v_separation", 8); k.add_child(g)
	for t in satilik(): g.add_child(_d("%s  ₺%d" % [Tasit.TIP[t][0], fiyat(t)], func(): satin_al(t)))
	var c: Button = h._b("Kapat", kapat); c.position = Vector2(panel.get_viewport_rect().size.x - 300, 30); panel.add_child(c)
func _d(t: String, f: Callable) -> Button: var b: Button = o.hud._b(t, f); b.custom_minimum_size = Vector2(360, 54); b.add_theme_font_size_override("font_size", 24); var s := StyleBoxFlat.new(); s.bg_color = Color(o.hud.EMA, .14); s.set_corner_radius_all(5); s.content_margin_left = 14; b.add_theme_stylebox_override("normal", s); return b
func kapat() -> void:
	if panel: panel.queue_free(); panel = null
func _ode(u: int, f: Callable) -> void:
	if o.para < u: o.hud.yaz("Paran yetmiyor: ₺%d gerek" % u); return
	o.para -= u; o.hud.yaz(f.call()); o.ses.cal("kapi", -6); o._kaydet(); kapat(); ac()
func guclendir(a: Tasit, m: int, t: int) -> void:
	for i in m: a.guc += 1; a.acc *= 1.12; a.top *= 1.06
	for i in t: a.tut += 1; a.tutus *= 1.1
func satin_al(t: String) -> void:
	var u := fiyat(t)
	if o.para < u: o.hud.yaz("Paran yetmiyor: ₺%d gerek" % u); return
	o.para -= u; koy(t, null, 0, 0); o.hud.yaz("%s senin! Galerinin önünde" % Tasit.TIP[t][0]); o.ses.cal("kapi", -6); o._kaydet(); kapat()
## kendi aracını galerinin önüne koyar (eskisi varsa satılmış sayılır, yerine yenisi gelir)
func koy(t: String, renk, guc: int, tut: int) -> Tasit:
	if benim and is_instance_valid(benim) and benim != o.arac: o.trafik.park.erase(benim); benim.queue_free()
	benim = Tasit.yap(t, renk); o.add_child(benim); o.trafik.park.append(benim); var p: Vector3 = o.it(Vector3(yer.x - 6, 0, yer.y + 12), 1.4); benim.position = p; benim.rotation.y = PI / 2; benim.benim = true; guclendir(benim, guc, tut); o._far(benim, false); return benim
func kayit() -> Dictionary:
	if benim == null or not is_instance_valid(benim): return {}
	var c: Color = benim.renk_; return {tip = benim.tip, renk = [c.r, c.g, c.b], guc = benim.guc, tut = benim.tut}
func yukle(k: Dictionary) -> void:
	if k.has("tip") and Tasit.TIP.has(k.tip): koy(k.tip, Color(k.renk[0], k.renk[1], k.renk[2]) if k.has("renk") else null, int(k.get("guc", 0)), int(k.get("tut", 0)))
