extends Node2D

const UI = preload("res://scripts/ui_helpers.gd")
const LevelData = preload("res://scripts/level_data.gd")
const ScreenFarm = preload("res://scripts/screen_farm.gd")
const ScreenStage = preload("res://scripts/screen_stage.gd")
const ScreenWorkshop = preload("res://scripts/screen_workshop.gd")
const ScreenShop = preload("res://scripts/screen_shop.gd")
const ScreenInventory = preload("res://scripts/screen_inventory.gd")
const ScreenUpgrades = preload("res://scripts/screen_upgrades.gd")
const ScreenSettings = preload("res://scripts/screen_settings.gd")

const TOP_H := 90.0
const NAV_H := 110.0
const NAV_ITEMS := [
    ["farm", "المزرعة"],
    ["stages", "المراحل"],
    ["workshop", "المصنع"],
    ["shop", "المتجر"],
    ["inventory", "الحقيبة"],
    ["upgrades", "ترقية"],
]

var root: Control
var gold_label: Label
var cash_label: Label
var diamond_label: Label
var nav_buttons: Dictionary = {}
var screens: Dictionary = {}
var current = null
var current_name: String = ""
var fade: ColorRect
var tween: Tween
var dialog: AcceptDialog
var confirm: ConfirmationDialog
var tick: float = 0.0

func _ready() -> void:
    var canvas := CanvasLayer.new()
    add_child(canvas)
    root = Control.new()
    root.set_anchors_preset(Control.PRESET_FULL_RECT)
    canvas.add_child(root)
    root.add_child(UI.color_rect(Color(0.12, 0.12, 0.14)))

    _add_screen("farm", ScreenFarm)
    _add_screen("stages", ScreenStage)
    _add_screen("workshop", ScreenWorkshop)
    _add_screen("shop", ScreenShop)
    _add_screen("inventory", ScreenInventory)
    _add_screen("upgrades", ScreenUpgrades)
    _add_screen("settings", ScreenSettings)

    _build_top_bar()
    _build_nav()
    _build_dialogs()

    fade = UI.color_rect(Color.BLACK)
    fade.modulate.a = 0.0
    root.add_child(fade)

    StageManager.stage_finished.connect(_on_stage_finished)
    _show("farm")
    _refresh_top()

func _add_screen(screen_name: String, script_res) -> void:
    var s = script_res.new()
    s.setup(self)
    s.visible = false
    s.offset_top = TOP_H
    s.offset_bottom = -NAV_H
    root.add_child(s)
    screens[screen_name] = s

func _build_top_bar() -> void:
    var bar := UI.color_rect(Color(0.08, 0.08, 0.1))
    bar.anchor_bottom = 0.0
    bar.offset_top = 0
    bar.offset_bottom = TOP_H
    root.add_child(bar)

    var row := HBoxContainer.new()
    row.set_anchors_preset(Control.PRESET_FULL_RECT)
    row.offset_left = 12
    row.offset_right = -12
    row.add_theme_constant_override("separation", 10)
    bar.add_child(row)

    gold_label = _top_label()
    cash_label = _top_label()
    diamond_label = _top_label()
    row.add_child(gold_label)
    row.add_child(cash_label)
    row.add_child(diamond_label)

    var settings_btn := UI.button("إعدادات", Vector2(130, 60), 20)
    settings_btn.pressed.connect(go_to.bind("settings"))
    row.add_child(settings_btn)

func _top_label() -> Label:
    var l := UI.label("", 22)
    l.autowrap_mode = TextServer.AUTOWRAP_OFF
    l.custom_minimum_size = Vector2(150, 0)
    l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    return l

func _build_nav() -> void:
    var bar := UI.color_rect(Color(0.08, 0.08, 0.1))
    bar.anchor_top = 1.0
    bar.anchor_bottom = 1.0
    bar.offset_top = -NAV_H
    bar.offset_bottom = 0
    root.add_child(bar)

    var row := HBoxContainer.new()
    row.set_anchors_preset(Control.PRESET_FULL_RECT)
    row.add_theme_constant_override("separation", 2)
    bar.add_child(row)

    for item in NAV_ITEMS:
        var b := UI.button(item[1], Vector2(116, NAV_H - 16), 20)
        b.pressed.connect(go_to.bind(item[0]))
        row.add_child(b)
        nav_buttons[item[0]] = b

func _build_dialogs() -> void:
    dialog = AcceptDialog.new()
    add_child(dialog)
    confirm = ConfirmationDialog.new()
    confirm.dialog_text = "سيتم حذف كل التقدم نهائيًا. هل أنت متأكد؟"
    confirm.confirmed.connect(_do_reset)
    add_child(confirm)

func go_to(screen_name: String) -> void:
    if screen_name == current_name:
        return
    if tween:
        tween.kill()
    tween = create_tween()
    tween.tween_property(fade, "modulate:a", 1.0, 0.12)
    tween.tween_callback(_show.bind(screen_name))
    tween.tween_property(fade, "modulate:a", 0.0, 0.12)

func _show(screen_name: String) -> void:
    if current:
        current.visible = false
    current = screens[screen_name]
    current_name = screen_name
    current.visible = true
    current.on_show()
    for key in nav_buttons.keys():
        nav_buttons[key].modulate = Color.WHITE if key == screen_name else Color(0.65, 0.65, 0.65)

func _process(delta: float) -> void:
    tick += delta
    if tick < 0.2:
        return
    tick = 0.0
    _refresh_top()
    if current:
        current.refresh()

func _refresh_top() -> void:
    gold_label.text = "ذهب: %d" % WalletManager.get_balance("gold")
    cash_label.text = "نقد: %d" % WalletManager.get_balance("cash")
    diamond_label.text = "ألماس: %d" % WalletManager.get_balance("diamond")

func show_message(title: String, text: String) -> void:
    dialog.title = title
    dialog.dialog_text = text
    dialog.popup_centered(Vector2i(600, 260))

func ask_reset() -> void:
    confirm.popup_centered(Vector2i(600, 260))

func _do_reset() -> void:
    SaveManager.reset_game()
    show_message("تمت الإعادة", "بدأت من جديد.")
    go_to("farm")

func _on_stage_finished(index: int, won: bool) -> void:
    if won:
        if index >= LevelData.total_stages() - 1:
            show_message("فوز كبير", "أحسنت! أكملت كل المراحل الـ %d" % LevelData.total_stages())
        else:
            show_message("فوز", "فزت بالمرحلة %d! فُتحت المرحلة التالية" % (index + 1))
    else:
        show_message("انتهى الوقت", "لم تصل للهدف في المرحلة %d، حاول مرة أخرى" % (index + 1))
