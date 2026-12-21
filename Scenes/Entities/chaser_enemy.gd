extends CharacterBody2D
@export var health_component : HealthComponent
@export var movement_component : MovementComponent
@export var hitbox_component : HitboxComponent
@export var effects_handler : StatusEffectsHandler
@export var bt_player: BTPlayer
@export var navigation_component: NavigationComponent

func _ready() -> void:
	health_component.changed_health.connect(set_health)
	health_component.killed.connect(die)
	hitbox_component.area_entered.connect(hit_player.bind())
	bt_player.blackboard.set_var(&"current_health", health_component.current_health)
	bt_player.blackboard.set_var(&"half_health", health_component.current_health / 2.)
	
func _physics_process(_delta: float) -> void:
	move_and_slide()
	if get_tree().get_node_count_in_group(&"Players") != 0:
		navigation_component.target = get_tree().get_first_node_in_group(&"Players")
		bt_player.blackboard.set_var(&"player_available", true)
	bt_player.blackboard.set_var(&"target", navigation_component.direction)
	
func _process(_delta: float) -> void:
	if health_component.current_health <= health_component.max_health / 2.:
		effects_handler.set_default_property(MovementStats, &"walk_max_speed", 500)


func set_health():
	bt_player.blackboard.set_var(&"current_health", health_component.current_health)

func die():
	queue_free()
	
func hit_player(player:Node2D):
	
	pass
