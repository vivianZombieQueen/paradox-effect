extends StaticBody3D


@export var parent: prop


func takeDamage(damage: float = 10):
	parent.takeDamage(damage)
