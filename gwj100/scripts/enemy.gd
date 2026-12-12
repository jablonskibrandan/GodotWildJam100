class_name Enemy
extends Damageable
## Simple chase -> windup -> strike -> recover state machine.
signal died
@export var role_name: String = "Enemy"
@export var max_health: float = 48.0
@export var move_speed: float = 2.7
@export var attack_damage: float = 13.0
@export var attack_range: float = 1.65
@export var windup: float = 0.62
@export var recovery: float = 0.75
@export var tint := Color(0.78, 0.24, 0.25)
@onready var body_mesh: MeshInstance3D = $BodyMesh
@onready var health_bar: Label3D = $Health
@onready var telegraph: MeshInstance3D = $Telegraph
var target: Player
var health: float
var _timer: float = 0.0
var _stagger: float = 0.0
var _material: StandardMaterial3D
var _state: int = 0
var _dead: bool = false
const CHASE := 0
const WINDUP := 1
const RECOVER := 2

func _ready() -> void:
	add_to_group("enemies")
	health = max_health
	_material = body_mesh.material_override.duplicate() as StandardMaterial3D
	body_mesh.material_override = _material
	_material.albedo_color = tint
	_update_health()
	telegraph.scale = Vector3(attack_range / 1.65, 1.0, attack_range / 1.65)
	telegraph.hide()

func _physics_process(delta: float) -> void:
	if _dead or not is_instance_valid(target) or not target.active:
		return
	_stagger = maxf(0.0, _stagger - delta)
	var offset := target.global_position - global_position
	offset.y = 0.0
	var distance := offset.length()
	velocity = Vector3.ZERO
	if not is_on_floor():
		velocity.y = -9.8
	if _stagger > 0.0:
		_material.albedo_color = Color(1.0, 0.95, 0.85)
		move_and_slide()
		return
	_material.albedo_color = tint if _state != WINDUP else Color(1.0, 0.65, 0.12)
	_timer -= delta
	match _state:
		CHASE:
			if distance <= attack_range:
				_state = WINDUP
				_timer = windup
				telegraph.show()
			else:
				var direction := offset.normalized() * move_speed
				velocity.x = direction.x
				velocity.z = direction.z
		WINDUP:
			if _timer <= 0.0:
				telegraph.hide()
				if distance <= attack_range + 0.35:
					target.take_damage(attack_damage)
				_state = RECOVER
				_timer = recovery
		RECOVER:
			if _timer <= 0.0:
				_state = CHASE
	move_and_slide()

func take_damage(amount: float, stagger: float = 0.0) -> void:
	if _dead:
		return
	health = maxf(0.0, health - amount)
	_update_health()
	_stagger = maxf(_stagger, stagger)
	if stagger >= 0.3:
		_state = RECOVER
		_timer = 0.25
		telegraph.hide()
	if health <= 0.0:
		_dead = true
		remove_from_group("enemies")
		died.emit()
		queue_free()

func _update_health() -> void:
	health_bar.text = "%s  %d / %d" % [role_name, ceili(health), ceili(max_health)]
