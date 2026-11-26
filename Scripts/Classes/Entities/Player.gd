class_name Player
extends CharacterBody3D

@export var player_id : int = 0
@export var interaction_area : Area3D

@export_group("Visuals")
@export var sprite_joint: Node3D
@export var sprite : AnimatedSprite3D

@export_group("Functionality")
@export var movement_component : MovementComponent
@export var input_component : InputComponent
@export var state_machine : StateMachine
@export var effects_handler: StatusEffectsHandlerNew
@export var health_component: HealthComponent

var size_mult : float = 1.0

var is_invicible : bool = false
var invincibilty_timer : int = -1:
	set(value):
		invincibilty_timer = value
		is_invicible = value > 0 

var debug_info : Dictionary[String, Variant] = {
	"process_delta": "",
	"physics_delta": "",
	
	"global_position": "",
	"velocity": "",
	"is_running": "",
	
	"input_direction": "",
	"direction": "",
	
	"shot_delay": "",
	"effects": [""]
}

func _enter_tree() -> void:
	Global.players[player_id] = self


func _process(_delta: float) -> void:
	print(effects_handler.get_default_property(MovementStats, &"walk_acceleration"))
	if movement_component:
		if (movement_component.direction.y == -1):
			pass
			#sprite.play("Y_idle-backwards")
		else:
			sprite.play("idle_front")
	
	update_debug()

func _physics_process(_delta: float) -> void:
	input_component.handle_inputs(player_id)

#region Debug Function
func update_debug() -> void:
	var text : String = ""
	
	for key in debug_info:
		if (key.contains("input_direction")):
			debug_info[key] = input_component.input_direction
		if (key.contains("process")):
			debug_info[key] = get_process_delta_time()
		elif (key.contains("physics")):
			debug_info[key] = get_physics_process_delta_time()
		elif (key.contains("effects")):
			if (effects_handler == null):
				continue
			debug_info[key] = []
			for fx in effects_handler.effects:
				debug_info[key].append_array([fx.effect_id, "%.2f" %fx.time_remaining])
		else:
			debug_info[key] = get(key)
		
		text += "%s: %s\n" % [key, str(debug_info[key])]
	
	%DebugLabel.text = text
#endregion

signal got_off_screen
func off_screen_notify() -> void:
	got_off_screen.emit()
