extends SubViewport

@export var resources: ResourceManager

var inventory: Inventory 
@onready var hotbar: HBoxContainer = %HotBar
@onready var health_bar : ProgressBar = %HealthProgressBar
@onready var health_value : Label = %HealthValue 

func _on_customer_health_changed(current_health: float) -> void:
	health_bar.value = current_health
	health_value.text = "%d / %d" % [int(current_health), resources.max_health]
	render_target_update_mode = SubViewport.UPDATE_ONCE
	
func update_hotbar() -> void:
	for i in range(Inventory.MAX_SLOTS):
		var slot = hotbar.get_child(i).get_child(1)
		var item_id = inventory.slots[i]
		
		var item_quantity = slot.get_node("VBoxContainer/ItemQuantity")
		
		if item_id.is_empty():
			item_quantity.text = ""
		else:
			item_quantity.text = str(inventory.items[item_id]) + "/15"
		
		update_hotbar_icon(i)
	refresh_display()

func update_hotbar_icon(slot_index: int) -> void:
	var slot_wrapper = hotbar.get_child(slot_index)
	var slot = slot_wrapper.get_child(1)
	var viewport: SubViewport = slot.get_node("VBoxContainer/ItemIcon/SubViewport")
	var preview_root: Node3D = viewport.get_node("PreviewRoot")
	var camera: Camera3D = preview_root.get_node("Camera3D")
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE

	
	# Remove previous preview
	for child in preview_root.get_children():
		if child is not Camera3D and child is not DirectionalLight3D:
			preview_root.remove_child(child)
			child.queue_free()
	
	var item_id = inventory.slots[slot_index]
	
	if item_id.is_empty():
		return
	
	# Find matching grocery product
	for product in get_tree().get_nodes_in_group("products"):
		if product.item_id == item_id and product.item_to_hold != null:
			var preview = product.item_to_hold.instantiate()
			
			var preview_model := Node3D.new()
			preview_root.add_child(preview_model)
			preview_model.add_child(preview)
			
			preview_model.rotation_degrees = Vector3(-90, 30, 0)
			
			# Scale Model
			preview.scale = Vector3(0.15, 0.15, 0.15)
			# Find Mesh
			var meshes = preview.find_children("*", "MeshInstance3D", true, false)
			if meshes.size() == 0:
				return
			
			var mesh: MeshInstance3D = meshes[0]
			var bounds = mesh.get_aabb()
			
			# Model center/size calculations
			var center = bounds.get_center()
			var model_size = bounds.size * 0.15
			var largest_dimension = maxf(model_size.x, maxf(model_size.y, model_size.z))
			
			# center model
			preview.position = -center * 0.15
			
			# Reposition camera based on model size
			var distance = largest_dimension / (2.0 * tan(deg_to_rad(camera.fov / 2.0)))
			camera.position = Vector3(distance * 0.8, distance * 0.8, distance * 1.2)
			camera.look_at(Vector3.ZERO)
			return
	
func refresh_display() -> void:
	await RenderingServer.frame_post_draw
	render_target_update_mode = SubViewport.UPDATE_ONCE
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not resources.is_node_ready():
		await resources.ready
	# Customer Health
	#health_bar.value = player.health
	#health_value.text = "%d / 100" % int(player.health)
	#player.health_changed.connect(_on_player_health_changed)
	inventory = resources.inventory
	# Hotbar
	inventory.inventory_changed.connect(update_hotbar)
	update_hotbar()
	
	health_bar.max_value = resources.max_health
	resources.health_changed.connect(_on_customer_health_changed)
	_on_customer_health_changed(resources.health)
	
	
