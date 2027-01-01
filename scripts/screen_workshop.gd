extends Control

const UI = preload("res://scripts/ui_helpers.gd")

var main
var chicken_label: Label
var machine_rows: Dictionary = {}

func setup(m) -> void:
    main = m
    set_anchors_preset(Control.PRESET_FULL_RECT)
    var col := UI.scroll_column(self)
    col.add_child(UI.label("المصنع", 30))
    chicken_label = UI.label("", 26)
    col.add_child(chicken_label)
    col.add_child(UI.label("كل دجاجة تضع بيضة كل %d ثانية وتُضاف إلى الحقيبة" % int(ProductionManager.EGG_TIME), 22))

    for id in ProductionManager.RECIPES.keys():
        var recipe: Dictionary = ProductionManager.RECIPES[id]
        var box := VBoxContainer.new()
        box.add_theme_constant_override("separation", 6)
        box.add_child(UI.label(str(recipe["name"]) + " - " + _recipe_text(recipe), 24))
        var state := UI.label("", 22)
        box.add_child(state)
        var bar := ProgressBar.new()
        bar.custom_minimum_size = Vector2(680, 24)
        bar.show_percentage = false
        box.add_child(bar)
        col.add_child(box)
        machine_rows[id] = {"state": state, "bar": bar}

func _recipe_text(recipe: Dictionary) -> String:
    var parts: Array = []
    var inputs: Dictionary = recipe["inputs"]
    for key in inputs.keys():
        parts.append("%d %s" % [int(inputs[key]), InventoryManager.ITEMS[key]["name"]])
    var output_name: String = InventoryManager.ITEMS[recipe["output"]]["name"]
    return "%s ← %s" % [" + ".join(PackedStringArray(parts)), output_name]

func on_show() -> void:
    refresh()

func refresh() -> void:
    chicken_label.text = "الدجاج: %d من %d" % [ProductionManager.chickens, ProductionManager.MAX_CHICKENS]
    for id in machine_rows.keys():
        var m: Dictionary = ProductionManager.machines[id]
        var recipe: Dictionary = ProductionManager.RECIPES[id]
        var row: Dictionary = machine_rows[id]
        var state: Label = row["state"]
        var bar: ProgressBar = row["bar"]
        bar.max_value = float(recipe["time"])
        if not m["owned"]:
            state.text = "غير مملوك - اشتره من المتجر (%d ذهب)" % int(recipe["price"])
            bar.value = 0
        elif m["busy"]:
            state.text = "يعمل..."
            bar.value = float(m["progress"])
        else:
            state.text = "خامل - بانتظار المواد"
            bar.value = 0
