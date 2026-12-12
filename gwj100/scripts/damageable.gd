class_name Damageable
extends CharacterBody3D
## Shared enemy damage contract. .

func take_damage(_amount: float, _stagger: float = 0.0) -> void:
	push_error("Damageable scene must override take_damage().")
