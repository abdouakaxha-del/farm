extends Node

signal production_changed

const CHICKEN_PRICE := 150
const MAX_CHICKENS := 5
const EGG_TIME := 12.0
const RECIPES := {
    "mill": {"name": "المطحنة", "inputs": {"wheat": 2}, "output": "flour", "time": 6.0, "price": 0},
    "bakery": {"name": "الفرن", "inputs": {"flour": 1, "egg": 1}, "output": "cake", "time": 10.0, "price": 300},
}

var chickens: int = 0
var egg_progress: float = 0.0
var machines: Dictionary = _default_machines()

func _default_machines() -> Dictionary:
    return {
        "mill": {"owned": true, "busy": false, "progress": 0.0},
        "bakery": {"owned": false, "busy": false, "progress": 0.0},
    }

func _process(delta: float) -> void:
    _update_chickens(delta)
    for id in machines.keys():
        _update_machine(id, delta)

func _update_chickens(delta: float) -> void:
    if chickens <= 0:
        return
    egg_progress += delta * chickens
    while egg_progress >= EGG_TIME:
        egg_progress -= EGG_TIME
        InventoryManager.add_item("egg", 1)

func _update_machine(id: String, delta: float) -> void:
    var m: Dictionary = machines[id]
    if not m["owned"]:
        return
    var recipe: Dictionary = RECIPES[id]
    if not m["busy"]:
        if not _has_inputs(recipe["inputs"]):
            return
        _take_inputs(recipe["inputs"])
        m["busy"] = true
        m["progress"] = 0.0
    m["progress"] = float(m["progress"]) + delta
    if float(m["progress"]) >= float(recipe["time"]):
        m["busy"] = false
        m["progress"] = 0.0
        InventoryManager.add_item(recipe["output"], 1)

func _has_inputs(inputs: Dictionary) -> bool:
    for key in inputs.keys():
        if InventoryManager.get_count(key) < int(inputs[key]):
            return false
    return true

func _take_inputs(inputs: Dictionary) -> void:
    for key in inputs.keys():
        InventoryManager.remove_item(key, int(inputs[key]))

func buy_chicken() -> bool:
    if chickens >= MAX_CHICKENS:
        return false
    if not WalletManager.spend("gold", CHICKEN_PRICE):
        return false
    chickens += 1
    production_changed.emit()
    return true

func buy_machine(id: String) -> bool:
    if not machines.has(id) or machines[id]["owned"]:
        return false
    if not WalletManager.spend("gold", int(RECIPES[id]["price"])):
        return false
    machines[id]["owned"] = true
    production_changed.emit()
    return true

func reset_defaults() -> void:
    chickens = 0
    egg_progress = 0.0
    machines = _default_machines()
    production_changed.emit()

func get_save_data() -> Dictionary:
    var m_data: Dictionary = {}
    for id in machines.keys():
        m_data[id] = {
            "owned": machines[id]["owned"],
            "busy": machines[id]["busy"],
            "progress": machines[id]["progress"],
        }
    return {"chickens": chickens, "egg_progress": egg_progress, "machines": m_data}

func load_save_data(data: Dictionary) -> void:
    chickens = clampi(int(data.get("chickens", 0)), 0, MAX_CHICKENS)
    egg_progress = float(data.get("egg_progress", 0.0))
    var saved: Dictionary = data.get("machines", {})
    for id in machines.keys():
        if saved.has(id):
            var s: Dictionary = saved[id]
            machines[id] = {
                "owned": bool(s.get("owned", machines[id]["owned"])),
                "busy": bool(s.get("busy", false)),
                "progress": float(s.get("progress", 0.0)),
            }
