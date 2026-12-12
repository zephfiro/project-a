extends Camera3D
var angle: float = 0.5
var focus_point := Vector3.ZERO
var focus_time: float = 0.0
var radius: float = 10.0
func focus(point: Vector3, duration: float = 0.8) -> void:
	focus_point = point
	focus_time = duration
func _process(delta: float) -> void:
	angle += delta * 0.12
	focus_time = maxf(0.0, focus_time - delta)
	var close := focus_time > 0.0
	radius = lerpf(radius, 5.0 if close else 10.0, 1.0-exp(-delta*5.0))
	var center := focus_point if close else Vector3.ZERO
	var desired := center + Vector3(sin(angle)*radius, radius*0.48, cos(angle)*radius)
	position = position.lerp(desired, 1.0-exp(-delta*5.0))
	look_at(center + Vector3.UP*0.6)
