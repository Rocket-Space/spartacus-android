extends Control

# Prototipo funcional inicial. No contiene arte ni audio originales.
var denarii := 500
var energy := 10
var influence := 0
var gladiators: Array[Dictionary] = [
    {"id":"GLAD-001", "name":"Gladiador de prueba", "speed":5, "brawn":5, "vitality":5, "level":1}
]
var status: Label
var content: VBoxContainer

func _ready() -> void:
    _build_ui()
    _show_ludus()

func _build_ui() -> void:
    var bg := ColorRect.new()
    bg.color = Color("#171310")
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 28)
    margin.add_theme_constant_override("margin_right", 28)
    margin.add_theme_constant_override("margin_top", 22)
    margin.add_theme_constant_override("margin_bottom", 22)
    add_child(margin)
    var root := VBoxContainer.new()
    root.add_theme_constant_override("separation", 14)
    margin.add_child(root)
    var title := Label.new()
    title.text = "SPARTACUS: GODS OF THE ARENA"
    title.add_theme_font_size_override("font_size", 28)
    title.add_theme_color_override("font_color", Color("#d6b77a"))
    root.add_child(title)
    status = Label.new()
    root.add_child(status)
    var nav := HBoxContainer.new()
    root.add_child(nav)
    for pair in [["Ludus", _show_ludus], ["Gladiadores", _show_gladiators], ["Arena", _show_arena]]:
        var b := Button.new()
        b.text = pair[0]
        b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        b.pressed.connect(pair[1])
        nav.add_child(b)
    root.add_child(HSeparator.new())
    content = VBoxContainer.new()
    content.size_flags_vertical = Control.SIZE_EXPAND_FILL
    root.add_child(content)

func _refresh_status() -> void:
    status.text = "Denarii: %d     Energía: %d     Influencia: %d" % [denarii, energy, influence]

func _clear_content() -> void:
    for child in content.get_children():
        child.queue_free()
    _refresh_status()

func _heading(value: String) -> void:
    var label := Label.new()
    label.text = value
    label.add_theme_font_size_override("font_size", 24)
    label.add_theme_color_override("font_color", Color("#d6b77a"))
    content.add_child(label)

func _show_ludus() -> void:
    _clear_content()
    _heading("LUDUS — Centro de gestión")
    var info := Label.new()
    info.text = "Prototipo inicial. Las pantallas originales requieren capturas verificadas."
    info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    content.add_child(info)
    var train := Button.new()
    train.text = "Entrenar gladiador (consume 1 energía)"
    train.pressed.connect(_train_first)
    content.add_child(train)
    var recruit := Button.new()
    recruit.text = "Reclutar gladiador de prueba (250 Denarii)"
    recruit.pressed.connect(_recruit)
    content.add_child(recruit)

func _show_gladiators() -> void:
    _clear_content()
    _heading("GLADIADORES")
    for g in gladiators:
        var label := Label.new()
        label.text = "%s | Nivel %d | Speed %d | Brawn %d | Vitality %d" % [g["name"], g["level"], g["speed"], g["brawn"], g["vitality"]]
        label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        content.add_child(label)

func _show_arena() -> void:
    _clear_content()
    _heading("ARENA — Pendiente de evidencia")
    var label := Label.new()
    label.text = "Las fuentes describen combates observados e interacción con el público, pero no confirman HUD, secuencias ni fórmulas. No se inventa una simulación."
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    content.add_child(label)

func _train_first() -> void:
    if energy <= 0 or gladiators.is_empty():
        return
    energy -= 1
    gladiators[0]["speed"] += 1
    gladiators[0]["level"] += 1
    _show_gladiators()

func _recruit() -> void:
    if denarii < 250:
        return
    denarii -= 250
    var n := gladiators.size() + 1
    gladiators.append({"id":"GLAD-%03d" % n, "name":"Gladiador de prueba %d" % n, "speed":5, "brawn":5, "vitality":5, "level":1})
    _show_gladiators()
