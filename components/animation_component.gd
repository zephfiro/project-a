extends Node
var active: Tween
func pulse(model: Node3D, toward: Vector3) -> void:
	if active and active.is_running(): active.kill()
	model.position = Vector3.ZERO
	active = create_tween()
	active.tween_property(model,"position",toward.normalized()*0.45,0.14)
	active.tween_property(model,"position",Vector3.ZERO,0.25)
