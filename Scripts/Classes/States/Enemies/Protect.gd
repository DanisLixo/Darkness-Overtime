extends State

@export var sprite : AnimatedSprite3D
@export var movement_component : MovementComponent
@export var navigation_component : NavigationComponent
var target : Node3D

func process(_delta: float) -> void:
	if target:
		navigation_component.target = target
		movement_component.move_direction(false, navigation_component.direction)
