extends Node
var hp: int = 100
var guarding: bool = false
func hit(amount: int) -> int:
	var damage := ceili(amount / 2.0) if guarding else amount
	damage = mini(hp, damage)
	hp -= damage
	return damage
