extends Node2D

signal schedule_change
var player
@onready var tex = $screen/tex
@onready var walk = $walk
var timer := {"Seashell": 10.0}
var seashell := {"Max": 10, "Number": 0, "CD": [5, 10]}

func _ready():
	emit_signal("schedule_change", "breakfast")
	while seashell["Number"] < seashell["Max"]: instantiate_clam()
	var character_data = load_data()["Characters"]
	for group in ["Group 1","Group 2","Group 3","Group 4"]:
		for person in character_data[group].keys().slice(2):
			var character = load_data()["Characters"][group][person]
			var thing = preload("res://scenes/character.tscn").instantiate()
			thing.global_position = Vector2(
				randi_range(character_data[group]["start_pos"][0], character_data[group]["start_pos"][0] + 128),
				randi_range(character_data[group]["start_pos"][1], character_data[group]["start_pos"][1] + 128)
				)
			thing.get_node("skin").texture = thing.get_node("skin").texture.duplicate(true)
			thing.get_node("skin").texture.region.position = Vector2(
				character["atlas_pos_x"] * 32,
				character_data[group]["atlas_pos_y"] * 32,
				)
			thing.name = person
			thing.set_script(load("res://scripts/character.gd"))
			add_child(thing)
			thing.set_process(false)
			thing.initialise()
			thing.set_process(true)
	var characters = []
	for group in ["Group 1","Group 2","Group 3","Group 4"]:
		for person in character_data[group].keys().slice(2):
			characters.append([person, group])
	var chosen = characters.pick_random()
	get_node(chosen[0]).name = "player"
	player = get_node("/root/world/player")
	player.set_script(load("res://scripts/player.gd"))
	player.set_process(false)
	player.initialise()
	player.set_process(true)
	player.group = chosen[1]
	characters = null
	chosen = null

func load_data():
	var file_path = "res://scripts/set_up.json"
	if not FileAccess.file_exists(file_path):
		return null
	var file = FileAccess.open(file_path, FileAccess.READ)
	var json_text = file.get_as_text()
	file.close()
	var parsed_data = JSON.parse_string(json_text)
	if parsed_data == null:
		return null
	return parsed_data

func instantiate_clam():
	var thing = preload("res://scenes/clam.tscn").instantiate()
	thing.base_pos = Vector2(randi_range(1216 + 20, 1408 - 20), randi_range(-1152 + 20, 768 - 20))
	thing.global_position = thing.base_pos + Vector2(240, 0)
	add_child(thing)
	seashell["Number"] += 1

func _input(event):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			walk.clear()
			player.target_position = get_global_mouse_position()
			var tile_coords = walk.local_to_map(get_global_mouse_position())
			walk.set_cell(tile_coords, 0, Vector2i(3, 5))

func _process(delta):
	for item in timer:
		if timer[item] >= 0:
			timer[item] -= delta
	if seashell["Number"] < seashell["Max"]:
		if timer["Seashell"] <= 0:
			timer["Seashell"] = randi_range(seashell["CD"][0], seashell["CD"][1])
			instantiate_clam()
