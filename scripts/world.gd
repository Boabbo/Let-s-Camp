extends Node2D

signal schedule_change(schedule)
var player
@onready var interact_screen := $screen/interact_screen
@onready var avatar_image := $screen/interact_screen/avatar_image
@onready var character_text := $screen/interact_screen/character_text
@onready var interact_text := $screen/interact_screen/interact_text
@onready var interact_button1 := $screen/interact_screen/interact_button1
@onready var interact_button2 := $screen/interact_screen/interact_button2
@onready var gameplay_screen := $screen/gameplay_screen
@onready var time_text := $screen/gameplay_screen/time_text
@onready var energy_bar := $screen/gameplay_screen/energy_bar
@onready var camera := $camera
@onready var background := $background
@onready var extras := $extras
var timer := {"Seashell": 10.0, "Sand": 0.0, "interact_text": 0.0}
var seashell := {"Max": 50, "Number": 0, "CD": [5, 10]}
var interacting: Character
var data: Dictionary
var time = {"day": 2, "hour": 5, "minute": 55, "second": 0}

func _ready():
	data = load_data()
	var dataa = data["Characters"]
	instantiate_characters(dataa)
	player = get_node("Ivan")
	for group in dataa:
		for person in dataa[group].keys().slice(2):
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
			if character.has("groups"):
				for groupp in character["groups"]:
					thing.add_to_group(groupp)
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
	thing.base_pos = Vector2(randi_range(1216 + 20, 1408 - 20), randi_range(-2784 + 20, 3680 - 20))
	thing.global_position = thing.base_pos + Vector2(240, 0)
	add_child(thing)
	thing.skin.texture = thing.skin.texture.duplicate()
	thing.skin.texture.region.position = Vector2(192 + randi_range(0,3) * 16, 0)
	seashell["Number"] += 1
	thing.global_rotation = randf_range(-PI, PI)

func _process(delta):
	time["second"] += delta #* 60
	if time["second"] >= 60:
		time["minute"] += 1
		time["second"] -= 60
	if time["minute"] >= 60:
		time["hour"] += 1
		time["minute"] -= 60
		check_schedule()
	for item in timer:
		if timer[item] >= 0:
			timer[item] -= delta
	if seashell["Number"] < seashell["Max"] and timer["Seashell"] < 0:
		timer["Seashell"] = randi_range(seashell["CD"][0], seashell["CD"][1])
		instantiate_clam()
	if interacting:
		interact_screen.show()
		character_text.text = str(interacting.name, ": ", interacting.affection, "%")
		avatar_image.texture.region = interacting.skin.texture.region
		gameplay_screen.hide()
	else:
		interact_screen.hide()
		gameplay_screen.show()
		interact_text.text = ""
	if timer["interact_text"] < 0:
		interact_text.text = ""
	energy_bar.value = player.energy
	time_text.text = "%02d:%02d" % [time["hour"], time["minute"]]

func check_schedule():
	var day_key = str("Day ", time["day"]) 
	var schedule = data["Schedule"]
	if not schedule.has(day_key): return
	if schedule[day_key].has(str(time["hour"])):
		emit_signal("schedule_change", schedule[day_key][str(time["hour"])])
		print(schedule[day_key][str(time["hour"])])

func fill_area(area: Rect2i, cell: Vector2i, proportion := 1.0, tilemap: TileMapLayer= extras):
	for y in area.size.y:
		for x in area.size.x:
			if randf() < proportion:
				tilemap.set_cell(Vector2i(x, y) + area.position, 1, cell)

func _on_interact_button1_pressed():
	interacting.interact(interact_button1.text)

func _on_interact_button2_pressed():
	interacting.interact(interact_button2.text)
