extends Node3D
func launch(start: Vector3, finish: Vector3, tint: Color) -> void:
	position = start
	var mesh := MeshInstance3D.new()
	var shape := SphereMesh.new()
	shape.radius = 0.14
	shape.height = 0.28
	mesh.mesh = shape
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.emission_enabled = true
	mat.emission = tint
	mesh.material_override = mat
	add_child(mesh)
	var t := create_tween()
	t.tween_property(self,"position",finish,0.45)
	t.tween_property(mesh,"scale",Vector3.ONE*3.0,0.12)
	t.tween_property(mesh,"scale",Vector3.ZERO,0.16)
	t.tween_callback(queue_free)
