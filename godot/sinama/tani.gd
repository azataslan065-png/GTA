extends Node
## Tanı kaydı ve çökme izi çözücüsü: sahte çökme kaydıyla
func _a(n: int, v) -> PackedByteArray:
	var b := PackedByteArray()
	if v is int: _y(b, n << 3); _y(b, v); return b
	var d: PackedByteArray = v.to_utf8_buffer() if v is String else v
	_y(b, n << 3 | 2); _y(b, d.size()); b.append_array(d); return b
func _y(b: PackedByteArray, x: int) -> void:
	while x > 127: b.append(x & 127 | 128); x >>= 7
	b.append(x)
func _t(id: int, ad: String, L: Array) -> PackedByteArray:
	var t := _a(1, id) + _a(2, ad)
	for f in L: t += _a(4, _a(1, 4096) + _a(4, f[0]) + _a(6, f[1]))
	return _a(16, _a(1, id) + _a(2, t))
func _ready() -> void:
	var b: PackedByteArray = _a(5, 9000) + _a(6, 9042) + _a(10, _a(1, 11) + _a(2, "SIGSEGV")) + _t(9000, "ana", [["bekle", "/x/libc.so"]]) + _t(9042, "VkThread", [["vkCreateGraphicsPipelines", "/vendor/lib64/hw/vulkan.adreno.so"], ["", "/data/app/libgodot_android.so"]])
	var m := Tani.izler(b); print("İZ ", m); var ok := m.contains("SIGSEGV") and m.contains("VkThread") and m.contains("vulkan.adreno.so vkCreate") and not m.contains("libc")
	var say := 0; Tani.new().sifirla(); DirAccess.remove_absolute(Tani.DOSYA); var v: Tani
	for a in ["çizim: gölge kisi", "kuruluyor: yeni tekneler", "çizim: hareket"]: v = Tani.new(); v.oku(); v.yaz(a); ok = ok and FileAccess.file_exists(Tani.YOL_D) == (say == 2); say += 1
	ok = ok and load("res://golge/kisi.gdshader").code == Tani.SADE; v = Tani.new(); v.oku(); print(v.metin()); ok = ok and v.atla == ["gölge kisi", "yeni tekneler", "hareket"]; v.sifirla(); ok = ok and not FileAccess.file_exists(Tani.YOL_D)
	print("SONUÇ ", "geçti, 0 kaldı" if ok else "KALDI"); get_tree().quit()
