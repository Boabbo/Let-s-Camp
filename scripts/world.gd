extends Node2D

signal schedule_change
@onready var player = %player

func _ready():
	emit_signal("schedule_change", "breakfast")

#func _process(_delta):
	#player.target_position = get_global_mouse_position()

func _input(event):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			player.target_position = get_global_mouse_position()
