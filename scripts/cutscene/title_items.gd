class_name TitleItems
extends Node3D

# TODO: should be part of the spect
@export var spin_speed := 0.5 
@export var bob_height := 0.1
@export var bob_speed := 0.3 

var _items: Array[Node3D] =[]
var _base_y: Array[float] =[]
var _phases: Array[float] =[]
var _axes: Array[Vector3] =[]
var _speeds: Array[float] = []
var _time := 0.0

func _ready() -> void:
	for child in get_children():
		# skip preview Cam (used for arranging obj in 3d space)
		if child is Camera3D:
			continue
			
		var item := child as Node3D
		
		# add item or each array (for unique effects per group/array)
		_items.append(item)
		_base_y.append(item.position.y)
		_phases.append(randf()*TAU)
		
		# tilted spin axis
		_axes.append(Vector3(randf_range(-0.4, 0.4), 1.0, randf_range(-0.4, 0.4)).normalized())
		
		# different speed per item, random direction
		var dir := 1.0 
		if randf() > 0.5:
			dir = -1.0
			
		_speeds.append(spin_speed * randf_range(0.6, 1.4) * dir)


func _process(delta: float) -> void:
	_time +=delta
	
	#spin and bob each item
	for i in _items.size():
		var item := _items[i]
		item.rotate(_axes[i], _speeds[i] *delta)
		item.position.y = _base_y[i] + sin(_time *bob_speed *TAU + _phases[i])* bob_height
