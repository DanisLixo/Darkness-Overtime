extends Node3D

@export var bullet_scene : PackedScene
@export var gun_pivot : Marker3D

@onready var camera: Camera3D = get_viewport().get_camera_3d()

var can_shoot := true
var shot_delay := 0.0
# Would this interpret the owner as a Player even if it isn't?
# No bro lmao

@onready var player : Player = owner

signal gun_shot

func _ready() -> void:
	gun_shot.connect(gun_fired)

func gun_fired() -> void:
	shot_delay = 0.2

func _process(delta: float) -> void:
	if (shot_delay > 0.0):
		shot_delay -= delta

func _physics_process(_delta: float) -> void:
	handle_input()
	handle_direction()

func handle_input() -> void:
	if (InputComponent.player_action_pressed(InputComponent.Action.SHOOT, player.player_id)):
		throw_projectile()

func handle_direction() -> void:
	if not camera:
		return

	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	var ray_origin: Vector3 = camera.project_ray_origin(mouse_pos)
	var ray_direction: Vector3 = camera.project_ray_normal(mouse_pos)
	
	var plane: Plane = Plane(Vector3.UP, global_position.y)
	
	# What the fuck is a Plane.
	var target_point: Variant = plane.intersects_ray(ray_origin, ray_direction)
	if (target_point != null):
		look_at(target_point, Vector3.UP)

func throw_projectile() -> void:
	if (!can_shoot || shot_delay > 0.0): 
		return
		
	if (!bullet_scene):
		return
	
	var bullet := bullet_scene.instantiate()
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = gun_pivot.global_position
	bullet.set_direction(Vector2.UP.rotated(deg_to_rad(rotation_degrees.y)))
	AudioManager.play_sfx("gun_shot", false, global_position)
	
	gun_shot.emit()
