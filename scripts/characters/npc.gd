extends Character
class_name NPC

var particles: CPUParticles2D

var target_position: Vector2
var timer = -.1
var executed := true

var astar := AStarGrid2D.new()
var path: Array[Vector2i] = []
var path_index := 0
var tilemap: TileMapLayer
var agent: NavigationAgent2D
var desired_velocity := Vector2.ZERO

var eating_area: Vector2
var affection := 0
var thoughts: Array
var food_phase := "meeting"
var cook_job := ""
const cleaning_area = [Vector2i(48, -680), Vector2i(48, -248), Vector2i(80, 440), Vector2i(112, 440), Vector2i(144, 440)]

func initialise():
	super.initialise()
	target_position = global_position
	tilemap = world.get_node("background")
	agent = get_node("navigator")
	setup_pathfind()
	var temp = load_data()["Characters"][group]["eating_pos"]
	eating_area = Vector2(temp[0], temp[1])
	agent.velocity_computed.connect(_on_velocity_computed)
	add_to_group("npc")
	clickbox.input_event.connect(_on_clickbox_input_event)
	particles = get_node("particles")

func _physics_process(_delta):
	desired_velocity = Vector2.ZERO
	if path_index < path.size():
		var next_position = tilemap.to_global(tilemap.map_to_local(path[path_index]))
		if global_position.distance_to(next_position) < 3.0:
			path_index += 1
		desired_velocity = global_position.direction_to(next_position) * SPEED
	agent.velocity = desired_velocity

func schedule_change(new_event: String):
	super.schedule_change(new_event)
	executed = false
	set_target_position(global_position)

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

func _process(_delta):
	if not player:
		return
	if global_position.distance_to(player.global_position) > 100:
		thoughts_text.text = ""
		if world.interacting == self:
			world.interacting = null
	if global_position != target_position:
		set_target_position(target_position)

func _on_clickbox_input_event(_viewport: Node, event: InputEvent, _shape_idx: int):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if global_position.distance_to(player.global_position) < 100:
				world.interacting = self

func affection_change(value: int):
	if value == 0: return
	if affection + value > 100: affection = value
	if affection + value < 0: affection = 0
	affection += value
	if value > 0:
		particles.emitting = true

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
