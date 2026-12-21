class_name BulletClass
extends BasicEnemy

var friendly: bool = true
var SPEED := 2.0

func _ready() -> void:
	hitbox_component.area_entered.connect(hit_something.bind())

func set_direction(direction: Vector2) -> void:
	velocity.x = direction.x * SPEED
	velocity.z = direction.y * SPEED

func hit_something(_body: Area2D) -> void:
	explode()
	
func explode() -> void:
	queue_free()
