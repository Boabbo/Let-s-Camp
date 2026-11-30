extends Character

var seashell := 0
var conditions := {"is_sweeping": false}

func _physics_process(delta):
	super._physics_process(delta)
	var input_dir = Input.get_vector("A", "D", "W", "S")
	if input_dir:
		velocity = velocity.lerp(input_dir * SPEED, .7) 
	else:
		velocity = velocity.lerp(Vector2.ZERO, .3)
	if conditions["is_sweeping"] == true:
		var coords = world.extras.local_to_map(world.extras.to_local(global_position))
		world.extras.set_cell(coords, -1)
