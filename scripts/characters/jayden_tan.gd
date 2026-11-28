extends NPC

func _process(_delta):
	match schedule:
		"free_time":
			if executed == false:
				set_target_position(Vector2i(1280, -160))
			executed = true
		"breakfast":
			if executed == false:
				set_target_position(eating_area + Vector2(randi_range(0, 128), randi_range(0, 128)))
				executed = true
