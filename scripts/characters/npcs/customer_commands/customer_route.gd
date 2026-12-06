class_name CustomerRoute
extends RefCounted

# Same as Aisle class, keep track of what isle
class AisleDetour:
	var aisle: Aisle
	var entrance: Marker3D
	var shelf: Shelf


# This is so that when customers enter the store
# They will go at the reverse order not including the
# outside point
const FIXED_START_COUNT: int = 3

var waypoint_index: int = 0
var completed_laps: int = 0
var rejoining_walkway: bool = false
var reverse_order: bool = false
var visited_aisles: Array[Aisle] = []


func get_waypoint(route: AisleRoute) -> Marker3D:
	var count := route.waypoints.size()
	if waypoint_index < 0 or waypoint_index >= count:
		return null

	var marker_index := waypoint_index
	if reverse_order and waypoint_index >= FIXED_START_COUNT:
		marker_index = count - 1 - (waypoint_index - FIXED_START_COUNT)

	return route.waypoints[marker_index]


func advance(route: AisleRoute, shopping_complete: bool, max_laps: int) -> bool:
	rejoining_walkway = false
	waypoint_index += 1
	if waypoint_index < route.waypoints.size():
		return true

	completed_laps += 1
	if shopping_complete or completed_laps >= max_laps:
		return false

	waypoint_index = FIXED_START_COUNT - 1
	visited_aisles.clear()
	return true


func find_aisle_detour(
	route: AisleRoute,
	origin: Vector3,
	entry_distance: float,
	shopping_list: ShoppingList,
	browse_command: BrowseCommand
) -> AisleDetour:
	if rejoining_walkway or shopping_list.is_complete():
		return null

	var closest: AisleDetour
	var closest_distance := entry_distance

	for aisle in route.aisles:
		if not is_instance_valid(aisle) or visited_aisles.has(aisle):
			continue

		if aisle.start_marker == null or aisle.end_marker == null:
			continue

		var entrance := aisle.start_marker
		var distance := _horizontal_distance(origin, entrance.global_position)
		var end_distance := _horizontal_distance(origin, aisle.end_marker.global_position)

		if end_distance < distance:
			entrance = aisle.end_marker
			distance = end_distance

		if distance > closest_distance:
			continue

		var shelf := browse_command.find_wanted_shelf(aisle, shopping_list)
		if shelf == null:
			continue

		closest = AisleDetour.new()
		closest.aisle = aisle
		closest.entrance = entrance
		closest.shelf = shelf
		closest_distance = distance

	return closest

# not x
func _horizontal_distance(from: Vector3, to: Vector3) -> float:
	var offset := to - from
	offset.y = 0.0
	return offset.length()
