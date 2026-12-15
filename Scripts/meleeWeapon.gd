class_name meleeWeapon
extends Node3D

# the player to detect inputs from
@export var player: playerCharacter:
	# connect player atttack signal here to prevent _ready issues
	set(value):
		player = value
		if player and player.has_signal("attack"):
			player.attack.connect(attack)

# the collision of the weapon
@export var collision: Area3D

# animation player
@export var attackAnim: AnimationPlayer

# damage dealt
@export var damage: float = 500

# controls if another attack can happen
var canAttack: bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# disable collision and connect body_entered event
	collision.body_entered.connect(collisionOverlap)
	
	# connect animation end event
	attackAnim.animation_finished.connect(attackFinished)


func collisionOverlap(body: Node3D):
	if body.has_method("takeDamage"):
		body.takeDamage(damage)


func attack():
	if canAttack:
		canAttack = false
		attackAnim.play("attack")


func attackFinished(anim_name: StringName):
	if anim_name == "attack":
		canAttack = true
