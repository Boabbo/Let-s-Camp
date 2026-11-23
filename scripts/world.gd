extends Node2D

signal schedule_change

func _ready():
	emit_signal("schedule_change", "breakfast")
