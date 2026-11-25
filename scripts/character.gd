extends CharacterBody2D

const SPEED = 60
@onready var skin = get_node("skin")
@onready var animator = get_node("animator")
var world
var schedule := ""
var target_position: Vector2

func _ready():
	world = get_parent()
	world.schedule_change.connect(schedule_change)
	target_position = global_position

func schedule_change(new_event: String):
	schedule = new_event

func _process(delta):
	if global_position.distance_to(target_position) >= 5.0:
		velocity = global_position.direction_to(target_position) * SPEED
	else:
		velocity = Vector2.ZERO
	
	if abs(velocity.x) > 0:
		animator.play("walking")
		if velocity.x < 0:
			skin.flip_h = true
		if velocity.x > 0:
			skin.flip_h = false
	else:
		animator.play("idle")
	
	move_and_slide()
