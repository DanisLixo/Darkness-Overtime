class_name NavigationComponent
extends NavigationAgent3D

@export var timer : Timer
var parent : CharacterBody3D
var direction : Vector2
var target : Node3D

func _ready() -> void:
	timer.start()
	parent = get_parent()
	timer.timeout.connect(on_timer_timeout)

func _physics_process(_delta: float) -> void:
	if parent:
		print(parent.global_position.direction_to(get_next_path_position()))
		direction.x = parent.global_position.direction_to(get_next_path_position()).x
		direction.y = parent.global_position.direction_to(get_next_path_position()).z

func on_timer_timeout():
	if target:
		target_position = target.global_position
