class_name propSpawner
extends Node3D

@export var spawnChance: int = 30
@export var props: Array[PackedScene]
@export var parent: Node

@export_range(-360, 360, 5) var rotationMin: float = 0
@export_range(-360, 360, 5) var rotationMax: float = 0

@export var scaleMin: float = 1
@export var scaleMax: float = 1

func _ready() -> void:
	pass


# Called when the node enters the scene tree for the first time.
func spawnProp():
	# if valid props, and chance succeeds, spawn a prop from props list
	if props.size() > 0:
		if (SeedHandler.roomRNG.randi_range(1, 100) <= spawnChance):
			var newProp: prop = props.get(SeedHandler.roomRNG.randi_range(0, props.size()- 1)).instantiate()
			
			add_child(newProp)
			
			# set props position
			newProp.global_position = global_position
			
			# randomize rotation
			newProp.rotation.y = SeedHandler.roomRNG.randf_range(rotationMin, rotationMax)
			
			# randomize size
			newProp.scale.x = SeedHandler.roomRNG.randf_range(scaleMin, scaleMax)
			newProp.scale.y = newProp.scale.x
			newProp.scale.z = newProp.scale.x
			
			
			# add prop to child props list if parent is set and parent has child props list
			if parent != null:
				if "childProps" in parent:
					parent.childProps.append(newProp)
