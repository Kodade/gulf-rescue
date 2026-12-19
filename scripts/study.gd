extends Node3D

const Flight := preload("res://scripts/flight.gd")
var flight := Flight.new()
var suspended := false
var overhead := false
var pad := -1
var focused := true
@onready var camera := $Camera3D as Camera3D

func _ready() -> void:
	_reset_camera()
	_sync(0)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_IN:
		focused = true
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
		focused = false
		suspended = true
		$Overlay/Instruments.queue_redraw()

func _input(event: InputEvent) -> void:
	if not focused or not event.is_pressed() or event.is_echo():
		return
	var key := KEY_NONE
	var button := JOY_BUTTON_INVALID
	if event is InputEventKey:
		key = event.keycode
	elif event is InputEventJoypadButton:
		button = event.button_index
		pad = event.device
	if key == KEY_R or button == JOY_BUTTON_Y:
		flight = Flight.new()
		suspended = false
		overhead = false
		_reset_camera()
		_sync(0)
	elif (key == KEY_ESCAPE or button == JOY_BUTTON_START) and not flight.result:
		suspended = not suspended
	elif key == KEY_C or button == JOY_BUTTON_X:
		overhead = not overhead
		_reset_camera()
	$Overlay/Instruments.queue_redraw()

func _keys(positive: Key, negative: Key) -> float:
	return float(Input.is_physical_key_pressed(positive)) - float(Input.is_physical_key_pressed(negative))

func _axis(axis: JoyAxis) -> float:
	var value := Input.get_joy_axis(pad, axis)
	return signf(value) * maxf(absf(value) - 0.16, 0) / 0.84

func _physics_process(_delta: float) -> void:
	if suspended or flight.result:
		return
	var stick := Vector2(_keys(KEY_D, KEY_A), _keys(KEY_S, KEY_W))
	var lift := _keys(KEY_SPACE, KEY_CTRL)
	var pedals := _keys(KEY_Q, KEY_E)
	var devices := Input.get_connected_joypads()
	if devices.size():
		if not devices.has(pad):
			pad = devices[0]
		stick += Vector2(_axis(JOY_AXIS_LEFT_X), _axis(JOY_AXIS_LEFT_Y))
		lift += _axis(JOY_AXIS_TRIGGER_RIGHT) - _axis(JOY_AXIS_TRIGGER_LEFT)
		pedals += float(Input.is_joy_button_pressed(pad, JOY_BUTTON_LEFT_SHOULDER)) - float(Input.is_joy_button_pressed(pad, JOY_BUTTON_RIGHT_SHOULDER))
	flight.step(stick, clampf(lift, -1, 1), clampf(pedals, -1, 1))
	_sync(Flight.STEP)

func _camera_offset() -> Vector3:
	return Vector3(-0.01, 14, 0) if overhead else Vector3(-8, 3.8, 3.3)

func _reset_camera() -> void:
	camera.position = flight.pos + _camera_offset()
	camera.look_at(flight.pos + (Vector3.ZERO if overhead else Vector3(2, 0.15, 0)), Vector3.RIGHT if overhead else Vector3.UP)

func _sync(dt: float) -> void:
	camera.position = camera.position.lerp(flight.pos + _camera_offset(), 1.0 - exp(-9 * dt))
	$Coast.sync(flight, dt)
	$Overlay/Instruments.queue_redraw()
