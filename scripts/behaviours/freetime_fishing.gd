extends Behaviour

func start():
	await get_tree().create_timer(randf_range(0, 2)).timeout
	if not character.fishing_spot:
		get_tree().call_group("fishermen", "fishermen_assemble", Vector2i(1280, randi_range(-1312, 3040)))

func update(delta):
	pass
