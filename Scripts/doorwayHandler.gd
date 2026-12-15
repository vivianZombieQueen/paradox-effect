class_name doorwayHandler
extends Node3D


# static body of the default wall
@export var defaultWall: StaticBody3D
# static body of wall with doorway
@export var doorwayWall: StaticBody3D


# hides default wall mesh and disables default wall collision
# shows doorway wall mesh and enables doorway wall collision
func openDoorway():
	# disable and hide default wall
	if defaultWall != null:
		defaultWall.hide()
		defaultWall.set_collision_layer_value(5, false)
		defaultWall.set_collision_layer_value(32, true)
	
	# enable and show doorway wall
	if doorwayWall != null:
		doorwayWall.show()
		doorwayWall.set_collision_layer_value(5, true)
		doorwayWall.set_collision_layer_value(32, false)


# the opposite of open doorway, as expected
# i probably wont need this
func closeDoorway():
	# enable and show default wall
	if defaultWall != null:
		defaultWall.show()
		defaultWall.set_collision_layer_value(5, true)
		defaultWall.set_collision_layer_value(32, false)
	
	# disable and hide doorway wall
	if doorwayWall != null:
		doorwayWall.hide()
		doorwayWall.set_collision_layer_value(5, false)
		doorwayWall.set_collision_layer_value(32, true)
