extends Node

signal inventory_changed

const ITEMS := {
    "wheat": {"name": "قمح", "price": 10},
    "carrot": {"name": "جزر", "price": 18},
    "tomato": {"name": "طماطم", "price": 30},
    "flour": {"name": "دقيق", "price": 22},
    "egg": {"name": "بيض", "price": 12},
    "cake": {"name": "كعكة", "price": 90},
}

var items: Dictionary = {}

func get_count(item_id: String) -> int:
    return int(items.get(item_id, 0))

func add_item(item_id: String, amount: int = 1) -> void:
    if not ITEMS.has(item_id) or amount <= 0:
        return
    items[item_id] = get_count(item_id) + amount
    inventory_changed.emit()

func remove_item(item_id: String, amount: int = 1) -> bool:
    if get_count(item_id) < amount:
        return false
    items[item_id] = get_count(item_id) - amount
    if int(items[item_id]) <= 0:
        items.erase(item_id)
    inventory_changed.emit()
    return true

func sell_price(item_id: String) -> int:
    var base: float = float(ITEMS[item_id]["price"])
    return int(round(base * FarmManager.price_multiplier()))

func sell(item_id: String, amount: int = 1) -> int:
    var count: int = mini(amount, get_count(item_id))
    if count <= 0:
        return 0
    var unit: int = sell_price(item_id)
    remove_item(item_id, count)
    var total: int = unit * count
    WalletManager.earn("gold", total)
    StageManager.add_earning(total)
    return total

func reset_defaults() -> void:
    items = {}
    inventory_changed.emit()

func get_save_data() -> Dictionary:
    return items.duplicate()

func load_save_data(data: Dictionary) -> void:
    items = {}
    for key in data.keys():
        if ITEMS.has(key) and int(data[key]) > 0:
            items[key] = int(data[key])
    inventory_changed.emit()
