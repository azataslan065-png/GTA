extends Node3D
## Kare levhası: her satır bir hareket. -- '["yuru","kos"]' [beden]
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var L: Array = JSON.parse_string(a[0]); var bd := int(a[1]) if a.size() > 1 else 0; var e := WorldEnvironment.new(); var c := Environment.new(); c.background_mode = Environment.BG_COLOR; c.background_color = Color(.55, .6, .66); c.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; c.ambient_light_color = Color(.8, .85, 1); c.ambient_light_energy = .7; c.tonemap_mode = Environment.TONE_MAPPER_AGX; e.environment = c; add_child(e)
	var g := DirectionalLight3D.new(); g.rotation = Vector3(-.8, .6, 0); g.light_energy = 1.6; g.shadow_enabled = true; add_child(g); var N := 8
	for s in L.size():
		var pl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(N * 1.7, 1.); pl.mesh = pm; pl.position = Vector3((N - 1) * .85, -s * 2.35, 0); add_child(pl)
		for i in N:
			var k := Kisi.yap(bd); add_child(k); k.renk([[.1, .13, .22], [.05, .08, .16], [1, 1, 1], [.05, .03, .018]]); k.position = Vector3(i * 1.7, -s * 2.35, 0); k.rotation.y = PI / 2 * .8; var ad = L[s]
			if ad is float: for q in 60 + i * 2: k.adim(1 / 30., ad)
			else:
				k.oyna(ad, false, 1., .0001); k.adim(.001, 0); k.adim(Kisi.sure(k.cins, ad) * (i + .02) / N, 0)
	var K := Camera3D.new(); K.projection = Camera3D.PROJECTION_ORTHOGONAL; K.size = L.size() * 2.35; add_child(K); K.position = Vector3((N - 1) * .85, -(L.size() - 1) * 2.35 / 2 + .95, 20)
	for i in 4: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("/tmp/k_klip%s.jpg" % (a[2] if a.size() > 2 else ""), .92); print("çizim"); get_tree().quit()
