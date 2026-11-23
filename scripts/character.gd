extends CharacterBody2D

var world
var schedule := ""
const SPEED = 30

func _ready():
	world = get_parent()
	world.schedule_change.connect(schedule_change)

func schedule_change(new_event: String):
	schedule = new_event

func _process(_delta):
	if schedule == "breakfast":
		pass
