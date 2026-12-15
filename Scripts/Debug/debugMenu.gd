extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_line_edit_text_submitted(new_text: String) -> void:
	# get the int of the text input
	var seed = int(new_text)
	
	# if no text input, make new seed
	if new_text.is_empty():
		seed = hash(randf())
	
	# if seed = 0 but more than 1 character, use hash on the text
	if seed == 0 and new_text.length() != 1:
		SeedHandler.setSeed(hash(new_text))
	# otherwise use the actual seed int
	else:
		SeedHandler.setSeed(seed)
	
	get_tree().change_scene_to_file("res://Scenes/dev_map.tscn")
