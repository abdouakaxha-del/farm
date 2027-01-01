extends Node

const SAVE_PATH := "user://save_game.json"
const AUTOSAVE_INTERVAL := 30.0

var autosave_timer: float = 0.0

func _ready() -> void:
    load_game()

func _process(delta: float) -> void:
    autosave_timer += delta
    if autosave_timer >= AUTOSAVE_INTERVAL:
        autosave_timer = 0.0
        save_game()

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
        save_game()

func save_game() -> void:
    var data: Dictionary = {
        "wallet": WalletManager.get_save_data(),
        "farm": FarmManager.get_save_data(),
        "inventory": InventoryManager.get_save_data(),
        "production": ProductionManager.get_save_data(),
        "stages": StageManager.get_save_data(),
    }
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file == null:
        return
    file.store_string(JSON.stringify(data))
    file.close()

func load_game() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        return
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file == null:
        return
    var parsed: Variant = JSON.parse_string(file.get_as_text())
    file.close()
    if typeof(parsed) != TYPE_DICTIONARY:
        return
    var data: Dictionary = parsed
    WalletManager.load_save_data(_section(data, "wallet"))
    FarmManager.load_save_data(_section(data, "farm"))
    InventoryManager.load_save_data(_section(data, "inventory"))
    ProductionManager.load_save_data(_section(data, "production"))
    StageManager.load_save_data(_section(data, "stages"))

func reset_game() -> void:
    WalletManager.reset_defaults()
    FarmManager.reset_defaults()
    InventoryManager.reset_defaults()
    ProductionManager.reset_defaults()
    StageManager.reset_defaults()
    if FileAccess.file_exists(SAVE_PATH):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
    save_game()

func _section(data: Dictionary, key: String) -> Dictionary:
    var value: Variant = data.get(key, {})
    if typeof(value) == TYPE_DICTIONARY:
        return value
    return {}
