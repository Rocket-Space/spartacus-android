extends Control

# Reconstructed playable prototype based on historical screenshots of
# "Spartacus: Gods of the Arena - The Game". Numeric balance, arena unlock rules
# and combat formulas are provisional reconstruction values, not original data.
# Art in recursos/imagenes/reconstruidos/ is newly generated (RECONSTRUIDO).

const SAVE_PATH := "user://spartacus_save.cfg"
const C_BG := Color("#100d0b")
const C_PANEL := Color("#211914")
const C_PANEL_ALT := Color("#30231a")
const C_GOLD := Color("#d5ad69")
const C_TEXT := Color("#f0e3ce")
const C_MUTED := Color("#b2a18a")
const C_RED := Color("#8d3428")
const C_GREEN := Color("#637c43")
const C_ARENA_TITLE := Color("#efdcb4")
const C_BAR_SPEED := Color("#e6a93c")
const C_BAR_BRAWN := Color("#c2542f")
const C_BAR_HEALTH := Color("#7fb04a")

const RECONSTRUCTED_ART := "res://recursos/imagenes/reconstruidos/"
const ARENA_BG := "res://recursos/imagenes/reconstruidos/arena_pompeii_bg.jpg"
const ARENA_PLAYER_ART := "res://recursos/imagenes/reconstruidos/gladiator_spartan_warrior.png"
const ARENA_OPPONENT_ART := "res://recursos/imagenes/reconstruidos/gladiator_apollonarious.png"
const AVATAR_ART := "res://recursos/imagenes/reconstruidos/avatar_ludus.png"

const PORTRAITS := {
	"spartan": "res://recursos/imagenes/reconstruidos/gladiator_spartan_warrior.png",
	"gannicus": "res://recursos/imagenes/gladiator_gannicus.svg",
	"varro": "res://recursos/imagenes/gladiator_varro.svg",
	"caburus": "res://recursos/imagenes/gladiator_caburus.svg"
}
const RECRUIT_POOL := [
	{"id": "varro", "name": "Varro", "speed": 6, "brawn": 5, "vitality": 7, "level": 1},
	{"id": "caburus", "name": "Caburus", "speed": 4, "brawn": 8, "vitality": 9, "level": 1},
	{"id": "gannicus", "name": "Gannicus", "speed": 8, "brawn": 7, "vitality": 6, "level": 1}
]

# Arena order documented from 2011 player accounts. Purse bases are provisional.
const ARENAS := [
	{"id": "paestum", "name": "PAESTUM", "purse_base": 1500},
	{"id": "pompeii", "name": "POMPEII", "purse_base": 8400},
	{"id": "neapolis", "name": "NEAPOLIS", "purse_base": 14000},
	{"id": "capua", "name": "CAPUA", "purse_base": 21000},
	{"id": "rome", "name": "ROME", "purse_base": 30000}
]

# First opponent matches the reference screenshot ("POMPEII DIVISION 4").
# The rest of the roster is a provisional reconstruction pool.
const OPPONENTS := [
	{"name": "APOLLONARIOUS", "speed": 100, "brawn": 4, "health": 90, "level": 23},
	{"name": "CRIXUS", "speed": 84, "brawn": 7, "health": 96, "level": 25},
	{"name": "OENOMAUS", "speed": 72, "brawn": 6, "health": 100, "level": 21},
	{"name": "BARCA", "speed": 68, "brawn": 9, "health": 88, "level": 24},
	{"name": "DAGON", "speed": 91, "brawn": 5, "health": 92, "level": 26},
	{"name": "SEPTIMUS", "speed": 77, "brawn": 8, "health": 95, "level": 22}
]

const DIVISION_TARGET := 10
const DIVISIONS_PER_ARENA := 3
const ODDS_BASE := 45
const CHANGE_ARENA_COST := 10
const IMPROVE_ODDS_COST := 20
const IMPROVE_ODDS_STEP := 5
const IMPROVE_ODDS_MAX := 20
const INTERVENTIONS := [
	{"id": "heal", "label": "CURA A TU HÉROE", "cost": 40},
	{"id": "groin", "label": "GOLPE EN LA INGLE", "cost": 15},
	{"id": "sand", "label": "ARENA EN LOS OJOS", "cost": 15},
	{"id": "dual", "label": "DUAL WEAPON", "cost": 30},
	{"id": "poison", "label": "POISON OPPONENT", "cost": 60}
]


class CoinIcon extends Control:
	var tint := Color("#e7b84a")

	func _draw() -> void:
		var radius := minf(size.x, size.y) * 0.5
		var center := size * 0.5
		draw_circle(center, radius, Color("#6b4c18"))
		draw_circle(center, radius * 0.84, tint)
		draw_arc(center, radius * 0.55, 0.0, TAU, 20, Color("#8a6524"), 2.0)


class StatBar extends Control:
	var value := 0.0
	var max_value := 100.0
	var fill := Color("#e6a93c")

	func _draw() -> void:
		var h := size.y
		var radius := int(h / 2.0)
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color("#2a1a12")
		bg.set_corner_radius_all(radius)
		draw_style_box(bg, Rect2(Vector2.ZERO, size))
		var frac := clampf(value / maxf(max_value, 0.001), 0.0, 1.0)
		if frac > 0.0:
			var fg := StyleBoxFlat.new()
			fg.bg_color = fill
			fg.set_corner_radius_all(radius)
			draw_style_box(fg, Rect2(Vector2.ZERO, Vector2(maxf(h, size.x * frac), h)))


class ShieldBadge extends Control:
	var number := 1

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var pts := PackedVector2Array([
			Vector2(w * 0.12, h * 0.12), Vector2(w * 0.5, h * 0.04),
			Vector2(w * 0.88, h * 0.12), Vector2(w * 0.88, h * 0.55),
			Vector2(w * 0.5, h * 0.96), Vector2(w * 0.12, h * 0.55)
		])
		draw_colored_polygon(pts, Color("#e8dcbd"))
		pts.append(pts[0])
		draw_polyline(pts, Color("#3b2c1c"), 3.0)
		draw_circle(Vector2(w * 0.5, h * 0.47), w * 0.31, Color("#c9a35a"))
		var font := get_theme_default_font()
		var font_size := int(h * 0.32)
		var text := str(number)
		var text_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
		draw_string(font, Vector2((w - text_size.x) / 2.0, h * 0.47 + text_size.y * 0.32), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color("#1d140d"))


class CoinStack extends Control:
	func _draw() -> void:
		var gold := Color("#e7b84a")
		var dark := Color("#8a6524")
		var stacks := [[0.22, 5], [0.5, 8], [0.78, 4]]
		for stack in stacks:
			var cx: float = size.x * float(stack[0])
			var count := int(stack[1])
			for i in range(count):
				var cy := size.y * 0.82 - i * (size.y * 0.078)
				draw_circle(Vector2(cx, cy), size.x * 0.135, dark)
				draw_circle(Vector2(cx, cy - size.y * 0.022), size.x * 0.125, gold)


class StarRating extends Control:
	var filled := 3
	var total := 5

	func _draw() -> void:
		var radius := size.y * 0.42
		for i in range(total):
			var center := Vector2(radius + 2.0 + i * (size.y + 2.0), size.y * 0.5)
			_draw_star(center, radius, i < filled)

	func _draw_star(center: Vector2, radius: float, on: bool) -> void:
		var pts := PackedVector2Array()
		for k in range(10):
			var r := radius if k % 2 == 0 else radius * 0.45
			var angle := -PI / 2.0 + k * PI / 5.0
			pts.append(center + Vector2(cos(angle), sin(angle)) * r)
		draw_colored_polygon(pts, Color("#e7b84a") if on else Color("#4a3826"))


var denarii := 99087
var influence := 900
var energy := 5
var max_energy := 5
var last_energy_regen_at := 0
var energy_timer: Timer
var house_name := "THE HOUSE OF DIANE"
var ludus_rating := 3
var level := 10
var division := 4
var arena_index := 1
var division_wins := 8
var opponent_index := 0
var roster: Array = []
var selected_index := 0
var active_tab := "ludus"
var body: Control
var page: VBoxContainer
var resource_labels := {}
var status_label: Label
var equipment_catalog: Dictionary = {}
var equipment_owned: Dictionary = {}
var equipped_weapon_id := ""
var equipped_shield_id := ""
var equipped_armor_id := ""
var selected_weapon: Dictionary = {}
var preview_model: Node3D
var odds_boost := 0
var arena_effects: Dictionary = {}

func _process(delta: float) -> void:
	if preview_model != null and is_instance_valid(preview_model) and active_tab == "arsenal":
		preview_model.rotate_y(delta * 0.45)

func _ready() -> void:
	_load_game()
	_load_equipment_catalog()
	_build_shell()
	energy_timer = Timer.new()
	energy_timer.wait_time = 30.0
	energy_timer.timeout.connect(_on_energy_tick)
	add_child(energy_timer)
	energy_timer.start()
	_show_tab("ludus")

func _load_game() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		denarii = int(config.get_value("game", "denarii", denarii))
		influence = int(config.get_value("game", "influence", influence))
		energy = int(config.get_value("game", "energy", energy))
		max_energy = int(config.get_value("game", "max_energy", max_energy))
		last_energy_regen_at = int(config.get_value("game", "last_energy_regen_at", Time.get_unix_time_from_system()))
		house_name = str(config.get_value("game", "house_name", house_name))
		ludus_rating = int(config.get_value("game", "ludus_rating", ludus_rating))
		level = int(config.get_value("game", "level", level))
		division = int(config.get_value("game", "division", division))
		arena_index = int(config.get_value("game", "arena_index", arena_index))
		division_wins = int(config.get_value("game", "division_wins", division_wins))
		opponent_index = int(config.get_value("game", "opponent_index", opponent_index))
		roster = config.get_value("game", "roster", [])
		selected_index = int(config.get_value("game", "selected_index", 0))
		equipment_owned = config.get_value("game", "equipment_owned", {})
		equipped_weapon_id = str(config.get_value("game", "equipped_weapon_id", ""))
		equipped_shield_id = str(config.get_value("game", "equipped_shield_id", ""))
		equipped_armor_id = str(config.get_value("game", "equipped_armor_id", ""))
	if roster.is_empty():
		roster = [{
			"id": "spartan", "name": "Spartan Warrior",
			"speed": 36, "brawn": 4, "vitality": 10,
			"health": 100, "wins": 0, "losses": 0, "level": 23
		}]
		_save_game()
	selected_index = clampi(selected_index, 0, roster.size() - 1)
	arena_index = clampi(arena_index, 0, ARENAS.size() - 1)
	opponent_index = clampi(opponent_index, 0, OPPONENTS.size() - 1)
	energy = clampi(energy, 0, max_energy)
	_regenerate_energy()

func _save_game() -> void:
	var config := ConfigFile.new()
	config.set_value("game", "denarii", denarii)
	config.set_value("game", "influence", influence)
	config.set_value("game", "energy", energy)
	config.set_value("game", "max_energy", max_energy)
	config.set_value("game", "last_energy_regen_at", last_energy_regen_at)
	config.set_value("game", "house_name", house_name)
	config.set_value("game", "ludus_rating", ludus_rating)
	config.set_value("game", "level", level)
	config.set_value("game", "division", division)
	config.set_value("game", "arena_index", arena_index)
	config.set_value("game", "division_wins", division_wins)
	config.set_value("game", "opponent_index", opponent_index)
	config.set_value("game", "roster", roster)
	config.set_value("game", "selected_index", selected_index)
	config.set_value("game", "equipment_owned", equipment_owned)
	config.set_value("game", "equipped_weapon_id", equipped_weapon_id)
	config.set_value("game", "equipped_shield_id", equipped_shield_id)
	config.set_value("game", "equipped_armor_id", equipped_armor_id)
	var error := config.save(SAVE_PATH)
	if error != OK:
		push_error("Could not save game: " + str(error))

func _regenerate_energy() -> void:
	var now := int(Time.get_unix_time_from_system())
	if last_energy_regen_at <= 0:
		last_energy_regen_at = now
	if energy >= max_energy:
		last_energy_regen_at = now
		return
	var elapsed := maxi(0, now - last_energy_regen_at)
	var recovered := int(elapsed / 300)
	if recovered > 0:
		energy = mini(max_energy, energy + recovered)
		last_energy_regen_at += recovered * 300
		if energy >= max_energy:
			last_energy_regen_at = now

func _on_energy_tick() -> void:
	var previous := energy
	_regenerate_energy()
	if energy != previous:
		_save_game()
		_refresh_resources()
		if active_tab == "arena":
			_show_tab("arena")

func _build_shell() -> void:
	var bg := ColorRect.new()
	bg.color = C_BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var header := PanelContainer.new()
	var header_style := StyleBoxFlat.new()
	header_style.bg_color = Color(0.09, 0.045, 0.03, 0.96)
	header_style.border_color = Color("#7a5326")
	header_style.border_width_bottom = 2
	header.add_theme_stylebox_override("panel", header_style)
	header.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	header.offset_bottom = 78
	add_child(header)

	var hmargin := MarginContainer.new()
	hmargin.add_theme_constant_override("margin_left", 18)
	hmargin.add_theme_constant_override("margin_right", 18)
	hmargin.add_theme_constant_override("margin_top", 8)
	hmargin.add_theme_constant_override("margin_bottom", 8)
	header.add_child(hmargin)

	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 10)
	hmargin.add_child(hrow)

	var avatar := TextureRect.new()
	avatar.texture = load(AVATAR_ART)
	avatar.custom_minimum_size = Vector2(60, 60)
	avatar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	avatar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hrow.add_child(avatar)

	var idbox := VBoxContainer.new()
	idbox.add_theme_constant_override("separation", 0)
	idbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hrow.add_child(idbox)
	var house := Label.new()
	house.text = house_name
	house.add_theme_font_size_override("font_size", 21)
	house.add_theme_color_override("font_color", Color("#e8c47e"))
	idbox.add_child(house)
	var rating_row := HBoxContainer.new()
	rating_row.add_theme_constant_override("separation", 6)
	idbox.add_child(rating_row)
	var rating_caption := Label.new()
	rating_caption.text = "Ludus Rating"
	rating_caption.add_theme_font_size_override("font_size", 13)
	rating_caption.add_theme_color_override("font_color", C_MUTED)
	rating_row.add_child(rating_caption)
	var stars := StarRating.new()
	stars.filled = ludus_rating
	stars.custom_minimum_size = Vector2(110, 18)
	stars.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rating_row.add_child(stars)
	var level_label := Label.new()
	level_label.text = "Level %d" % level
	level_label.add_theme_font_size_override("font_size", 14)
	level_label.add_theme_color_override("font_color", C_TEXT)
	rating_row.add_child(level_label)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hrow.add_child(spacer)

	hrow.add_child(_resource_pill("coin", "denarii", "denarii"))
	hrow.add_child(_resource_pill("influence", "influence", "influence"))
	hrow.add_child(_resource_pill("energy", "energy", ""))
	hrow.add_child(_resource_pill("glad", "gladiators", ""))

	body = Control.new()
	body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	body.offset_top = 78
	add_child(body)

	status_label = Label.new()
	status_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	status_label.offset_top = -34
	status_label.offset_bottom = -6
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_label.add_theme_color_override("font_color", C_GOLD)
	status_label.add_theme_color_override("font_outline_color", Color("#120806"))
	status_label.add_theme_constant_override("outline_size", 6)
	status_label.add_theme_font_size_override("font_size", 13)
	add_child(status_label)
	_refresh_resources()

func _resource_pill(icon_kind: String, value_key: String, plus_kind: String) -> PanelContainer:
	var pill := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#2b1710")
	style.border_color = Color("#6e4a22")
	style.set_border_width_all(1)
	style.set_corner_radius_all(16)
	style.content_margin_left = 8
	style.content_margin_right = 6
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	pill.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	pill.add_child(row)
	var coin := CoinIcon.new()
	coin.custom_minimum_size = Vector2(22, 22)
	coin.tint = {"coin": Color("#e7b84a"), "influence": Color("#e8dcc0"), "energy": Color("#6fc3e0"), "glad": Color("#b06a3e")}.get(icon_kind, Color("#e7b84a"))
	row.add_child(coin)
	var value := Label.new()
	value.add_theme_font_size_override("font_size", 16)
	value.add_theme_color_override("font_color", C_TEXT)
	row.add_child(value)
	resource_labels[value_key] = value
	if plus_kind != "":
		var plus := Button.new()
		plus.text = "+"
		plus.custom_minimum_size = Vector2(26, 26)
		plus.focus_mode = Control.FOCUS_NONE
		var pstyle := StyleBoxFlat.new()
		pstyle.bg_color = Color("#4f8f2f")
		pstyle.border_color = Color("#8cc85f")
		pstyle.set_border_width_all(1)
		pstyle.set_corner_radius_all(6)
		plus.add_theme_stylebox_override("normal", pstyle)
		plus.add_theme_stylebox_override("hover", pstyle)
		plus.add_theme_stylebox_override("pressed", pstyle)
		plus.add_theme_color_override("font_color", Color("#f3ffe6"))
		plus.pressed.connect(_on_buy_pressed.bind(plus_kind))
		row.add_child(plus)
	return pill

func _on_buy_pressed(_kind: String) -> void:
	_set_status("Las compras con créditos de Facebook no están disponibles en esta reconstrucción offline.")

func _show_tab(tab_id: String) -> void:
	active_tab = tab_id
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()
	page = null
	preview_model = null
	if active_tab == "arena":
		_build_arena()
	else:
		_build_tabbed(tab_id)
	_refresh_resources()

func _build_tabbed(tab_id: String) -> void:
	var holder := VBoxContainer.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.add_theme_constant_override("separation", 6)
	body.add_child(holder)
	var tabs_wrap := MarginContainer.new()
	tabs_wrap.add_theme_constant_override("margin_left", 14)
	tabs_wrap.add_theme_constant_override("margin_right", 14)
	tabs_wrap.add_theme_constant_override("margin_top", 10)
	holder.add_child(tabs_wrap)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	tabs_wrap.add_child(tabs)
	for item in [{"id": "ludus", "text": "LUDUS"}, {"id": "roster", "text": "GLADIADORES"}, {"id": "arsenal", "text": "ARSENAL"}, {"id": "arena", "text": "ARENA"}]:
		var tab := Button.new()
		tab.text = item.text
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.custom_minimum_size.y = 40
		if item.id == tab_id:
			tab.add_theme_color_override("font_color", C_GOLD)
		tab.pressed.connect(_show_tab.bind(item.id))
		tabs.add_child(tab)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	holder.add_child(scroll)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 40)
	scroll.add_child(margin)
	page = VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 12)
	margin.add_child(page)
	match tab_id:
		"ludus":
			_build_ludus()
		"roster":
			_build_roster()
		"arsenal":
			_build_arsenal()

func _build_ludus() -> void:
	var fighter: Dictionary = roster[selected_index]
	var portrait_panel := _panel()
	var portrait := TextureRect.new()
	portrait.custom_minimum_size = Vector2(0, 340)
	portrait.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var path := str(PORTRAITS.get(str(fighter.get("id", "spartan")), PORTRAITS["spartan"]))
	portrait.texture = load(path)
	portrait_panel.add_child(portrait)
	page.add_child(portrait_panel)

	var name_label := _heading(str(fighter.get("name", "GLADIATOR")).to_upper())
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page.add_child(name_label)

	var health := int(fighter.get("health", 100))
	var health_label := Label.new()
	health_label.text = "SALUD  %d / 100     VICTORIAS  %d" % [health, int(fighter.get("wins", 0))]
	health_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	health_label.add_theme_color_override("font_color", C_TEXT)
	page.add_child(health_label)

	var stats_panel := _panel()
	var stats := VBoxContainer.new()
	stats.add_theme_constant_override("separation", 8)
	for stat in ["speed", "brawn", "vitality"]:
		var row := HBoxContainer.new()
		var label := Label.new()
		label.text = {"speed": "VELOCIDAD", "brawn": "FUERZA", "vitality": "VITALIDAD"}[stat]
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.add_theme_color_override("font_color", C_MUTED)
		row.add_child(label)
		var value := Label.new()
		value.text = str(fighter.get(stat, 1))
		value.add_theme_color_override("font_color", C_GOLD)
		row.add_child(value)
		stats.add_child(row)
	stats_panel.add_child(stats)
	page.add_child(stats_panel)

	page.add_child(_heading("ENTRENAMIENTO"))
	var training := GridContainer.new()
	training.columns = 3
	training.add_theme_constant_override("h_separation", 6)
	page.add_child(training)
	for stat in ["speed", "brawn", "vitality"]:
		var button := Button.new()
		button.text = {"speed": "VELOCIDAD\n+1 · 5 D", "brawn": "FUERZA\n+1 · 5 D", "vitality": "VITALIDAD\n+1 · 5 D"}[stat]
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 58
		button.pressed.connect(_train.bind(stat))
		training.add_child(button)

	var arena_button := Button.new()
	arena_button.text = "ARENAS"
	arena_button.custom_minimum_size = Vector2(0, 62)
	arena_button.focus_mode = Control.FOCUS_NONE
	_style_action_button(arena_button, Color("#e3b244"), Color("#7a4d14"), Color("#2a1608"), 24)
	arena_button.pressed.connect(_show_tab.bind("arena"))
	page.add_child(arena_button)

	var arena_hint := Label.new()
	arena_hint.text = "LUCHA TU CAMINO HACIA ROMA"
	arena_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	arena_hint.add_theme_font_size_override("font_size", 13)
	arena_hint.add_theme_color_override("font_color", C_MUTED)
	page.add_child(arena_hint)

func _build_roster() -> void:
	page.add_child(_heading("TU ESCUELA DE GLADIADORES"))
	var hint := Label.new()
	hint.text = "Selecciona un luchador para ver sus atributos y entrenarlo."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_color_override("font_color", C_MUTED)
	page.add_child(hint)
	for i in range(roster.size()):
		var fighter: Dictionary = roster[i]
		var card := _panel()
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		card.add_child(row)
		var portrait := TextureRect.new()
		portrait.custom_minimum_size = Vector2(86, 116)
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		portrait.texture = load(str(PORTRAITS.get(str(fighter.get("id", "spartan")), PORTRAITS["spartan"])))
		row.add_child(portrait)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 2)
		row.add_child(info)
		var name_label := _heading(str(fighter.get("name", "GLADIATOR")))
		info.add_child(name_label)
		var details := Label.new()
		details.text = "VEL %d  ·  FUE %d  ·  VIT %d\nSalud %d/100\nVictorias %d" % [
			int(fighter.get("speed", 1)), int(fighter.get("brawn", 1)),
			int(fighter.get("vitality", 1)), int(fighter.get("health", 100)),
			int(fighter.get("wins", 0))]
		details.add_theme_color_override("font_color", C_TEXT)
		info.add_child(details)
		var select := Button.new()
		select.text = "EN USO" if i == selected_index else "SELECCIONAR"
		select.disabled = i == selected_index
		select.pressed.connect(_select_gladiator.bind(i))
		info.add_child(select)
		page.add_child(card)

	page.add_child(_heading("RECLUTAMIENTO"))
	var recruit_hint := Label.new()
	recruit_hint.text = "Coste provisional: 30 denarios. Máximo de plantilla: 9."
	recruit_hint.add_theme_color_override("font_color", C_MUTED)
	page.add_child(recruit_hint)
	var recruit := Button.new()
	recruit.text = "RECLUTAR GLADIADOR · 30 D"
	recruit.custom_minimum_size.y = 50
	recruit.disabled = roster.size() >= 9 or denarii < 30
	recruit.pressed.connect(_recruit)
	page.add_child(recruit)
	if roster.size() > 1:
		var sell := Button.new()
		sell.text = "VENDER GLADIADOR SELECCIONADO · +10 D"
		sell.pressed.connect(_sell_selected)
		page.add_child(sell)

# ---------------------------------------------------------------------------
# Arena pre-fight screen, reconstructed from the "POMPEII DIVISION 4" capture.
# ---------------------------------------------------------------------------

func _current_purse() -> int:
	var arena_info: Dictionary = ARENAS[arena_index]
	return int(arena_info.purse_base) + (division - 1) * 500

func _build_arena() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	body.add_child(root)

	var bg := TextureRect.new()
	bg.texture = load(ARENA_BG)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)

	var shade := ColorRect.new()
	shade.color = Color(0.04, 0.015, 0.01, 0.42)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(shade)

	var watermark := Label.new()
	watermark.text = "FIGHT"
	watermark.add_theme_font_size_override("font_size", 210)
	watermark.add_theme_color_override("font_color", Color(0.5, 0.08, 0.05, 0.34))
	watermark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	watermark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	watermark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	watermark.offset_top = -50
	root.add_child(watermark)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 26)
	margin.add_theme_constant_override("margin_right", 26)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 40)
	root.add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 4)
	margin.add_child(layout)

	var arena_info: Dictionary = ARENAS[arena_index]
	var title := Label.new()
	title.text = "%s  DIVISION %d" % [str(arena_info.name), division]
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", C_ARENA_TITLE)
	title.add_theme_color_override("font_outline_color", Color("#260a08"))
	title.add_theme_constant_override("outline_size", 12)
	layout.add_child(title)

	var remaining := maxi(0, DIVISION_TARGET - division_wins)
	var subtitle := Label.new()
	subtitle.text = "%d of %d Wins Achieved. Win %d more to advance." % [division_wins, DIVISION_TARGET, remaining]
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 16)
	subtitle.add_theme_color_override("font_color", Color("#e2cfae"))
	subtitle.add_theme_color_override("font_outline_color", Color("#1c0806"))
	subtitle.add_theme_constant_override("outline_size", 6)
	layout.add_child(subtitle)

	var fighter: Dictionary = roster[selected_index]
	var opponent := _effective_opponent()

	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 12)
	layout.add_child(row)

	row.add_child(_arrow_button("<", _cycle_player.bind(-1), HORIZONTAL_ALIGNMENT_LEFT))
	row.add_child(_build_fighter_column(
		ARENA_PLAYER_ART, str(fighter.get("name", "Gladiator")).to_upper(),
		{"speed": int(fighter.get("speed", 1)), "brawn": int(fighter.get("brawn", 1)), "health": int(fighter.get("health", 100))},
		int(fighter.get("level", 1))))
	row.add_child(_build_center_column())
	row.add_child(_build_fighter_column(
		ARENA_OPPONENT_ART, str(opponent.name),
		{"speed": int(opponent.speed), "brawn": int(opponent.brawn), "health": int(opponent.health)},
		int(opponent.level)))
	row.add_child(_arrow_button(">", _cycle_player.bind(1), HORIZONTAL_ALIGNMENT_RIGHT))

	var buttons := VBoxContainer.new()
	buttons.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	buttons.add_theme_constant_override("separation", 6)
	layout.add_child(buttons)

	var fight_button := Button.new()
	fight_button.text = "FIGHT"
	fight_button.custom_minimum_size = Vector2(460, 46)
	fight_button.focus_mode = Control.FOCUS_NONE
	_style_action_button(fight_button, Color("#e3b244"), Color("#7a4d14"), Color("#2a1608"), 22)
	fight_button.disabled = energy < 1
	fight_button.pressed.connect(_fight)
	buttons.add_child(fight_button)

	var odds_buttons := HBoxContainer.new()
	odds_buttons.add_theme_constant_override("separation", 8)
	buttons.add_child(odds_buttons)

	var change_button := Button.new()
	change_button.text = "CAMBIAR ARENA · %d D" % CHANGE_ARENA_COST
	change_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	change_button.custom_minimum_size = Vector2(0, 40)
	change_button.focus_mode = Control.FOCUS_NONE
	_style_action_button(change_button, Color("#8a4526"), Color("#3c1c0e"), Color("#f4e8d2"), 13)
	change_button.disabled = denarii < CHANGE_ARENA_COST
	change_button.pressed.connect(_change_arena)
	odds_buttons.add_child(change_button)

	var improve_button := Button.new()
	improve_button.text = "MEJORA TU VENTAJA · %d D" % IMPROVE_ODDS_COST
	improve_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	improve_button.custom_minimum_size = Vector2(0, 40)
	improve_button.focus_mode = Control.FOCUS_NONE
	_style_action_button(improve_button, Color("#2f6f4f"), Color("#123524"), Color("#f2fff6"), 13)
	improve_button.disabled = denarii < IMPROVE_ODDS_COST or odds_boost >= IMPROVE_ODDS_MAX
	improve_button.pressed.connect(_improve_odds)
	odds_buttons.add_child(improve_button)

	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 8)
	buttons.add_child(nav)

	var back := Button.new()
	back.text = "LUDUS"
	back.custom_minimum_size = Vector2(110, 32)
	back.focus_mode = Control.FOCUS_NONE
	_style_action_button(back, Color("#d5ad69"), Color("#5a3c16"), Color("#241408"), 13)
	back.pressed.connect(_show_tab.bind("ludus"))
	nav.add_child(back)

	var find_button := Button.new()
	find_button.text = "FIND THE FIGHT"
	find_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	find_button.custom_minimum_size = Vector2(0, 32)
	find_button.focus_mode = Control.FOCUS_NONE
	_style_action_button(find_button, Color("#2aa3c4"), Color("#135a70"), Color("#f2fbff"), 13)
	find_button.pressed.connect(_find_fight)
	nav.add_child(find_button)

	layout.add_child(_build_intervention_bar())

func _arrow_button(text: String, callback: Callable, _align: int) -> Button:
	var button := Button.new()
	button.text = text
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.custom_minimum_size = Vector2(46, 90)
	button.focus_mode = Control.FOCUS_NONE
	for state in ["normal", "hover", "pressed", "focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0, 0, 0, 0.0)
		button.add_theme_stylebox_override(state, style)
	button.add_theme_color_override("font_color", Color("#39b9d8"))
	button.add_theme_color_override("font_hover_color", Color("#8fe6ff"))
	button.add_theme_color_override("font_pressed_color", Color("#1f7d95"))
	button.add_theme_font_size_override("font_size", 44)
	button.pressed.connect(callback)
	return button

func _style_action_button(button: Button, bg: Color, border: Color, font_color: Color, font_size: int) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = bg
	normal.border_color = border
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(10)
	normal.content_margin_left = 12
	normal.content_margin_right = 12
	var hover := normal.duplicate()
	hover.bg_color = bg.lightened(0.12)
	var pressed := normal.duplicate()
	pressed.bg_color = bg.darkened(0.15)
	var disabled := normal.duplicate()
	disabled.bg_color = Color("#5a5044")
	disabled.border_color = Color("#3a3229")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_stylebox_override("focus", normal)
	button.add_theme_color_override("font_color", font_color)
	button.add_theme_color_override("font_hover_color", font_color)
	button.add_theme_color_override("font_pressed_color", font_color)
	button.add_theme_color_override("font_disabled_color", Color("#b8ac98"))
	button.add_theme_font_size_override("font_size", font_size)

func _build_fighter_column(art_path: String, display_name: String, stats: Dictionary, fighter_level: int) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 2)

	var portrait := TextureRect.new()
	portrait.texture = load(art_path)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.size_flags_vertical = Control.SIZE_EXPAND_FILL
	portrait.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	portrait.custom_minimum_size = Vector2(0, 150)
	col.add_child(portrait)

	var name_label := Label.new()
	name_label.text = display_name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 24)
	name_label.add_theme_color_override("font_color", Color("#f4e8d2"))
	name_label.add_theme_color_override("font_outline_color", Color("#1c0806"))
	name_label.add_theme_constant_override("outline_size", 8)
	col.add_child(name_label)

	var stats_row := HBoxContainer.new()
	stats_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stats_row.add_theme_constant_override("separation", 10)
	col.add_child(stats_row)

	var badge := ShieldBadge.new()
	badge.number = fighter_level
	badge.custom_minimum_size = Vector2(54, 64)
	stats_row.add_child(badge)

	var bars := VBoxContainer.new()
	bars.add_theme_constant_override("separation", 3)
	bars.custom_minimum_size = Vector2(200, 0)
	bars.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	stats_row.add_child(bars)
	bars.add_child(_stat_bar_row("SPEED", float(stats.speed), 100.0, C_BAR_SPEED))
	bars.add_child(_stat_bar_row("BRAWN", float(stats.brawn), 100.0, C_BAR_BRAWN))
	bars.add_child(_stat_bar_row("HEALTH", float(stats.health), 100.0, C_BAR_HEALTH))
	return col

func _stat_bar_row(label_text: String, value: float, max_value: float, color: Color) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var name_label := Label.new()
	name_label.text = label_text
	name_label.custom_minimum_size = Vector2(56, 0)
	name_label.add_theme_font_size_override("font_size", 11)
	name_label.add_theme_color_override("font_color", Color("#d8c7a8"))
	row.add_child(name_label)
	var bar := StatBar.new()
	bar.value = value
	bar.max_value = max_value
	bar.fill = color
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.custom_minimum_size = Vector2(0, 11)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(bar)
	var val_label := Label.new()
	val_label.text = str(int(value))
	val_label.custom_minimum_size = Vector2(30, 0)
	val_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	val_label.add_theme_font_size_override("font_size", 12)
	val_label.add_theme_color_override("font_color", C_TEXT)
	row.add_child(val_label)
	return row

func _build_center_column() -> VBoxContainer:
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(300, 0)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 2)
	col.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	var odds := Label.new()
	odds.text = "%d%%" % _victory_odds()
	odds.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	odds.add_theme_font_size_override("font_size", 40)
	odds.add_theme_color_override("font_color", Color("#f1d18a"))
	odds.add_theme_color_override("font_outline_color", Color("#2a0c06"))
	odds.add_theme_constant_override("outline_size", 10)
	col.add_child(odds)

	var caption := Label.new()
	caption.text = "PROBABILIDAD DE LA VICTORIA"
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size", 11)
	caption.add_theme_color_override("font_color", Color("#dcc9a8"))
	col.add_child(caption)

	var summary := Label.new()
	summary.text = "RESUMEN DE LOS PUNTOS DE VENTAJA"
	summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	summary.add_theme_font_size_override("font_size", 12)
	summary.add_theme_color_override("font_color", C_GOLD)
	col.add_child(summary)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	col.add_child(grid)
	for entry in _odds_breakdown():
		var name_label := Label.new()
		name_label.text = str(entry.label)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.add_theme_font_size_override("font_size", 12)
		name_label.add_theme_color_override("font_color", C_MUTED)
		grid.add_child(name_label)
		var amount := int(entry.value)
		var value_label := Label.new()
		value_label.text = ("+%d%%" % amount) if amount >= 0 else ("%d%%" % amount)
		value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value_label.add_theme_font_size_override("font_size", 12)
		var tint := Color("#9dc46a") if amount >= 0 else Color("#e07a5f")
		value_label.add_theme_color_override("font_color", tint)
		grid.add_child(value_label)

	var formula_note := Label.new()
	formula_note.text = "Fórmula reconstruida"
	if odds_boost > 0:
		formula_note.text += " · ventaja comprada +%d%%" % odds_boost
	formula_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	formula_note.add_theme_font_size_override("font_size", 10)
	formula_note.add_theme_color_override("font_color", Color("#8d7b64"))
	col.add_child(formula_note)

	var coins := CoinStack.new()
	coins.custom_minimum_size = Vector2(90, 48)
	coins.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(coins)

	var purse_label := Label.new()
	purse_label.text = str(_current_purse())
	purse_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	purse_label.add_theme_font_size_override("font_size", 28)
	purse_label.add_theme_color_override("font_color", Color("#f1d18a"))
	purse_label.add_theme_color_override("font_outline_color", Color("#2a0c06"))
	purse_label.add_theme_constant_override("outline_size", 8)
	col.add_child(purse_label)

	var purse_caption := Label.new()
	purse_caption.text = "MATCHUP PURSE"
	purse_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	purse_caption.add_theme_font_size_override("font_size", 12)
	purse_caption.add_theme_color_override("font_color", Color("#dcc9a8"))
	purse_caption.add_theme_color_override("font_outline_color", Color("#1c0806"))
	purse_caption.add_theme_constant_override("outline_size", 5)
	col.add_child(purse_caption)
	return col

func _cycle_player(direction: int) -> void:
	if roster.size() <= 1:
		_set_status("Solo tienes un gladiador en tu Ludus.")
		return
	selected_index = wrapi(selected_index + direction, 0, roster.size())
	_reset_arena_effects()
	_save_game()
	_show_tab("arena")
	_set_status("Gladiador seleccionado: %s." % str(roster[selected_index].get("name", "Gladiador")))

func _find_fight() -> void:
	opponent_index = wrapi(opponent_index + 1, 0, OPPONENTS.size())
	_reset_arena_effects()
	_save_game()
	_show_tab("arena")
	_set_status("Nuevo rival: %s." % str(OPPONENTS[opponent_index].name))

func _reset_arena_effects() -> void:
	arena_effects = {}
	odds_boost = 0

func _weight_score(weight: String) -> int:
	return {"Very Light": 0, "Light": 1, "Heavy": 2, "Very Heavy": 3}.get(weight, 0)

func _find_equipped_item(item_id: String) -> Dictionary:
	if item_id.is_empty():
		return {}
	for category in ["weapons", "shields", "armor"]:
		var item := _get_equipment_item(str(category), item_id)
		if not item.is_empty():
			return item
	return {}

func _gear_totals() -> Dictionary:
	var attack := 0
	var defense := 0
	var weight := 0
	for item_id in [equipped_weapon_id, equipped_shield_id, equipped_armor_id]:
		var item := _find_equipped_item(str(item_id))
		attack += int(item.get("attack", 0))
		defense += int(item.get("defense", 0))
		weight += _weight_score(str(item.get("weight", "")))
	return {"attack": attack, "defense": defense, "weight": weight}

func _effective_opponent() -> Dictionary:
	var source: Dictionary = OPPONENTS[opponent_index]
	var opponent := {
		"name": str(source.get("name", "RIVAL")),
		"speed": int(source.get("speed", 50)),
		"brawn": int(source.get("brawn", 5)),
		"health": int(source.get("health", 90)),
		"level": int(source.get("level", 1))
	}
	if bool(arena_effects.get("groin", false)):
		opponent["brawn"] = maxi(0, int(opponent.get("brawn", 0)) - 2)
	if bool(arena_effects.get("sand", false)):
		opponent["speed"] = maxi(0, int(opponent.get("speed", 0)) - 20)
	if bool(arena_effects.get("poison", false)):
		opponent["health"] = maxi(10, int(opponent.get("health", 0)) - 30)
	return opponent

func _odds_breakdown() -> Array:
	var fighter: Dictionary = roster[selected_index]
	var opponent := _effective_opponent()
	var gear := _gear_totals()
	var attack_bonus := int(gear.attack)
	if bool(arena_effects.get("dual", false)):
		attack_bonus += 6
	var own_speed := float(fighter.get("speed", 1))
	var own_brawn := float(fighter.get("brawn", 1))
	var own_vitality := float(fighter.get("vitality", 1))
	var rival_speed := float(opponent.speed)
	var rival_brawn := float(opponent.brawn)
	var rival_health := float(opponent.health)
	return [
		{"label": "Velocidad", "value": clampi(roundi((own_speed - rival_speed) * 0.1), -8, 8)},
		{"label": "Fuerza", "value": clampi(roundi(own_brawn - rival_brawn), -8, 8)},
		{"label": "Vitalidad", "value": clampi(roundi(own_vitality - rival_health / 10.0), -8, 8)},
		{"label": "Ataque", "value": clampi(roundi(float(attack_bonus) * 0.5), -8, 8)},
		{"label": "Defensa", "value": clampi(roundi(float(gear.defense) * 0.5), -8, 8)},
		{"label": "Movilidad", "value": clampi(3 - ceili(float(gear.weight) * 0.5), -4, 4)},
		{"label": "Bono por victorias", "value": mini(8, roundi(float(fighter.get("wins", 0)) * 0.08))}
	]

func _victory_odds() -> int:
	var total := ODDS_BASE + odds_boost
	for entry in _odds_breakdown():
		total += int(entry.value)
	return clampi(total, 5, 95)

func _change_arena() -> void:
	if denarii < CHANGE_ARENA_COST:
		_set_status("Necesitas %d denarios para cambiar de arena." % CHANGE_ARENA_COST)
		return
	denarii -= CHANGE_ARENA_COST
	opponent_index = wrapi(opponent_index + 1, 0, OPPONENTS.size())
	_reset_arena_effects()
	_save_game()
	_show_tab("arena")
	var rival_name := str(OPPONENTS[opponent_index].name)
	_set_status("Nuevo rival en la arena: %s. Coste: %d denarios." % [rival_name, CHANGE_ARENA_COST])

func _improve_odds() -> void:
	if odds_boost >= IMPROVE_ODDS_MAX:
		_set_status("Ya alcanzaste la ventaja máxima comprada (%d%%)." % IMPROVE_ODDS_MAX)
		return
	if denarii < IMPROVE_ODDS_COST:
		_set_status("Necesitas %d denarios para mejorar tu ventaja." % IMPROVE_ODDS_COST)
		return
	denarii -= IMPROVE_ODDS_COST
	odds_boost += IMPROVE_ODDS_STEP
	_save_game()
	_show_tab("arena")
	var summary := "Ventaja mejorada: +%d%% (probabilidad %d%%)." % [odds_boost, _victory_odds()]
	_set_status("%s Coste: %d denarios." % [summary, IMPROVE_ODDS_COST])

func _build_intervention_bar() -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.04, 0.03, 0.92)
	style.border_color = Color("#5a3c16")
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	panel.add_theme_stylebox_override("panel", style)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 3)
	panel.add_child(col)
	var caption := Label.new()
	caption.text = "ACCIONES DE INTERVENCIÓN · INFLUENCIA"
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size", 10)
	caption.add_theme_color_override("font_color", C_GOLD)
	col.add_child(caption)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	col.add_child(row)
	for entry in INTERVENTIONS:
		var id := str(entry.id)
		var cost := int(entry.cost)
		var used := bool(arena_effects.get(id, false))
		var button := Button.new()
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size = Vector2(0, 38)
		button.focus_mode = Control.FOCUS_NONE
		button.text = "%s\n%d" % [str(entry.label), cost]
		if used:
			button.text = "%s\nUSADO" % str(entry.label)
		_style_action_button(button, Color("#5d2a1e"), Color("#2e130c"), Color("#f4e8d2"), 10)
		button.disabled = used or influence < cost
		button.pressed.connect(_use_intervention.bind(entry))
		row.add_child(button)
	return panel

func _use_intervention(entry: Dictionary) -> void:
	var id := str(entry.id)
	var cost := int(entry.cost)
	if bool(arena_effects.get(id, false)):
		_set_status("Ya usaste %s en este enfrentamiento." % str(entry.label))
		return
	if id == "heal" and int(roster[selected_index].get("health", 100)) >= 100:
		_set_status("Tu héroe ya tiene la salud al máximo.")
		return
	if influence < cost:
		_set_status("No tienes influencia suficiente: %s cuesta %d." % [str(entry.label), cost])
		return
	influence -= cost
	arena_effects[id] = true
	var message := ""
	match id:
		"heal":
			var fighter: Dictionary = roster[selected_index]
			var before := int(fighter.get("health", 100))
			fighter["health"] = mini(100, before + 25)
			roster[selected_index] = fighter
			message = "Curación: salud %d → %d" % [before, int(fighter.health)]
		"groin":
			message = "Golpe en la ingle: fuerza del rival -2"
		"sand":
			message = "Arena en los ojos: velocidad del rival -20"
		"dual":
			message = "Doble arma: ataque +6 para este combate"
		"poison":
			message = "Veneno: salud del rival -30"
	_save_game()
	_refresh_resources()
	_show_tab("arena")
	_set_status("%s (-%d influencia)." % [message, cost])

func _fight() -> void:
	_regenerate_energy()
	if energy < 1:
		_set_status("No tienes energía suficiente.")
		return
	energy -= 1
	var fighter: Dictionary = roster[selected_index]
	var opponent := _effective_opponent()
	var weapon := _get_equipment_item("weapons", equipped_weapon_id)
	var shield := _get_equipment_item("shields", equipped_shield_id)
	var armor := _get_equipment_item("armor", equipped_armor_id)
	var attack_bonus := float(weapon.get("attack", 0)) + float(shield.get("attack", 0))
	if bool(arena_effects.get("dual", false)):
		attack_bonus += 6.0
	var defense_rating := int(shield.get("defense", 0)) + int(armor.get("defense", 0))
	var own_power := float(fighter.get("speed", 1)) * 0.35 + float(fighter.get("brawn", 1)) * 2.5 + float(fighter.get("health", 100)) * 0.08 + attack_bonus + float(defense_rating) * 0.5 + randf_range(-6.0, 6.0)
	var opponent_power := float(opponent.speed) * 0.35 + float(opponent.brawn) * 2.5 + float(opponent.health) * 0.08 + randf_range(-6.0, 6.0)
	var won := own_power >= opponent_power

	for equipped_id in [equipped_weapon_id, equipped_shield_id, equipped_armor_id]:
		if not str(equipped_id).is_empty() and equipment_owned.has(equipped_id):
			equipment_owned[equipped_id] = maxi(0, int(equipment_owned[equipped_id]) - 1)
	if int(equipment_owned.get(equipped_weapon_id, 0)) <= 0:
		equipped_weapon_id = ""
	if int(equipment_owned.get(equipped_shield_id, 0)) <= 0:
		equipped_shield_id = ""
	if int(equipment_owned.get(equipped_armor_id, 0)) <= 0:
		equipped_armor_id = ""

	var purse := _current_purse()
	var lines: Array = []
	var used_interventions: Array = []
	for entry in INTERVENTIONS:
		if bool(arena_effects.get(str(entry.id), false)):
			used_interventions.append(str(entry.label))
	var health := int(fighter.get("health", 100))
	var damage_taken := 0
	if won:
		fighter["wins"] = int(fighter.get("wins", 0)) + 1
		division_wins += 1
		denarii += purse
		influence += 50
		damage_taken = maxi(2, 14 - defense_rating)
		fighter["health"] = maxi(1, health - damage_taken)
		lines.append("%s dominates the sand of %s." % [str(fighter.get("name", "Gladiator")).to_upper(), str(ARENAS[arena_index].name).capitalize()])
		lines.append("Purse +%d denarii  ·  +50 influence  ·  Health -%d" % [purse, damage_taken])
		if defense_rating > 0:
			lines.append("Equipment defense absorbed part of the damage: %d." % defense_rating)
		if division_wins >= DIVISION_TARGET:
			division_wins = 0
			division += 1
			lines.append("Division complete! You advance to Division %d." % division)
			if division > DIVISIONS_PER_ARENA and arena_index < ARENAS.size() - 1:
				arena_index += 1
				division = 1
				lines.append("New arena unlocked: %s." % str(ARENAS[arena_index].name))
	else:
		fighter["losses"] = int(fighter.get("losses", 0)) + 1
		damage_taken = maxi(5, 22 - defense_rating)
		fighter["health"] = maxi(1, health - damage_taken)
		lines.append("%s falls to %s." % [str(fighter.get("name", "Gladiator")).to_upper(), str(opponent.name)])
		lines.append("Health -%d. Train, rest or equip better gear and try again." % damage_taken)
		lines.append("Reconstructed rule: no permanent death is applied in this prototype.")
	if not used_interventions.is_empty():
		var interventions_text := ", ".join(PackedStringArray(used_interventions))
		lines.append("Intervenciones en el combate: %s." % interventions_text)
	_reset_arena_effects()
	roster[selected_index] = fighter
	_save_game()
	_refresh_resources()
	_show_result("VICTORY" if won else "DEFEAT", lines, won)

func _show_result(title_text: String, lines: Array, won: bool) -> void:
	var overlay := Control.new()
	overlay.name = "FightResult"
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 10
	body.add_child(overlay)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#1c110d")
	style.border_color = Color("#c9973f") if won else Color("#8d3428")
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.content_margin_left = 30
	style.content_margin_right = 30
	style.content_margin_top = 22
	style.content_margin_bottom = 22
	panel.add_theme_stylebox_override("panel", style)
	panel.custom_minimum_size = Vector2(460, 0)
	center.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	panel.add_child(col)
	var heading := Label.new()
	heading.text = title_text
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 36)
	heading.add_theme_color_override("font_color", Color("#f1c96f") if won else Color("#e07a5f"))
	col.add_child(heading)
	for line in lines:
		var row_label := Label.new()
		row_label.text = str(line)
		row_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		row_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row_label.add_theme_font_size_override("font_size", 16)
		row_label.add_theme_color_override("font_color", C_TEXT)
		col.add_child(row_label)
	var cont := Button.new()
	cont.text = "CONTINUE"
	cont.custom_minimum_size = Vector2(200, 46)
	cont.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cont.pressed.connect(_close_result)
	col.add_child(cont)

func _close_result() -> void:
	_show_tab("arena")

# ---------------------------------------------------------------------------
# Arsenal (equipment catalogue) and supporting systems.
# ---------------------------------------------------------------------------

func _load_equipment_catalog() -> void:
	if not equipment_catalog.is_empty():
		return
	var file := FileAccess.open("res://game/data/equipment_catalog_2011_02.json", FileAccess.READ)
	if file == null:
		push_error("Historical equipment catalogue could not be opened.")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		equipment_catalog = parsed

func _build_arsenal() -> void:
	_load_equipment_catalog()
	page.add_child(_heading("ARSENAL · EQUIPAMIENTO"))
	var disclaimer := Label.new()
	disclaimer.text = "Catálogo documentado en una guía de febrero de 2011. Los modelos 3D y sus texturas son reconstrucciones Blender, no archivos originales recuperados."
	disclaimer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	disclaimer.add_theme_color_override("font_color", C_MUTED)
	page.add_child(disclaimer)

	var weapons: Array = equipment_catalog.get("categories", {}).get("weapons", [])
	if weapons.is_empty():
		page.add_child(_heading("CATÁLOGO NO DISPONIBLE"))
		return
	var current: Dictionary = weapons[0]
	for item in weapons:
		if str(item.get("id", "")) == equipped_weapon_id:
			current = item
			break
	selected_weapon = current

	var preview_panel := _panel()
	var viewport_container := SubViewportContainer.new()
	viewport_container.custom_minimum_size = Vector2(0, 260)
	viewport_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	viewport_container.stretch = true
	var viewport := SubViewport.new()
	viewport.size = Vector2i(512, 512)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport_container.add_child(viewport)
	preview_panel.add_child(viewport_container)
	page.add_child(preview_panel)

	var world := Node3D.new()
	viewport.add_child(world)
	var camera := Camera3D.new()
	world.add_child(camera)
	camera.position = Vector3(3.0, -5.5, 2.2)
	camera.look_at(Vector3(0, 0, 0.65), Vector3.UP)
	camera.current = true
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-35, -25, 0)
	light.light_energy = 2.0
	world.add_child(light)
	var fill := OmniLight3D.new()
	fill.position = Vector3(-2, -2, 1)
	fill.light_energy = 0.8
	world.add_child(fill)

	var model_path := "res://recursos/modelos/reconstruidos/weapon_%s_%s.glb" % [
		str(current.get("id", "weapon_wood_gladius")).trim_prefix("weapon_").get_slice("_", 0),
		str(current.get("id", "weapon_wood_gladius")).trim_prefix("weapon_").get_slice("_", 1)]
	if ResourceLoader.exists(model_path):
		var packed := load(model_path) as PackedScene
		if packed:
			preview_model = packed.instantiate() as Node3D
			if preview_model:
				world.add_child(preview_model)
	else:
		var fallback := Label.new()
		fallback.text = "MODELO 3D PENDIENTE DE GENERACIÓN EN CI"
		fallback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fallback.add_theme_color_override("font_color", C_GOLD)
		page.add_child(fallback)

	var item_name := _heading(str(current.get("name", "Arma")))
	item_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page.add_child(item_name)
	var item_details := Label.new()
	item_details.text = "ATAQUE %d  ·  PESO %s  ·  DURABILIDAD %d USOS" % [
		int(current.get("attack", 0)), str(current.get("weight", "—")),
		int(current.get("uses", 0))]
	item_details.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item_details.add_theme_color_override("font_color", C_TEXT)
	page.add_child(item_details)

	page.add_child(_heading("ARMAS DOCUMENTADAS · FEBRERO 2011"))
	for item in weapons:
		var item_id := str(item.get("id", ""))
		var cost: Dictionary = item.get("cost", {})
		var currency := str(cost.get("currency", "Denarii"))
		var amount := int(cost.get("amount", 0))
		var owned := equipment_owned.has(item_id)
		var equipped := equipped_weapon_id == item_id
		var uses_left := int(equipment_owned.get(item_id, 0))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var details := Label.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		details.text = "%s\nATQ %d · %s · %d usos%s" % [
			str(item.get("name", item_id)), int(item.get("attack", 0)),
			str(item.get("weight", "—")), int(item.get("uses", 0)),
			(" · RESTAN %d" % uses_left) if owned else ""]
		details.add_theme_color_override("font_color", C_TEXT)
		row.add_child(details)
		var action := Button.new()
		action.custom_minimum_size = Vector2(108, 48)
		if equipped:
			action.text = "EQUIPADA"
			action.disabled = true
		elif owned:
			action.text = "EQUIPAR"
			action.disabled = uses_left <= 0
		else:
			action.text = "COMPRAR\n%d %s" % [amount, "D" if currency == "Denarii" else "I"]
			action.disabled = (denarii < amount) if currency == "Denarii" else (influence < amount)
		action.pressed.connect(_purchase_or_equip_weapon.bind(item))
		row.add_child(action)
		page.add_child(row)

	_build_defense_equipment_section("shields", "ESCUDOS · DEFENSA")
	_build_defense_equipment_section("armor", "ARMADURAS · PROTECCIÓN")

func _build_defense_equipment_section(category: String, section_title: String) -> void:
	var items: Array = equipment_catalog.get("categories", {}).get(category, [])
	page.add_child(_heading(section_title))
	if items.is_empty():
		var empty := Label.new()
		empty.text = "Sin entradas verificadas en el catálogo."
		empty.add_theme_color_override("font_color", C_MUTED)
		page.add_child(empty)
		return
	for item in items:
		var item_id := str(item.get("id", ""))
		var is_shield := category == "shields"
		var equipped_id := equipped_shield_id if is_shield else equipped_armor_id
		var owned := equipment_owned.has(item_id)
		var uses_left := int(equipment_owned.get(item_id, 0))
		var cost: Dictionary = item.get("cost", {})
		var currency := str(cost.get("currency", "Denarii"))
		var amount := int(cost.get("amount", 0))
		var card := _panel()
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)
		if is_shield:
			var preview := TextureRect.new()
			preview.custom_minimum_size = Vector2(76, 88)
			preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			var preview_path := "res://recursos/imagenes/equipamiento/%s.png" % item_id
			if ResourceLoader.exists(preview_path):
				preview.texture = load(preview_path)
			row.add_child(preview)
		var info := Label.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.text = "%s\nDEF %d · ATQ %d · %s\n%d usos%s" % [
			str(item.get("name", item_id)), int(item.get("defense", 0)),
			int(item.get("attack", 0)), str(item.get("weight", "—")),
			int(item.get("uses", 0)), (" · RESTAN %d" % uses_left) if owned else ""]
		info.add_theme_color_override("font_color", C_TEXT)
		row.add_child(info)
		var action := Button.new()
		action.custom_minimum_size = Vector2(104, 48)
		if equipped_id == item_id:
			action.text = "EQUIPADO"
			action.disabled = true
		elif owned:
			action.text = "EQUIPAR"
			action.disabled = uses_left <= 0
		else:
			action.text = "COMPRAR\n%d %s" % [amount, "D" if currency == "Denarii" else "I"]
			action.disabled = (denarii < amount) if currency == "Denarii" else (influence < amount)
		action.pressed.connect(_purchase_or_equip_defense.bind(item, category))
		row.add_child(action)
		page.add_child(card)

func _purchase_or_equip_defense(item: Dictionary, category: String) -> void:
	var item_id := str(item.get("id", ""))
	if item_id.is_empty():
		return
	if not equipment_owned.has(item_id):
		var cost: Dictionary = item.get("cost", {})
		var amount := int(cost.get("amount", 0))
		if str(cost.get("currency", "Denarii")) == "Influence":
			if influence < amount:
				_set_status("No tienes influencia suficiente.")
				return
			influence -= amount
		else:
			if denarii < amount:
				_set_status("No tienes denarios suficientes.")
				return
			denarii -= amount
		equipment_owned[item_id] = int(item.get("uses", 1))
	if int(equipment_owned.get(item_id, 0)) <= 0:
		_set_status("Este equipo ya no tiene usos. Compra otra unidad.")
		return
	if category == "shields":
		equipped_shield_id = item_id
	else:
		equipped_armor_id = item_id
	_save_game()
	_set_status("%s equipado." % str(item.get("name", "Equipo")))
	_show_tab("arsenal")

func _get_equipment_item(category: String, item_id: String) -> Dictionary:
	if item_id.is_empty():
		return {}
	var categories: Dictionary = equipment_catalog.get("categories", {})
	for item in categories.get(category, []):
		if str(item.get("id", "")) == item_id:
			return item
	return {}

func _purchase_or_equip_weapon(item: Dictionary) -> void:
	var item_id := str(item.get("id", ""))
	if item_id.is_empty():
		return
	if not equipment_owned.has(item_id):
		var cost: Dictionary = item.get("cost", {})
		var amount := int(cost.get("amount", 0))
		if str(cost.get("currency", "Denarii")) == "Influence":
			if influence < amount:
				_set_status("No tienes influencia suficiente.")
				return
			influence -= amount
		else:
			if denarii < amount:
				_set_status("No tienes denarios suficientes.")
				return
			denarii -= amount
		equipment_owned[item_id] = int(item.get("uses", 1))
	if int(equipment_owned.get(item_id, 0)) <= 0:
		_set_status("Esta arma ya no tiene usos. Compra otra.")
		return
	equipped_weapon_id = item_id
	_save_game()
	_set_status("%s equipada." % str(item.get("name", "Arma")))
	_show_tab("arsenal")

func _train(stat: String) -> void:
	if denarii < 5:
		_set_status("No tienes suficientes denarios para entrenar.")
		return
	var fighter: Dictionary = roster[selected_index]
	fighter[stat] = int(fighter.get(stat, 1)) + 1
	roster[selected_index] = fighter
	denarii -= 5
	_save_game()
	_set_status("Entrenamiento completado: %s +1." % stat)
	_show_tab("ludus")

func _select_gladiator(index: int) -> void:
	selected_index = index
	_save_game()
	_show_tab("ludus")

func _recruit() -> void:
	if roster.size() >= 9 or denarii < 30:
		_set_status("No puedes reclutar ahora.")
		return
	var candidates: Array = RECRUIT_POOL.duplicate(true)
	var candidate: Dictionary = candidates[randi() % candidates.size()].duplicate(true)
	candidate["health"] = 100
	candidate["wins"] = 0
	candidate["losses"] = 0
	roster.append(candidate)
	denarii -= 30
	_save_game()
	_set_status("%s se ha unido a tu Ludus." % candidate.name)
	_show_tab("roster")

func _sell_selected() -> void:
	if roster.size() <= 1:
		_set_status("Debes conservar al menos un gladiador.")
		return
	var sold_name := str(roster[selected_index].get("name", "Gladiador"))
	roster.remove_at(selected_index)
	selected_index = clampi(selected_index, 0, roster.size() - 1)
	denarii += 10
	_save_game()
	_set_status("%s ha sido vendido. Has recibido 10 denarios." % sold_name)
	_show_tab("roster")

func _refresh_resources() -> void:
	if resource_labels.is_empty():
		return
	resource_labels["denarii"].text = str(denarii)
	resource_labels["influence"].text = str(influence)
	resource_labels["energy"].text = "%d/%d" % [energy, max_energy]
	resource_labels["gladiators"].text = "%d/9" % roster.size()

func _set_status(message: String) -> void:
	if status_label:
		status_label.text = message
	_refresh_resources()

func _heading(value: String) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", 17)
	label.add_theme_color_override("font_color", C_GOLD)
	return label

func _panel() -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = C_PANEL
	style.border_color = Color("#5a4430")
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", style)
	return panel
