class_name Orb
extends Node3D
## One visual orb and its independent recovery timer.

@onready var mesh: MeshInstance3D = $Mesh
var cooldown: float = 0.0
var hold_time: float = 0.0
var _material: StandardMaterial3D

func _ready() -> void:
	_material = mesh.material_override.duplicate() as StandardMaterial3D
	mesh.material_override = _material

func tick(delta: float, tint: Color, near_target: bool) -> void:
	cooldown = maxf(0.0, cooldown - delta)
	hold_time = maxf(0.0, hold_time - delta)
	var available := is_available()
	_material.albedo_color = tint if available else tint.darkened(0.75)
	_material.emission = tint
	_material.emission_energy_multiplier = (2.0 if near_target else 0.65) if available else 0.04
	mesh.scale = Vector3.ONE * (1.18 if available and near_target else (1.0 if available else 0.65))

func capture(recharge: float) -> void:
	cooldown = recharge
	hold_time = 0.12

func is_available() -> bool:
	return cooldown <= 0.0
