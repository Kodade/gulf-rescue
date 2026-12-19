extends Node3D


const BASE := Vector3(-5, 0, 0)
const LANDING := Vector3(5, 0, 0)


func over_pad(position_world: Vector3, pad: Vector3) -> bool:
	var delta := position_world - pad
	return absf(delta.x) <= 1.8 and absf(delta.z) <= 1.8


func block(center: Vector3, size: Vector3, color: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var finish := StandardMaterial3D.new()
	finish.albedo_color = color
	finish.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material = finish
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = center
	add_child(part)


func _ready() -> void:
	for pad in [BASE, LANDING]:
		block(pad, Vector3(3.6, 0.12, 3.6), Color("38616a"))
		for offset in [-0.7, 0.7]:
			block(pad + Vector3(offset, 0.08, 0), Vector3(0.25, 0.04, 2.1), Color.WHITE)
		block(pad + Vector3.UP * 0.08, Vector3(1.4, 0.04, 0.25), Color.WHITE)
	for i in range(-3, 4):
		block(Vector3(i * 0.8, 0, 0), Vector3(0.45, 0.05, 0.12), Color("f8cf86"))
	var cabin := Vector3(0, 1.5, 0)
	block(cabin, Vector3(2, 0.9, 1), Color("fa763e"))
	block(cabin + Vector3(0.73, 0.11, 0), Vector3(0.6, 0.56, 1.02), Color("a8e5ee"))
	block(cabin + Vector3(-1.85, 0, 0), Vector3(2, 0.22, 0.23), Color("fcba65"))
	block(cabin + Vector3(-2.8, 0.2, 0), Vector3(0.28, 0.9, 0.12), Color("fa763e"))
	block(cabin + Vector3.UP * 0.62, Vector3(0.16, 0.4, 0.16), Color.GRAY)
	block(cabin + Vector3.UP * 0.85, Vector3(4.7, 0.09, 0.17), Color.WHITE)
	block(cabin + Vector3.UP * 0.85, Vector3(0.17, 0.09, 4.7), Color.WHITE)
