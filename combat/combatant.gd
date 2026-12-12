extends Node
const Life = preload("res://components/life_component.gd")
const Affinity = preload("res://components/affinity_component.gd")
const Status = preload("res://components/status_component.gd")
const Actions = preload("res://components/action_component.gd")
var life = Life.new()
var affinity = Affinity.new()
var status = Status.new()
var actions = Actions.new()
func setup(label: String, element: String, weakness: String) -> void:
	name = label
	actions.element = element
	affinity.weakness = weakness
	add_child(life)
	add_child(affinity)
	add_child(status)
	add_child(actions)
