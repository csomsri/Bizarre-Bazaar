extends Control

@export var drop_count := 60
@export var color :=Color(0.55, 0.0, 0.0)   
@export var spray_center := Vector2(0.7, 0.4)       
@export var spread:= 0.35                         

var _drops: Array = []   # drop (positions, radius)

func _ready() -> void:
	_drops.clear()
	for i in drop_count:
		# more droplest around the center
		var angle := randf() * TAU
		var dist := pow(randf(), 1.8) * spread
		var pos := (spray_center + Vector2(cos(angle),sin(angle)) * dist)* size
		var radius :=randf_range(1.5, 7.0) * (1.0 -dist/spread * 0.6)   
		_drops.append([pos, radius])
	queue_redraw()

func _draw() -> void:
	for d in _drops:
		draw_circle(d[0], d[1],color)
		draw_circle(d[0], d[1] * 0.5, color.darkened(0.35))
