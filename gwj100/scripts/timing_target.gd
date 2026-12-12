class_name TimingTarget
extends Node3D
## Visualizes the timing windows. The orbit rig owns the actual hit rules.
@onready var good_arc: MeshInstance3D = $GoodArc
@onready var perfect_arc: MeshInstance3D = $PerfectArc
@onready var marker: MeshInstance3D = $Marker

func configure(radius: float, height: float, good_width: float, perfect_width: float) -> void:
	good_arc.mesh = _make_arc(radius, height, good_width, 0.07, Color(0.95, 0.62, 0.16))
	perfect_arc.mesh = _make_arc(radius, height + 0.012, perfect_width, 0.11, Color(1.0, 0.95, 0.68))
	marker.position = Vector3(0.0, height + 0.22, -radius)

func _make_arc(radius: float, height: float, half_width: float, thickness: float, color: Color) -> ImmediateMesh:
	var mesh := ImmediateMesh.new()
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_color = color
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, material)
	for i in range(33):
		var angle := deg_to_rad(lerpf(-half_width, half_width, float(i) / 32.0))
		var direction := Vector3(sin(angle), 0.0, -cos(angle))
		mesh.surface_add_vertex(direction * (radius - thickness) + Vector3.UP * height)
		mesh.surface_add_vertex(direction * (radius + thickness) + Vector3.UP * height)
	mesh.surface_end()
	return mesh
