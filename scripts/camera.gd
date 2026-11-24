extends Camera2D

@onready var player = %player

func _ready() -> void:
	global_position = player.global_position + Vector2(0, 30)
	global_position = global_position.lerp(player.global_position, 0.8)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	global_position = global_position.lerp(player.global_position, 0.1)
