extends Node3D
var tag: Label3D
func part(mesh: Mesh, pos: Vector3, size: Vector3, tint: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.position = pos
	m.scale = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	m.material_override = mat
	add_child(m)
	return m
func setup(label: String, tint: Color, kind: int) -> void:
	var sprite_path := "res://assets/sprites/%s.png" % label.to_lower()
	if ResourceLoader.exists(sprite_path):
		var sprite := Sprite3D.new()
		sprite.texture = load(sprite_path) as Texture2D
		sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		sprite.pixel_size = 1.8 / float(sprite.texture.get_height())
		sprite.position.y = 0.9
		add_child(sprite)
		create_tag(label)
		return
	var dark := Color("#263343")
	if label == "Mycel":
		part(CapsuleMesh.new(),Vector3(0,0.65,0),Vector3(0.65,0.85,0.65),Color("#e5d5b0"))
		part(SphereMesh.new(),Vector3(0,1.25,0),Vector3(1.4,0.55,1.4),tint)
		for x in [-0.3,0.3]:
			part(SphereMesh.new(),Vector3(x,1.43,0.15),Vector3.ONE*0.15,Color.WHITE)
	elif kind < 2:
		part(CapsuleMesh.new(),Vector3(0,0.85,0),Vector3(0.65,0.75,0.45),tint)
		part(SphereMesh.new(),Vector3(0,1.5,0),Vector3.ONE*0.55,Color("#e9bc98") if kind == 0 else tint)
		for x in [-0.24,0.24]:
			part(CapsuleMesh.new(),Vector3(x,0.32,0),Vector3(0.22,0.55,0.22),dark)
			part(CapsuleMesh.new(),Vector3(x*1.7,0.85,0),Vector3(0.2,0.55,0.2),tint)
			if kind == 1:
				var ear := CylinderMesh.new()
				ear.top_radius = 0.0
				ear.bottom_radius = 0.15
				ear.height = 0.35
				part(ear,Vector3(x,1.85,0),Vector3.ONE,tint)
		if kind == 0:
			part(BoxMesh.new(),Vector3(0,1.65,-0.15),Vector3(0.55,0.45,0.3),Color("#50382d"))
			part(BoxMesh.new(),Vector3(0,0.85,-0.3),Vector3(0.55,0.65,0.3),dark)
	else:
		part(BoxMesh.new(),Vector3(0,0.85,0),Vector3(0.9,0.7,0.7),dark)
		part(BoxMesh.new(),Vector3(0,1.3,0),Vector3(0.65,0.35,0.55),tint)
		for x in [-0.55,0.55]:
			part(BoxMesh.new(),Vector3(x,0.55,0),Vector3(0.25,0.9,0.3),dark)
		part(BoxMesh.new(),Vector3(0,1.3,0.3),Vector3(0.45,0.08,0.08),Color("#ff384c"))
	create_tag(label)
func create_tag(label: String) -> void:
	tag = Label3D.new()
	tag.position.y = 2.15
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.font_size = 42
	tag.text = label
	add_child(tag)
func update_hp(label: String, hp: int) -> void:
	tag.text = "%s | %d HP" % [label,hp]
	visible = hp > 0
