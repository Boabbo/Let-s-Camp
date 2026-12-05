extends Area2D

var world: Node2D
var player: Character
var skin: Sprite2D
var base_pos: Vector2

func _ready():
	player = get_node("/root/world/Ivan")
	world = get_node("/root/world")
	skin = get_node("skin")

func _process(_delta):
	global_position = global_position.lerp(base_pos, .03)

func _on_body_entered(body):
	if body == player:
		world.extras.seashell["Number"] -= 1
		player.seashell += 1
		player.energy += 1
		queue_free()
