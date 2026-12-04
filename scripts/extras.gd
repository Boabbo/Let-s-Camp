extends TileMapLayer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if timer["Sand"] < 0:
		fill_area(Rect2i(Vector2i(1, -1),Vector2i(16, 11)), Vector2i(3 ,5), .025)
		timer["Sand"] = 10
