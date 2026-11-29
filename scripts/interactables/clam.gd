extends Area2D

var world
var player
var base_pos: Vector2

func _ready():
	player = get_node("/root/world/Ivan")
	world = get_node("/root/world")

func _process(_delta):
	global_position = global_position.lerp(base_pos, .03)

func _on_body_entered(body):
	if body == player:
		world.seashell["Number"] -= 1
		player.seashell += 1
		queue_free()
