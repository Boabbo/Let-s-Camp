extends Node2D

signal schedule_change(schedule)
var player
@onready var interact_screen := $screen/character_interact
@onready var avatar_image := $screen/character_interact/avatar_box/avatar_image
@onready var text_text := $screen/character_interact/text_text
@onready var camera := $camera
@onready var extras := $extras
@onready var energy_bar := $screen/screen/energy_bar
var timer := {"Seashell": 10.0, "Sand": 0.0}
var seashell := {"Max": 10, "Number": 0, "CD": [5, 10]}
var interacting: Character
var data: Dictionary

func _ready():
	data = load_data()["Characters"]
	instantiate_characters(data)
	player = get_node("Ivan")
	for group in data:
		for person in data[group].keys().slice(2):
			if person == "Ivan":
				continue
			get_node(person).player = player
	camera.player = player
	camera.global_position = player.global_position + Vector2(0, -100)
	
	while seashell["Number"] < seashell["Max"]:instantiate_clam()
	
	var broom_pos = [Vector2(320, -32), Vector2(288, 320)]
	for i in 2:
		var thing = preload("res://scenes/broom.tscn").instantiate()
		thing.global_position = broom_pos[i]
		add_child(thing)
	
	emit_signal("schedule_change", "free_time")
	
func instantiate_characters(character_data: Dictionary):
	for group in character_data:
		for person in character_data[group].keys().slice(2):
			var character = load_data()["Characters"][group][person]
			var thing = preload("res://scenes/character.tscn").instantiate()
			thing.global_position = Vector2(
				randi_range(character_data[group]["eating_pos"][0], character_data[group]["eating_pos"][0] + 128),
				randi_range(character_data[group]["eating_pos"][1], character_data[group]["eating_pos"][1] + 128)
				)
			thing.name = person
			var temp = ""
			for i in person.to_lower():
				if i == " ":
					temp += "_"
				else:
					temp += i
			thing.set_script(load(str("res://scripts/characters/", temp, ".gd")))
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
	thing.skin.texture = thing.skin.texture.duplicate()
	thing.skin.texture.region.position = Vector2(192 + randi_range(0,3) * 16, 0)
	seashell["Number"] += 1
	thing.global_rotation = randf_range(-PI, PI)

func _process(delta):
	for item in timer:
		if timer[item] >= 0:
			timer[item] -= delta
	if seashell["Number"] < seashell["Max"]:
		if timer["Seashell"] < 0:
			timer["Seashell"] = randi_range(seashell["CD"][0], seashell["CD"][1])
			instantiate_clam()
	if interacting:
		interact_screen.show()
		text_text.text = str(interacting.name, ": ", interacting.affection)
		avatar_image.texture.region = interacting.skin.texture.region
	else:
		interact_screen.hide()
	if timer["Sand"] < 0:
		fill_area(Rect2i(Vector2i(1, -1),Vector2i(16, 11)), Vector2i(3 ,5), .025)
		timer["Sand"] = 10
	energy_bar.value = player.energy

func fill_area(area: Rect2i, cell: Vector2i, proportion := 1.0, tilemap: TileMapLayer= extras):
	for y in area.size.y:
		for x in area.size.x:
			if randf() < proportion:
				tilemap.set_cell(Vector2i(x, y) + area.position, 1, cell)
