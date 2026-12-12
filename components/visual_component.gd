extends Node3D
var body: MeshInstance3D
var tag: Label3D
func setup(label: String, tint: Color, kind: int) -> void:
	body = MeshInstance3D.new()
	if kind == 0:
		body.mesh = CapsuleMesh.new()
	elif kind == 1:
		body.mesh = SphereMesh.new()
	else:
		body.mesh = BoxMesh.new()
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	body.material_override = material
	body.position.y = 0.65
	add_child(body)
	tag = Label3D.new()
	tag.position.y = 1.8
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.font_size = 42
	tag.text = label
	add_child(tag)
func update_hp(label: String, hp: int) -> void:
	tag.text = "%s | %d HP" % [label,hp]
	visible = hp > 0
