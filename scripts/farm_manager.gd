extends Node

signal crop_grown(plot_index: int)
signal crop_harvested(plot_index: int, crop_id: String)

const CROPS := {
    "wheat": {"grow_time": 5.0, "name": "قمح"},
    "carrot": {"grow_time": 8.0, "name": "جزر"},
    "tomato": {"grow_time": 12.0, "name": "طماطم"},
}
const PLOT_COUNT := 4
const MAX_UPGRADE_LEVEL := 5
const SPEED_STEP := 0.1
const PRICE_STEP := 0.05

var plots: Array = []
var speed_level: int = 0
var price_level: int = 0

func _ready() -> void:
    _reset_plots()

func _reset_plots() -> void:
    plots.clear()
    for i in range(PLOT_COUNT):
        plots.append({"crop": "", "timer": 0.0, "ripe": false})

func plant(plot_index: int, crop_id: String) -> bool:
    if plot_index < 0 or plot_index >= plots.size():
        return false
    if not CROPS.has(crop_id) or plots[plot_index]["crop"] != "":
        return false
    plots[plot_index] = {"crop": crop_id, "timer": 0.0, "ripe": false}
    return true

func grow_time_for(crop_id: String) -> float:
    var base: float = float(CROPS[crop_id]["grow_time"])
    return base * (1.0 - SPEED_STEP * speed_level)

func _process(delta: float) -> void:
    for i in range(plots.size()):
        var plot: Dictionary = plots[i]
        if plot["crop"] == "" or plot["ripe"]:
            continue
        plot["timer"] = float(plot["timer"]) + delta
        if plot["timer"] >= grow_time_for(plot["crop"]):
            plot["ripe"] = true
            crop_grown.emit(i)

func harvest(plot_index: int) -> String:
    if plot_index < 0 or plot_index >= plots.size():
        return ""
    var plot: Dictionary = plots[plot_index]
    if not plot["ripe"]:
        return ""
    var crop_id: String = plot["crop"]
    plots[plot_index] = {"crop": "", "timer": 0.0, "ripe": false}
    InventoryManager.add_item(crop_id, 1)
    crop_harvested.emit(plot_index, crop_id)
    return crop_id

func upgrade_cost(kind: String) -> int:
    var level: int = speed_level if kind == "speed" else price_level
    return 100 * (level + 1) * (level + 1)

func buy_upgrade(kind: String) -> bool:
    var level: int = speed_level if kind == "speed" else price_level
    if level >= MAX_UPGRADE_LEVEL:
        return false
    if not WalletManager.spend("gold", upgrade_cost(kind)):
        return false
    if kind == "speed":
        speed_level += 1
    else:
        price_level += 1
    return true

func price_multiplier() -> float:
    return 1.0 + PRICE_STEP * price_level

func reset_defaults() -> void:
    speed_level = 0
    price_level = 0
    _reset_plots()

func get_save_data() -> Dictionary:
    var plot_data: Array = []
    for plot in plots:
        plot_data.append({"crop": plot["crop"], "timer": plot["timer"], "ripe": plot["ripe"]})
    return {"plots": plot_data, "speed_level": speed_level, "price_level": price_level}

func load_save_data(data: Dictionary) -> void:
    speed_level = clampi(int(data.get("speed_level", 0)), 0, MAX_UPGRADE_LEVEL)
    price_level = clampi(int(data.get("price_level", 0)), 0, MAX_UPGRADE_LEVEL)
    var saved: Array = data.get("plots", [])
    _reset_plots()
    for i in range(min(saved.size(), PLOT_COUNT)):
        var p: Dictionary = saved[i]
        var crop: String = str(p.get("crop", ""))
        if CROPS.has(crop):
            plots[i] = {"crop": crop, "timer": float(p.get("timer", 0.0)), "ripe": bool(p.get("ripe", false))}
