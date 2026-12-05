extends CharacterBody2D
class_name Character

var player: Character

var skin: Sprite2D
var animator: AnimationPlayer
var shirt: Sprite2D
var clickbox: Area2D
var detectbox: Area2D
var thoughts_text: Label
var world: Node2D

const SPEED = 120
var group: String
var character_name: String
var height: int
var doing_something := false

var schedule := ""

func initialise():
	world = get_parent()
	world.schedule_change.connect(schedule_change)
	skin = get_node("skin")
	animator = get_node("animator")
	shirt =  get_node("skin/shirt")
	clickbox = get_node("clickbox")
	detectbox = get_node("detectbox")
	thoughts_text = get_node("thoughts_text")

func schedule_change(new_event: String):
	schedule = new_event

func _physics_process(_delta):
	update_animation()
	move_and_slide()

func update_animation():
	if doing_something: return
	if abs(velocity.length()) > 0.1:
		animator.play("walking")
		if velocity.x < 0:
			skin.scale.x = -1
		if velocity.x > 0:
			skin.scale.x = 1
	else:
		animator.play("idle")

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

func get_surroundings_bodies() -> Array:
	var bodies = detectbox.get_overlapping_bodies()
	bodies.erase(self)
	return bodies
