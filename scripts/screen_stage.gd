extends Control

const UI = preload("res://scripts/ui_helpers.gd")
const LevelData = preload("res://scripts/level_data.gd")

var main
var info: Label
var start_btn: Button
var buttons: Array = []
var selected: int = 0

func setup(m) -> void:
    main = m
    set_anchors_preset(Control.PRESET_FULL_RECT)
    var col := UI.scroll_column(self)
    info = UI.label("", 26)
    col.add_child(info)
    start_btn = UI.button("ابدأ المرحلة", Vector2(680, 90), 30)
    start_btn.pressed.connect(_on_start)
    col.add_child(start_btn)

    var grid := GridContainer.new()
    grid.columns = 5
    grid.add_theme_constant_override("h_separation", 8)
    grid.add_theme_constant_override("v_separation", 8)
    col.add_child(grid)
    for i in range(LevelData.total_stages()):
        var b := UI.button(str(i + 1), Vector2(120, 72), 22)
        b.pressed.connect(_on_select.bind(i))
        grid.add_child(b)
        buttons.append(b)

func on_show() -> void:
    selected = StageManager.current_index if StageManager.active else StageManager.unlocked_index
    refresh()

func refresh() -> void:
    for i in range(buttons.size()):
        var b: Button = buttons[i]
        var unlocked: bool = StageManager.is_unlocked(i)
        b.disabled = not unlocked
        if i < StageManager.unlocked_index:
            b.text = "%d\nمكتمل" % (i + 1)
        elif unlocked:
            b.text = str(i + 1)
        else:
            b.text = "%d\nمقفل" % (i + 1)
        b.modulate = Color.WHITE if i == selected else Color(0.8, 0.8, 0.8)
    var data: Dictionary = LevelData.get_stage(selected)
    info.text = "المرحلة %d - الجزء: %s\nالهدف: %d ذهب خلال %d ثانية" % [
        selected + 1, data["part_name"], data["goal"], int(data["time_limit"])
    ]
    start_btn.disabled = StageManager.active or not StageManager.is_unlocked(selected)

func _on_select(i: int) -> void:
    selected = i
    refresh()

func _on_start() -> void:
    if StageManager.start_stage(selected):
        main.go_to("farm")
