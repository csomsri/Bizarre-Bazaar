# Filename: Player.gd
# This file handles the player logic, animations, and resources
extends CharacterBody3D

# Money update
signal money_changed(current_money: float)

# Camera Logic
@export var mouse_sensitivity: float = 0.004
@onready var camera_move: Camera3D = $Camera3D

# Animation
@onready var gun_holder: Marker3D = $Camera3D/Gun # added thi intead above, it was breaking cutscene debug input
@onready var animation_player: AnimationPlayer = $Casual_2/AnimationPlayer
@onready var grocery_hold: Marker3D = $Casual_2/CharacterArmature/Skeleton3D/GroceryHandAttachment/GroceryHold
@onready var box_holder: Marker3D = $Casual_2/CharacterArmature/Skeleton3D/BoxAttachment/BoxHold

# Camera System
@onready var body_mesh: Node3D = $Casual_2
@onready var view_camera: Camera3D = $Camera3D

# Able to confront, make longer perhaps
@export var confront_range : float = 10.0

var controls_enabled := true
var held_box: RestockBox = null

# Currency in the game is a float, calculated via ints
var money := 0.0

# UI/Interaction: Interaction Ray + HUD
var held_interaction_target: Node = null
var current_interactable: InteractableObject = null
@onready var interaction_ray: RayCast3D = $Camera3D/InteractionRay
@onready var gameplay_hud: CanvasLayer = $"../GameplayHUD"
@onready var inventory: Inventory = get_parent().get_node("Inventory")

# Player Attributes 
var health = 100.0
var stamina = 100.0
var max_stamina = 100.0
var stamina_recovery = 5.0
var regen = false
var regen_delay = 2.5
var regen_timer = 0.0
var min_stamina = 15.0
var depleted = false 
var running = false
var player_fov = 75.0
var player_sprint_fov = 90.0
var player_change_fov = 5.0
signal health_changed(current_health: float)
var confrontation_visibility: Dictionary = {}
var equipped_gun: RigidBody3D = null
var item_held: Node3D
var return_held_item: Callable
var SPEED = 5.0
const SPRINT_SPEED = BASE_SPEED * 2.0
const BASE_SPEED = 5.0
const JUMP_VELOCITY = 4.5
var reserve_ammo : Dictionary[String,int] = {}


var weapon_selected := false
signal weapon_selection_changed(selected: bool)

# Loot, holding cash
var recovered_wallet_cash: float = 0.0


# Ready
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	add_to_group("player")
	
	inventory.selection_changed.connect(update_held_item)
	inventory.inventory_changed.connect(update_held_item)


# Inpts
func _unhandled_input(event: InputEvent) -> void:
	# recapture mouse on player click
	if event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		return
		
	if not controls_enabled:
		return
		
	# Confrontation
	if event.is_action_pressed("confront"):
		var customer := get_confrontation_target()
		if customer != null:
			get_viewport().set_input_as_handled()
			customer.confront()
		return
	
	# Clicking
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			rotate_y(-event.relative.x * mouse_sensitivity)

			var min_angle := -89.0

			if is_instance_valid(held_box):
				min_angle = -10.0

			camera_move.rotation.x = clampf(
				camera_move.rotation.x - event.relative.y * mouse_sensitivity,
				deg_to_rad(min_angle),
				deg_to_rad(60)
			)
			
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return
		
		
func _physics_process(delta: float) -> void:
	# UI/Interaction: Checking for if object is interactable
	# 				  also checks if already in dialogue or not
	if gameplay_hud.customer_dialogue_active:
		return
		
	check_for_interactable()
	if Input.is_action_just_pressed("interact") and current_interactable != null:
		print("Interacting with: ", current_interactable.interaction_target)
		current_interactable.interact()
		if gameplay_hud.customer_dialogue_active:
			return
	
	# Holding Interaction
	handle_held_interaction(delta)
	
	# UI/Interaction: TEMP: Testing if player health bar works
	if Input.is_action_just_pressed("test_damage"):
		take_damage(10)
	if not controls_enabled:
		return
	
	# Drop item
	if Input.is_action_just_pressed("drop") and is_instance_valid(item_held) and not weapon_selected:
		drop_held_item()
	
	# Gravity applied when not on floor
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# Interaction
	if Input.is_action_just_pressed("interact"):
		if not is_instance_valid(held_box):
			animation_player.play("Interact")
	
	# ui_accept == SPACE_BUTTON
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("right", "left", "backward", "forward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	#
	running = Input.is_action_pressed("sprint") and stamina > 0 and depleted == false and input_dir.length() > 0
	
	# If no stamina, stamina depleted
	if(stamina <= 0.0):
		depleted = true
	elif(stamina >= min_stamina):
		depleted = false
	
	# While running double speed
	if(running):
		SPEED = SPRINT_SPEED
		stamina = maxf(stamina - 1 * delta, 0.0)
		if(stamina > 0.0):
			camera_move.fov = lerpf(camera_move.fov, player_sprint_fov, delta * player_change_fov)
		else:
			camera_move.fov = lerpf(camera_move.fov, player_fov, delta * player_change_fov)
		regen = false
		regen_timer = 0.0
	else:
		SPEED = BASE_SPEED
		camera_move.fov = lerpf(camera_move.fov, player_fov, delta * player_change_fov)
		regen_timer += delta
		if(regen_timer >= regen_delay):
			regen = true
		if(regen):
			stamina = minf(stamina + stamina_recovery * delta, max_stamina)
	if is_on_floor():
		if is_instance_valid(held_box):
			animation_player.play("custom/Idle_Box")

		elif animation_player.current_animation != "Interact" or not animation_player.is_playing():
			if input_dir.length() > 0:
				if is_instance_valid(item_held):
					animation_player.play("Run_Shoot")
				else:
					animation_player.play("Walk")
			else:
				if is_instance_valid(item_held):
					animation_player.play("Idle_Gun_Pointing")
				else:
					animation_player.play("Idle")
			
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)


	if equipped_gun and weapon_selected:
		var try_fire = false
		
		if equipped_gun.automatic:
			try_fire = Input.is_action_pressed("shoot")
		else:
			try_fire = Input.is_action_just_pressed("shoot")
			
		if try_fire:
			var exclude: Array[RID] = [get_rid()]
			equipped_gun.shoot(camera_move, exclude)
		
		if Input.is_action_just_pressed("reload"):
			equipped_gun.reload()
		




	move_and_slide()
	
	#if Engine.get_physics_frames() % 60 == 0:
		#print("On floor: ", is_on_floor())
		#print("Player Y: ", global_position.y)
		

#unbind the player movement and sets body invisible for when they enter cams
func set_controls_enabled( enabled: bool) ->void:
	controls_enabled = enabled
	velocity = Vector3.ZERO
	
	
func set_body_visible( can_see: bool) -> void:
	body_mesh.visible = can_see
	if equipped_gun:
		equipped_gun.visible = can_see and weapon_selected
	

func take_damage(dmg: float)-> void:
	health -= dmg
	health = max(health, 0.0)
	health_changed.emit(health)

	if health <= 0.0:
		ShiftMgr.lose_game("died")


func spend_money(amount: int)-> void:
	money -= amount
	money_changed.emit(money)

func get_reserve(weapon_id: String) -> int:
	return reserve_ammo.get(weapon_id, 0)


func add_reserve(weapon_id: String, amount: int) -> void:
	reserve_ammo[weapon_id] = get_reserve(weapon_id) + amount


# Takes up to `amount` rounds out of the reserve and returns how many were actually taken
func take_reserve(weapon_id: String, amount: int) -> int:
	var taken := mini(amount, get_reserve(weapon_id))
	reserve_ammo[weapon_id] = get_reserve(weapon_id) - taken
	return taken




func add_money(amount: float) -> void:
	money += amount
	money_changed.emit(money)


# UI/Interaction
# FUNC check_for_interaction: check if object is interactble when player looks at it
func check_for_interactable() -> void:
	current_interactable = null
	gameplay_hud.hide_interaction_prompt()

	var customer := get_confrontation_target()
		
	# Prompt Selection
	if customer != null:
		var prompt := "Confront"
		if ShiftMgr.is_closing and customer.can_be_asked_to_leave():
			prompt = "Ask to leave"
		elif customer is PettyThief:
			prompt = "Confront about unpaid items"

		gameplay_hud.show_interaction_prompt(prompt)
		return
	

	if not interaction_ray.is_colliding():
		return

	var current_node := interaction_ray.get_collider() as Node
	while current_node != null:
		for child in current_node.get_children():
			if child is InteractableObject and child.can_interact():
				current_interactable = child
				gameplay_hud.show_interaction_prompt(child.get_prompt_text())
				return

		current_node = current_node.get_parent()
		
		
func show_item(item_scene: PackedScene, scale_multiplier: float = 1.0,return_to_stock: Callable = Callable()) -> void:
	if item_scene == null:
		return

	if is_instance_valid(item_held):
		item_held.queue_free()

	item_held = item_scene.instantiate() as Node3D
	grocery_hold.add_child(item_held)
	return_held_item = return_to_stock
	item_held.position = Vector3.ZERO
	item_held.scale *= scale_multiplier

	var hold_position := grocery_hold.global_position
	item_held.global_position = hold_position

	var bounds := AABB()
	var found_mesh := false

	for child in item_held.find_children("*", "MeshInstance3D", true, false):
		var mesh := child as MeshInstance3D
		if mesh.mesh == null:
			continue

		var mesh_bounds := mesh.global_transform * mesh.get_aabb()
		bounds = bounds.merge(mesh_bounds) if found_mesh else mesh_bounds
		found_mesh = true

	if found_mesh:
		item_held.global_position += hold_position - bounds.get_center()


# 
func handle_held_interaction(delta: float) -> void:
	var target: Node = null

	if is_instance_valid(current_interactable):
		target = current_interactable.interaction_target

	if not is_instance_valid(target):
		cancel_held_interaction()
		return

	if not target.has_method("hold_interact"):
		cancel_held_interaction()
		return

	if held_interaction_target != target:
		cancel_held_interaction()
		held_interaction_target = target

	if Input.is_action_pressed("interact"):
		target.hold_interact(delta)
	else:
		target.release_interact()


# Once already held release
func cancel_held_interaction() -> void:
	if is_instance_valid(held_interaction_target):
		if held_interaction_target.has_method("release_interact"):
			held_interaction_target.release_interact()

	held_interaction_target = null
	
	
# Check for selected item and hold it
func update_held_item() -> void:
	if is_instance_valid(held_box):
		return
	var selected_item_id := inventory.get_selected_item_id()
	
	# Empty slot: hide held item
	if selected_item_id.is_empty():
		if is_instance_valid(item_held):
			item_held.queue_free()
			item_held = null
		return
	
	for product in get_tree().get_nodes_in_group("products"):
		if product.item_id == selected_item_id:
			show_item(
				product.item_to_hold,
				product.scale_item,
				product._return_to_backroom
			)
			return
	
	if is_instance_valid(item_held):
		item_held.queue_free()
		item_held = null


func set_weapon_selected(selected: bool) -> void:
	weapon_selected = selected

	if is_instance_valid(equipped_gun):
		equipped_gun.visible = selected
		# Switching away from the gun cancels a reload in progress
		if not selected:
			equipped_gun.cancel_reload()

	if selected and is_instance_valid(equipped_gun):
		gameplay_hud.show_weapon_controls()
	else:
		gameplay_hud.hide_weapon_controls()

	weapon_selection_changed.emit(selected)



# If has a held item, drop it 
func drop_held_item() -> void:
	if not is_instance_valid(item_held) or not return_held_item.is_valid():
		return
	
	var item_to_drop = item_held
	var return_callback = return_held_item
	
	item_held = null
	return_held_item = Callable()
	
	if not return_callback.call():
		item_held = item_to_drop
		return_held_item = return_callback
		return
	
	if is_instance_valid(item_to_drop):
		item_to_drop.queue_free()
		

# Pick up wallet bh adding money
func pick_up_wallet(amount: float) -> bool:
	if not is_finite(amount) or amount <= 0.0:
		return false

	if not inventory.add_item(Inventory.RECOVERED_WALLET_ID, 1):
		return false

	var total_cents := roundi(recovered_wallet_cash * 100.0)
	total_cents += roundi(amount * 100.0)
	recovered_wallet_cash = float(total_cents) / 100.0
	
	return true


func get_wallet_amount() -> float:
	if inventory.get_selected_item_id() != Inventory.RECOVERED_WALLET_ID:
		return 0.0

	return recovered_wallet_cash


func deposit_wallet(store: StoreManager) -> bool:
	var amount := get_wallet_amount()
	if amount <= 0.0 or not is_instance_valid(store):
		return false

	var wallet_id := Inventory.RECOVERED_WALLET_ID
	var wallet_count: int = inventory.items.get(wallet_id, 0)
	if not inventory.remove_item(wallet_id, wallet_count):
		return false

	if not store.store_wallet._add_money(amount):
		inventory.add_item(wallet_id, wallet_count)
		return false

	recovered_wallet_cash = 0.0
	return true


func get_confrontation_target() -> Customer:
	if not controls_enabled or not interaction_ray.is_colliding():
		return null

	var target := interaction_ray.get_collider() as Node
	while target != null:
		if target is Customer:
			var customer := target as Customer

			if (
				customer.state == Customer.State.CONFRONTED
				or customer.resources.is_dead
				or customer.is_queued_for_deletion()
				or global_position.distance_squared_to(customer.global_position) > confront_range * confront_range
			):
				return null

			# Confrontation of a Thief during closing
			if customer is PettyThief:
				var thief := customer as PettyThief
				var can_ask_to_leave := ShiftMgr.is_closing and thief.can_be_asked_to_leave()
				if not can_ask_to_leave and not thief.can_confront_theft():
					return null

			return customer

		target = target.get_parent()

	return null	

func hide_for_confrontation() -> void:
	if not confrontation_visibility.is_empty():
		return

	var nodes := [
		body_mesh,
		equipped_gun,
		gameplay_hud,
		get_node_or_null("CanvasLayer")
	]

	for visual in nodes:
		if is_instance_valid(visual):
			confrontation_visibility[visual] = visual.visible
			visual.hide()


func restore_after_confrontation() -> void:
	for visual in confrontation_visibility:
		if is_instance_valid(visual):
			visual.visible = confrontation_visibility[visual]

	confrontation_visibility.clear()
