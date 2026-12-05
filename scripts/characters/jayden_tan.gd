extends NPC

var fishing_spot

func _init():
	thoughts = ["I could use a seashell...", "I wonder if they can fish now", "I'm hungry"]
	timer = {"thought": 0.0, "": 0.0}

func _process(delta):
	super._process(delta)
	if global_position.distance_to(player.global_position) < 100:
		if timer["thought"] > 0: timer["thought"] -= delta
		elif timer["thought"] <= 0:
			thoughts_text.text = thoughts.pick_random()
			timer["thought"] = randf_range(3, 8)
	if world.interacting == self:
		world.interact_button1.text = ("Talk")
		world.interact_button2.text = str("Give seashells")
		if player.seashell >= 1:
			world.interact_button2.show()
		elif player.seashell < 1:
			world.interact_button2.hide()
		world.interact_text.text = str("schedule: ", schedule, "food_phase: ", food_phase, " | distance: ",global_position.distance_to(target_position))
	match schedule:
		"free_time":
			if executed == false:
				executed = true
				await get_tree().create_timer(randf_range(0, 2)).timeout
				if not fishing_spot:
					get_tree().call_group("fishermen", "fishermen_assemble", Vector2i(1280, randi_range(-1312, 3040)))
				set_target_position(fishing_spot + Vector2i(0, randi_range(-3, 3) * 32))
			fishing_spot = null
		"food_time":
			if executed == false:
				food_phase = "meeting"
				executed = true
			match food_phase:
				"meeting":
					set_target_position(eating_area + Vector2(randi_range(0, 128), randi_range(0, 128)))
					if global_position.distance_to(eating_area + Vector2(64, 64)) < 60:
						food_phase = "wait"
				"wait":
					for character in get_tree().get_nodes_in_group(group):
						if character.food_phase == "wait": food_phase = "cook"
				"cook":
					pass
				"eat":
					pass
				"clean":
					pass
				"finish":
					food_phase = ""
					executed = false
					schedule = "free_time"

func fishermen_assemble(place: Vector2i):
	fishing_spot = place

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
		
func schedule_change(new_event: String):
	super.schedule_change(new_event)
	fishing_spot = null
