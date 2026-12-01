extends NPC

func _init():
	thoughts = ["I could use a seashell...", "I wonder if they can fish now", "I'm hungry"]

func _process(delta):
	super._process(delta)
	match schedule:
		"free_time":
			if executed == false:
				set_target_position(Vector2i(1280, randi_range(-768, 704)))
			executed = true
			if global_position.distance_to(player.global_position) < 100:
				if timer > 0: timer -= delta
				elif timer <= 0:
					thoughts_text.text = thoughts.pick_random()
					timer = randf_range(3, 8)
		"breakfast":
			if executed == false:
				set_target_position(eating_area + Vector2(randi_range(0, 128), randi_range(0, 128)))
				executed = true

func _on_clickbox_input_event(viewport: Node, event: InputEvent, shape_idx: int):
	if world.interacting == self:
		if player.seashell >= 1:
			player.seashell -= 1
			affection_change(1)
			if randf() > .8:
				player.energy += 1
	super._on_clickbox_input_event(viewport, event, shape_idx)
