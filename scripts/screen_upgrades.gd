extends Control

const UI = preload("res://scripts/ui_helpers.gd")

var main
var speed_info: Label
var speed_btn: Button
var price_info: Label
var price_btn: Button
var status: Label

func setup(m) -> void:
    main = m
    set_anchors_preset(Control.PRESET_FULL_RECT)
    var col := UI.scroll_column(self)
    col.add_child(UI.label("الترقيات", 30))

    speed_info = UI.label("", 24)
    col.add_child(speed_info)
    speed_btn = UI.button("", Vector2(680, 80), 26)
    speed_btn.pressed.connect(_on_buy.bind("speed"))
    col.add_child(speed_btn)

    price_info = UI.label("", 24)
    col.add_child(price_info)
    price_btn = UI.button("", Vector2(680, 80), 26)
    price_btn.pressed.connect(_on_buy.bind("price"))
    col.add_child(price_btn)

    status = UI.label("", 24)
    col.add_child(status)

func on_show() -> void:
    refresh()

func refresh() -> void:
    var max_level: int = FarmManager.MAX_UPGRADE_LEVEL
    speed_info.text = "تسريع النمو: المستوى %d من %d\nكل مستوى يقلل وقت النمو 10%%" % [FarmManager.speed_level, max_level]
    price_info.text = "زيادة الأسعار: المستوى %d من %d\nكل مستوى يزيد سعر البيع 5%%" % [FarmManager.price_level, max_level]
    _update_button(speed_btn, "speed", FarmManager.speed_level)
    _update_button(price_btn, "price", FarmManager.price_level)

func _update_button(btn: Button, kind: String, level: int) -> void:
    if level >= FarmManager.MAX_UPGRADE_LEVEL:
        btn.text = "وصلت للحد الأقصى"
        btn.disabled = true
    else:
        btn.text = "رقِّ (%d ذهب)" % FarmManager.upgrade_cost(kind)
        btn.disabled = false

func _on_buy(kind: String) -> void:
    if FarmManager.buy_upgrade(kind):
        status.text = "تمت الترقية"
    else:
        status.text = "لا يكفي الذهب"
    refresh()
