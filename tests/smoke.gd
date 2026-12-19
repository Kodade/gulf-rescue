extends SceneTree


func _initialize() -> void:
	var icon := ProjectSettings.get_setting("application/config/icon", "") as String
	if icon.is_empty() or not ResourceLoader.exists(icon, "Texture2D"):
		push_error("Missing application icon")
		quit(1)
		return
	var scene := load("res://scenes/main.tscn") as PackedScene
	var main := scene.instantiate()
	root.add_child(main)
	await process_frame
	var study := main.get_node("Study")
	if not root.get_camera_3d() or study.get_child_count() < 3:
		push_error("Missing geometry or active camera")
		quit(1)
		return
	if not study.over_pad(study.BASE + Vector3.UP * 5, study.BASE):
		push_error("Altitude must not change projected pad alignment")
		quit(1)
		return
	if study.over_pad(study.BASE, study.LANDING) or study.over_pad(Vector3.ZERO, study.BASE):
		push_error("Approaches must be distinct")
		quit(1)
		return
	quit(0)
