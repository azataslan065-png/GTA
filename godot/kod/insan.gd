class_name Insanlar extends Node3D
## Dört beden; her bedenin yakın (tam) ve uzak (sade) çoklu ağı. L: {x,y,z,a,kare,dur,poz,b,k,r:[ust,alt,ten,sac]}
const UST := [[.03, .032, .036], [.62, .61, .58], [.1, .13, .22], [.3, .05, .05], [.16, .2, .13], [.42, .36, .27], [.2, .22, .25], [.55, .4, .18], [.07, .16, .18], [.7, .68, .64]]
const ALT := [[.05, .08, .16], [.025, .027, .03], [.1, .1, .11], [.2, .17, .12], [.07, .1, .17]]
const TEN := [[1., 1., 1.], [.86, .8, .74], [.72, .62, .54], [1.04, 1., .96]]
const SAC := [[.02, .014, .01], [.05, .03, .018], [.012, .01, .01], [.12, .075, .04], [.3, .29, .28]]
const MX := 24
var B: Array; var M := []
func _ready() -> void:
	B = JSON.parse_string(FileAccess.get_file_as_string("res://veri/yaya.json"))
	for k in 4:
		var j = B[k]; var o := "res://veri/yaya%d_" % k; var oku := func(a): return FileAccess.get_file_as_bytes(o + a + ".bin")
		var P: PackedVector3Array; var f: PackedFloat32Array = oku.call("p").to_float32_array(); var u: PackedFloat32Array = oku.call("u").to_float32_array(); var c: PackedFloat32Array = oku.call("c").to_float32_array(); var U: PackedVector2Array; var C: PackedColorArray; var Nn: PackedVector3Array
		for i in int(j.V): P.append(Vector3(f[i * 3], f[i * 3 + 1], f[i * 3 + 2])); U.append(Vector2(u[i * 2], u[i * 2 + 1])); C.append(Color(c[i * 4], c[i * 4 + 1], c[i * 4 + 2], c[i * 4 + 3])); Nn.append(Vector3.UP)
		var tex := func(a): return ImageTexture.create_from_image(Image.create_from_data(int(j.W), int(j.H), false, Image.FORMAT_RGBAH, oku.call(a)))
		var tP = tex.call("t"); var tN = tex.call("n"); var kat := []
		for q in 2:
			var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = P; A[Mesh.ARRAY_NORMAL] = Nn; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_COLOR] = C
			var I: PackedInt32Array = oku.call("i" if q == 0 else "l").to_int32_array()
			for i in range(0, I.size(), 3): var t := I[i + 1]; I[i + 1] = I[i + 2]; I[i + 2] = t
			A[Mesh.ARRAY_INDEX] = I; var g := ArrayMesh.new(); g.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES * 0)
			var m := ShaderMaterial.new(); m.shader = load("res://golge/yaya.gdshader"); var im := Image.create(4, MX, false, Image.FORMAT_RGBAF); var rt := ImageTexture.create_from_image(im)
			for e in [["tP", tP], ["tN", tN], ["yT", load("res://doku/yaya_%d.webp" % k)], ["rT", rt], ["W", int(j.W)], ["sa", int(j.sa)], ["K", int(j.K)], ["ym", j.boy]]: m.set_shader_parameter(e[0], e[1])
			var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = g; mm.instance_count = MX; mm.visible_instance_count = 0
			var d := MultiMeshInstance3D.new(); d.multimesh = mm; d.material_override = m; d.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(1700, 600, 1500)); add_child(d); kat.append({mm = mm, im = im, rt = rt, n = 0})
		M.append(kat)
func adim(k: int, m: float) -> float: return m / B[k].hiz * B[k].K / B[k].d
static func renk() -> Array: return [UST.pick_random(), ALT.pick_random(), TEN.pick_random(), SAC.pick_random()]
func yaz(L: Array, p: Vector3) -> void:
	for a in M: for k in a: k.n = 0
	for e in L:
		var d := Vector2(e.x - p.x, e.z - p.z).length()
		if d > 140: continue
		var t = M[e.k][0 if d < 26 else 1]
		if t.n >= MX: continue
		var i: int = t.n; t.n += 1; t.mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, e.a), Vector3(e.x, e.y, e.z))); t.mm.set_instance_custom_data(i, Color(e.kare, e.dur, e.poz, e.b))
		for q in 4: t.im.set_pixel(q, i, Color(e.r[q][0], e.r[q][1], e.r[q][2]))
	for a in M: for k in a:
		k.mm.visible_instance_count = k.n
		if k.n: k.rt.update(k.im)
