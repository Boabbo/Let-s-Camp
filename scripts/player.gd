extends CharacterBody2D

const SPEED = 60
var skin: Sprite2D
var animator: AnimationPlayer
var world: Node2D
var group
var schedule := ""
var target_position: Vector2

func initialise():
	world = get_parent()
	world.schedule_change.connect(schedule_change)
	target_position = global_position
	skin = get_node("skin")
	animator = get_node("animator")

func schedule_change(new_event: String):
	schedule = new_event

func _process(_delta):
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
