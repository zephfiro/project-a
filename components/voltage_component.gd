extends Node
signal changed(value: int)
var value: int = 0
func gain(amount: int) -> void:
	value = mini(100,value+amount)
	changed.emit(value)
func spend(amount: int) -> bool:
	if value < amount: return false
	value -= amount
	changed.emit(value)
	return true
