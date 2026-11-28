extends Node2D

signal schedule_change
var player
@onready var tex = $screen/tex
@onready var walk = $walk
@onready var camera = $camera
var timer := {"Seashell": 10.0}
var seashell := {"Max": 10, "Number": 0, "CD": [5, 10]}

func _ready():
	instantiate_characters()
	#region #player instancing
	var character_data = load_data()["Characters"]
	player = get_node("Ivan")
	player.name = "player"
	player.set_script(load("res://scripts/characters/player.gd"))
	player.group = "Group 4"
	player.character_name = "Ivan"
	var shirt = player.get_node("skin/shirt")
	shirt.material = shirt.material.duplicate()
	shirt.material.set_shader_parameter("shirt_colour", Color.html(character_data["Group 4"]["Ivan"]["house"]))
	player.initialise()
	player.set_process(true)
	#endregion
	camera.player = player
	camera.global_position = player.global_position + Vector2(0, -100)
	
	while seashell["Number"] < seashell["Max"]:instantiate_clam()
	emit_signal("schedule_change", "free_time")
	
func instantiate_characters():
	var character_data = load_data()["Characters"]
	for group in character_data:
		for person in character_data[group].keys().slice(2):
			var character = load_data()["Characters"][group][person]
			var thing = preload("res://scenes/character.tscn").instantiate()
			thing.global_position = Vector2(
				randi_range(character_data[group]["eating_pos"][0], character_data[group]["eating_pos"][0] + 128),
				randi_range(character_data[group]["eating_pos"][1], character_data[group]["eating_pos"][1] + 128)
				)
			thing.name = person
			if character.has("script"):
				thing.set_script(load(character["script"]))
			else:
				thing.set_script(load("res://scripts/characters/npc.gd"))
			thing.character_name = person
			thing.group = group
			add_child(thing)
			var shirt = thing.get_node("skin/shirt")
			shirt.material = shirt.material.duplicate()
			shirt.material.set_shader_parameter("shirt_colour", Color.html(character["house"]))
			thing.initialise()
			thing.skin.texture = thing.get_node("skin").texture.duplicate(true)
			thing.skin.texture.region.position = Vector2(
				character["atlas_pos_x"] * 32,
				character_data[group]["atlas_pos_y"] * 32,
				)
			thing.set_process(true)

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
