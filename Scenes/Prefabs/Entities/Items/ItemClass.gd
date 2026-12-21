class_name ItemClass
extends Node3D

func _ready() -> void:
	add_to_group("Items")

func collected(player: Player, effects: Array[StatusEffect]) -> void:
	player.effects_handler.update_effects(effects)
	queue_free()
