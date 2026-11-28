extends Character
class_name NPC

var timer := -.1
var executed := true

var astar := AStarGrid2D.new()
var path: Array[Vector2i] = []
var path_index := 0
var tilemap: TileMapLayer
var agent: NavigationAgent2D
var desired_velocity := Vector2.ZERO

var eating_area: Vector2

func initialise():
	super.initialise()
	tilemap = world.get_node("background")
	agent = get_node("navigator")
	setup_pathfind()
	var temp = load_data()["Characters"][group]["eating_pos"]
	eating_area = Vector2(temp[0], temp[1])
	agent.velocity_computed.connect(_on_velocity_computed)
	add_to_group("npc")

func _physics_process(delta):
	desired_velocity = Vector2.ZERO
	if path_index < path.size():
		var next_cell = path[path_index]
		var next_position = tilemap.to_global(tilemap.map_to_local(path[path_index]))
		if global_position.distance_to(next_position) < 3.0:
			path_index += 1
		desired_velocity = global_position.direction_to(next_position) * SPEED
	agent.velocity = desired_velocity

func schedule_change(new_event: String):
	super.schedule_change(new_event)
	executed = false

func set_target_position(new_position: Vector2):
	target_position = new_position
	agent.target_position = new_position
	pathfind()

func setup_pathfind():
	astar.region = tilemap.get_used_rect()
	astar.cell_size = tilemap.tile_set.tile_size
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astar.update()
	for cell in tilemap.get_used_cells():
		var tile_data = tilemap.get_cell_tile_data(cell)
		if tile_data and tile_data.get_custom_data("blocked"):
			astar.set_point_solid(cell)

func pathfind():
	var start = tilemap.local_to_map(tilemap.to_local(global_position))
	var end = tilemap.local_to_map(tilemap.to_local(target_position))
	if astar.is_point_solid(end):
		path.clear()
		return
	path = astar.get_id_path(start, end)
	path_index = 1

func _on_velocity_computed(safe_velocity: Vector2):
	velocity = safe_velocity
	update_animation()
	move_and_slide()

func _is_tile_occupied(cell: Vector2i):
	for npc in get_tree().get_nodes_in_group("npc"):
		if npc == self: continue
		var npc_cell = tilemap.local_to_map(tilemap.to_local(npc.global_position))
		if npc_cell == cell:
			return true
	return false

func _process(delta):
	match schedule:
		"free_time":
			if timer > 0: timer -= delta
			elif timer <= 0:
				set_target_position(global_position + Vector2(randi_range(-2, 2) * 32, randi_range(-2, 2) * 32))
				timer = randf_range(3, 8)
		"breakfast":
			if executed == false:
				set_target_position(eating_area + Vector2(randi_range(0, 128), randi_range(0, 128)))
				executed = true
