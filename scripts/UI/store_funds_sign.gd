# store_funds_sign.gd
# UI/Interaction

extends Label3D

# Match Font with Gameplay HUD
const FONT := preload("res://assets/fonts/Fredoka-Bold.ttf")

@onready var store_manager: StoreManager = get_parent().get_node("StoreManager")


func _ready() -> void:
	# Apply HUD font to display
	font = FONT
	
	# Tracks changes in store balance
	store_manager.store_wallet.balance_changed.connect(update_balance)
	# Display current balance when sign loads
	update_balance(store_manager.store_wallet.check_balance())

# Updates the sign whenever store balance changes
func update_balance(amount: float) -> void:
	text = "STORE FUNDS\n$%.2f" % amount
