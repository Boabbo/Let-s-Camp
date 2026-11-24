extends Area2D

var player

func _ready():
	player = %player

func _on_body_entered(body):
	if body == player:
		print("touched~")
		queue_free()
