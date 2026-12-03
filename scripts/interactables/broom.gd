extends Area2D

var world: Node2D
var player: Character
var player_hand: Node2D
var animator: AnimationPlayer
var base_pos: Vector2
var taken := false
var timers := {}
var energy_timer := 0.0
var interacting_text := "Drop"

func _ready():
	world = get_node("/root/world")
	player = world.get_node("Ivan")
	player_hand = player.get_node("skin/hand")
	animator = get_node("animator")
	base_pos = global_position

func _on_body_entered(body):
	if body == player and not taken and player.interacting == null:
		global_position = player.global_position
		taken = true
		player.interacting = self

func _process(delta):
	for item in timers:
		if timers[item] <= 0:
			timers.erase(item)
			return
		if timers[item] > 0: timers[item] -= delta
	if not taken:
		animator.play("idle")
		return
	global_position = player_hand.global_position
	animator.play("sweep")
	if player.global_position.distance_to(base_pos) <= 10:
		taken = false
		global_position = base_pos
		player.interacting = null
	if energy_timer >= 0: energy_timer -= delta
	if energy_timer < 0:
		player.energy -= 1
		energy_timer = 5
	var coords = world.extras.local_to_map(world.extras.to_local(global_position))
	if world.extras.get_cell_source_id(coords) != -1:
		world.extras.set_cell(coords, -1)
		for character in player.get_surroundings_bodies():
			if not timers.has(character) and character is Character:
				if randf() > .5:
					character.affection_change(1)
				timers[character] = 5.0
	if world.background.get_cell_atlas_coords(coords) != Vector2i(0, 7):
		taken = false
		player.interacting = null
