extends SceneTree
## Oyuna girince kaç çizim programı hâlâ derleniyor? (telefonda ilk 30-40 saniye yavaştı) Kullanım: -s res://sinama/isinma.gd
var g; var n := 0; var kn := 0; var t := 0.; var b := Vector3.ZERO; var as_ := -1
func sayi() -> Vector3: var P := Performance; return Vector3(P.get_monitor(P.PIPELINE_COMPILATIONS_MESH) + P.get_monitor(P.PIPELINE_COMPILATIONS_SURFACE), P.get_monitor(P.PIPELINE_COMPILATIONS_DRAW), P.get_monitor(P.PIPELINE_COMPILATIONS_SPECIALIZATION))
func _init(): g = load("res://giris.tscn").instantiate(); root.add_child(g)
func _process(d):
	t += d
	if g.asama != as_: as_ = g.asama; print("Ö asama ", as_, " t=", snappedf(t, .1), " ", sayi())
	kn = kn + 1 if g.asama == 3 else 0
	if g.asama == 3 and n == 0 and (not g.has_method("_isit") or kn > 26): b = sayi(); g._basla(); n = 1; print("Ö başla t=", snappedf(t, .1), " ", b)
	elif n > 0:
		n += 1
		if n in [3, 10, 30, 60, 100]: print("Ö kare ", n, " sonradan derlenen ", sayi() - b)
		if n == 30: g.ana.yer = Vector3(1000, .3, 420)
		if n == 60: g.ana.saat = 22.
		if n > 100: quit()
	return false
