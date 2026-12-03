extends Interactable

const COLOR_OFF := Color(0.28, 0.28, 0.3)
const COLOR_ON := Color(0.72, 0.72, 0.75)

@onready var mesh: MeshInstance3D = $Mesh

var _on := false


func _ready() -> void:
	var current := mesh.get_surface_override_material(0)
	if current:
		mesh.set_surface_override_material(0, current.duplicate())


func interact(_player: Node) -> void:
	_on = not _on
	var material := mesh.get_surface_override_material(0) as StandardMaterial3D
	if material:
		material.albedo_color = COLOR_ON if _on else COLOR_OFF
