class_name ImpactBurst
extends Node3D
@onready var mesh: MeshInstance3D = $Mesh
var _elapsed := 0.0
var _radius := 1.0
var _material: StandardMaterial3D

func play(point: Vector3, tint: Color, radius: float) -> void:
	global_position = point
	_radius = radius
	_material = mesh.material_override.duplicate() as StandardMaterial3D
	_material.albedo_color = tint
	mesh.material_override = _material

func _process(delta: float) -> void:
	if _material == null:
		return
	_elapsed += delta
	var progress := clampf(_elapsed / 0.28, 0.0, 1.0)
	mesh.scale = Vector3.ONE * lerpf(0.12, _radius, progress)
	var color := _material.albedo_color
	color.a = 1.0 - progress
	_material.albedo_color = color
	if progress >= 1.0:
		queue_free()
