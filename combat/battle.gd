extends Control
const Unit = preload("res://combat/combatant.gd")
const Arena = preload("res://combat/arena_view.gd")
var arena
const Voltage = preload("res://components/voltage_component.gd")
var voltage = Voltage.new()
var busy: bool = false
var allies: Array = []
var enemies: Array = []
var cursor: int = 0
var actor
var bonus: bool = false
var round_number: int = 1
var finished: bool = false
var panel: VBoxContainer
var log_label: RichTextLabel
var controls: VBoxContainer
var state_label: Label
func _ready() -> void:
	add_child(voltage)
	panel = VBoxContainer.new()
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	state_label = Label.new()
	panel.add_child(state_label)
	controls = VBoxContainer.new()
	panel.add_child(controls)
	log_label = RichTextLabel.new()
	log_label.custom_minimum_size.y = 80
	log_label.size_flags_vertical = Control.SIZE_FILL
	panel.add_child(log_label)
	for spec in [["Valery","laser",""],["Bastet","voltagem",""],["Mycel","esporo",""]]:
		allies.append(make_unit(spec))
	for spec in [["Drone","laser","voltagem"],["Sentinela","laser","esporo"]]:
		enemies.append(make_unit(spec))
	arena = Arena.new()
	panel.add_child(arena)
	panel.move_child(arena,1)
	arena.setup(allies,enemies)
	begin_turn()
func make_unit(spec: Array):
	var unit = Unit.new()
	add_child(unit)
	unit.setup(spec[0],spec[1],spec[2])
	return unit
func say(message: String) -> void:
	log_label.append_text(message + "\n")
	log_label.scroll_to_line(log_label.get_line_count()-1)
func living(team: Array) -> Array:
	return team.filter(func(u): return u.life.hp > 0)
func begin_turn() -> void:
	if check_end(): return
	while cursor < allies.size() and allies[cursor].life.hp <= 0:
		cursor += 1
	if cursor >= allies.size():
		enemy_phase()
		return
	actor = allies[cursor]
	actor.life.guarding = false
	bonus = false
	refresh()
func refresh() -> void:
	arena.sync()
	for child in controls.get_children():
		controls.remove_child(child)
		child.queue_free()
	var lines: Array[String] = []
	for u in allies + enemies:
		lines.append("%s: %d HP" % [u.name,u.life.hp])
	state_label.text = "Rodada %d | %s\n%s" % [round_number, str(actor.name) if is_instance_valid(actor) else "", "  |  ".join(lines)]
	state_label.text += "\nVoltagem biológica: %d%%" % voltage.value
	if finished:
		button("Reiniciar", func(): get_tree().reload_current_scene())
		return
	for target in living(enemies):
		button("Ataque básico > " + str(target.name), strike.bind(target,"",20))
		button(actor.actions.element + " > " + str(target.name), strike.bind(target,actor.actions.element,30))
		if voltage.value >= 40:
			button("EX > " + str(target.name), ex_attack.bind(target))
	if voltage.value >= 100:
		button("Protocolo de Colapso", collapse)
	button("Defender", defend)
	if bonus:
		for ally in living(allies):
			if ally != actor and not ally.actions.extra_used:
				button("Bio-Sync > " + str(ally.name), transfer.bind(ally))
func button(label: String, callback: Callable) -> void:
	var b := Button.new()
	b.text = label
	b.pressed.connect(callback)
	controls.add_child(b)
func strike(target, element: String, base: int) -> void:
	if busy: return
	busy = true
	controls.hide()
	arena.attack(actor,target,element)
	await get_tree().create_timer(0.55).timeout
	busy = false
	controls.show()
	var weak: bool = target.affinity.multiplier(element) > 1.0
	var damage: int = roundi(base * target.affinity.multiplier(element))
	if target.status.glitch == "laser": damage += 10
	say("%s > %s: %d dano" % [actor.name,target.name,target.life.hit(damage)])
	voltage.gain(20 if weak else 10)
	if weak:
		target.status.apply(element)
		say("Glitch: " + element)
	if check_end(): return
	if weak and not actor.actions.extra_used:
		actor.actions.extra_used = true
		bonus = true
		refresh()
	else:
		advance()
func ex_attack(target) -> void:
	if not busy and voltage.spend(40):
		strike(target,actor.actions.element,60)
func collapse() -> void:
	if busy or not voltage.spend(100): return
	busy = true
	controls.hide()
	for target in living(enemies):
		arena.attack(actor,target,"laser")
		await get_tree().create_timer(0.55).timeout
		say("Colapso: %s recebe %d dano" % [target.name,target.life.hit(70)])
		arena.sync()
	busy = false
	controls.show()
	if not check_end(): advance()
func transfer(ally) -> void:
	say("Bio-Sync: %s > %s" % [actor.name,ally.name])
	actor = ally
	arena.focus(ally)
	refresh()
func defend() -> void:
	actor.life.guarding = true
	say(str(actor.name) + " defendeu")
	advance()
func advance() -> void:
	cursor += 1
	begin_turn()
func enemy_phase() -> void:
	controls.hide()
	for enemy in living(enemies):
		var effect: String = enemy.status.glitch
		enemy.status.glitch = ""
		if effect == "esporo":
			say("%s: %d dano de esporo" % [enemy.name,enemy.life.hit(10)])
		if check_end(): return
		if enemy.life.hp <= 0 or effect == "voltagem": continue
		var target = living(allies)[0]
		arena.attack(enemy,target)
		await get_tree().create_timer(0.55).timeout
		say("%s > %s: %d dano" % [enemy.name,target.name,target.life.hit(18)])
		if check_end(): return
	controls.show()
	round_number += 1
	cursor = 0
	for ally in allies: ally.actions.extra_used = false
	begin_turn()
func check_end() -> bool:
	if living(allies).is_empty() or living(enemies).is_empty():
		controls.show()
		finished = true
		say("Derrota" if living(allies).is_empty() else "Vitória! +20 sucata")
		refresh()
	return finished
