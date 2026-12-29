class_name Market extends Node
## Market ve çanta: marketin önünde durunca "Market" düğmesi çıkar (klavye K).
## Yiyecek canı hemen doldurur. İlk yardım çantası ve benzin bidonu çantada taşınır, gerektiğinde kendiliğinden kullanılır:
## can 25'in altına düşünce ilk yardım, aracın yakıtı bitince bidon.
const MAL := [["su", "Su", 10, "can +15"], ["sandvic", "Sandviç", 30, "can +40"], ["ilkyardim", "İlk yardım çantası", 150, "çantada durur"], ["bidon", "Benzin bidonu", 90, "çantada durur"]]
var o; var Y: Array[Vector2] = []; var panel: Control; var canta := {ilkyardim = 0, bidon = 0}
func _ready() -> void:
	for u in o.plan.kurum: if u.ku == "market": Y.append(Vector2(u.x, u.z))
func yakin() -> bool:
	if o.arac or o.ucak or o.suda: return false
	if o.icm.ic == "market": return o.icm.kasa.distance_to(Vector2(o.yer.x, o.yer.z)) < 2.2
	return Y.any(func(p): return p.distance_to(Vector2(o.yer.x, o.yer.z)) < 16.)
func ilerle(_dt: float) -> void:
	if panel and not yakin(): kapat()
	if not panel and yakin() and (Input.is_action_just_pressed("galeri") or o.hud.dok.al("market")):
		if o.icm.ic == "market": ac()
		else: o.icm.gir()
	if canta.ilkyardim > 0 and o.can < 25 and o.can > 0 and o.olum <= 0: canta.ilkyardim -= 1; o.can = 100.; o.hud.yaz("İlk yardım çantası kullanıldı (%d kaldı)" % canta.ilkyardim)
	if canta.bidon > 0 and o.arac and o.arac.tip != "bisiklet" and o.arac.yakit <= 0: canta.bidon -= 1; o.arac.yakit = 30.; o.hud.yaz("Bidondaki benzin depoya döküldü (%d kaldı)" % canta.bidon)
func al(k: String) -> String:
	for m in MAL:
		if m[0] != k: continue
		if o.para < m[2]: return "Paran yetmiyor: ₺%d gerek" % m[2]
		o.para -= m[2]
		match k:
			"su": o.can = minf(100, o.can + 15)
			"sandvic": o.can = minf(100, o.can + 40)
			_: canta[k] += 1
		o.ses.cal("tik", -8); o._kaydet(); return "%s alındı" % m[1]
	return ""
func ac() -> void:
	var h = o.hud; panel = ColorRect.new(); (panel as ColorRect).color = Color(h.LAC, .9); panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); h.kok.add_child(panel)
	var k := VBoxContainer.new(); k.position = Vector2(60, 36); k.add_theme_constant_override("separation", 12); panel.add_child(k)
	k.add_child(h._l("Market  ·  ₺%d  ·  can %d" % [o.para, int(o.can)], 44, h.EMA)); k.add_child(h._l("Çantada: ilk yardım %d · bidon %d" % [canta.ilkyardim, canta.bidon], 24, h.EMA))
	for m in MAL:
		var b: Button = h._b("%s  ₺%d   (%s)" % [m[1], m[2], m[3]], func(): o.hud.yaz(al(m[0])); kapat(); ac()); b.custom_minimum_size = Vector2(560, 56); b.add_theme_font_size_override("font_size", 26); var s := StyleBoxFlat.new(); s.bg_color = Color(h.EMA, .14); s.set_corner_radius_all(5); s.content_margin_left = 14; b.add_theme_stylebox_override("normal", s); k.add_child(b)
	var c: Button = h._b("Kapat", kapat); c.position = Vector2(panel.get_viewport_rect().size.x - 300, 30); panel.add_child(c)
func kapat() -> void:
	if panel: panel.queue_free(); panel = null
