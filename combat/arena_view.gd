extends SubViewportContainer
const Visual = preload("res://components/visual_component.gd")
const Motion = preload("res://components/animation_component.gd")
const Director = preload("res://components/camera_director_component.gd")
const Projectile = preload("res://components/projectile_component.gd")
var world: Node3D
var camera
var models: Dictionary = {}
func setup(allies: Array, enemies: Array) -> void:
	stretch = true
	custom_minimum_size.y = 320
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	var viewport := SubViewport.new()
	viewport.size = Vector2i(960,320)
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	world = Node3D.new()
	viewport.add_child(world)
	var floor_mesh := MeshInstance3D.new()
	var disk := CylinderMesh.new()
	disk.top_radius = 5.0
	disk.bottom_radius = 5.0
	disk.height = 0.25
	floor_mesh.mesh = disk
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#315b50")
	floor_mesh.material_override = mat
	floor_mesh.position.y = -0.2
	world.add_child(floor_mesh)
	for i in range(12):
		var rock := MeshInstance3D.new()
		var shape := PrismMesh.new()
		rock.mesh = shape
		rock.material_override = mat
		var angle := i*TAU/12.0
		rock.position = Vector3(cos(angle)*4.6,0.4,sin(angle)*4.6)
		rock.scale = Vector3(0.4,1.4,0.5)
		world.add_child(rock)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55,-35,0)
	light.light_energy = 1.5
	world.add_child(light)
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = Color("#182638")
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color("#b7d8ff")
	environment.environment.ambient_light_energy = 0.7
	world.add_child(environment)
	camera = Director.new()
	camera.position = Vector3(5,5,8)
	world.add_child(camera)
	camera.current = true
	for i in range(allies.size()):
		spawn(allies[i],Vector3(-2.3,0,(i-1)*1.6),[Color("#e6ad60"),Color("#b4a5ee"),Color("#80db9a")][i],i)
	for i in range(enemies.size()):
		spawn(enemies[i],Vector3(2.3,0,(i-0.5)*2.0),Color("#e45f71"),2)
func spawn(unit, pos: Vector3, tint: Color, kind: int) -> void:
	var anchor := Node3D.new()
	world.add_child(anchor)
	anchor.position = pos
	var visual = Visual.new()
	anchor.add_child(visual)
	visual.setup(str(unit.name),tint,kind)
	var motion = Motion.new()
	anchor.add_child(motion)
	models[unit] = [anchor,visual,motion]
func sync() -> void:
	for unit in models:
		models[unit][1].update_hp(str(unit.name),unit.life.hp)
func attack(source, target, element: String = "") -> void:
	var a: Array = models[source]
	var b: Array = models[target]
	a[2].pulse(a[1],b[0].position-a[0].position)
	var shot = Projectile.new()
	world.add_child(shot)
	var tint: Color = {"laser":Color.CYAN,"voltagem":Color.YELLOW,"esporo":Color.GREEN}.get(element,Color.ORANGE)
	shot.launch(a[0].position+Vector3.UP,b[0].position+Vector3.UP,tint)
	camera.focus((a[0].position+b[0].position)*0.5,1.0)
func focus(unit) -> void:
	camera.focus(models[unit][0].position,0.9)
