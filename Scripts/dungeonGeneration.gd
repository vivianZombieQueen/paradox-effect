extends Node3D

# default room to load if a room is invalid
var defaultRoom = preload("res://Scenes/Room Types/basic_room.tscn")


# list of scenes to attempt to spawn as rooms
# first room is the starting room
@export var roomTypes: Array[PackedScene] = [preload("res://Scenes/Room Types/basic_room.tscn")]


# the max amount of rooms it will generate
@export var maxRooms: int = 5


# array of all the rooms created for the dungeon
var createdRooms: Array[Node3D] = []
# determines which createdRooms are valid
var validRooms: Array[bool] = []


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# make sure every RoomType is a valid RoomType
	for i in roomTypes.size():
		var roomInst = roomTypes[i].instantiate()
		
		if !(roomInst.has_meta("RoomType")):
			print(str(roomTypes[i]) + " is not a valid RoomType!")
			# replace invalid room with default room
			roomTypes.set(i, defaultRoom)
	
	
	
	generateDungeon()




func generateDungeon():
	# stores newly created rooms
	var newRoom: roomType
	
	# create starting room
	newRoom = roomTypes[0].instantiate()
	
	createRoom(newRoom)
	
	for i in maxRooms:
		# get an existing valid room
		var roomIndex = 0
		if validRooms.has(true):
			while validRooms[roomIndex] != true:
				roomIndex = SeedHandler.roomRNG.randi_range(0, validRooms.size() - 1)
		else:
			print("can't fit more rooms!")
			print(validRooms)
			print(createdRooms)
			break
		
		
		# set parent room
		var parentRoom: roomType = createdRooms[roomIndex]
		
		# make random new room
		newRoom = roomTypes[SeedHandler.roomRNG.randi_range(0, roomTypes.size() - 1)].instantiate()
		createRoom(newRoom)
		
		
		# get the entry and exit points
		var entryIndex = parentRoom.useRoom()
		var exitIndex = newRoom.useRoom()
		
		# store the Marker3Ds that represent the entrance/exit to a room
		# entry is the door from the previous room you ENTER from
		# exit is the door from the new room you EXIT from
		var entryPoint: Marker3D = parentRoom.spawnPositions.get(entryIndex)
		var exitPoint: Marker3D = newRoom.spawnPositions.get(exitIndex)
		
		# set the rotation of the new room to be opposite of the rotation of the entry point
		# add the exit point's rotation to fix offsets
		newRoom.global_rotation.y = (entryPoint.global_rotation.y + PI) - exitPoint.rotation.y
		
		# force update transform to prevent potential issues
		newRoom.force_update_transform()
		
		# get the offset between the new room's origin and the exit door's position
		var newRoomExitOffset: Vector3 = newRoom.global_position - exitPoint.global_position
		
		# move the new room to the entry door, then add the offset
		newRoom.global_position = entryPoint.global_position + newRoomExitOffset
		
		# uses up the room's spawn positions
		parentRoom.usedPositions.set(entryIndex, true)
		newRoom.usedPositions.set(exitIndex, true)
		
		# mark parent room as invalid if needed
		if parentRoom.usedUp():
			validRooms.set(roomIndex, false)
		
		# force update transform to prevent potential issues
		newRoom.force_update_transform()
		await get_tree().physics_frame
		
		# make sure new room has space. remove it from world and boths arrays if it doesn't
		if newRoom.checkOverlap():
			createdRooms.remove_at(-1)
			validRooms.remove_at(-1)
			newRoom.queue_free()
		
		
		else:
			# if rooms successfully generated, open the respective doorways.
			newRoom.openDoorway(exitIndex)
			parentRoom.openDoorway(entryIndex)
			
			# spawn props in room
			newRoom.spawnProps()
			
			newRoom.enableNav()
			
			# make sure the new room has more entry points
			if createdRooms.get(createdRooms.size() - 1).usedUp():
				validRooms.set(createdRooms.size() - 1, false)
	
	print(str(createdRooms.size()) + " rooms successfully generated!")



func createRoom(room):
	add_child(room)
	createdRooms.append(room)
	validRooms.append(true)
