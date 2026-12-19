extends SceneTree

var game
var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func fly(ticks: int, code := KEY_NONE) -> void:
	if code:
		key(code, true)
	for tick in ticks:
		game._physics_process(1.0 / 60)
	if code:
		key(code, false)

func _initialize() -> void:
	var icon := ProjectSettings.get_setting("application/config/icon", "") as String
	check(ResourceLoader.exists(icon, "Texture2D"), "Missing application icon")
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_physics_process(false)
	check(root.get_camera_3d() != null and game.get_node("Coast").get_child_count() > 3, "Missing camera or geometry")
	fly(60, KEY_W)
	var f = game.flight
	check(f.pos == f.BASE and f.hold_ticks == 0, "Must start grounded")
	fly(105, KEY_SPACE)
	fly(120)
	var before: Vector3 = f.pos
	var held: int = f.hold_ticks
	check(held > 0, "Lift and release must start hover")
	game.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	fly(60, KEY_W)
	check(game.suspended and f.hold_ticks == held and before == f.pos, "Focus loss must freeze flight and timer")
	game.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	check(game.suspended, "Focus return must wait for resume")
	fly(0, KEY_ESCAPE)
	fly(0, KEY_C)
	check(game.overhead and not game.suspended, "Camera and resume")
	fly(0, KEY_C)
	fly(18, KEY_A)
	fly(240)
	fly(18, KEY_A)
	fly(240)
	print("A hold %d ticks, AGL %.3f m, drift %.3f m" % [f.hold_ticks, f.pos.y, f.pos.z])
	check(f.hold_ticks == 600 and f.target() == f.LANDING, "Keyboard course failed to hold")
	fly(150, KEY_W)
	fly(18, KEY_A)
	fly(60)
	fly(240, KEY_CTRL)
	print("B: %s, sink %.3f m/s, travel %.3f m/s, offset %.3f m" % [f.result, f.sink, f.speed, f.offset().length()])
	check(f.result == "Course complete", "Complete the course via keyboard")
	fly(0, KEY_R)
	fly(50, KEY_SPACE)
	fly(60, KEY_W)
	fly(180, KEY_CTRL)
	check(game.flight.result == "Off-pad landing", "Failed approach")
	var button := InputEventJoypadButton.new()
	button.pressed = true
	button.button_index = JOY_BUTTON_X
	game._input(button)
	check(game.overhead, "Controller camera")
	button.button_index = JOY_BUTTON_Y
	game._input(button)
	f = game.flight
	check(f.pos == f.BASE and f.result.is_empty() and not game.overhead and not game.suspended, "Restart after failure")
	check(f.velocity == Vector3.ZERO and f.hold_ticks == 0 and f.yaw == 0 and f.sink == 0, "Stale flight data")
	button.button_index = JOY_BUTTON_START
	game._input(button)
	check(game.suspended, "Controller pause")
	game._input(button)
	check(not game.suspended, "Controller resume")
	quit(int(failures > 0))
