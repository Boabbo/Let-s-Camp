extends Character

var seashell := 0
var energy := 100
var interacting: Node2D

func initialise():
	super.initialise()
	remove_from_group("Group 4")
	thoughts_text.text = ""

func _physics_process(delta):
	super._physics_process(delta)
	var input_dir = Input.get_vector("A", "D", "W", "S")
	if input_dir:
		velocity = velocity.lerp(input_dir * SPEED, .7) 
	else:
		velocity = velocity.lerp(Vector2.ZERO, .3)
