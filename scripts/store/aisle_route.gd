# This file contains information of aisle
class_name AisleRoute
extends Node3D

# Waypoints
@export var waypoints: Array[Marker3D] = []

# Aisles
@export var aisles: Array[Aisle] = []

# Find consecutive wapoints in a route
# Returns Aisle if found consec aisles
# Returns null otherwise
func get_aisle_for_leg(destination_index: int) -> Aisle:
	if destination_index <= 0 or destination_index >= waypoints.size():
		return null
	
	var from := waypoints[destination_index - 1]
	var to := waypoints[destination_index]

	for aisle in aisles:
		if aisle == null or aisle.start_marker == null or aisle.end_marker == null:
			continue

		if (from == aisle.start_marker and to == aisle.end_marker) or (
			from == aisle.end_marker and to == aisle.start_marker
		):
			return aisle

	return null
