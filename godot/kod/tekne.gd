class_name Tekne extends Ucak
## Binilebilir deniz araçları: dalgayla yükselir, dümen hıza göre tutar, karaya çıkamaz, arkasında köpük bırakır
const DTIP := {sahilguvenlik = ["Sahil güvenlik botu", 6.5, 21., .62, -1.4], romorkor = ["Römorkör", 2.6, 9., .4, -1.4], sandal = ["Sandal", 2., 4.2, 1.1, -1.4], yelkenli = ["Yelkenli gemi", 1.3, 8., .22, -1.4], yukgemisi = ["Yük gemisi", .8, 10., .1, -4.2],
	surat_teknesi = ["Sürat teknesi", 8., 30., .75, -1.85], jetski = ["Jetski", 9., 26., 1.2, -1.65], balikci_teknesi = ["Balıkçı teknesi", 2.2, 10., .45, -2.2], vapur = ["Vapur", 1.2, 9., .14, -3.6], yat = ["Yat", 3., 16., .3, -2.4]}
## Model Üretme tekneleri (model/y/tekneler): başlangıç omurgada (su payı DTIP[4]), ön +Z, pervane ayrı düğüm
const YENI := ["surat_teknesi", "jetski", "balikci_teknesi", "vapur", "yat"]
## jetskide sürücü görünür (motor duruşu); gövdeye göre oturma yeri
const BINEK := {jetski = Vector3(0, .12, -.35)}
var acc := 1.; var don := .5; var su := -1.4; var en := 2.; var v := 0.; var dumen := 0.; var kopuk: MeshInstance3D; var km: ShaderMaterial; var orta := Vector3.ZERO; var perv: Array[Node3D] = []
static func dalga(x: float, z: float) -> float: # deniz.gdshader ile aynı
	var y := 0.; var t := Ucak.zaman
	for D in [[.86, .5, 41., .24], [.98, -.2, 27., .14], [.6, .8, 17., .08], [.93, .36, 9.5, .035]]:
		var k: float = 6.2832 / D[2]; y += D[3] * sin(-(x * D[0] + z * D[1]) * k + t * sqrt(9.8 * k) * .62)
	return y
static func yap_(t: String) -> Tekne:
	var u := Tekne.new(); var T: Array = DTIP[t]; u.tip = t; u.ad = T[0]; u.tur = 3; u.acc = T[1]; u.top = T[2]; u.don = T[3]; u.su = T[4]; var s: Node3D = load(("res://model/y/tekneler/%s.glb" if t in YENI else "res://model/%s.glb") % t).instantiate(); u.add_child(s); var k := AABB(); var ilk := true
	for m in s.find_children("*", "MeshInstance3D", true, false):
		var b: AABB = (Tasit._yerel(m, s) if t in YENI else m.transform) * m.mesh.get_aabb(); m.lod_bias = 5.
		if String(m.name).begins_with("pervane"): u.perv.append(m)
		for q in m.mesh.get_surface_count():
			var y := m.mesh.surface_get_material(q) as BaseMaterial3D
			if y and y.resource_name.ends_with("sails"): var ym := ShaderMaterial.new(); ym.shader = load("res://golge/yelken.gdshader"); ym.set_shader_parameter("t", y.albedo_texture); m.set_surface_override_material(q, ym)
		if ilk: k = b; ilk = false
		else: k = k.merge(b)
	u.boy = k.size.z; u.en = k.size.x; u.orta = k.get_center(); u.km = ShaderMaterial.new(); u.km.shader = Shader.new()
	u.km.shader.code = "shader_type spatial;render_mode world_vertex_coords,blend_mix,depth_draw_never,shadows_disabled,cull_disabled;uniform float g=0.;global uniform float zaman;float r(vec2 p){return fract(sin(dot(p,vec2(12.9,78.2)))*43758.5);}float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(r(i),r(i+vec2(1,0)),f.x),mix(r(i+vec2(0,1)),r(i+vec2(1,1)),f.x),f.y);}varying vec3 w;void vertex(){w=VERTEX;vec4 D[4]=vec4[4](vec4(.86,.5,41.,.24),vec4(.98,-.2,27.,.14),vec4(.6,.8,17.,.08),vec4(.93,.36,9.5,.035));float h=0.;for(int i=0;i<4;i++){float k=6.2832/D[i].z;h+=D[i].w*sin(-dot(w.xz,D[i].xy)*k+zaman*sqrt(9.8*k)*.62);}VERTEX.y=-1.05+h;NORMAL=vec3(0.,1.,0.);}void fragment(){float y=UV.y,x=abs(UV.x-.5)*2.;float a=n(w.xz*1.1+zaman*.12)*.34+n(w.xz*3.1-zaman*.2)*.34+n(w.xz*9.3+zaman*.4)*.32;float k=mix(.26,.92,pow(y,.8));float kol=exp(-pow((x-k)/(.045+.10*y),2.))*pow(1.-y,.8);float orta=smoothstep(.30+.12*y,.0,x)*pow(1.-y,2.2);float ic=smoothstep(k,k*.4,x)*pow(1.-y,1.6)*.35;float m=kol*.9+orta*1.25+ic;float ko=smoothstep(.66-m*.30,.78-m*.24,a);ALBEDO=mix(vec3(.20,.46,.47),vec3(.80,.86,.87),ko);ROUGHNESS=mix(.25,.9,ko);SPECULAR=.4;ALPHA=g*clamp(m,0.,1.)*mix(.22,.82,ko)*smoothstep(0.,.05,y)*(1.-smoothstep(.75,1.,y))*(1.-smoothstep(.93,1.,x));}"
	var m := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(u.en * 3., minf(u.boy * 3., 70.)); p.subdivide_depth = 14; p.subdivide_width = 3; m.mesh = p; m.rotation.y = PI; m.material_override = u.km; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; u.add_child(m); u.kopuk = m; return u
func uc(dt: float, g: float, d: float, y: float, _yer: float, engel: Callable) -> void:
	var i := clampf(g + y, -1, 1); v += (acc * i - v * absf(v) * acc / (top * top) * 1. - v * .05) * dt; v = clampf(v, -top * .3, top); dumen = lerpf(dumen, d, minf(1, dt * 2.2)); yon -= dumen * don * dt * clampf(v / (top * .3), -1, 1); devir = 1.; gaz = clampf(absf(v) / top, 0, 1)
	var f := Vector3(sin(yon), 0, cos(yon)); var p := position + f * v * dt; p.x = clampf(p.x, 960, 2600); p.z = clampf(p.z, -1200, 2200)
	for q in [boy * .46, 0., -boy * .46]: # karaya oturma
		var b: Vector3 = p + f * q
		if Dogal.yer(b.x, b.z) > (-1.7 if su > -2 else -3.) or b.x < 976.5 + en * .4 or Dogal.iskele(b.x, b.z, en * .45):
			v *= -.2; var geri := Vector3(1, 0, 0) if b.x < 1040 + boy else -f; p = position + geri * dt * 1.5; break
	h = f * v; position = p; yerde = absf(v) < 1.6; duzelt(dt)
	for q in perv: q.rotate_object_local(Vector3.BACK, v * dt * 4.) # pervane döner
func duzelt(dt: float) -> void: ## dalgada yükselme, baş ve yan yatma
	var f := Vector3(sin(yon), 0, cos(yon)); var s := Vector3(cos(yon), 0, -sin(yon)); var L := boy * .35; var W := maxf(en * .4, 1.); var p := position; var a := dalga(p.x + f.x * L, p.z + f.z * L); var b := dalga(p.x - f.x * L, p.z - f.z * L); var c := dalga(p.x + s.x * W, p.z + s.z * W); var e := dalga(p.x - s.x * W, p.z - s.z * W)
	var hf := clampf(v / top, 0, 1); position.y = lerpf(position.y, su + (a + b) / 2 + (.18 if tip == "sahilguvenlik" else 0.) * hf, minf(1, dt * 5)); yunus = lerpf(yunus, atan2(a - b, 2 * L) * .8 + hf * (.07 if tip == "sahilguvenlik" else .015), minf(1, dt * 3)); yatis = lerpf(yatis, atan2(c - e, 2 * W) * .4 + dumen * hf * .16, minf(1, dt * 3)); rotation = Vector3(-yunus, yon, yatis)
	kopuk.position = Vector3(orta.x, -1.0 - position.y, orta.z - boy * .42 - minf(boy * 1.5, 35.)); kopuk.rotation = Vector3(0, PI, 0); km.set_shader_parameter("g", clampf(absf(v) / 5., 0, 1)); kopuk.visible = absf(v) > .5
