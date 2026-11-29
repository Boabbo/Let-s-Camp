extends NPC

func _init():
	thoughts = ["Y’all wanna play Mafia?", "Have you seen Pretisha?"]

func _process(delta):
	super._process(delta)
	match schedule:
		"free_time":
			if timer > 0: timer -= delta
			if timer <= 0:
				if global_position.distance_to(player.global_position) < 100:
					thoughts_text.text = thoughts.pick_random()
				set_target_position(global_position + Vector2(randi_range(-2, 2), randi_range(-2, 2)) * 32)
				timer = randf_range(3, 8)
