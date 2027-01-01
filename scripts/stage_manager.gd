extends Node

const LevelData = preload("res://scripts/level_data.gd")

signal stage_started(index: int)
signal stage_finished(index: int, won: bool)

var unlocked_index: int = 0
var current_index: int = 0
var active: bool = false
var earned: int = 0
var goal: int = 0
var time_left: float = 0.0

func _process(delta: float) -> void:
    if not active:
        return
    time_left = maxf(0.0, time_left - delta)
    if earned >= goal:
        _finish(true)
    elif time_left <= 0.0:
        _finish(false)

func is_unlocked(index: int) -> bool:
    return index >= 0 and index <= unlocked_index and index < LevelData.total_stages()

func start_stage(index: int) -> bool:
    if active or not is_unlocked(index):
        return false
    var data: Dictionary = LevelData.get_stage(index)
    current_index = index
    goal = int(data["goal"])
    time_left = float(data["time_limit"])
    earned = 0
    active = true
    stage_started.emit(index)
    return true

func add_earning(amount: int) -> void:
    if active:
        earned += amount

func _finish(won: bool) -> void:
    active = false
    if won and current_index == unlocked_index and unlocked_index < LevelData.total_stages() - 1:
        unlocked_index += 1
    stage_finished.emit(current_index, won)
    SaveManager.save_game()

func reset_defaults() -> void:
    unlocked_index = 0
    current_index = 0
    active = false
    earned = 0
    goal = 0
    time_left = 0.0

func get_save_data() -> Dictionary:
    return {"unlocked_index": unlocked_index}

func load_save_data(data: Dictionary) -> void:
    unlocked_index = clampi(int(data.get("unlocked_index", 0)), 0, LevelData.total_stages() - 1)
