extends ColorRect

# TODO: should be in spec
@export var interval := 0.35
@export var red := Color(1.0, 0.0, 0.0, 0.25)
@export var blue := Color(0.0, 0.3, 1.0, 0.25)

var _timer := 0.0
var _is_red := true

func _ready() -> void:
	color = red

# alternate red and blue like a police car, only while faded in
func _process(delta: float) -> void:
	if modulate.a == 0.0:
		return
	_timer += delta
	if _timer >= interval:
		_timer = 0.0
		_is_red = not _is_red
		if _is_red:
			color = red
		else:
			color = blue
