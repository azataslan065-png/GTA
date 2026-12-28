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
func sagda(p0: Vector3, p1: Vector3, y: float) -> float: return (p1 - p0).dot(Vector3(-cos(y), 0, sin(y)))
func _ready() -> void:
	o = load("res://ana.tscn").instantiate(); add_child(o); await get_tree().process_frame; o.basla = true; o.hud.menu.visible = false
	for y in [0., 1.2, PI, -2.]:
		for x in o.trafik.A: x.visible = false; x.ai.on = false
		o.yer = Vector3(448, 0, 448); o.yaw = y; o.can = 100; var p: Vector3 = o.yer; await bas(["ileri"], .8); b("yaya ileri", (o.yer - p).dot(Vector3(sin(y), 0, cos(y))) > .8); o.yaw = y; p = o.yer; await bas(["sag"], .8); b("yaya sağ", sagda(p, o.yer, y) > .5, sagda(p, o.yer, y))
	o.yer = Vector3(902.4, 0, 402); await get_tree().process_frame; o._bin(); b("arabaya bin", o.arac != null)
	var a = o.arac; a.position = Vector3(954, 0, 80); a.rotation.y = 0; o.serbest = 0; var p1: Vector3 = a.position; await bas(["ileri"], 3.); b("araç ileri gider", a.position.z > p1.z + 25, a.v); var r0: float = a.rotation.y; p1 = a.position; await bas(["ileri", "sag"], .7); b("sağ tuşu sağa döndürür", sagda(p1, a.position, r0) > .3, sagda(p1, a.position, r0)); r0 = a.rotation.y; p1 = a.position; await bas(["ileri", "sol"], .9); b("sol tuşu sola döndürür", sagda(p1, a.position, r0) < -.2); await bas(["fren"], 2.5); b("fren durdurur / geri", a.v < 1, a.v); a.v = 0; o._bin(); b("arabadan in", o.arac == null)
	a.rotation.y = -PI / 2; o.yer = a.position + Vector3(1.5, 0, 0); o._bin(); a.position = Vector3(920, 0, 448); a.rotation.y = PI; await bas(["ileri"], 6.); b("binanın içinden geçmez", o.it(a.position, .5).distance_to(a.position) < .3); a.v = 0; o._bin()
	for u in o.U:
		o.can = 100; o.yer = u.position + Vector3(2, 0, 0); o._bin(); if o.ucak != u: b(u.ad + " binilir", false); continue
		u.position = Vector3(1000, o.zemin(1000, 80), 60); u.yon = 0; var y0: float = u.position.y
		if u.tur == 0: await bas(["gaz"], 9.); await bas(["gaz", "ileri"], 3.)
		else: await bas(["gaz"], 3.); await bas(["ileri"], 3.)
		b(u.ad + " havalanır", u.position.y > y0 + 4, u.position.y); var d0: float = u.yon; var q: Vector3 = u.position; await bas(["sag"], 2.); b(u.ad + " sağa döner", sagda(q, u.position + Vector3(sin(u.yon), 0, cos(u.yon)) * 20, d0) > 0); u.position.y = o.zemin(u.position.x, u.position.z); u.yerde = true; u.h = Vector3.ZERO; u.gaz = 0; o._bin()
	for x in o.trafik.A: if not x.ai.get("polis", false): o.trafik.dog(x)
	o.yer = Vector3(480, 0, 480); var don := {}; for x in o.trafik.A: if x.visible: don[x] = x.position
	await bas([], 40.); var hr := 0; var cak := 0; for x in don: if is_instance_valid(x) and x.position.distance_to(don[x]) > 5: hr += 1
	for x in o.trafik.A: for z in o.trafik.A: if x != z and x.visible and z.visible and x.position.distance_to(z.position) < 2.: cak += 1
	b("trafik akıyor", hr > don.size() * .7, "%d/%d" % [hr, don.size()]); b("araçlar iç içe değil", cak == 0, cak); print("SONUÇ ", iyi, " geçti, ", kotu, " kaldı"); get_tree().quit()
