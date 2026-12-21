class_name PlayerPassageArea3D
extends PlayerDetectorArea3D

enum DoorMode {ENTER_EXIT, ENTER, EXIT}

@export var mode: DoorMode
@export var room_owner: Room
@export var neighbor_room: Room

signal player_entered_room(player: Player, previous_room: Room, next_room: Room)

func _ready() -> void:
	match mode:
		DoorMode.ENTER_EXIT:
			player_entered.connect(on_room_player_entered)

func on_room_player_entered(player: Player) -> void:
	player_entered_room.emit(player, room_owner, neighbor_room)
	set_new_room_owner(room_owner, neighbor_room)

func set_new_room_owner(previous_room: Room, new_room: Room) -> void:
	room_owner = new_room
	neighbor_room = previous_room
