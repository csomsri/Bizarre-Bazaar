# store_funds_sign.gd
# UI/Interaction

extends Label3D

# Gameplay HUD Styling
const FONT := GameplayHUD.FONT
const TEXT_COLOR := GameplayHUD.TEXT
const MONEY_COLOR := GameplayHUD.MONEY


@onready var balance_label: Label3D = $BalanceLabel
@onready var store_manager: StoreManager = get_parent().get_node("StoreManager")


func _ready() -> void:
	# Set up heading text
	font = FONT
	text = "STORE FUNDS:"
	modulate = TEXT_COLOR
	
	# Set up balance text
	balance_label.font = FONT
	balance_label.modulate = MONEY_COLOR
	
	# Tracks changes in store balance
	store_manager.store_wallet.balance_changed.connect(update_balance)
	# Display current balance when sign loads
	update_balance(store_manager.store_wallet.check_balance())

# Updates the sign whenever store balance changes
func update_balance(amount: float) -> void:
	balance_label.text = "$%.2f" % amount
