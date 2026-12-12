class_name OrbitRig
extends Node3D
## Owns timing and orb recovery; independent of combat damage and enemies.

signal fired(quality: int, origin: Vector3)

enum Quality { NORMAL, GOOD, PERFECT }

@export var orb_scene: PackedScene
@export var radius: float = 1.65
@export var height: float = 0.32
@export var seconds_per_revolution: float = 2.0
@export var good_half_width_degrees: float = 30.0
@export var perfect_half_width_degrees: float = 14.0
@export var recharge_seconds: float = 0.85
@export var attack_interval: float = 0.32
@export_range(1, 4, 1) var starting_orb_count: int = 1

const SOLAR_COLOR := Color(1.0, 0.68, 0.15)
const LUNAR_COLOR := Color(0.53, 0.38, 1.0)
var solar: bool = true
var _phase: float = 0.0
var _lockout: float = 0.0
var _orbs: Array[Orb] = []
@onready var ring: MeshInstance3D = $Ring
@onready var timing_target: TimingTarget = $TimingTarget

func _ready() -> void:
	var torus := TorusMesh.new()
	torus.inner_radius = radius - 0.018
	torus.outer_radius = radius + 0.018
	ring.mesh = torus
	ring.position.y = height
	timing_target.configure(radius, height, good_half_width_degrees, perfect_half_width_degrees)
	for i in range(starting_orb_count):
		var orb := orb_scene.instantiate() as Orb
		add_child(orb)
		_orbs.append(orb)
	for i in range(_orbs.size()):
		_orbs[i].position = _point(_angle_for(i), radius)

func _physics_process(delta: float) -> void:
	_lockout = maxf(0.0, _lockout - delta)
	# Keep the rhythm constant across light/dark for the first playtest.
	_phase = fposmod(_phase + TAU * delta / maxf(0.1, seconds_per_revolution), TAU)
	var tint := SOLAR_COLOR if solar else LUNAR_COLOR
	for i in range(_orbs.size()):
		var angle := _angle_for(i)
		var orb := _orbs[i]
		if orb.hold_time <= 0.0:
			orb.position = _point(angle, radius)
		orb.tick(delta, tint, _error(angle) <= deg_to_rad(good_half_width_degrees))

func try_fire() -> bool:
	if _lockout > 0.0:
		return false
	var best: Orb = null
	var error := INF
	for i in range(_orbs.size()):
		if not _orbs[i].is_available():
			continue
		var candidate := _error(_angle_for(i))
		if candidate < error:
			error = candidate
			best = _orbs[i]
	if best == null:
		return false
	var quality := Quality.NORMAL
	if error <= deg_to_rad(perfect_half_width_degrees):
		quality = Quality.PERFECT
	elif error <= deg_to_rad(good_half_width_degrees):
		quality = Quality.GOOD
	best.capture(recharge_seconds)
	_lockout = attack_interval
	fired.emit(quality, best.global_position)
	return true

func _angle_for(index: int) -> float:
	return _phase + TAU * float(index) / float(_orbs.size())

func _error(angle: float) -> float:
	return absf(wrapf(angle, -PI, PI))

func _point(angle: float, r: float) -> Vector3:
	return Vector3(sin(angle) * r, height, -cos(angle) * r)
