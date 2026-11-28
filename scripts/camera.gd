extends Camera2D

var player

func _process(_delta):
	global_position = global_position.lerp(player.global_position, 0.1)
