# NPC Logic: Customers loot as they drop on death
class_name CustomerLoot
extends Area3D

var items: Dictionary[String, int] = {}
var money: float = 0.0

# There is loot of there is money and itmes
func can_pickup() -> bool:
	return money > 0.0 or not items.is_empty()


# Connect inventroy with player
func collect() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if not is_instance_valid(player):
		return

	var player_inventory := player.get("inventory") as Inventory
	if not is_instance_valid(player_inventory):
		return

	for item_id in items.keys():
		var quantity: int = items[item_id]
		if player_inventory.add_item(item_id, quantity):
			items.erase(item_id)

	if money > 0.0 and player.has_method("pick_up_wallet"):
		if player.call("pick_up_wallet", money) == true:
			money = 0.0

	if items.is_empty() and money <= 0.0:
		queue_free()
