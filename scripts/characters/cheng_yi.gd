extends NPC

var fishing_spot
var cook_duration := 0.0
var eat_duration := 0.0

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
		world.interact_button2.hide()
	match schedule:
		"free_time":
			if executed == false:
				executed = true
				await get_tree().create_timer(randf_range(0, 2)).timeout
				if not fishing_spot:
					get_tree().call_group("fishermen", "fishermen_assemble", Vector2i(1280, randi_range(-1312, 3040)))
				set_target_position(fishing_spot + Vector2i(0, randi_range(-3, 3) * 32))
		"food_time":
			if executed == false:
				doing_something = false
				food_phase = "meet"
				executed = true
			world.interact_text.text = str("schedule: ", schedule, "food_phase: ", food_phase, " | distance: ",global_position.distance_to(target_position))
			match food_phase:
				"meet":
					set_target_position(eating_area + Vector2(randi_range(0, 128), randi_range(0, 128)))
					food_phase = "meeting"
					doing_something = false
				"meeting":
					if global_position.distance_to(target_position) < 35:
						food_phase = "wait"
				"wait":
					for character in get_tree().get_nodes_in_group(group):
						if character.food_phase == "wait":
							food_phase = "cook"
							cook_duration = 10
				"cook":
					if cook_duration >= 0:
						cook_duration -= delta
					if cook_duration < 0:
						food_phase = "eat"
						eat_duration = 10
					doing_something = true
					animator.play("doing")
				"eat":
					set_target_position(global_position + Vector2(randi_range(-2, 2), randi_range(-2, 2)) * 32)
					food_phase = "eating"
					doing_something = false
				"eating":
					if global_position.distance_to(target_position) > 35: return
					if eat_duration >= 0:
						eat_duration -= delta
					if eat_duration < 0:
						food_phase = "clean"
					doing_something = true
					animator.play("doing")
				"clean":
					set_target_position(cleaning_area.pick_random())
					food_phase = "cleaning"
					doing_something = false
				"cleaning":
					if global_position.distance_to(target_position) > 35: return
					food_phase = "finish"
				"finish":
					doing_something = false
					food_phase = ""
					executed = false
					schedule = "free_time"

func fishermen_assemble(place: Vector2i):
	fishing_spot = place

func interact(event: String):
	if world.interacting != self:
		return
	match event:
		"Talk":
			world.interact_text.text = ["You wanna fight is it?", "Yes?"].pick_random()
			world.timer["interact_text"] = 5

func schedule_change(new_event: String):
	super.schedule_change(new_event)
	fishing_spot = null
