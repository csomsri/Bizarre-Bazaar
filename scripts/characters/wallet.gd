class_name Wallet
extends RefCounted

# Money
signal balance_changed(amount: float)
var balance_in_cents: int

# Once
var identity: String = ""
const VALID_IDENTITIES := [
	"Criminal",
	"Thief",
	"Player",
	"Outstanding_Citizen",
]

# Character ID assigning
func assign_identity(character_type: String) -> bool:
	if not VALID_IDENTITIES.has(character_type):
		push_warning("Unknown character type: " + character_type)
		return false

	identity = character_type
	return true


func check_identity() -> String:
	return identity


func _add_money(amount: float) -> bool:
	if (amount < 0 or not is_finite(amount)):
		print("Wallet: Cannot add negative or infinite money.")
		return false
		
	balance_in_cents += _to_cents(amount)
	balance_changed.emit(check_balance())
	return true


# Returns the amount of money left
func _give_money(amount: float) -> bool:
	if (amount < 0.0 or not is_finite(amount)):
		print("Wallet: Cannot give negative or infinite money.")
		return false
		
	var cost_in_cents := _to_cents(amount)
	if cost_in_cents > balance_in_cents:
		print("Wallet: No money")
		return false
	
	balance_in_cents -= cost_in_cents
	balance_changed.emit(check_balance())
	return true
		
		
func check_balance() -> float:
	return float(balance_in_cents) / 100.0
	
	
func give_all_balance() -> float:
	var amount := check_balance()
	balance_in_cents = 0
	balance_changed.emit(check_balance())
	return amount
	
	
func _to_cents(amount: float) -> int:
	return roundi(amount * 100.0)
	
		
