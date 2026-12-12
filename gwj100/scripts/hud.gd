class_name HUD
extends CanvasLayer
## Minimal combat feedback only; no quest or progression UI.
@onready var health: ProgressBar = $Margin/Info/Health
@onready var mode_label: Label = $Margin/Info/Mode
@onready var feedback: Label = $Feedback
@onready var status: Label = $Status
var _feedback_time: float = 0.0

func _process(delta: float) -> void:
	_feedback_time = maxf(0.0, _feedback_time - delta)
	feedback.modulate.a = minf(1.0, _feedback_time * 4.0)

func set_health(current: float, maximum: float) -> void:
	health.max_value = maximum
	health.value = current

func set_combat_state(solar: bool, dash: bool) -> void:
	mode_label.text = "%s  |  DASH %s" % ["SOLAR" if solar else "LUNAR", "READY" if dash else "COOLDOWN"]
	mode_label.add_theme_color_override("font_color", OrbitRig.SOLAR_COLOR if solar else OrbitRig.LUNAR_COLOR.lightened(0.3))

func show_feedback(message: String, color: Color) -> void:
	feedback.text = message
	feedback.add_theme_color_override("font_color", color)
	_feedback_time = 1.1
	feedback.modulate.a = 1.0

func show_status(message: String) -> void:
	status.text = message
