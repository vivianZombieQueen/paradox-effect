extends Node


var currentSeed: int
var roomRNG: RandomNumberGenerator = RandomNumberGenerator.new()
var itemRNG: RandomNumberGenerator = RandomNumberGenerator.new()
var pickupRNG: RandomNumberGenerator = RandomNumberGenerator.new()


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	roomRNG.randomize()
	setSeed(roomRNG.seed)


func setSeed(seed: int):
	currentSeed = seed
	roomRNG.seed = seed + hash("_rooms")
	itemRNG.seed = seed + hash("_items")
	pickupRNG.seed = seed + hash("_pickups")
	print(currentSeed)
