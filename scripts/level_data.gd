extends RefCounted

const PARTS := 4
const STAGES_PER_PART := 30
const PART_NAMES := ["الحقل", "الصحراء", "الغابة", "الثلج"]
const PART_COLORS := [
    Color(0.35, 0.55, 0.28),
    Color(0.62, 0.48, 0.24),
    Color(0.15, 0.35, 0.20),
    Color(0.42, 0.58, 0.72),
]

static func total_stages() -> int:
    return PARTS * STAGES_PER_PART

static func get_stage(index: int) -> Dictionary:
    if index < 0 or index >= total_stages():
        return {}
    var part: int = index / STAGES_PER_PART
    var local: int = index % STAGES_PER_PART
    var goal: int = 40 + index * 4 + part * 30
    var time_limit: float = maxf(60.0, 100.0 - index * 0.3)
    return {
        "index": index,
        "part": part,
        "stage": local,
        "part_name": PART_NAMES[part],
        "color": PART_COLORS[part],
        "goal": goal,
        "time_limit": time_limit,
    }
