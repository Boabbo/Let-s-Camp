extends NPC

var fishing_spot

func _init():
	thoughts = ["tikitiki", "Where are they?", "I wanna fish"]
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
		world.interact_button2.hide()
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
				set_target_position(eating_area + Vector2(randi_range(0, 128), randi_range(0, 128)))
				executed = true

func fishermen_assemble(place: Vector2i):
	fishing_spot = place

func interact(event: String):
	if world.interacting != self:
		return
	match event:
		"Talk":
			world.interact_text.text = ["TIKITIKI", "We can fish now right?"].pick_random()
			world.timer["interact_text"] = 5

func schedule_change(new_event: String):
	super.schedule_change(new_event)
	fishing_spot = null
