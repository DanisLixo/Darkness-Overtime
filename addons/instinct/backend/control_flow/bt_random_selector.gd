@icon("../../icons/bt_random_selector.svg")
class_name BTRandomSelector
extends BTControlFlow

@export_custom(PROPERTY_HINT_RANGE, "0.1,100,0.1,suffix:%") var chance : float = 50


func _tick(delta : float) -> TickReturn:
	return children[0 if randf() < chance/100. == true else 1]._tick(delta)
