class_name Level
extends Node

@export var camera_handler: CameraHandler
@export var initial_room: Room

@onready var room_holder: RoomHolder = $Rooms
@onready var rooms: Array[Room] = room_holder.get_rooms()
@onready var current_room: Room = initial_room

func _ready() -> void:
	change_current_room(null, null, current_room)

func change_current_room(_player: Player, _previous_room: Room, next_room: Room) -> void:
	current_room = next_room
	
	camera_handler.change_focused_room(current_room, true)
