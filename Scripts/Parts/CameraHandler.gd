class_name CameraHandler
extends Node3D

@export var player: Player
@export var level: Level
@export var camera: Camera3D = get_parent()

var min_bounds := Vector3(-INF, -INF, -INF)
var max_bounds := Vector3(INF, INF, INF)
var is_following_player: bool = false

func handle_mouse() -> void:
	if not camera:
		return

	# 1. Get mouse screen coordinates and project a 3D ray from the camera
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	var ray_origin: Vector3 = camera.project_ray_origin(mouse_pos)
	var ray_direction: Vector3 = camera.project_ray_normal(mouse_pos)

	# 2. Create an infinite horizontal plane at the gun's exact Y height
	var aim_plane := Plane(Vector3.UP, global_position.y)

	# 3. Find where the mouse ray hits that plane
	var target_point = aim_plane.intersects_ray(ray_origin, ray_direction)

	if target_point:
		# 4. Rotate the pivot to look at the intersection point (keeping Y flat)
		look_at(target_point, Vector3.UP)

func _physics_process(delta: float) -> void:
	if (is_following_player):
		handle_player_following()
		
func handle_player_following() -> void:
	camera.global_position.x = player.global_position.x
	camera.global_position.z = player.global_position.z
	
	camera.global_position.x = clampf(global_position.x, min_bounds.x, max_bounds.x)
	camera.global_position.z = clampf(global_position.z, min_bounds.z, max_bounds.z)

func change_focused_room(new_room: Room, player_if_null: bool = false) -> void:
	if (new_room == null):
		if (player_if_null):
			is_following_player = true
		return
	
	var properties: Dictionary = new_room.camera_properties
	
	camera.global_position.x = new_room.camera_point.global_position.x
	camera.global_position.z = new_room.camera_point.global_position.z
	
	if (properties["force_follow_player"]):
		min_bounds = properties["min_limit"]
		max_bounds = properties["max_limit"]
		is_following_player = true
	if (properties.get("copy_y_direction", false)):
		camera.global_position.y = new_room.camera_point.y
	
	camera.size = properties.get("size", 10.0)
