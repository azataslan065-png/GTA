class_name Yagmur extends Node3D
## Yağmur: ara ara bulut gelir, damlalar kamerayı izler, yol ıslanır ve parlar, gök kapanır. Yağmur dinince yol yavaşça kurur.
## ayar: "oto" (kendiliğinden), "acik" (hep yağar), "kapali" (hiç yağmaz)
var o; var siddet := 0.; var hedef := 0.; var islak := 0.; var _sayac := 0.; var ayar := "oto"
var P := GPUParticles3D.new()
func _ready() -> void:
	_sayac = randf_range(150, 300)
	var m := ParticleProcessMaterial.new(); m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; m.emission_box_extents = Vector3(22, 1, 22); m.direction = Vector3(.08, -1, .03); m.spread = 2.; m.initial_velocity_min = 20.; m.initial_velocity_max = 25.; m.gravity = Vector3.ZERO
	P.process_material = m; P.amount = 900 if OS.has_feature("mobile") else 2200; P.lifetime = .9; P.local_coords = false; P.visibility_aabb = AABB(Vector3(-25, -30, -25), Vector3(50, 34, 50)); P.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; P.emitting = false
	var q := QuadMesh.new(); q.size = Vector2(.012, .55); var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.albedo_color = Color(.78, .82, .88, .32); s.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y; s.billboard_keep_scale = true; q.material = s; P.draw_pass_1 = q
	add_child(P)
func ilerle(dt: float) -> void:
	match ayar:
		"acik": hedef = 1.
		"kapali": hedef = 0.
		_:
			_sayac -= dt
			if _sayac <= 0:
				if hedef > 0: hedef = 0.; _sayac = randf_range(240, 480) # açık hava
				elif randf() < .4: hedef = randf_range(.45, 1.); _sayac = randf_range(90, 200) # yağmur
				else: _sayac = randf_range(120, 240)
	siddet = move_toward(siddet, hedef, dt / 12.) # bulut yavaş gelir, yavaş gider
	islak = move_toward(islak, siddet, dt / (20. if siddet > islak else 90.)) # çabuk ıslanır, geç kurur
	RenderingServer.global_shader_parameter_set("islak", islak)
	P.emitting = siddet > .03 and o.icm.ic == ""; P.amount_ratio = clampf(siddet, 0, 1)
	var k: Camera3D = get_viewport().get_camera_3d()
	if k: P.global_position = k.global_position + Vector3(0, 10, 0) + (-k.global_basis.z * Vector3(1, 0, 1)) * 8.
