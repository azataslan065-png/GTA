extends Node3D
var kam := Camera3D.new(); var gunes := DirectionalLight3D.new(); var cevre := Environment.new()
func _ready() -> void:
	add_child(Sehir.new()); _isik(); kam.fov = 58; kam.near = .12; kam.far = 5000; add_child(kam); kam.current = true
	var a := OS.get_cmdline_user_args()
	if a.size(): _cek(a[0])
func _isik() -> void:
	var g := PanoramaSkyMaterial.new(); g.panorama = load("res://gok/gun.hdr"); g.energy_multiplier = 1.0
	var s := Sky.new(); s.sky_material = g; s.radiance_size = Sky.RADIANCE_SIZE_256
	var c := cevre; c.background_mode = Environment.BG_SKY; c.sky = s; c.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; c.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	c.tonemap_mode = Environment.TONE_MAPPER_AGX; c.tonemap_exposure = 1.0
	c.ssao_enabled = true; c.ssao_radius = 1.6; c.ssao_intensity = 2.2; c.ssil_enabled = true; c.ssr_enabled = true; c.ssr_max_steps = 48
	c.glow_enabled = true; c.glow_intensity = .5; c.glow_bloom = .04; c.glow_hdr_threshold = 1.2
	c.fog_enabled = true; c.fog_density = .00035; c.fog_aerial_perspective = .8; c.fog_sky_affect = 0
	c.adjustment_enabled = true; c.adjustment_saturation = 1.12; c.adjustment_contrast = 1.06
	var w := WorldEnvironment.new(); w.environment = c; add_child(w)
	var y := Vector3(.555, .741, .377); gunes.look_at_from_position(y * 100, Vector3.ZERO); gunes.light_color = Color(1, .96, .88); gunes.light_energy = 2.6
	gunes.shadow_enabled = true; gunes.directional_shadow_max_distance = 260; gunes.directional_shadow_split_1 = .06; gunes.directional_shadow_split_2 = .18; gunes.directional_shadow_split_3 = .45; gunes.directional_shadow_blend_splits = true; gunes.light_angular_distance = .5; gunes.shadow_bias = .04; gunes.shadow_normal_bias = 1.2; add_child(gunes)
func _cek(l: String) -> void:
	for o in JSON.parse_string(l):
		kam.look_at_from_position(Vector3(o.p[0], o.p[1], o.p[2]), Vector3(o.b[0], o.b[1], o.b[2]))
		for i in 14: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("/tmp/k_%s.jpg" % o.ad, .92)
		print(o.ad, " çizim ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " üçgen ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	get_tree().quit()
