# gameplay_hud.gd
# UI/Interaction

extends CanvasLayer
class_name GameplayHUD

const FONT := preload("res://assets/fonts/Fredoka-Bold.ttf")
const INK := Color(0.09, 0.10, 0.17, 0.84)
const INK_LINE := Color(1, 1, 1, 0.10)
const TEXT := Color("fff8ef")
const TEXT_DIM := Color(1, 0.97, 0.93, 0.62)
const MONEY := Color("ffd166")
const GO := Color("7be0a5")
const WARN := Color("ff8f70")
const KEY_COLOR := Color("ffe7a8")

# low health stuff
@onready var low_health_effect: ColorRect = $LowHealthEffect
@onready var low_health_material := low_health_effect.material as ShaderMaterial
var objective_panel: PanelContainer
@export var light_manager: LightManager

# HUD Labels and Progress Bars
@onready var day_label: Label = $HUDRoot/MarginContainer/MainLayout/TopBar/DayPanel/DayLabel
@onready var time_label: Label = $HUDRoot/MarginContainer/MainLayout/TopBar/TimePanel/TimeLabel
@onready var money_label: Label = $HUDRoot/MarginContainer/MainLayout/TopBar/MoneyPanel/MoneyLabel

@onready var trust_value: Label = $HUDRoot/status/TrustPanel/TrustLayout/TrustHeader/TrustValue
@onready var trust_bar: ProgressBar = $HUDRoot/status/TrustPanel/TrustLayout/TrustProgressBar

@onready var thieves_caught_label: Label = %ThievesCaughtLabel

# Health Bar
@onready var health_value: Label = $HUDRoot/MarginContainer/MainLayout/BottomBar/HealthPanel/HealthLayout/HealthHeader/HealthValue 
@onready var health_bar: ProgressBar = $HUDRoot/MarginContainer/MainLayout/BottomBar/HealthPanel/HealthLayout/HealthProgressBar
@onready var player = get_parent().get_node("Player2")

# Interaction Prompt
@onready var interaction_prompt: Label = $HUDRoot/InteractionPrompt

# Restock Tasks
@onready var restock_tasks_panel: PanelContainer = $HUDRoot/RestockTasksPanel
@onready var store_manager: StoreManager = get_parent().get_node("StoreManager")
@onready var inventory: Inventory = get_parent().get_node("Inventory")
@onready var task_list: VBoxContainer = $HUDRoot/RestockTasksPanel/VBoxContainer/ScrollContainer/TaskList

# Hotbar
@onready var hotbar: HBoxContainer = $HUDRoot/HotBar
@onready var weapon_slot: Control = hotbar.get_child(hotbar.get_child_count() -1)

# Customer
@onready var customer_dialogue := get_node_or_null("CustomerDialogue") as DialogueBox
var customer_dialogue_active: bool = false


# FUNCTIONS: Use these in scripts to update HUD
func _ready() -> void:
	low_health_material = low_health_material.duplicate()
	low_health_effect.material = low_health_material
	# Weapons Controls + Restock Tasks Panel Hidden
	$HUDRoot/WeaponControls.hide()
	restock_tasks_panel.hide()
	
	# Temp values on money,trust,thieves (for testing)
	set_night(ShiftMgr.current_shift)
	set_time(ShiftMgr.get_time_str())
	
	# Money
	player.money_changed.connect(set_money)
	set_money(player.money)
	
	# Status
	set_boss_trust(store_manager.boss_trust)
	store_manager.boss_trust_change.connect(set_boss_trust)
	store_manager.thieves_caught_changed.connect(set_thieves_caught)
	set_thieves_caught(store_manager.thieves_caught)
	

	
	# Player Health
	health_bar.value = player.health
	health_value.text = "%d / 100" % int(player.health)
	player.health_changed.connect(_on_player_health_changed)
	update_low_health(player.health, 100.0)
	
	# Shift and Time
	ShiftMgr.time_changed.connect(_on_time_changed)
	ShiftMgr.shift_started.connect(_on_shift_started)
	
	# Restock
	inventory.inventory_changed.connect(refresh_restock_tasks)
	store_manager.stock_changed.connect(_on_restock_restock_changed)
	
	for shelf in store_manager.shelves:
		if shelf != null:
			shelf.stock_changed.connect(_on_shelf_restock_changed)
	
	# Hotbar
	inventory.inventory_changed.connect(update_hotbar)
	update_hotbar()
	
	inventory.selection_changed.connect(update_hotbar_selection)
	update_hotbar_selection()
	
	inventory.inventory_changed.connect(update_hotbar_selection)
	
	_style_bar(health_bar, GO)
	_style_bar(trust_bar, GO)
	var theme:= Theme.new()
	theme.default_font = FONT
	theme.default_font_size = 18
	$HUDRoot.theme = theme
	create_objective_panel()
	light_manager.power_changed.connect(show_blackout_objective)
	_panel(day_label.get_parent(), INK, 10)
	_panel(time_label.get_parent(), INK, 10)
	_panel(money_label.get_parent(), INK, 10)
	_panel(trust_bar.get_parent().get_parent(), INK, 10)
	_panel(health_bar.get_parent().get_parent(), INK, 10)
	_panel(restock_tasks_panel, INK, 10)
	
	_panel(thieves_caught_label.get_parent().get_parent(), INK, 10)
	
	for i in range(Inventory.MAX_SLOTS):
		var slot_wrapper = hotbar.get_child(i)
		var slot = slot_wrapper.get_child(1)
		
		if(slot is PanelContainer or slot is Panel):
			_panel(slot, INK, 6)
	hotbar.add_theme_constant_override("seperation", 8)
# FUNC _on_player_health_changed: for updating health bar
func _on_player_health_changed(current_health: float) -> void:
	health_bar.value = current_health
	health_value.text = "%d / 100" % int(current_health)
	update_low_health(current_health, 100.0)


# FUNC set_day: Updates current in-game day
func set_night(night_number: int) -> void:
	day_label.text = "NIGHT %02d" % night_number

# FUNC set_time: Updates in-game clock
func set_time(time_text: String) -> void:
	time_label.text = time_text

# FUNC set_money: Updates player's money
#	   amount is stored in cents
func set_money(amount: float) -> void:
	if amount < 0.0:
		money_label.text = "-$%.2f" % absf(amount)
		money_label.add_theme_color_override("font_color", Color("#ff6666"))
	else:
		money_label.text = "$%.2f" % amount
		money_label.add_theme_color_override("font_color", MONEY)

# FUNC set_boss_trust: Updates boss trust level and progress bar
func set_boss_trust(amount: int) -> void:
	# Make sure trust stays between 0,100
	var trust: int = clampi(amount, 0, 100)
	
	
	trust_value.text = str(trust) + " / 100"
	trust_bar.value = trust


# FUNC set_thieves_caught: Updates number of thieves caught
func set_thieves_caught(amount: int) -> void:
	var total: int = maxi(amount, 0)
	thieves_caught_label.text = "THIEVES CAUGHT: " + str(total)


# INTERACTION PROMPTS
# FUNC show_interaction_prompt AND hide_interction_prompt: show/hide prompt
func show_interaction_prompt(prompt_text: String, key : String = '') -> void:
	# Prompts that start with their own key hint, like "[R] ...", don't get the E prefix
	if prompt_text.begins_with("["):
		interaction_prompt.text = prompt_text
	elif key:
		interaction_prompt.text = ("%s - " + prompt_text) % key
		
	else:
		interaction_prompt.text = key + " - " + prompt_text
	interaction_prompt.show()
	

func hide_interaction_prompt() -> void:
	interaction_prompt.hide()

# SHIFT MANAGER UPDATES
# FUNC _on_time_chaned: HUD updates whenever ShiftMgr emits time_changed
func _on_time_changed(hour: int, minute: int) -> void:
	var hour_12 := hour % 12
	if hour_12 == 0:
		hour_12 = 12
	
	var period := "AM" if hour < 12 else "PM"
	set_time("%d:%02d %s" % [hour_12, minute, period])

func _on_shift_started(shift_no: int) -> void:
	set_night(shift_no)

# WEAPON INTERACTIONS
func show_weapon_controls() -> void:
	$HUDRoot/WeaponControls.show()

func hide_weapon_controls() -> void:
	$HUDRoot/WeaponControls.hide()


# RESTOCK TASK LIST
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_restock_tasks"):
		restock_tasks_panel.visible = not restock_tasks_panel.visible
	
		if restock_tasks_panel.visible:
			refresh_restock_tasks()
	
		get_viewport().set_input_as_handled()

func refresh_restock_tasks() -> void:
	if not restock_tasks_panel.visible:
		return
	# Remove Old Task Entries
	for child in task_list.get_children():
		child.queue_free()
	
	# Create 1 task for each shelf
	for shelf in store_manager.shelves:
		if shelf == null: continue
		
		var item_id = shelf.item_id
		if item_id.is_empty(): continue
		
		var shelf_quantity = shelf.shelf_items.get(item_id, 0)
		var items_needed = shelf.shelf_capacity - shelf_quantity
		if shelf_quantity >= shelf.shelf_capacity: continue
		
		var inventory_quantity = inventory.items.get(item_id, 0)
		var backroom_quantity = store_manager.get_stock(item_id)
		
		var task_label = Label.new()
		task_label.text = "%s (Shelf %d)\nShelf: %d / %d\nNeeds: %d\nInventory: %d\nBackroom: Unlimited" % [
			item_id.capitalize(),
			shelf.shelf_id,
			shelf_quantity,
			shelf.shelf_capacity,
			items_needed,
			inventory_quantity
		]
		task_list.add_child(task_label)
		
		var spacer = Control.new()
		spacer.custom_minimum_size.y = 10
		task_list.add_child(spacer)


func _on_restock_restock_changed(_item_id: String, _quantity: int) -> void:
	refresh_restock_tasks()

func _on_shelf_restock_changed(_item_id: String) -> void:
	refresh_restock_tasks()


# HOTBAR FUNCTIONS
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

func update_hotbar_icon(slot_index: int) -> void:
	var slot_wrapper = hotbar.get_child(slot_index)
	var slot = slot_wrapper.get_child(1)
	var viewport: SubViewport = slot.get_node("VBoxContainer/ItemIcon/SubViewport")
	viewport.transparent_bg = true
	var preview_root: Node3D = viewport.get_node("PreviewRoot")
	var camera: Camera3D = preview_root.get_node("Camera3D")
	
	
# Remove previous preview
	for child in preview_root.get_children():
		if child is not Camera3D and child is not DirectionalLight3D:
			preview_root.remove_child(child)
			child.queue_free()

	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	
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
			var size = bounds.size * 0.15
			var largest_dimension = maxf(size.x, maxf(size.y, size.z))
			
			# center model
			preview.position = -center * 0.15
			
			# Reposition camera based on model size
			var distance = largest_dimension / (2.0 * tan(deg_to_rad(camera.fov / 2.0)))
			camera.position = Vector3(distance * 0.8, distance * 0.8, distance * 1.2)
			camera.look_at(Vector3.ZERO)
			return

func update_hotbar_selection() -> void:
	for i in range(Inventory.MAX_SLOTS):
		var slot_wrapper = hotbar.get_child(i)
		var slot = slot_wrapper.get_child(1)
		var item_id = inventory.slots[i]
		
		var item_name = slot_wrapper.get_node("ItemName")
		
		if i == inventory.selected_slot and not player.weapon_selected:
			item_name.text = item_id.capitalize()
			item_name.modulate.a = 1.0
			slot.modulate = Color(1, 1, 0.5)
		else:
			item_name.text = " "
			item_name.modulate.a = 0.0
			slot.modulate = Color(1, 1, 1)
			weapon_slot.modulate = Color(1, 1, 0.5) if player.weapon_selected else Color(1.0, 0.584, 0.905, 1.0)
			
			

# NPC Confrontation Section
func show_customer_dialogue(speaker: String, text: String) -> void:
	if not is_instance_valid(customer_dialogue):
		push_warning("GameplayHUD: Add a CustomerDialogue child.")
		return

	if customer_dialogue_active:
		return

	customer_dialogue_active = true
	hide_interaction_prompt()

	customer_dialogue.show_box()
	customer_dialogue.show_line(speaker, text)
	await customer_dialogue.continue_pressed
	customer_dialogue.hide_box()

	# Stop other interactions
	while Input.is_action_pressed("interact"):
		await get_tree().process_frame

	customer_dialogue_active = false


var police_notice: Label
var police_notice_timer: Tween



# MADE WITH AI: Notifier for Police noticing you
func show_police_notice(message: String) -> void:
	if not is_instance_valid(police_notice):
		police_notice = Label.new()
		add_child(police_notice)
		police_notice.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		police_notice.offset_left = -280.0
		police_notice.offset_right = 280.0
		police_notice.offset_top = 48.0
		police_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		police_notice.mouse_filter = Control.MOUSE_FILTER_IGNORE
		police_notice.add_theme_color_override("font_outline_color", Color.BLACK)
		police_notice.add_theme_constant_override("outline_size", 6)

	if police_notice_timer != null and police_notice_timer.is_valid():
		police_notice_timer.kill()

	police_notice.text = message
	police_notice.show()
	police_notice_timer = create_tween()
	police_notice_timer.tween_interval(2.5)
	police_notice_timer.tween_callback(police_notice.hide)


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1:
				select_hotbar(0)
			KEY_2:
				select_hotbar(1)
			KEY_3:
				select_hotbar(2)
			KEY_4:
				select_hotbar(3)
			KEY_5:
				select_hotbar(4)
			KEY_6:
				select_hotbar(Inventory.MAX_SLOTS)


	if event is InputEventMouseButton and event.pressed:
		# The wheel cycles through the item slots and then the weapon slot
		var count := Inventory.MAX_SLOTS + 1
		var current := Inventory.MAX_SLOTS if player.weapon_selected else inventory.selected_slot
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			select_hotbar((current + 1) % count)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			select_hotbar((current - 1 + count) % count)
		
	
func _panel(panel: Control, color: Color, padding: int) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(12)
	style.set_content_margin_all(padding)
	style.content_margin_left = padding + 4
	style.content_margin_right = padding + 4
	style.border_color = INK_LINE
	style.set_border_width_all(1)
	style.shadow_color = Color(0, 0, 0, 0.18)
	style.shadow_size = 6
	panel.add_theme_stylebox_override("panel", style)

func _style_bar(bar: ProgressBar, color: Color) -> void:
	var background := StyleBoxFlat.new()
	background.bg_color = Color ("20212c")
	background.set_corner_radius_all(6)
	
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	fill.set_corner_radius_all(6)
	
	bar.add_theme_stylebox_override("background", background)
	bar.add_theme_stylebox_override("fill", fill)
	
	
func show_blackout_objective(power_on: bool) -> void:
	objective_panel.visible = not power_on

# low health stuff
func update_low_health(health: float, max_health: float) -> void:
	var health_ratio := health / max_health
	var intensity := clampf((0.35 - health_ratio) / 0.35, 0.0, 1.0)

	low_health_material.set_shader_parameter("intensity", intensity)
	
func create_objective_panel() -> void:
	objective_panel = PanelContainer.new()
	$HUDRoot.add_child(objective_panel)
	objective_panel.position = Vector2(15, 80)
	_panel(objective_panel, INK, 10)

	var layout = VBoxContainer.new()
	objective_panel.add_child(layout)

	var heading = Label.new()
	heading.text = "URGENT OBJECTIVE"
	heading.add_theme_color_override("font_color", WARN)
	layout.add_child(heading)

	var objective = Label.new()
	objective.text = "Restore the power"
	objective.add_theme_color_override("font_color", TEXT)
	layout.add_child(objective)

	var description = Label.new()
	description.text = "Locate the glowing breaker box\nand restore the lights."
	description.add_theme_color_override("font_color", TEXT_DIM)
	description.add_theme_font_size_override("font_size", 14)
	layout.add_child(description)

	objective_panel.hide()


# 0 to6 slots, 6 is weapon
func select_hotbar(index: int) -> void:
	var weapon := index == Inventory.MAX_SLOTS
	player.set_weapon_selected(weapon)
	if not weapon:
		inventory.select_slot(index)
	update_hotbar_selection()
