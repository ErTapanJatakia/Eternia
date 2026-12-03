extends SceneTree

const MAIN_SCENE := preload("res://scenes/main.tscn")

var failed := false


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var main: Node = MAIN_SCENE.instantiate()
	root.add_child(main)
	await process_frame

	main.call("_show_game")
	main.set("joystick_side", "right")
	main.call("_layout_interface")
	var viewport_size: Vector2 = get_root().get_viewport().get_visible_rect().size
	var joystick: Control = main.get("joystick")
	var attack_button: Button = main.get("attack_button")
	var interact_button: Button = main.get("interact_button")
	var ration_button: Button = main.get("ration_button")
	_expect(attack_button.position.x + attack_button.size.x <= joystick.position.x, "right-side joystick does not overlap attack control")
	_expect(interact_button.position.x + interact_button.size.x <= joystick.position.x, "right-side joystick does not overlap interaction control")
	_expect(ration_button.position.x + ration_button.size.x <= joystick.position.x, "right-side joystick does not overlap ration control")
	_expect(joystick.position.x + joystick.size.x <= viewport_size.x, "right-side joystick remains within viewport bounds")

	main.call("_show_inventory")
	_expect(get_tree().paused, "inventory overlay pauses gameplay simulation")
	main.call("_set_joystick_direction", Vector2.RIGHT)
	var player: Node2D = main.get("player")
	_expect(player.get("virtual_direction") == Vector2.ZERO, "joystick input is blocked while inventory overlay is open")
	main.call("_close_overlay")
	_expect(not get_tree().paused, "closing inventory resumes gameplay")

	main.call("_show_journal")
	_expect(get_tree().paused, "quest journal overlay pauses gameplay simulation")
	main.call("_close_overlay")
	_expect(not get_tree().paused, "closing quest journal resumes gameplay")

	main.call("_show_title")
	main.queue_free()
	await process_frame
	print("ETERNIA main UI layout and modal interaction tests completed.")
	quit(1 if failed else 0)


func _expect(condition: bool, description: String) -> void:
	if not condition:
		failed = true
		push_error("Main UI test failed: " + description)
