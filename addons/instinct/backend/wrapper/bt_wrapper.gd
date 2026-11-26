@abstract
@icon("../../icons/bt_wrapper.svg")
class_name BTWrapper
extends BehaviorTree

@onready var child : BehaviorTree = get_child(0)
	
func _tick(delta : float) -> TickReturn:
	return TickReturn.SUCCESS
