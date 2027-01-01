extends Control

const UI = preload("res://scripts/ui_helpers.gd")

var main
var status: Label
var rows: Dictionary = {}

func setup(m) -> void:
    main = m
    set_anchors_preset(Control.PRESET_FULL_RECT)
    var col := UI.scroll_column(self)
    col.add_child(UI.label("الحقيبة", 30))
    status = UI.label("بع منتجاتك لتحصل على الذهب", 24)
    col.add_child(status)

    for item_id in InventoryManager.ITEMS.keys():
        var row := HBoxContainer.new()
        row.add_theme_constant_override("separation", 8)
        var name_lbl := UI.label(str(InventoryManager.ITEMS[item_id]["name"]), 26)
        name_lbl.custom_minimum_size = Vector2(130, 0)
        row.add_child(name_lbl)
        var count_lbl := UI.label("", 26)
        count_lbl.custom_minimum_size = Vector2(80, 0)
        row.add_child(count_lbl)
        var price_lbl := UI.label("", 22)
        price_lbl.custom_minimum_size = Vector2(140, 0)
        row.add_child(price_lbl)
        var one_btn := UI.button("بيع 1", Vector2(110, 64), 22)
        one_btn.pressed.connect(_sell.bind(item_id, 1))
        row.add_child(one_btn)
        var all_btn := UI.button("بيع الكل", Vector2(160, 64), 22)
        all_btn.pressed.connect(_sell.bind(item_id, -1))
        row.add_child(all_btn)
        col.add_child(row)
        rows[item_id] = {"count": count_lbl, "price": price_lbl, "one": one_btn, "all": all_btn}

func on_show() -> void:
    refresh()

func refresh() -> void:
    for item_id in rows.keys():
        var row: Dictionary = rows[item_id]
        var have: int = InventoryManager.get_count(item_id)
        var count_lbl: Label = row["count"]
        var price_lbl: Label = row["price"]
        var one_btn: Button = row["one"]
        var all_btn: Button = row["all"]
        count_lbl.text = "x%d" % have
        price_lbl.text = "%d ذهب/وحدة" % InventoryManager.sell_price(item_id)
        one_btn.disabled = have <= 0
        all_btn.disabled = have <= 0

func _sell(item_id: String, amount: int) -> void:
    var count: int = amount if amount > 0 else InventoryManager.get_count(item_id)
    var got: int = InventoryManager.sell(item_id, count)
    if got > 0:
        status.text = "بعت %s بـ %d ذهب" % [InventoryManager.ITEMS[item_id]["name"], got]
    else:
        status.text = "لا يوجد ما تبيعه من هذا المنتج"
    refresh()
