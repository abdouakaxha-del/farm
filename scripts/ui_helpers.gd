extends RefCounted

static func label(text: String, size: int = 26, color: Color = Color.WHITE) -> Label:
    var l := Label.new()
    l.text = text
    l.add_theme_font_size_override("font_size", size)
    l.add_theme_color_override("font_color", color)
    l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    return l

static func button(text: String, min_size: Vector2 = Vector2(200, 80), size: int = 24) -> Button:
    var b := Button.new()
    b.text = text
    b.custom_minimum_size = min_size
    b.add_theme_font_size_override("font_size", size)
    return b

static func color_rect(color: Color) -> ColorRect:
    var r := ColorRect.new()
    r.color = color
    r.set_anchors_preset(Control.PRESET_FULL_RECT)
    r.mouse_filter = Control.MOUSE_FILTER_IGNORE
    return r

static func scroll_column(parent: Control) -> VBoxContainer:
    var scroll := ScrollContainer.new()
    scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    parent.add_child(scroll)
    var col := VBoxContainer.new()
    col.custom_minimum_size = Vector2(680, 0)
    col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    col.add_theme_constant_override("separation", 14)
    scroll.add_child(col)
    return col

# يستخدم صورة إن وُجدت في assets/sprites، وإلا يرسم مربعًا ملونًا بنص بديل
static func sprite(sprite_name: String, min_size: Vector2, fallback_color: Color, fallback_text: String) -> Control:
    var path: String = "res://assets/sprites/%s.png" % sprite_name
    if ResourceLoader.exists(path):
        var tex := TextureRect.new()
        tex.texture = load(path)
        tex.custom_minimum_size = min_size
        tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        return tex
    var box := ColorRect.new()
    box.color = fallback_color
    box.custom_minimum_size = min_size
    var text_label := label(fallback_text, 20)
    text_label.set_anchors_preset(Control.PRESET_FULL_RECT)
    text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    text_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    box.add_child(text_label)
    return box
