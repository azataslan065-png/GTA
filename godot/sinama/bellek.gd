## Telefon belleği ölçümü: giriş akışını oynatır, oyuna girince ekran belleğini yazar (araclar/bellek.sh). 7. APK telefonda 620 MB ile kapandı; çalışan 5. APK 430 MB idi.
extends SceneTree
var g; var t := 0.0; var basildi := false
func _init():
	g = load("res://giris.tscn").instantiate(); root.add_child(g)
func rap(ad):
	print("BELLEK ", ad, " t=", snappedf(t,.1), " asama=", g.asama, " statik=", int(OS.get_static_memory_usage()/1e6), "MB video=", int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1e6), "MB doku=", int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)/1e6), "MB tampon=", int(Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED)/1e6), "MB nesne=", Performance.get_monitor(Performance.OBJECT_COUNT), " dugum=", Performance.get_monitor(Performance.OBJECT_NODE_COUNT), " cizim=", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " ucgen=", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
func _process(d):
	t += d
	if int(t*10) % 20 == 0: rap("ara")
	if g.asama == 3 and not basildi: basildi = true; rap("kapak"); g._basla()
	if basildi and t > 40: rap("son"); quit()
	return false
