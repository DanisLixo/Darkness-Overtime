##The root which ticks its first child, should only be used at the start of a [BehaviorTree]
##
@icon("../icons/bt_root.svg")
class_name BTRoot
extends BehaviorTree

##The speed which the root will call [method BehaviorTree._tick]
@export_custom(PROPERTY_HINT_RANGE, "0.5, 20, suffix:per second") var tick_speed : float = 1:
	set(new_val):
		tick_speed = new_val
		updates_per_second = 1. / tick_speed
		
@export var debug_mode : bool = false
		
@onready var child : BehaviorTree = get_child(0)
@export_storage var updates_per_second : float
var time : float = 0
	
func _ready() -> void:
	updates_per_second = 1. / tick_speed
	time = randf_range(0.0, updates_per_second)
	
func _physics_process(delta: float) -> void:
	time += delta
	if time >= updates_per_second:
		if child:
			var status = child._tick(time)
			if debug_mode:
				print_debug(TickReturn.keys()[status])
		time -= updates_per_second
