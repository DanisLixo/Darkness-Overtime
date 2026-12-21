extends CharacterBody2D
@export var health_component : HealthComponent
@export var state_machine : StateMachine
@export var movement_component : MovementComponent

@export var protect_area : Area3D

var current_allies : Array[Node3D]

func _physics_process(_delta: float) -> void:
	move_and_slide()

func die():
	queue_free()
