extends NPC

func _init():
	thoughts = ["I could use a seashell...", "I wonder if they can fish now", "I'm hungry"]
	timer = {"thought": 0.0, "": 0.0}

func _process(delta):
	super._process(delta)
	if world.interacting == self:
		world.interact_button1.text = ("Talk")
		world.interact_button2.text = str("Give seashells")
		if player.seashell >= 1:
			world.interact_button2.show()
		elif player.seashell < 1:
			world.interact_button2.hide()
		
	match schedule:
		"free_time":
			if executed == false:
				set_target_position(Vector2i(1280, randi_range(-768, 704)))
			executed = true
			if global_position.distance_to(player.global_position) < 100:
				if timer["thought"] > 0: timer["thought"] -= delta
				elif timer["thought"] <= 0:
					thoughts_text.text = thoughts.pick_random()
					timer["thought"] = randf_range(3, 8)
		"breakfast":
			if executed == false:
				set_target_position(eating_area + Vector2(randi_range(0, 128), randi_range(0, 128)))
				executed = true

func interact(event: String):
	if world.interacting != self:
		return
	match event:
		"Give seashells":
			if player.seashell >= 1:
				player.seashell -= 1
				affection_change(1)
				if randf() > .8:
					player.energy += 1
				world.interact_text.text = ("Thanks for the shells :)")
				world.timer["interact_text"] = 5
		"Talk":
			world.interact_text.text = ("I don't have what you want. Sorry.")
			world.timer["interact_text"] = 5
		
