class_name roomType
extends Node3D

# list of Marker3Ds that determine valid room spawning positions
@export var spawnPositions: Array[Marker3D] = []

# list of doorway handlers that toggle the wall/doorway meshes and collision
@export var doorHandlers: Array[doorwayHandler] = []

# area3D that determines how close to another room this room can be before it isn't generated
@export var generationDenial: ShapeCast3D

# holds the static body of the room's collision
@export var roomCollision: StaticBody3D

# array that holds all prop spawner objects
@export var propSpawners: Array[propSpawner]

# nav mesh for the room
@export var navMesh: NavigationRegion3D

# area3D to detect player
@export var roomArea: Area3D


# list that determines what spawnPositions have been used
var usedPositions: Array[bool]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# disable nav mesh
	navMesh.enabled = false
	
	# for every valid spawn position, add a respective used position set to false
	for i in spawnPositions.size():
		usedPositions.append(false)


# check if any doorways have not been used
func usedUp() -> bool:
	return !usedPositions.has(false)


func getEntry() -> Marker3D:
	if usedUp():
		print("CAN'T GET ENTRY!")
		return null
	
	# pick entry points until getting an unused one
	var entryIndex = SeedHandler.roomRNG.randi_range(0, spawnPositions.size() - 1)
	
	while (usedPositions.get(entryIndex) == true):
		entryIndex = SeedHandler.roomRNG.randi_range(0, spawnPositions.size() - 1)
	
	return spawnPositions.get(entryIndex)


func useRoom() -> int:
	var index = SeedHandler.roomRNG.randi_range(0, spawnPositions.size() - 1)
	
	while (usedPositions.get(index) == true):
		index = SeedHandler.roomRNG.randi_range(0, spawnPositions.size() - 1)
	
	usedPositions.set(index, true)
	
	return index


# check if overlapping an existing room
func checkOverlap() -> bool:
	# remove collision exceptions
	generationDenial.clear_exceptions()
	
	# adds own collision as exception
	generationDenial.add_exception(roomCollision)
	
	# update shape cast
	generationDenial.force_shapecast_update()
	
	if generationDenial.is_colliding():
		return true
	
	return false


func spawnProps():
	for i in propSpawners.size():
		propSpawners[i].spawnProp()


func openDoorway(doorway: int):
	if doorHandlers[doorway] != null:
		doorHandlers[doorway].openDoorway()


func playerEnter(body: Node3D):
	if body is playerCharacter:
		navMesh.enabled = true


func playerExit(body: Node3D):
	if body is playerCharacter:
		navMesh.enabled = false


func enableNav():
	roomArea.connect("body_entered", playerEnter)
	roomArea.connect("body_exited", playerExit)
