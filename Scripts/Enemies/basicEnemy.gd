extends CharacterBody3D


@export var navAgent: NavigationAgent3D
@export var updateTimer: Timer
@export var updateDelay: float = 0.1
@export var speed: float = 5

var player: Node3D


func _ready() -> void:
	set_physics_process(false)
	await get_tree().physics_frame
	set_physics_process(true)
	
	player = get_tree().get_first_node_in_group("player")
	updateTarget()
	updateTimer.wait_time = updateDelay
	updateTimer.start(updateDelay)


func _physics_process(delta: float) -> void:
	if not player:
		return
	
	var nextPos = navAgent.get_next_path_position()
	var dir = global_position.direction_to(nextPos)
	
	var attemptedVel = dir * speed
	
	navAgent.velocity = attemptedVel


func updateTarget():
	navAgent.target_position = player.global_position
	


func _on_update_target_timeout() -> void:
	updateTarget()


func _on_navigation_agent_3d_velocity_computed(safe_velocity: Vector3) -> void:
	velocity.x = safe_velocity.x
	velocity.z = safe_velocity.z
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * get_physics_process_delta_time()
	
	move_and_slide()


func _on_navigation_agent_3d_navigation_finished() -> void:
	updateTarget()
