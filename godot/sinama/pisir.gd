extends Node
## Şehri bir kez kurup hazır sahne olarak kaydeder (telefonda beklemesin): godot --headless res://sinama/pisir.tscn
func _ready() -> void:
	var d := Node3D.new(); d.name = "Dunya"; var s := Sehir.new(); d.add_child(s); s.kur(); var g := Dogal.new(); d.add_child(g); g.kur(s.plan); var a := Ayrinti.new(); d.add_child(a); a.kur()
	for k in [s, g, a]: k.set_script(null)
	_sahip(d, d); var p := PackedScene.new(); p.pack(d); print("kayıt ", ResourceSaver.save(p, "res://veri/dunya.scn", ResourceSaver.FLAG_COMPRESS), " düğüm ", d.get_child(0).get_child_count(), " ", d.get_child(1).get_child_count(), " ", d.get_child(2).get_child_count()); get_tree().quit()
func _sahip(n: Node, k: Node) -> void:
	for c in n.get_children():
		c.scene_file_path = "" # hazır modelin iç parçaları hem modelden hem buradan iki kez kaydedilmesin: aynı adlı ikizler telefonda ekran okuyucu parçasını çökertiyordu (12. tanı, 01.01.2027)
		c.owner = k; _sahip(c, k)
