class_name MovementComponent
extends Node

@onready var parent : CharacterBody3D = get_parent()

@export var interaction_area : Area3D

@export var movement_stats = MovementStats.new()

@export var effects_handler : StatusEffectsHandlerNew = null

var override_values : Dictionary[StringName, Variant]
var input_direction : Vector2 = Vector2.ZERO
var direction : Vector2i = Vector2i.ZERO

var can_run : bool = true

var can_jump : bool = true
var jump_cooldown : bool = 0

var is_skidding : bool = false
var is_running : bool = false

func _ready() -> void:
	add_to_group(&"StatusAffectable")

func _register_values() -> Dictionary[StringName, Variant]:
	var default_values : Dictionary[StringName, Variant]

	return default_values
	
func move_direction(running: bool, new_input_direction: Vector2) -> void:
	if effects_handler:
		input_direction = new_input_direction
		override_values = effects_handler.override_action(StatusEffect.ActionType.MOVE)
		ground_acceleration(running)
		deceleration()

func move_tween(position:Vector3, is_sprint:bool = false):
	if effects_handler:
		override_values = movement_stats.get_overrides(StatusEffect.ActionType.MOVE)
	#var cur_speed = sprint_speed if is_sprint and sprint_speed != 0 else speed
	#var tween = create_tween()
	#tween.tween_property(parent, "position", position, cur_speed)
	#return tween
	
func ground_acceleration(running: bool) -> void:
	var target_accel = override_values.get(&"MovementStats.walk_acceleration")
	var target_speed = override_values.get(&"MovementStats.walk_max_speed")
	if (can_run and running):
		target_accel = override_values.get(&"MovementStats.run_acceleration")
		target_speed = override_values.get(&"MovementStats.run_max_speed")

	if (input_direction.x != 0.0):
		parent.velocity.x = move_toward(parent.velocity.x, target_speed * input_direction.x, target_accel)
	if (input_direction.y != 0.0):
		parent.velocity.z = move_toward(parent.velocity.z, target_speed * input_direction.y, target_accel)

func deceleration() -> void:
	var target_decel : float = override_values.get(&"MovementStats.walk_deceleration", 0.0) if !is_skidding else override_values.get(&"MovementComponent.run_deceleration", 0.0)
	if (input_direction.x == 0.0):
		parent.velocity.x = move_toward(parent.velocity.x, 0.0, target_decel)
	if (input_direction.y == 0.0):
		parent.velocity.z = move_toward(parent.velocity.z, 0.0, target_decel)
	if (parent.velocity == Vector3.ZERO):
		is_skidding = false
		
func jump() -> void:
	override_values = effects_handler.override_action(StatusEffect.ActionType.JUMP)
	parent.velocity.y = -override_values.get(&"MovementStats.jump_height")

func _physics_process(_delta: float) -> void:
	if not parent.is_on_floor() and effects_handler:
		var gravity: float = override_values.get(&"MovementStats.jump_gravity", 0.23)
		parent.velocity.y -= gravity
		deceleration()
