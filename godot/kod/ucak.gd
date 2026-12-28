class_name Ucak extends Node3D
## Binilebilir uçan araçlar. tur: 0 uçak (hız ister), 1 helikopter, 2 uzay aracı (havada durur, çok hızlı)
const TIP := {ciftkanat = ["Çift kanatlı uçak", 0, 38., 15.], pervaneli = ["Pervaneli uçak", 0, 52., 18.], yolcuucagi = ["Yolcu uçağı", 0, 72., 26.], roketucak = ["Roket uçak", 0, 120., 28.], helikopter = ["Helikopter", 1, 42., 0.], uzaygemisi = ["Uzay gemisi", 2, 110., 0.], uzayavcisi = ["Uzay avcısı", 2, 150., 0.]}
var tip := ""; var ad := ""; var tur := 0; var top := 0.; var kalkis := 0.; var h := Vector3.ZERO; var gaz := 0.; var yunus := 0.; var yatis := 0.; var yon := 0.; var boy := 10.; var yerde := true; var devir := 0.; var disk: MeshInstance3D
static var zaman := 0.
static func yap(t: String) -> Ucak:
	var u := Ucak.new(); u.tip = t; var T: Array = TIP[t]; u.ad = T[0]; u.tur = T[1]; u.top = T[2]; u.kalkis = T[3]; var s: Node3D = load("res://model/%s.glb" % t).instantiate(); u.add_child(s); var k := AABB()
	for m in s.find_children("*", "MeshInstance3D", true, false): k = k.merge(m.mesh.get_aabb()); m.lod_bias = 6.
	u.boy = k.size.z
	if u.tur < 2 and t != "roketucak":
		var m := MeshInstance3D.new(); var c := CylinderMesh.new(); var hk := u.tur == 1; c.top_radius = 6.6 if hk else .95; c.bottom_radius = c.top_radius; c.height = .01; m.mesh = c; m.position = Vector3(0, 4.62, 2.45) if hk else Vector3(0, 1.32 if t == "pervaneli" else 1.6, k.end.z - .1); m.rotation.x = 0. if hk else PI / 2
		var q := ShaderMaterial.new(); q.shader = Shader.new(); q.shader.code = "shader_type spatial;render_mode blend_mix,unshaded,cull_disabled,shadows_disabled;uniform float d=0.;varying vec3 p;void vertex(){p=VERTEX;}void fragment(){float r=length(p.xz),a=atan(p.z,p.x)+TIME*31.;ALBEDO=vec3(.10);ALPHA=d*(.10+.16*pow(abs(cos(a)),8.));}"; m.material_override = q; m.visible = t != "yolcuucagi"; u.disk = m; u.add_child(m)
	return u
## g: gaz -1..1, d: dön -1..1, y: yunuslama -1..1
func uc(dt: float, g: float, d: float, y: float, yer: float, engel: Callable) -> void:
	devir = move_toward(devir, 1., dt * .5); var i := Vector3(sin(yon), 0, cos(yon)); var sag := Vector3(-cos(yon), 0, sin(yon))
	if tur == 0:
		gaz = clampf(gaz + g * dt * .45, 0, 1); var hz := h.length(); hz += (gaz * top - hz) * dt * .35
		if yerde:
			yon -= d * dt * .8 * clampf(hz / 8, 0, 1); yunus = lerpf(yunus, 0, dt * 4); yatis = lerpf(yatis, 0, dt * 4); if hz > kalkis and y > .1: yerde = false; yunus = .16
		else:
			yatis = lerpf(yatis, d * .85, dt * 1.8); yunus = clampf(yunus + y * dt * .75, -.7, .7); if absf(y) < .05: yunus = lerpf(yunus, 0, dt * .5)
			if hz < kalkis * .8: yunus = lerpf(yunus, -.5, dt * 1.2)
			yon -= yatis * dt * .85
		h = Vector3(sin(yon) * cos(yunus), sin(yunus) if not yerde else 0., cos(yon) * cos(yunus)) * hz
	else:
		var hedef := i * (top * clampf(y, -.5, 1.)) + Vector3.UP * g * (14. if tur == 1 else 26.)
		if yerde: hedef.x = 0; hedef.z = 0
		h = h.lerp(hedef, 1. - exp(-dt * (.9 if tur == 1 else 1.5))); yon -= d * dt * 1.25; yunus = lerpf(yunus, -h.dot(i) / top * .38, dt * 3); yatis = lerpf(yatis, d * (.22 if tur == 1 else .5), dt * 2.5)
		if yerde and g > .1: yerde = false
	var p := position + h * dt; p.x = clampf(p.x, -900, 2400); p.z = clampf(p.z, -900, 1900); p.y = minf(p.y, 420)
	if engel.call(p): h *= -.25; p = position + h * dt; 
	if p.y <= yer: p.y = yer; if h.y < 0: h.y = 0; yerde = tur > 0 or h.length() < top; if tur > 0: h *= .9
	position = p; rotation = Vector3(-yunus, yon, yatis); if disk: disk.material_override.set_shader_parameter("d", devir)
