class_name Player
extends CharacterBody3D
## Movement, camera, health and attacking. Timing lives in OrbitRig.
signal health_changed(current: float, maximum: float)
signal attack_feedback(message: String, color: Color)
signal defeated

@export var projectile_scene: PackedScene
@export var move_speed: float = 6.0
@export var dash_speed: float = 15.0
@export var dash_duration: float = 0.18
@export var dash_cooldown: float = 0.85
@export var max_health: float = 100.0
@export var mouse_sensitivity: float = 0.0035
@export var target_range: float = 19.0
@export var base_damage: float = 12.0
@export var perfect_multiplier: float = 3.0
@export var lunar_damage_scale: float = 0.85
@export var good_multiplier: float = 1.65
@onready var orbit: OrbitRig = $OrbitRig
@onready var body_mesh: MeshInstance3D = $BodyMesh
var arena: Arena
var projectile_parent: Node3D
var health: float
var active: bool = true
var solar: bool = true
var _dash_left: float = 0.0
var _dash_wait: float = 0.0
var _dash_direction := Vector3.ZERO
var _hurt_time: float = 0.0
var _body_material: StandardMaterial3D

func _ready() -> void:
	health = max_health
	_body_material = body_mesh.material_override.duplicate() as StandardMaterial3D
	body_mesh.material_override = _body_material
	orbit.fired.connect(_on_orb_fired)

func configure(world: Arena, shots: Node3D) -> void:
	arena = world
	projectile_parent = shots

func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
	if event.is_action_pressed("attack") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if not orbit.try_fire():
			attack_feedback.emit("RECHARGING", Color(0.7, 0.73, 0.8))

func _physics_process(delta: float) -> void:
	if not active:
		return
	_dash_wait = maxf(0.0, _dash_wait - delta)
	_dash_left = maxf(0.0, _dash_left - delta)
	_hurt_time = maxf(0.0, _hurt_time - delta)
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := global_transform.basis * Vector3(input.x, 0.0, input.y)
	if Input.is_action_just_pressed("dash") and _dash_wait <= 0.0:
		_dash_left = dash_duration
		_dash_wait = dash_cooldown
		_dash_direction = direction.normalized() if direction.length_squared() > 0.01 else -global_transform.basis.z
	if _dash_left > 0.0:
		velocity = _dash_direction * dash_speed
	else:
		velocity = direction * move_speed
	if not is_on_floor():
		velocity.y = -9.8
	move_and_slide()
	if arena != null:
		solar = arena.is_solar_at(global_position)
	orbit.solar = solar
	_body_material.albedo_color = Color(1.0, 0.25, 0.2) if _hurt_time > 0.0 else (Color(0.68, 0.73, 0.78) if solar else Color(0.55, 0.45, 0.85))

func take_damage(amount: float) -> void:
	if not active or _dash_left > 0.0 or _hurt_time > 0.0:
		return
	health = maxf(0.0, health - amount)
	_hurt_time = 0.4
	health_changed.emit(health, max_health)
	if health <= 0.0:
		active = false
		defeated.emit()

func heal(amount: float) -> void:
	if active:
		health = minf(max_health, health + amount)
		health_changed.emit(health, max_health)

func dash_ready() -> bool:
	return _dash_wait <= 0.0

func _on_orb_fired(quality: int, origin: Vector3) -> void:
	if not active or projectile_parent == null:
		return
	var multiplier := 1.0
	var label := "NORMAL"
	if quality == OrbitRig.Quality.GOOD:
		multiplier = good_multiplier
		label = "GOOD"
	elif quality == OrbitRig.Quality.PERFECT:
		multiplier = perfect_multiplier
		label = "PERFECT!"
	# Form is captured when the shot is fired.
	var shot := projectile_scene.instantiate() as Projectile
	projectile_parent.add_child(shot)
	var direction := _aim_direction(origin)
	shot.launch(origin, direction, base_damage * multiplier * (1.0 if solar else lunar_damage_scale), solar, quality)
	shot.impact.connect(_on_shot_impact)
	attack_feedback.emit(label, OrbitRig.SOLAR_COLOR if solar else OrbitRig.LUNAR_COLOR)

func _on_shot_impact(_point: Vector3, shot_solar: bool, quality: int) -> void:
	if active and not shot_solar and quality == OrbitRig.Quality.PERFECT:
		heal(8.0)

func _aim_direction(origin: Vector3) -> Vector3:
	# A generous forward cone avoids requiring precision aiming and timing together. This will probably make the player feel betting about hits (?)
	var forward := -global_transform.basis.z
	var best: Node3D = null
	var best_score := -INF
	for candidate in get_tree().get_nodes_in_group("enemies"):
		var enemy := candidate as Node3D
		if enemy == null:
			continue
		var offset := enemy.global_position + Vector3.UP * 0.9 - global_position
		var distance := offset.length()
		var flat := Vector3(offset.x, 0.0, offset.z).normalized()
		var alignment := forward.dot(flat)
		if distance > target_range or alignment < 0.35:
			continue
		var score := alignment * 2.0 - distance / target_range
		if score > best_score:
			best = enemy
			best_score = score
	if best != null:
		return (best.global_position + Vector3.UP * 0.9 - origin).normalized()
	return forward
