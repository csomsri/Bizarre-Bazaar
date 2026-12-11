# NPC Logic: Handeling routes and counter
class_name CustomerRoute
extends RefCounted

# The first waypoint is the outside approachthen when enter do loops
const FIXED_START_COUNT: int = 1

# Counting
var waypoint_index: int = 0
var completed_laps: int = 0
var reverse_order: bool = false

# Get way points
func get_waypoint(route: AisleRoute) -> Marker3D:
	var count := route.waypoints.size()
	if waypoint_index < 0 or waypoint_index >= count:
		return null

	var marker_index := waypoint_index
	if reverse_order and waypoint_index >= FIXED_START_COUNT:
		marker_index = count - 1 - (waypoint_index - FIXED_START_COUNT)

	return route.waypoints[marker_index]


# Go to the next
func advance(route: AisleRoute, max_laps: int) -> bool:
	waypoint_index += 1
	if waypoint_index < route.waypoints.size():
		return true

	completed_laps += 1
	if completed_laps >= max_laps or route.waypoints.size() <= FIXED_START_COUNT:
		return false

	waypoint_index = FIXED_START_COUNT
	return true
