@icon("../../icons/bt_relocator.svg")
class_name BTRelocator
extends BTWrapper

@export var success : TickReturn = TickReturn.SUCCESS
@export var failure : TickReturn = TickReturn.FAILURE
@export var running : TickReturn = TickReturn.RUNNING


func _tick(delta : float) -> TickReturn:
	match child._tick(delta):
		TickReturn.SUCCESS:
			return success
		TickReturn.RUNNING:
			return running
	return failure
