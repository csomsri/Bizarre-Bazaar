class_name RestockBox
extends RigidBody3D


@onready var left_flap: Node3D = $box/Cube_001
@onready var right_flap: Node3D = $box/Cube_003

@onready var tape_left: MeshInstance3D = $box/Cube_001/TapeLeft
@onready var tape_right: MeshInstance3D = $box/Cube_003/TapeRight

@export var open_time := 0.5

@export var item_id: String = ""
@export var quantity: int = 12
@export var pickup_range := 5.0

@export var floor_scale := 1.5
@export var held_scale := 1.0

@onready var box_model: Node3D = $box

@onready var product_label: Label3D = $box/ProductLabel

var is_open := false
var equipped := false

var nearby_player: CharacterBody3D = null
var holder: CharacterBody3D = null
var world_parent: Node = null
var org_collision_layer := 0
var org_collision_mask := 0


func _ready() -> void:
	world_parent = get_parent()
	org_collision_layer = collision_layer
	org_collision_mask = collision_mask
	box_model.scale = Vector3.ONE * floor_scale
	update_label()


func can_pickup() -> bool:
	if equipped or nearby_player == null:
		return false

	if global_position.distance_to(nearby_player.global_position) > pickup_range:
		return false

	if nearby_player.held_box != null:
		return false

	if nearby_player.equipped_gun != null:
		return false

	if is_instance_valid(nearby_player.item_held):
		return false

	return true


func pickup() -> void:
	if not can_pickup():
		return

	holder = nearby_player
	var box_holder = holder.box_holder

	if box_holder == null:
		holder = null
		return

	freeze = true
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	box_model.scale = Vector3.ONE * held_scale

	collision_layer = 0
	collision_mask = 0

	reparent(box_holder, false)
	position = Vector3.ZERO
	rotation = Vector3.ZERO

	holder.held_box = self
	equipped = true

	holder.camera_move.rotation.x = clampf(holder.camera_move.rotation.x, deg_to_rad(-10), deg_to_rad(60))

	open_box()
	refresh_product_prompts()


func drop_box() -> void:
	if not equipped:
		return

	reparent(world_parent, true)

	collision_layer = org_collision_layer
	collision_mask = org_collision_mask

	box_model.scale = Vector3.ONE * floor_scale
	freeze = false
	sleeping = false

	if is_instance_valid(holder):
		holder.held_box = null
		holder.update_held_item()
		holder = null

	equipped = false
	close_box()
	refresh_product_prompts()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("drop") and equipped:
		drop_box()


func _on_pickup_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		nearby_player = body


func _on_pickup_body_exit(body: Node3D) -> void:
	if body == nearby_player:
		nearby_player = null


func open_box() -> void:
	if is_open:
		return

	is_open = true

	tape_left.hide()
	tape_right.hide()

	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(left_flap, "rotation_degrees:x", 90, open_time)
	tween.tween_property(right_flap, "rotation_degrees:x", -90, open_time)
	
func take_items(amount: int) -> int:
	return maxi(amount, 0)

func is_empty() -> bool:
	return false

func update_label() -> void:
	product_label.text = "%s\nQTY: Unlimited" % item_id.capitalize()
	product_label.text = "%s\nQTY: %d" % [item_id.capitalize(), quantity]


func refresh_product_prompts() -> void:
	for product in get_tree().get_nodes_in_group("products"):
		if product.has_method("update_prompt"):
			product.update_prompt()

func close_box() -> void:
	if not is_open:
		return

	is_open = false

	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(left_flap, "rotation_degrees:x", 0.0, open_time)
	tween.tween_property(right_flap, "rotation_degrees:x", 0.0, open_time)
