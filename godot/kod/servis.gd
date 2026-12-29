class_name Servis extends Node
## Benzinlik ve tamirci. Araçta yakıt azalır, bitince gaz çalışmaz. Pompaya yanaşıp durunca depo dolar (₺/yüzde).
## Tamirciye girip durunca araç onarılır; aranıyorsan araç boyanır ve polis izini kaybeder.
const TUKET := .025 # metre başına yüzde: dolu depo yaklaşık 4 km
const LITRE := 1.5 # yüzde başına ₺
const BOYA_UCRET := 250
var o; var P: Array[Vector2] = []; var T: Array[Vector2] = []; var _t := 0.; var _odenen := 0.; var _durum := ""
func _ready() -> void:
	for e in JSON.parse_string(FileAccess.get_file_as_string("res://esya/ek.json")).pompa: P.append(Vector2(e.x, e.z))
	for u in o.plan.kurum: if u.ku == "tamirci": T.append(Vector2(u.x, u.z))
static func yakitsiz(a) -> bool: return a.tip != "bisiklet" and a.yakit <= 0
func tuket(a, dt: float) -> void:
	if a.tip == "bisiklet": return
	var once: float = a.yakit; a.yakit = maxf(0, a.yakit - absf(a.v) * dt * TUKET * (1.4 if a.kutle > 2 else 1.))
	if once > 15 and a.yakit <= 15: o.hud.yaz("Yakıt azaldı, benzinliğe uğra (haritada Y)")
	if once > 0 and a.yakit <= 0: o.hud.yaz("Yakıt bitti. Aracı it ya da yenisini bul")
func ilerle(dt: float) -> void:
	var a = o.arac
	if a == null or a.tip == "bisiklet": _durum = ""; return
	var q := Vector2(a.position.x, a.position.z); var dur := absf(a.v) < 1.
	if dur and a.yakit < 99.5 and P.any(func(p): return p.distance_to(q) < 5.5):
		if _durum != "yakit": _durum = "yakit"; _odenen = 0.
		var al := minf(minf(100. - a.yakit, 25. * dt), o.para / LITRE - _odenen / LITRE)
		if al <= 0: o.hud.yaz("Paran yetmiyor"); _durum = "bitti"; return
		a.yakit += al; _odenen += al * LITRE
		if a.yakit >= 99.5: a.yakit = 100.; o.para -= int(ceil(_odenen)); o.hud.yaz("Depo doldu: ₺%d" % int(ceil(_odenen))); o.ses.cal("tik", -8); _durum = "bitti"; o._kaydet()
		return
	if _durum == "yakit": o.para -= int(ceil(_odenen)); o.hud.yaz("Yakıt alındı: ₺%d" % int(ceil(_odenen))); _durum = ""
	if dur and T.any(func(p): return p.distance_to(q) < 16.):
		if _durum == "tamir": return
		if a.hp < 99 or o.aranma > 0:
			var u := int((100. - a.hp) * 4) + (BOYA_UCRET if o.aranma > 0 else 0)
			if o.para < u: o.hud.yaz("Tamir ₺%d, paran yetmiyor" % u); _durum = "tamir"; return
			o.para -= u; a.hp = 100.; var t := "Araç onarıldı: ₺%d" % u
			if o.aranma > 0: a.boya(Tasit.BOYA.pick_random()); o.aranma = 0; o.trafik.polis(0); t = "Araç boyandı, polis izini kaybetti: ₺%d" % u
			o.hud.yaz(t); o.ses.cal("kapi", -6); o._kaydet()
		_durum = "tamir"
	elif _durum == "tamir" or _durum == "bitti": _durum = ""
