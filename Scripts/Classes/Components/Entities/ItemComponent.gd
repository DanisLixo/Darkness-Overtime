##ItemComponent, includes a StatusEffectResource and an Icon, should be paired with a Sprite2D and a PlayerDetectorArea
class_name ItemComponent
extends PlayerDetectorArea3D

@export var effects: Array[StatusEffect]

signal collected(player: Player, effects: Array[StatusEffect])
	
func on_player_entered(player: Player) -> void:
	collected.emit(player, effects)
