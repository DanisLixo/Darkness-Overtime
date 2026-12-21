class_name RoomHolder
extends Node

func get_rooms() -> Array[Room]:
	var room_arr: Array[Room] = []
	
	for room: Node in get_children():
		if (room is Room):
			room_arr.push_back(room)
			
	return room_arr
