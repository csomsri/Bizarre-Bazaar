# Aisle class, assign start points and shelves associated with aisles
class_name Aisle
extends Node3D

@export var start_marker: Marker3D
@export var end_marker: Marker3D
@export var shelves: Array[Shelf] = []

# Need to fix:
func get_sideways_direction() -> Vector3:
	var along_aisle := end_marker.global_position - start_marker.global_position
	along_aisle.y = 0.0
	return along_aisle.normalized().cross(Vector3.UP)


# Stop logcation based on shelf position
func get_browse_position(shelf: Shelf) -> Vector3:
	var shelf_position := shelf.get_shelf_position()
	var start := start_marker.global_position
	var end := end_marker.global_position

	var walkway_height := start.y
	start.y = walkway_height
	end.y = walkway_height
	shelf_position.y = walkway_height

	return Geometry3D.get_closest_point_to_segment(shelf_position, start, end)
