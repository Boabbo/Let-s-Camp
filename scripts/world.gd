extends Node2D

signal schedule_change
@onready var player = %player
@onready var tex = $screen/tex
@onready var walk = $walk
var timer := {"Seashell": 10.0}
var seashell := {"Max": 10, "Number": 0, "CD": [5, 10]}

func _ready():
	emit_signal("schedule_change", "breakfast")
	while seashell["Number"] < seashell["Max"]: instantiate_clam()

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
