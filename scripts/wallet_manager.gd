extends Node

signal balance_changed(currency: String, new_amount: int)

var balances: Dictionary = {"gold": 100, "cash": 0, "diamond": 0}

func earn(currency: String, amount: int) -> void:
    if not balances.has(currency) or amount <= 0:
        return
    balances[currency] = int(balances[currency]) + amount
    balance_changed.emit(currency, int(balances[currency]))

func spend(currency: String, amount: int) -> bool:
    if not balances.has(currency) or int(balances[currency]) < amount:
        return false
    balances[currency] = int(balances[currency]) - amount
    balance_changed.emit(currency, int(balances[currency]))
    return true

func get_balance(currency: String) -> int:
    return int(balances.get(currency, 0))

func reset_defaults() -> void:
    balances = {"gold": 100, "cash": 0, "diamond": 0}
    balance_changed.emit("gold", 100)

func get_save_data() -> Dictionary:
    return balances.duplicate()

func load_save_data(data: Dictionary) -> void:
    for key in balances.keys():
        if data.has(key):
            balances[key] = int(data[key])
    balance_changed.emit("gold", get_balance("gold"))
