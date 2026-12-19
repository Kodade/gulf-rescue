extends Node3D

const Flight := preload("res://scripts/flight.gd")
const RED := "f13b29"
const WHITE := "fff6dc"
const GOLD := "ffcd46"
const DARK := "142f42"
var ship := Node3D.new()
var rotor := Node3D.new()
var sock := Node3D.new()
var shadow := Node3D.new()
var rims := []
var finishes := {}
var time := 0.0

func _paint(code: String) -> StandardMaterial3D:
	if not finishes.has(code):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(code)
		if mat.albedo_color.a < 1:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		finishes[code] = mat
	return finishes[code]

func _part(parent: Node3D, mesh: Mesh, at: Vector3, size: Vector3, code: String) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = at
	part.scale = size
	part.material_override = _paint(code)
	parent.add_child(part)
	return part

func _box(parent: Node3D, at: Vector3, size: Vector3, code: String) -> MeshInstance3D:
	return _part(parent, BoxMesh.new(), at, size, code)

func _oval(parent: Node3D, at: Vector3, size: Vector3, code: String) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 16
	mesh.rings = 8
	return _part(parent, mesh, at, size, code)

func _drum(parent: Node3D, at: Vector3, diameter: float, height: float, code: String, taper := 1.0) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = 24
	mesh.top_radius = 0.5 * taper
	return _part(parent, mesh, at, Vector3(diameter, height / 2, diameter), code)

func _ready() -> void:
	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-50, -45, 0)
	sun.light_color = Color("fff0d4")
	sun.light_energy = 0.64
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 65
	var env := Environment.new()
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color("397ab7")
	sky.sky_horizon_color = Color("ffebc8")
	sky.sky_curve = 0.42
	env.sky = Sky.new()
	env.sky.sky_material = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c6e2ff")
	env.ambient_light_energy = 0.37
	env.fog_enabled = true
	env.fog_density = 0.003
	env.fog_light_color = Color("a6cbdc")
	get_viewport().world_3d.environment = env
	_shore()
	_field()
	_aircraft()

func _shore() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	_box(self, Vector3(0, -1.2, 0), Vector3(900, 1, 900), "195c71")
	for i in 180:
		_box(self, Vector3(rng.randf_range(-18, 76), -0.69, rng.randf_range(-55, 50)), Vector3(0.1, 0.02, rng.randf_range(0.5, 4)), "75bfbd" if i % 3 else "396c80")
	for i in 26:
		_oval(self, Vector3(rng.randf_range(75, 125), rng.randf_range(14, 19), rng.randf_range(-135, 80)), Vector3(38, rng.randf_range(7, 17), 39), "647992" if i % 2 else "94a9bb")
	_box(self, Vector3(48, -0.8, -26), Vector3(16, 2, 93), "b3aa76")
	for i in 10:
		if i in [2, 6, 7]:
			continue
		var p := Vector3(44, 0, -64 + i * 8)
		_box(self, p + Vector3(0, 2.5, 0), Vector3(4, 2.7, 5), ["f4b493","8ebeb7","e6d196"][i % 3])
		for side in [-1, 1]:
			_box(self, p + Vector3(0, 4.25, side * 1.4), Vector3(5, 0.2, 3.1), "385666").rotation.x = side * 0.34
			_box(self, p + Vector3(-2, 2.6, side * 1.25), Vector3(0.1, 1.3, 1), DARK)
			_box(self, p + Vector3(-1.7, 0.6, side * 2), Vector3(0.28, 1.3, 0.28), "715849")
		var palm := p + Vector3(-4, 0, 3.6)
		_drum(self, palm + Vector3(0, 3, 0), 0.32, 6, "886449").rotation.x = 0.13
		for j in 7:
			var leaf := Node3D.new()
			add_child(leaf)
			leaf.position = palm + Vector3(0, 6, 0.8)
			leaf.rotation.y = j * TAU / 7
			_oval(leaf, Vector3(1, 0, 0), Vector3(3, 0.38, 0.85), "386957").rotation.z = -0.3
		if i % 2:
			_box(self, p + Vector3(-10, 0, 0), Vector3(14, 0.28, 2), "ab8357")
			for j in 4:
				_drum(self, p + Vector3(-16 + j * 3, 0, 1), 0.28, 2.2, "785c46")
	var tower := Vector3(37, 0, -24)
	for side in [-1, 1]:
		_drum(self, tower + Vector3(0, 5, side * 1.6), 0.35, 11, WHITE)
	_drum(self, tower + Vector3(0, 11, 0), 5, 3, WHITE)
	_drum(self, tower + Vector3(0, 11.6, 0), 5.05, 0.45, RED)
	_drum(self, tower + Vector3(0, 13, 0), 5.4, 1, WHITE, 0)

func _field() -> void:
	_box(self, Vector3(0, -0.55, 0), Vector3(25, 1, 17), "485864")
	for i in range(-3, 4):
		_box(self, Vector3(i * 3.5, -0.045, 0), Vector3(0.035, 0.01, 17), "485963")
		_box(self, Vector3(i * 0.88, 0, 0), Vector3(0.52, 0.02, 0.15), GOLD)
	for side in [-1, 1]:
		_box(self, Vector3(0, -0.03, side * 8), Vector3(24, 0.02, 0.12), WHITE)
		_box(self, Vector3(side * 12, -0.03, 0), Vector3(0.12, 0.02, 16), WHITE)
		for i in range(-5, 6):
			_drum(self, Vector3(i * 2.3, 0.04, side * 8.3), 0.18, 0.18, GOLD)
	for p: Vector3 in [Flight.BASE, Flight.LANDING]:
		var rim := _box(self, p, Vector3(3.6, 0.025, 3.6), WHITE)
		rims.append(rim)
		_box(self, p + Vector3.UP * 0.016, Vector3(3.32, 0.02, 3.32), "214859")
		for side in [-1, 1]:
			_box(self, p + Vector3(0, 0.03, side * 0.64), Vector3(2.1, 0.015, 0.3), WHITE)
		_box(self, p + Vector3.UP * 0.03, Vector3(0.3, 0.015, 1.3), WHITE)
	for i in int(Flight.MAST_HEIGHT * 2):
		_drum(self, Flight.MAST + Vector3.UP * (i * 0.5 + 0.25), 0.12, 0.5, WHITE if i % 2 else RED)
	add_child(sock)
	sock.position = Flight.MAST + Vector3.UP * Flight.MAST_HEIGHT
	for i in 5:
		_drum(sock, Vector3(0, 0, 0.2 + i * 0.4), 0.62 - 0.075 * i, 0.41, RED if i % 2 == 0 else WHITE, 0.88).rotation.x = PI / 2

# Wrap each diagonal stripe around the ellipsoidal cabin.
func _stripe(x: float) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 32:
		for corner: int in [0, 1, 2, 2, 1, 3]:
			var angle := (i + (corner >> 1)) * TAU / 32
			var u := (x + 0.22 * cos(angle) + 0.14 * (corner & 1)) / 1.45
			var r := sqrt(1 - u * u)
			var n := Vector3(u, r * cos(angle), r * sin(angle))
			surface.set_normal((n / Vector3(1.45, 0.67, 0.71)).normalized())
			surface.add_vertex(n * Vector3(1.47, 0.685, 0.725))
	var stripe := _part(ship, surface.commit(), Vector3(0, 0.92, 0), Vector3.ONE, RED)
	stripe.material_override = _paint(RED).duplicate()
	stripe.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED

func _aircraft() -> void:
	add_child(ship)
	add_child(shadow)
	_oval(shadow, Vector3.ZERO, Vector3(2.8, 0.003, 1.4), "08254072")
	_oval(ship, Vector3(0, 0.92, 0), Vector3(2.9, 1.34, 1.42), WHITE)
	_oval(ship, Vector3(0.85, 0.85, 0), Vector3(1.55, 0.96, 1.39), RED)
	_oval(ship, Vector3(0.75, 1.17, 0), Vector3(1.55, 0.92, 1.39), "163851")
	_oval(ship, Vector3(-0.3, 1.54, 0), Vector3(1.85, 0.55, 0.96), RED)
	_drum(ship, Vector3(-1.91, 1.14, 0), 0.32, 2.8, WHITE, 1.85).rotation.z = -1.69
	for x in [-2.44, -2.21]:
		_drum(ship, Vector3(x, 1.14 - (x + 1.91) * 0.12, 0), 0.48 + (x + 1.91) * 0.1, 0.13, RED).rotation.z = -1.69
	_box(ship, Vector3(-2.8, 1.31, 0), Vector3(0.35, 0.09, 1.6), RED)
	_box(ship, Vector3(-3.27, 1.4, 0), Vector3(0.54, 1.34, 0.19), RED).rotation.z = 0.24
	_box(ship, Vector3(-3.43, 2.06, 0), Vector3(0.55, 0.18, 0.2), GOLD)
	_drum(ship, Vector3(-3.28, 1.46, 0), 0.91, 0.25, RED).rotation.x = PI / 2
	_drum(ship, Vector3(-3.28, 1.46, 0), 0.69, 0.27, DARK).rotation.x = PI / 2
	_stripe(-1.09)
	_stripe(-0.82)
	for side in [-1, 1]:
		for i in 4:
			_box(ship, Vector3(-3.28, 1.46, side * 0.14), Vector3(0.6, 0.045, 0.02), "a6bdc1").rotation.z = PI * i / 4
		_oval(ship, Vector3(-0.18, 1.1, side * 0.61), Vector3(0.69, 0.58, 0.23), DARK)
		for x in [-0.73, 0.86]:
			_drum(ship, Vector3(x, 0.4, side * 0.54), 0.08, 0.55, DARK)
			_drum(ship, Vector3(x, 0.16, side * 0.54), 0.32, 0.16, DARK).rotation.x = PI / 2
			_drum(ship, Vector3(x, 0.16, side * 0.54), 0.16, 0.17, WHITE).rotation.x = PI / 2
	_drum(ship, Vector3(0, 1.87, 0), 0.14, 0.5, DARK)
	ship.add_child(rotor)
	rotor.position.y = Flight.HUB
	_drum(rotor, Vector3.ZERO, 0.36, 0.13, DARK)
	_drum(rotor, Vector3.ZERO, Flight.RADIUS * 2, 0.01, "19324b18")
	for i in 3:
		_box(rotor, Vector3.ZERO, Vector3(Flight.RADIUS * 2, 0.024, 0.105), "142f4266").rotation.y = PI * i / 3

func sync(f: Flight, dt: float) -> void:
	time = time + dt if dt else 0
	ship.position = f.pos
	ship.rotation.y = f.yaw
	ship.rotation.z = f.cyclic.y * 0.095
	ship.rotation.x = f.cyclic.x * 0.095
	rotor.rotation.y = time * 3.5
	shadow.position = Vector3(f.pos.x, 0.05, f.pos.z)
	shadow.rotation.y = f.yaw
	sock.rotation.x = 0.2 + sin(time * 3) * 0.06 if f.wind_knots else 1.45
	for i in 2:
		rims[i].material_override = _paint(GOLD if i == int(f.hold_ticks == Flight.HOLD) else WHITE)
