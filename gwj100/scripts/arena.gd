class_name Arena
extends Node3D
## Not sure how to do this in the future, but right now, just have set zones.
@onready var zones: Node3D = $Zones

func is_solar_at(point: Vector3) -> bool:
	for child in zones.get_children():
		var zone := child as LightZone
		if zone != null and zone.is_solar and zone.contains(point):
			return true
	for child in zones.get_children():
		var zone := child as LightZone
		if zone != null and not zone.is_solar and zone.contains(point):
			return false
	return true
