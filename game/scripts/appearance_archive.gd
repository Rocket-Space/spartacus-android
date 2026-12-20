extends Control

const DATA_PATH := "res://game/data/gladiator_appearance_profiles.json"
const BG := Color("#17120f")
const PANEL := Color("#2b2119")
const GOLD := Color("#d2ad68")
const TEXT := Color("#eadfc9")
const MUTED := Color("#a99a82")
const BORDER := Color("#514438")
var archive: Dictionary = {}

func _ready() -> void:
    _load_data()
    _build_ui()

func _load_data() -> void:
    var file := FileAccess.open(DATA_PATH, FileAccess.READ)
    if file == null:
        push_error("Appearance archive data missing.")
        return
    var parsed = JSON.parse_string(file.get_as_text())
    if typeof(parsed) == TYPE_DICTIONARY:
        archive = parsed
    else:
        push_error("Appearance archive JSON is invalid.")

func _build_ui() -> void:
    var bg := ColorRect.new()
    bg.color = BG
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 18)
    margin.add_theme_constant_override("margin_right", 18)
    margin.add_theme_constant_override("margin_top", 14)
    margin.add_theme_constant_override("margin_bottom", 14)
    add_child(margin)
    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 9)
    margin.add_child(layout)
    var header := HBoxContainer.new()
    layout.add_child(header)
    var title := Label.new()
    title.text = "ARCHIVO VISUAL · GLADIADORES"
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", GOLD)
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    header.add_child(title)
    var back := Button.new()
    back.text = "VOLVER"
    back.pressed.connect(func(): get_tree().change_scene_to_file("res://game/scenes/main.tscn"))
    header.add_child(back)
    var intro := Label.new()
    intro.text = "Referencias históricas del juego y capturas publicadas por jugadores. Los ángulos ausentes se reconstruirán y etiquetarán; no se inventarán como originales."
    intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    intro.add_theme_color_override("font_color", MUTED)
    layout.add_child(intro)
    var count := Label.new()
    count.text = "%d perfiles · %d fuentes visuales catalogadas" % [archive.get("gladiators", []).size(), archive.get("screenshot_references", []).size()]
    count.add_theme_color_override("font_color", GOLD)
    layout.add_child(count)
    var scroll := ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    layout.add_child(scroll)
    var list := VBoxContainer.new()
    list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    list.add_theme_constant_override("separation", 7)
    scroll.add_child(list)
    _add_heading(list, "GLADIADORES IDENTIFICADOS")
    for profile in archive.get("gladiators", []):
        list.add_child(_profile_card(profile))
    _add_heading(list, "PROCEDENCIAS DOCUMENTADAS")
    for origin in archive.get("origins", []):
        var label := Label.new()
        label.text = "%s · %s" % [origin.get("name", ""), origin.get("visual_status", "PENDING")]
        label.add_theme_color_override("font_color", TEXT)
        list.add_child(label)
    _add_heading(list, "CAPTURAS Y FUENTES")
    for source in archive.get("screenshot_references", []):
        var row := HBoxContainer.new()
        var label := Label.new()
        label.text = "%s · %s" % [source.get("id", ""), source.get("label", "")]
        label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        label.add_theme_color_override("font_color", TEXT)
        row.add_child(label)
        var open := Button.new()
        open.text = "ABRIR"
        var url := str(source.get("url", ""))
        open.pressed.connect(func(): OS.shell_open(url))
        row.add_child(open)
        list.add_child(row)
    var footer := Label.new()
    footer.text = "Esta fase cataloga fuentes y perfiles. Los recortes individuales y las mallas 3D de caras/peinados aún no están integrados. Las imágenes de terceros no se empaquetan ni redistribuyen."
    footer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    footer.add_theme_color_override("font_color", MUTED)
    layout.add_child(footer)

func _add_heading(parent: VBoxContainer, value: String) -> void:
    var heading := Label.new()
    heading.text = value
    heading.add_theme_font_size_override("font_size", 16)
    heading.add_theme_color_override("font_color", GOLD)
    parent.add_child(heading)

func _profile_card(data: Dictionary) -> Control:
    var card := PanelContainer.new()
    var style := StyleBoxFlat.new()
    style.bg_color = PANEL
    style.border_color = BORDER
    style.set_border_width_all(1)
    style.content_margin_left = 9
    style.content_margin_right = 9
    style.content_margin_top = 8
    style.content_margin_bottom = 8
    card.add_theme_stylebox_override("panel", style)
    var column := VBoxContainer.new()
    card.add_child(column)
    var name := Label.new()
    name.text = str(data.get("name", "Unknown"))
    name.add_theme_font_size_override("font_size", 15)
    name.add_theme_color_override("font_color", GOLD)
    column.add_child(name)
    var state := Label.new()
    state.text = str(data.get("visual_status", "PENDING"))
    state.add_theme_color_override("font_color", MUTED)
    column.add_child(state)
    var angles := Label.new()
    angles.text = "Frontal: pendiente de recorte · Lateral: pendiente de comparación · Posterior: reconstrucción pendiente"
    angles.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    angles.add_theme_color_override("font_color", TEXT)
    column.add_child(angles)
    var evidence := Label.new()
    evidence.text = "Fuentes: " + ", ".join(data.get("evidence", []))
    evidence.add_theme_color_override("font_color", MUTED)
    column.add_child(evidence)
    return card
