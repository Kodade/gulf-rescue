extends SceneTree

const Flight := preload("res://scripts/flight.gd")
var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	for wind in [0, 8]:
		var f := Flight.new()
		f.wind_knots = wind
		f.pos.y = 4
		for tick in 600:
			f.step(Vector2.ZERO, 0, 0)
		print("10 s hands off, %d kt: drift %.3f m, AGL %.3f m" % [wind, f.pos.z, f.pos.y])
		check(absf(f.pos.z - (2.4 if wind else 0.0)) < 0.001 and f.pos.y == 4, "Drift or height changed")
		check(f.hold_ticks == (0 if wind else 599), "Incorrect uninterrupted hold")
	_test_hold()
	_test_contacts()
	quit(int(failures > 0))

func _test_hold() -> void:
	var f := Flight.new()
	f.wind_knots = 0
	f.pos += Vector3(1.8, 3.5, -1.8)
	check(f.aligned() and f.in_band(), "Square corner and lower height limit must count")
	for tick in 600:
		f.step(Vector2.ZERO, 0, 0)
	check(f.hold_ticks == 599 and f.target() == Flight.BASE, "Early destination change")
	f.pos.z = -1.801
	f.step(Vector2.ZERO, 0, 0)
	check(f.hold_ticks == 0, "Leaving square must reset hold")
	f.pos = Flight.BASE + Vector3.UP * 4.5
	check(f.in_band(), "Upper height limit")
	for tick in 10:
		f.step(Vector2.ZERO, 0, 0)
	f.pos.y = 4.51
	f.step(Vector2.ZERO, 0, 0)
	check(f.aligned() and not f.in_band() and f.hold_ticks == 0, "Height reset independent of alignment")
	f.pos.y = 4
	for tick in 601:
		f.step(Vector2.ZERO, 0, 0)
	check(f.hold_ticks == 600 and f.target() == Flight.LANDING, "600 complete intervals required")
	f.step(Vector2.UP, 0, 1)
	check(f.yaw > 0 and f.velocity.z < 0, "Pedals must rotate cyclic thrust")

func _test_contacts() -> void:
	var f := Flight.new()
	f.pos = Flight.MAST + Vector3(2, 2, 0)
	f.step(Vector2.ZERO, 0, 0)
	check(f.result == "Rotor strike" and f.pos.y > 0, "Blade contact independent of ground")
	f = Flight.new()
	f.pos = Flight.MAST + Vector3(2, 4, 0)
	f.step(Vector2.ZERO, 0, 0)
	check(f.result.is_empty(), "Blades above mast should clear")
	f.pos = Flight.MAST + Vector3(0, 4, 0)
	f.step(Vector2.ZERO, 0, 0)
	check(f.result == "Mast collision", "Body contact independent of rotor")
	for velocity: Vector3 in [Vector3(0,-3,0), Vector3(2,-1,0), Vector3.DOWN]:
		f = Flight.new()
		f.pos.y = 0.005
		f.velocity = velocity
		f.step(Vector2.ZERO, -1, 0)
		check(f.result == ("" if velocity == Vector3.DOWN else "Hard landing"), "Touchdown envelope")
		check(f.velocity == Vector3.ZERO and f.sink > 0, "Record contact before braking")
	f = Flight.new()
	f.pos = Flight.LANDING + Vector3.UP * 0.005
	f.velocity = Vector3.DOWN
	f.step(Vector2.ZERO, -1, 0)
	check(f.result == "Off-pad landing", "Cannot skip hover by landing on B")
