extends Control

# Static, evidence-backed UI reconstruction of one published Ludus screenshot.
# This is a visual reference build, not a playable simulation and not an original asset pack.

const SNAPSHOT_PATH := "res://game/data/reference_snapshots.json"

const C_BG := Color("#17120f")
const C_PANEL := Color("#2b2119")
const C_PANEL_ALT := Color("#392b20")
const C_GOLD := Color("#d2ad68")
const C_TEXT := Color("#eadfc9")
const C_MUTED := Color("#a99a82")
const C_LOCK := Color("#514438")
const C_GREEN := Color("#63834c")

var snapshot: Dictionary = {}
var status_label: Label

func _ready() -> void:
    _load_snapshot()
    _build_reference_screen()

func _load_snapshot() -> void:
    if not FileAccess.file_exists(SNAPSHOT_PATH):
        push_error("Reference snapshot missing: " + SNAPSHOT_PATH)
        return
    var file := FileAccess.open(SNAPSHOT_PATH, FileAccess.READ)
    if file == null:
        push_error("Cannot open reference snapshot.")
        return
    var parsed = JSON.parse_string(file.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        push_error("Reference snapshot JSON is invalid.")
        return
    snapshot = parsed.get("gameyum_ludus_snapshot", {})

func _build_reference_screen() -> void:
    var background := ColorRect.new()
    background.color = C_BG
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(background)

    var outer := MarginContainer.new()
    outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    outer.add_theme_constant_override("margin_left", 18)
    outer.add_theme_constant_override("margin_right", 18)
    outer.add_theme_constant_override("margin_top", 14)
    outer.add_theme_constant_override("margin_bottom", 14)
    add_child(outer)

    var root := VBoxContainer.new()
    root.add_theme_constant_override("separation", 10)
    outer.add_child(root)

    root.add_child(_build_title_bar())
    root.add_child(_build_resource_bar())

    var body := HBoxContainer.new()
    body.size_flags_vertical = Control.SIZE_EXPAND_FILL
    body.add_theme_constant_override("separation", 10)
    root.add_child(body)

    body.add_child(_build_gladiator_panel())
    body.add_child(_build_roster_panel())
    body.add_child(_build_arena_panel())

    root.add_child(_build_social_bar())

    status_label = Label.new()
    status_label.text = "RECONSTRUCCIÓN VISUAL ESTÁTICA · Sin lógica de partida ni recursos originales integrados"
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status_label.add_theme_font_size_override("font_size", 11)
    status_label.add_theme_color_override("font_color", C_MUTED)
    root.add_child(status_label)

func _build_title_bar() -> Control:
    var panel := _panel()
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 14)
    panel.add_child(row)

    var title := Label.new()
    title.text = "SPARTACUS"
    title.add_theme_font_size_override("font_size", 27)
    title.add_theme_color_override("font_color", C_GOLD)
    title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    row.add_child(title)

    var subtitle := Label.new()
    subtitle.text = "GODS OF THE ARENA"
    subtitle.add_theme_font_size_override("font_size", 15)
    subtitle.add_theme_color_override("font_color", C_TEXT)
    subtitle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    row.add_child(subtitle)

    var spacer := Control.new()
    spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.add_child(spacer)

    for label_text in ["SEND GIFTS", "PLAY", "INVITE"]:
        var button := Button.new()
        button.text = label_text
        button.disabled = true
        button.custom_minimum_size = Vector2(96, 38)
        row.add_child(button)

    var archive_button := Button.new()
    archive_button.text = "VISUAL ARCHIVE"
    archive_button.custom_minimum_size = Vector2(128, 38)
    archive_button.pressed.connect(_open_appearance_archive)
    row.add_child(archive_button)

    return panel

func _open_appearance_archive() -> void:
    get_tree().change_scene_to_file("res://game/scenes/appearance_archive.tscn")

func _build_resource_bar() -> Control:
    var panel := _panel(C_PANEL_ALT)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 22)
    panel.add_child(row)

    var house := _resource_label(str(snapshot.get("house", "HOUSE —")))
    house.add_theme_color_override("font_color", C_GOLD)
    row.add_child(house)

    row.add_child(_resource_label("XP  ·  LEVEL " + str(snapshot.get("level", "—"))))

    var energy: Dictionary = snapshot.get("energy", {})
    row.add_child(_resource_label("ENERGY  " + str(energy.get("current", "—")) + "/" + str(energy.get("maximum", "—"))))

    row.add_child(_resource_label("DENARII  " + str(snapshot.get("denarii", "—"))))
    row.add_child(_resource_label("INFLUENCE  " + str(snapshot.get("influence", "—"))))

    return panel

func _build_gladiator_panel() -> Control:
    var panel := _panel()
    panel.custom_minimum_size.x = 270
    panel.size_flags_horizontal = Control.SIZE_FILL

    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 8)
    panel.add_child(column)

    column.add_child(_section_title("YOUR GLADIATOR"))

    var portrait := PanelContainer.new()
    portrait.custom_minimum_size = Vector2(0, 168)
    portrait.add_theme_stylebox_override("panel", _style(C_PANEL_ALT, C_GOLD))
    column.add_child(portrait)

    var portrait_label := Label.new()
    portrait_label.text = "RETRATO ORIGINAL\nNO RECUPERADO"
    portrait_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    portrait_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    portrait_label.add_theme_color_override("font_color", C_MUTED)
    portrait_label.add_theme_font_size_override("font_size", 13)
    portrait.add_child(portrait_label)

    var gladiator: Dictionary = snapshot.get("gladiator", {})
    column.add_child(_section_title(str(gladiator.get("name", "GLADIATOR"))))

    var stats: Dictionary = gladiator.get("stats", {})
    column.add_child(_stat_row("SPEED", stats.get("speed", "—")))
    column.add_child(_stat_row("BRAWN", stats.get("brawn", "—")))
    column.add_child(_stat_row("VITALITY", stats.get("vitality", "—")))

    var actions := HBoxContainer.new()
    actions.add_theme_constant_override("separation", 5)
    column.add_child(actions)
    for label_text in ["TRAIN", "EQUIP", "SELL"]:
        var button := Button.new()
        button.text = label_text
        button.disabled = true
        button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        actions.add_child(button)

    var note := Label.new()
    note.text = "Acciones desactivadas: reglas y costes pendientes de validar."
    note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    note.add_theme_font_size_override("font_size", 10)
    note.add_theme_color_override("font_color", C_MUTED)
    column.add_child(note)

    return panel

func _build_roster_panel() -> Control:
    var panel := _panel()
    panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL

    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 8)
    panel.add_child(column)

    column.add_child(_section_title("LUDUS"))

    var hint := Label.new()
    hint.text = "Roster y espacios de gladiadores"
    hint.add_theme_color_override("font_color", C_MUTED)
    column.add_child(hint)

    var grid := GridContainer.new()
    grid.columns = 3
    grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
    grid.add_theme_constant_override("h_separation", 8)
    grid.add_theme_constant_override("v_separation", 8)
    column.add_child(grid)

    var slots: Array = snapshot.get("roster_slots", [])
    for i in range(9):
        var slot_data: Dictionary = slots[i] if i < slots.size() else {"state": "unknown"}
        grid.add_child(_roster_slot(slot_data, i))

    var recruit := Button.new()
    recruit.text = "BUY GLADIATOR"
    recruit.disabled = true
    recruit.custom_minimum_size.y = 42
    column.add_child(recruit)

    var footnote := Label.new()
    footnote.text = "Los espacios bloqueados se reproducen como referencia visual; desbloqueos y reclutamiento no están simulados."
    footnote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    footnote.add_theme_font_size_override("font_size", 10)
    footnote.add_theme_color_override("font_color", C_MUTED)
    column.add_child(footnote)

    return panel

func _build_arena_panel() -> Control:
    var panel := _panel()
    panel.custom_minimum_size.x = 220

    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 10)
    panel.add_child(column)

    column.add_child(_section_title("ARENAS"))

    var arena_placeholder := PanelContainer.new()
    arena_placeholder.size_flags_vertical = Control.SIZE_EXPAND_FILL
    arena_placeholder.add_theme_stylebox_override("panel", _style(C_PANEL_ALT, C_LOCK))
    column.add_child(arena_placeholder)

    var arena_text := Label.new()
    arena_text.text = "ACCESO A\nARENAS\n\nReferencia visual;\nprogresión pendiente."
    arena_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    arena_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    arena_text.add_theme_color_override("font_color", C_MUTED)
    arena_placeholder.add_child(arena_text)

    var news := Button.new()
    news.text = "LUDUS NEWS"
    news.disabled = true
    news.custom_minimum_size.y = 42
    column.add_child(news)

    return panel

func _build_social_bar() -> Control:
    var panel := _panel(C_PANEL_ALT)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 10)
    panel.add_child(row)

    var gifts := Button.new()
    gifts.text = "SEND GIFTS"
    gifts.disabled = true
    row.add_child(gifts)

    var allies := Button.new()
    allies.text = "ADD ALLIES\nTO INCREASE MAX ENERGY"
    allies.disabled = true
    allies.custom_minimum_size.x = 190
    row.add_child(allies)

    var spacer := Control.new()
    spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.add_child(spacer)

    for i in range(5):
        var friend := PanelContainer.new()
        friend.custom_minimum_size = Vector2(56, 48)
        friend.add_theme_stylebox_override("panel", _style(C_PANEL, C_LOCK))
        var friend_label := Label.new()
        friend_label.text = "ALLY"
        friend_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        friend_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        friend_label.add_theme_font_size_override("font_size", 9)
        friend_label.add_theme_color_override("font_color", C_MUTED)
        friend.add_child(friend_label)
        row.add_child(friend)

    return panel

func _roster_slot(data: Dictionary, index: int) -> Control:
    var panel := PanelContainer.new()
    panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
    panel.custom_minimum_size = Vector2(92, 82)

    var state := str(data.get("state", "unknown"))
    var border := C_GOLD if state == "selected" else C_LOCK
    panel.add_theme_stylebox_override("panel", _style(C_PANEL_ALT if state == "selected" else C_LOCK, border))

    var label := Label.new()
    if state == "selected":
        label.text = str(data.get("label", "SELECTED"))
        label.add_theme_color_override("font_color", C_TEXT)
    elif state == "buy":
        label.text = "BUY\nGLADIATOR"
        label.add_theme_color_override("font_color", C_GOLD)
    elif state == "locked":
        label.text = "LOCKED"
        label.add_theme_color_override("font_color", C_MUTED)
    else:
        label.text = "—"
        label.add_theme_color_override("font_color", C_MUTED)
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    label.add_theme_font_size_override("font_size", 12)
    panel.add_child(label)
    return panel

func _stat_row(label_text: String, value: Variant) -> Control:
    var row := HBoxContainer.new()
    var name_label := Label.new()
    name_label.text = label_text
    name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    name_label.add_theme_color_override("font_color", C_MUTED)
    row.add_child(name_label)

    var value_label := Label.new()
    value_label.text = str(value)
    value_label.add_theme_color_override("font_color", C_TEXT)
    row.add_child(value_label)
    return row

func _section_title(value: String) -> Label:
    var label := Label.new()
    label.text = value
    label.add_theme_font_size_override("font_size", 17)
    label.add_theme_color_override("font_color", C_GOLD)
    return label

func _resource_label(value: String) -> Label:
    var label := Label.new()
    label.text = value
    label.add_theme_font_size_override("font_size", 13)
    label.add_theme_color_override("font_color", C_TEXT)
    label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    return label

func _panel(background: Color = C_PANEL) -> PanelContainer:
    var panel := PanelContainer.new()
    panel.add_theme_stylebox_override("panel", _style(background, C_LOCK))
    return panel

func _style(background: Color, border: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = background
    style.border_color = border
    style.set_border_width_all(1)
    style.set_corner_radius_all(3)
    style.content_margin_left = 10
    style.content_margin_right = 10
    style.content_margin_top = 8
    style.content_margin_bottom = 8
    return style
