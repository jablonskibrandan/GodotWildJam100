extends Node3D
@onready var arena: Arena = $Arena
@onready var player: Player = $Player
@onready var enemies: Node3D = $Enemies
@onready var projectiles: Node3D = $Projectiles
@onready var hud: HUD = $HUD
var _remaining: int = 0

func _ready() -> void:
	player.configure(arena, projectiles)
	player.health_changed.connect(hud.set_health)
	player.attack_feedback.connect(hud.show_feedback)
	player.defeated.connect(_on_defeat)
	for child in enemies.get_children():
		var enemy := child as Enemy
		if enemy == null:
			continue
		enemy.target = player
		enemy.died.connect(_on_enemy_died)
		_remaining += 1
	hud.set_health(player.health, player.max_health)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
	elif event.is_action_pressed("release_mouse"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event.is_action_pressed("attack") and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE and player.active:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		get_viewport().set_input_as_handled()

func _process(_delta: float) -> void:
	hud.set_combat_state(player.solar, player.dash_ready())

func _on_enemy_died() -> void:
	_remaining -= 1
	if _remaining == 0 and player.active:
		hud.show_status("Arena cleared — R to reset")

func _on_defeat() -> void:
	player.orbit.set_physics_process(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hud.show_status("Defeated — R to reset")
