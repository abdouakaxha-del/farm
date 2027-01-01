extends Control

const UI = preload("res://scripts/ui_helpers.gd")

var main
var status: Label

func setup(m) -> void:
    main = m
    set_anchors_preset(Control.PRESET_FULL_RECT)
    var col := UI.scroll_column(self)
    col.add_child(UI.label("الإعدادات", 30))
    col.add_child(UI.label("يُحفظ التقدم تلقائيًا كل 30 ثانية وعند الخروج من اللعبة.", 22))

    var save_btn := UI.button("احفظ الآن", Vector2(680, 80), 26)
    save_btn.pressed.connect(_on_save)
    col.add_child(save_btn)

    var reset_btn := UI.button("إعادة ضبط التقدم", Vector2(680, 80), 26)
    reset_btn.pressed.connect(_on_reset)
    col.add_child(reset_btn)

    status = UI.label("", 24)
    col.add_child(status)

func on_show() -> void:
    status.text = ""

func refresh() -> void:
    pass

func _on_save() -> void:
    SaveManager.save_game()
    status.text = "تم الحفظ"

func _on_reset() -> void:
    main.ask_reset()
