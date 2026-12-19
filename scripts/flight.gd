extends RefCounted

# World +X is the outbound course, +Z is downwind. Position is wheel height.
const BASE := Vector3(-5, 0, 0)
const LANDING := Vector3(5, 0, 0)
const MAST := Vector3(3, 0, -6)
const MAST_HEIGHT := 4.5
const HUB := 2.1
const RADIUS := 2.45
const HALF_PAD := 1.8
const HOLD := 600
const STEP := 1.0 / 60
const SAFE_SINK := 1.6
const SAFE_SPEED := 1.2

var pos := BASE
var velocity := Vector3.ZERO
var yaw := 0.0
var wind_knots := 8.0
var hold_ticks := 0
var was_valid := false
var result := ""
var sink := 0.0
var speed := 0.0
var cyclic := Vector2.ZERO

func target() -> Vector3:
	return LANDING if hold_ticks == HOLD else BASE

func offset() -> Vector2:
	var d := pos - target()
	return Vector2(d.z, -d.x)

func aligned() -> bool:
	var d := offset().abs()
	return maxf(d.x, d.y) <= HALF_PAD + 0.000001

func in_band() -> bool:
	return absf(pos.y - 4.0) <= 0.5

func rotor_clearance() -> float:
	var horizontal := Vector2(pos.x - MAST.x, pos.z - MAST.z).length() - RADIUS - 0.06
	return maxf(horizontal, pos.y + HUB - MAST_HEIGHT)

func step(stick: Vector2, lift: float, pedals: float) -> void:
	if result or (pos.y == 0 and lift <= 0):
		return
	yaw = wrapf(yaw + pedals * STEP * 1.5, -PI, PI)
	cyclic = cyclic.lerp(stick.limit_length(), STEP * 9)
	var thrust := Vector3(-cyclic.y, 0, cyclic.x).rotated(Vector3.UP, yaw) * 9.6
	# Collective commands climb rate. Neutral captures the training band nearby.
	var climb := lift * (2.4 if lift > 0 else 1.25)
	if is_zero_approx(lift) and absf(pos.y - 4) < 1.0:
		climb = (4 - pos.y) * 1.6
	thrust.y = 9.81 + (climb - velocity.y) * 5
	var wind := Vector3.BACK * wind_knots * 0.075
	var drag := Vector3(velocity.x, 0, velocity.z) * 2.4
	velocity += (thrust + Vector3.DOWN * 9.81 + wind - drag) * STEP
	pos += velocity * STEP
	var mast_distance := Vector2(pos.x - MAST.x, pos.z - MAST.z).length()
	if mast_distance <= 0.85 and pos.y < MAST_HEIGHT:
		result = "Mast collision"
	elif rotor_clearance() <= 0:
		result = "Rotor strike"
	elif absf(pos.x) > 12 or absf(pos.z) > 8 or pos.y > 12:
		result = "Outside training area"
	elif pos.y <= 0:
		pos.y = 0
		sink = -velocity.y
		speed = Vector2(velocity.x, velocity.z).length()
		velocity = Vector3.ZERO
		cyclic = Vector2.ZERO
		if sink > SAFE_SINK or speed > SAFE_SPEED:
			result = "Hard landing"
		elif not aligned():
			result = "Off-pad landing"
		elif hold_ticks == HOLD:
			result = "Course complete"
	if hold_ticks < HOLD:
		var valid := aligned() and in_band() and result.is_empty()
		hold_ticks = hold_ticks + 1 if valid and was_valid else 0
		was_valid = valid
