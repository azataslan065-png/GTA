extends Node
func t(i: int, p: Vector2, b: bool) -> void: var e := InputEventScreenTouch.new(); e.index = i; e.position = get_viewport().get_final_transform() * p; e.pressed = b; Input.parse_input_event(e)
func _ready() -> void:
	var o = load("res://ana.tscn").instantiate(); add_child(o); await get_tree().process_frame; o.basla = true; o.hud.menu.visible = false; o.hud.dokun = true
	for i in 5: await get_tree().process_frame
	for k in ["gaz", "fren", "bin"]:
		var p: Vector2 = o.hud._dugme()[k][0]; t(0, p, true); for i in 3: await get_tree().process_frame
		var a := [o.hud.gaz, o.hud.fren, o.arac != null]; t(0, p, false); for i in 3: await get_tree().process_frame
		print(k, " ", p, " basılı ", a, " bırakınca ", [o.hud.gaz, o.hud.fren])
	print(Input.get_connected_joypads()); get_tree().quit()
