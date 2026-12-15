class_name playerCharacter
extends CharacterBody3D

# attack signal
signal attack

# movement speed
@export var speed: float = 5.0
# jump velocity
@export var jumpVel: float = 4.5

# camera sensitivity
@export var cameraSens: float = 50

# camera
@export var camera: Camera3D

var mouseVis: bool = false

# handles camera movement
var lookDir: Vector2


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	#else:
		#velocity.y = -abs(get_floor_normal().y) * 0.1 * delta
	
	
	# attack input
	if Input.is_action_just_pressed("attack"):
		emit_signal("attack")
	
	
	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jumpVel
	
	
	# toggle mouse
	if Input.is_action_just_pressed("pause"):
		mouseVis = !mouseVis
		if mouseVis:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	
	if Input.is_action_just_pressed("summon"):
		var testEnemy: CharacterBody3D = preload("res://Scenes/Enemies/basicEnemy.tscn").instantiate()
		get_tree().get_first_node_in_group("game").add_child(testEnemy)
		testEnemy.global_position = global_position
	
	
	if Input.is_action_just_pressed("quit"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		get_tree().change_scene_to_file("res://Scenes/debug_menu.tscn")
	
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("moveLeft", "moveRight", "moveForward", "moveBackward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
	
	rotateCamera(delta)
	
	move_and_slide()



func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		lookDir = event.relative * 0.01


# rotates the camera
func rotateCamera(delta: float):
	var input = Input.get_vector("lookLeft", "lookRight", "lookDown", "lookUp")
	lookDir += input
	rotation.y -= lookDir.x * cameraSens * delta
	camera.rotation.x = clamp(camera.rotation.x - lookDir.y * cameraSens * delta, -1.5, 1.5)
	lookDir = Vector2.ZERO
