extends Control

const UI = preload("res://scripts/ui_helpers.gd")

var main
var chicken_info: Label
var chicken_btn: Button
var bakery_info: Label
var bakery_btn: Button
var status: Label

func setup(m) -> void:
    main = m
    set_anchors_preset(Control.PRESET_FULL_RECT)
    var col := UI.scroll_column(self)
    col.add_child(UI.label("المتجر", 30))

    chicken_info = UI.label("", 24)
    col.add_child(chicken_info)
    chicken_btn = UI.button("", Vector2(680, 80), 26)
    chicken_btn.pressed.connect(_on_buy_chicken)
    col.add_child(chicken_btn)

    bakery_info = UI.label("", 24)
    col.add_child(bakery_info)
    bakery_btn = UI.button("", Vector2(680, 80), 26)
    bakery_btn.pressed.connect(_on_buy_bakery)
    col.add_child(bakery_btn)

    status = UI.label("", 24)
    col.add_child(status)

func on_show() -> void:
    refresh()

func refresh() -> void:
    chicken_info.text = "دجاجة تضع بيضًا تلقائيًا\nالمملوك: %d من %d" % [ProductionManager.chickens, ProductionManager.MAX_CHICKENS]
    chicken_btn.text = "اشتر دجاجة (%d ذهب)" % ProductionManager.CHICKEN_PRICE
    chicken_btn.disabled = ProductionManager.chickens >= ProductionManager.MAX_CHICKENS

    var bakery_recipe: Dictionary = ProductionManager.RECIPES["bakery"]
    var owned: bool = ProductionManager.machines["bakery"]["owned"]
    bakery_info.text = "الفرن يحوّل الدقيق والبيض إلى كعكة"
    if owned:
        bakery_btn.text = "الفرن مملوك"
        bakery_btn.disabled = true
    else:
        bakery_btn.text = "اشترِ الفرن (%d ذهب)" % int(bakery_recipe["price"])
        bakery_btn.disabled = false

func _on_buy_chicken() -> void:
    if ProductionManager.buy_chicken():
        status.text = "اشتريت دجاجة جديدة"
    else:
        status.text = "لا يكفي الذهب أو وصلت للحد الأقصى"
    refresh()

func _on_buy_bakery() -> void:
    if ProductionManager.buy_machine("bakery"):
        status.text = "اشتريت الفرن"
    else:
        status.text = "لا يكفي الذهب"
    refresh()
