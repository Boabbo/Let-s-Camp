extends Character

var seashell := 0

func _physics_process(delta):
	super._physics_process(delta)
	if global_position.distance_to(target_position) >= 5.0:
		velocity = global_position.direction_to(target_position) * SPEED
	else:
		velocity = Vector2.ZERO
	
