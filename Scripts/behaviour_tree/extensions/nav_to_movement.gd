extends BTLeaf

enum TargetType {
	ENEMIES, PLAYERS
}

@export var navigation_component : NavigationComponent
@export var movement_component : MovementComponent
@export var protect_area : Area2D
@export var target_type : TargetType
@export var parent : Node2D

var current_allies : Array[Node2D]

func _tick(delta : float) -> TickReturn:
	if !navigation_component or !movement_component:
		printerr("Forgot to set navigation or movement components")
	current_allies = protect_area.get_overlapping_bodies().filter(func(body): return body != parent)

	match target_type:
		TargetType.ENEMIES:
			if current_allies.is_empty():
				navigation_component.target = null
				return TickReturn.FAILURE
			navigation_component.target = current_allies[0]
			movement_component.move_direction(false, navigation_component.direction)
			return TickReturn.SUCCESS
		TargetType.PLAYERS:
			navigation_component.target = get_tree().get_first_node_in_group("Players")
			movement_component.move_direction(false, navigation_component.direction)
			return TickReturn.SUCCESS
	return TickReturn.FAILURE
