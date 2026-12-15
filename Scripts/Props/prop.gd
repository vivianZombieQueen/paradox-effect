class_name prop
extends Node3D


@export var propSpawners: Array[propSpawner]

@export var health: float = 100

var destroyPart = preload("res://Scenes/Particles/prop_destroy_part.tscn")

var childProps: Array[prop]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawnProps()


func spawnProps():
	for i in propSpawners.size():
		propSpawners.get(i).spawnProp()


# take damage by a specified amount
func takeDamage(damage: float = 10):
	health -= damage
	
	# at 0 health destroy
	if health <= 0:
		destroy()


func destroy():
	# destroy all children
	for i in childProps.size():
		if childProps.get(i) != null:
			childProps.get(i).destroy()
	
	var newPart: GPUParticles3D = destroyPart.instantiate()
	get_tree().get_first_node_in_group("game").add_child(newPart)
	newPart.global_position = global_position
	newPart.restart()
	
	# queue free
	queue_free()
