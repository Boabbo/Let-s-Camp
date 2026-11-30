extends Area2D

var world: Node2D
var player: Character
var player_hand: Node2D
var animator: AnimationPlayer
var base_pos: Vector2
var taken := false

func _ready():
	world = get_node("/root/world")
	player = world.get_node("Ivan")
	player_hand = player.get_node("skin/hand")
	animator = get_node("animator")
	base_pos = global_position

func _on_body_entered(body):
	if body == player and not taken:
		global_position = player.global_position
		taken = true

func _process(_delta):
	if not taken:
		animator.play("idle")
		player.conditions["is_sweeping"] = false
		return
	global_position = player_hand.global_position
	animator.play("sweep")
	player.conditions["is_sweeping"] = true
	if player.global_position.distance_to(base_pos) <= 10:
		taken = false
		global_position = base_pos
