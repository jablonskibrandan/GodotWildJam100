class_name Projectile
extends Node3D
## Swept collision prevents fast projectiles tunneling through enemy colliders.
signal impact(point: Vector3, solar: bool, quality: int)
@export var speed: float = 23.0
@export var lifetime: float = 1.1
@export var burst_scene: PackedScene
@onready var mesh: MeshInstance3D = $Mesh
var _direction := Vector3.FORWARD
var _damage: float = 0.0
var _solar: bool = true
var _quality: int = 0
var _elapsed: float = 0.0
var _launched: bool = false
var _excluded: Array[RID] = []
var _pierces_left: int = 0
var _reported_impact: bool = false

func launch(origin: Vector3, direction: Vector3, damage: float, solar: bool, quality: int) -> void:
	global_position = origin
	_direction = direction.normalized()
	_damage = damage
	_solar = solar
	_quality = quality
	_pierces_left = 1 if not solar and quality != OrbitRig.Quality.NORMAL else 0
	var material := mesh.material_override.duplicate() as StandardMaterial3D
	material.albedo_color = OrbitRig.SOLAR_COLOR if solar else OrbitRig.LUNAR_COLOR
	material.emission = material.albedo_color
	mesh.material_override = material
	mesh.scale *= 1.65 if quality == OrbitRig.Quality.PERFECT else 1.0
	_launched = true

func _physics_process(delta: float) -> void:
	if not _launched:
		return
	_elapsed += delta
	if _elapsed > lifetime:
		queue_free()
		return
	var next := global_position + _direction * speed * delta
	var query := PhysicsRayQueryParameters3D.create(global_position, next, 5, _excluded)
	var result := get_world_3d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		global_position = next
		return
	var point: Vector3 = result["position"]
	var enemy := result["collider"] as Damageable
	if enemy != null:
		enemy.take_damage(_damage, 0.55 if _solar and _quality == OrbitRig.Quality.PERFECT else 0.1)
		if _solar and _quality == OrbitRig.Quality.PERFECT:
			for candidate in get_tree().get_nodes_in_group("enemies"):
				var other := candidate as Damageable
				if other != null and other != enemy and other.global_position.distance_to(point) <= 3.0:
					other.take_damage(_damage * 0.5, 0.3)
		if not _reported_impact:
			_reported_impact = true
			impact.emit(point, _solar, _quality)
		if _pierces_left > 0:
			_pierces_left -= 1
			_excluded.append(enemy.get_rid())
			_spawn_burst(point)
			global_position = point + _direction * 0.02
			return
	_spawn_burst(point)
	queue_free()

func _spawn_burst(point: Vector3) -> void:
	if burst_scene == null:
		return
	var burst := burst_scene.instantiate() as ImpactBurst
	get_parent().add_child(burst)
	burst.play(point, OrbitRig.SOLAR_COLOR if _solar else OrbitRig.LUNAR_COLOR, 2.0 if _quality == OrbitRig.Quality.PERFECT else 0.65)
