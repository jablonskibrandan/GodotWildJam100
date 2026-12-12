class_name LightZone
extends Node3D
#May want to do this differently, if we can, later. 
@export var radius: float = 4.0
@export var is_solar: bool = false
@onready var marker: MeshInstance3D = $Marker
@onready var lamp: OmniLight3D = $Lamp

func _ready() -> void:
	var disc := CylinderMesh.new()
	disc.top_radius = radius
	disc.bottom_radius = radius
	disc.height = 0.025
	marker.mesh = disc
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(1.0, 0.67, 0.15, 0.27) if is_solar else Color(0.27, 0.19, 0.55, 0.48)
	marker.material_override = material
	lamp.visible = is_solar
	lamp.omni_range = radius + 1.0

func contains(point: Vector3) -> bool:
	var offset := point - global_position
	return Vector2(offset.x, offset.z).length_squared() <= radius * radius
