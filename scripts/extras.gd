extends TileMapLayer

@onready var world = get_parent()
var timer := {"Seashell": 10.0, "Sand": 0.0,}
var seashell := {"Max": 50, "Number": 0, "CD": [5, 10]}

func activate():
	while seashell["Number"] < seashell["Max"]: instantiate_clam()

	var broom_pos = [Vector2(320, -32), Vector2(288, 320)]
	for i in 2:
		var thing = preload("res://scenes/broom.tscn").instantiate()
		thing.global_position = broom_pos[i]
		world.add_child.call_deferred(thing)

func _process(delta):
	for item in timer:
		if timer[item] >= 0:
			timer[item] -= delta
	if seashell["Number"] < seashell["Max"] and timer["Seashell"] < 0:
		timer["Seashell"] = randi_range(seashell["CD"][0], seashell["CD"][1])
		instantiate_clam()
	if timer["Sand"] < 0:
		fill_area(Rect2i(Vector2i(1, -1),Vector2i(16, 11)), Vector2i(3 ,5), .025)
		timer["Sand"] = 10

func instantiate_clam():
	var thing = preload("res://scenes/clam.tscn").instantiate()
	thing.base_pos = Vector2(randi_range(1216 + 20, 1408 - 20), randi_range(-2784 + 20, 3680 - 20))
	thing.global_position = thing.base_pos + Vector2(240, 0)
	thing.global_rotation = randf_range(-PI, PI)
	add_child(thing)
	thing.skin.texture = thing.skin.texture.duplicate()
	thing.skin.texture.region.position = Vector2(192 + randi_range(0,3) * 16, 0)
	seashell["Number"] += 1

func fill_area(area: Rect2i, cell: Vector2i, proportion := 1.0, tilemap: TileMapLayer = self):
	for y in area.size.y:
		for x in area.size.x:
			if randf() < proportion:
				tilemap.set_cell(Vector2i(x, y) + area.position, 1, cell)
