class_name Room
extends Node3D

@export var is_initial: bool = get_index() == 0
@export var camera_point: Node3D
@export var camera_limiter: MeshInstance3D
@export var camera_properties: Dictionary = {
	"size": 10.0,
	"copy_y_position": false,
	"force_follow_player": false
}

func _ready() -> void:
	camera_limiter.hide()
	camera_properties["min_limit"] = camera_limiter.position - camera_limiter.mesh.size
	camera_properties["max_limit"] = camera_limiter.position + camera_limiter.mesh.size
