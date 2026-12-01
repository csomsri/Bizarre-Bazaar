class_name TrafficCar
extends AnimatableBody3D

@onready var model: Node3D = $Model
@onready var customer_marker: Marker3D = $CustomerMarker


func set_car_model(asset: PackedScene):
	var car_model = asset.instantiate()
	model.add_child(car_model)

	car_model.position = Vector3.ZERO
	model.position.z = -10.0
