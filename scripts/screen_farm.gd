extends Control

const UI = preload("res://scripts/ui_helpers.gd")
const LevelData = preload("res://scripts/level_data.gd")

var main
var bg: ColorRect
var hud: VBoxContainer
var hud_title: Label
var hud_goal_text: Label
var hud_bar: ProgressBar
var hud_time: Label
var plot_buttons: Array = []
var crop_buttons: Dictionary = {}
var selected_crop: String = "wheat"
var status: Label

func setup(m) -> void:
    main = m
    set_anchors_preset(Control.PRESET_FULL_RECT)
    bg = UI.color_rect(Color(0.35, 0.55, 0.28))
    add_child(bg)

    var col := VBoxContainer.new()
    col.set_anchors_preset(Control.PRESET_FULL_RECT)
    col.offset_left = 20
    col.offset_right = -20
    col.offset_top = 16
    col.offset_bottom = -16
    col.add_theme_constant_override("separation", 16)
    add_child(col)

    hud = VBoxContainer.new()
    hud.visible = false
    col.add_child(hud)
    hud_title = UI.label("", 28)
    hud.add_child(hud_title)
    hud_goal_text = UI.label("", 24)
    hud.add_child(hud_goal_text)
    hud_bar = ProgressBar.new()
    hud_bar.custom_minimum_size = Vector2(680, 28)
    hud_bar.show_percentage = false
    hud.add_child(hud_bar)
    hud_time = UI.label("", 24)
    hud.add_child(hud_time)

    var grid := GridContainer.new()
    grid.columns = 2
    grid.add_theme_constant_override("h_separation", 20)
    grid.add_theme_constant_override("v_separation", 20)
    col.add_child(grid)
    for i in range(FarmManager.PLOT_COUNT):
        var b := UI.button("", Vector2(330, 200), 26)
        b.pressed.connect(_on_plot.bind(i))
        grid.add_child(b)
        plot_buttons.append(b)

    var crop_row := HBoxContainer.new()
    crop_row.alignment = BoxContainer.ALIGNMENT_CENTER
    crop_row.add_theme_constant_override("separation", 12)
    col.add_child(crop_row)
    for crop_id in FarmManager.CROPS.keys():
        var cb := UI.button("زرع " + str(FarmManager.CROPS[crop_id]["name"]), Vector2(210, 70), 22)
        cb.pressed.connect(_on_crop.bind(crop_id))
        crop_row.add_child(cb)
        crop_buttons[crop_id] = cb

    status = UI.label("اضغط على أرض فارغة للزراعة", 24)
    col.add_child(status)

func on_show() -> void:
    refresh()

func refresh() -> void:
    var stage_active: bool = StageManager.active
    var env_index: int = StageManager.current_index if stage_active else StageManager.unlocked_index
    bg.color = LevelData.get_stage(env_index)["color"]

    hud.visible = stage_active
    if stage_active:
        var data: Dictionary = LevelData.get_stage(StageManager.current_index)
        hud_title.text = "المرحلة %d - %s" % [StageManager.current_index + 1, data["part_name"]]
        hud_goal_text.text = "جمعت %d من %d ذهب" % [StageManager.earned, StageManager.goal]
        hud_bar.max_value = StageManager.goal
        hud_bar.value = StageManager.earned
        hud_time.text = "الوقت المتبقي: %d ث" % int(ceil(StageManager.time_left))

    for i in range(plot_buttons.size()):
        var plot: Dictionary = FarmManager.plots[i]
        var b: Button = plot_buttons[i]
        if plot["ripe"]:
            b.text = "أرض %d\nناضج - اضغط للحصاد" % (i + 1)
        elif plot["crop"] != "":
            var left: float = maxf(0.0, FarmManager.grow_time_for(plot["crop"]) - float(plot["timer"]))
            b.text = "أرض %d\n%s - %d ث" % [i + 1, FarmManager.CROPS[plot["crop"]]["name"], int(ceil(left))]
        else:
            b.text = "أرض %d\nفارغة" % (i + 1)

    for crop_id in crop_buttons.keys():
        var cb: Button = crop_buttons[crop_id]
        cb.modulate = Color.WHITE if crop_id == selected_crop else Color(0.6, 0.6, 0.6)

func _on_plot(i: int) -> void:
    var plot: Dictionary = FarmManager.plots[i]
    if plot["ripe"]:
        var crop: String = FarmManager.harvest(i)
        status.text = "حصدت %s وأضفته إلى الحقيبة" % FarmManager.CROPS[crop]["name"]
    elif plot["crop"] == "":
        if FarmManager.plant(i, selected_crop):
            status.text = "زرعت %s في الأرض %d" % [FarmManager.CROPS[selected_crop]["name"], i + 1]
    else:
        status.text = "المحصول ينمو..."
    refresh()

func _on_crop(crop_id: String) -> void:
    selected_crop = crop_id
    status.text = "المحصول المختار: %s" % FarmManager.CROPS[crop_id]["name"]
    refresh()
