extends Control

# Reconstructed playable prototype. Numeric costs and combat balance are provisional,
# not claims about the original Facebook game's hidden formulas.

const SAVE_PATH := "user://spartacus_save.cfg"
const C_BG := Color("#100d0b")
const C_PANEL := Color("#211914")
const C_PANEL_ALT := Color("#30231a")
const C_GOLD := Color("#d5ad69")
const C_TEXT := Color("#f0e3ce")
const C_MUTED := Color("#b2a18a")
const C_RED := Color("#8d3428")
const C_GREEN := Color("#637c43")

const PORTRAITS := {
	"gannicus": "res://recursos/imagenes/gladiator_gannicus.svg",
	"varro": "res://recursos/imagenes/gladiator_varro.svg",
	"caburus": "res://recursos/imagenes/gladiator_caburus.svg"
}
const RECRUIT_POOL := [
	{"id": "varro", "name": "Varro", "speed": 6, "brawn": 5, "vitality": 7},
	{"id": "caburus", "name": "Caburus", "speed": 4, "brawn": 8, "vitality": 9},
	{"id": "gannicus", "name": "Gannicus", "speed": 8, "brawn": 7, "vitality": 6}
]

var denarii := 100
var influence := 10
var energy := 5
var max_energy := 5
var last_energy_regen_at := 0
var energy_timer: Timer
var roster: Array = []
var selected_index := 0
var active_tab := "ludus"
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
		denarii = int(config.get_value("game", "denarii", 100))
		influence = int(config.get_value("game", "influence", 10))
		energy = int(config.get_value("game", "energy", 5))
		max_energy = int(config.get_value("game", "max_energy", 5))
		last_energy_regen_at = int(config.get_value("game", "last_energy_regen_at", Time.get_unix_time_from_system()))
		roster = config.get_value("game", "roster", [])
		selected_index = int(config.get_value("game", "selected_index", 0))
		equipment_owned = config.get_value("game", "equipment_owned", {})
		equipped_weapon_id = str(config.get_value("game", "equipped_weapon_id", ""))
		equipped_shield_id = str(config.get_value("game", "equipped_shield_id", ""))
		equipped_armor_id = str(config.get_value("game", "equipped_armor_id", ""))
	if roster.is_empty():
		roster = [{
			"id": "gannicus", "name": "Gannicus",
			"speed": 5, "brawn": 6, "vitality": 10,
			"health": 100, "wins": 0, "losses": 0
		}]
		_save_game()
	selected_index = clampi(selected_index, 0, roster.size() - 1)
	energy = clampi(energy, 0, max_energy)
	_regenerate_energy()

func _save_game() -> void:
	var config := ConfigFile.new()
	config.set_value("game", "denarii", denarii)
	config.set_value("game", "influence", influence)
	config.set_value("game", "energy", energy)
	config.set_value("game", "max_energy", max_energy)
	config.set_value("game", "last_energy_regen_at", last_energy_regen_at)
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

	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 24)
	scroll.add_child(margin)

	var shell := VBoxContainer.new()
	shell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shell.add_theme_constant_override("separation", 12)
	margin.add_child(shell)

	var title := Label.new()
	title.text = "SPARTACUS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", C_GOLD)
	shell.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "GODS OF THE ARENA"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 12)
	subtitle.add_theme_color_override("font_color", C_TEXT)
	shell.add_child(subtitle)

	var resources := _panel()
	var resource_grid := GridContainer.new()
	resource_grid.columns = 2
	resource_grid.add_theme_constant_override("h_separation", 12)
	resource_grid.add_theme_constant_override("v_separation", 5)
	resources.add_child(resource_grid)
	for key in ["denarii", "energy", "influence", "gladiators"]:
		var label := Label.new()
		label.add_theme_font_size_override("font_size", 14)
		label.add_theme_color_override("font_color", C_TEXT)
		resource_labels[key] = label
		resource_grid.add_child(label)
	shell.add_child(resources)

	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	shell.add_child(tabs)
	for item in [{"id":"ludus","text":"LUDUS"},{"id":"roster","text":"GLADIADORES"},{"id":"arena","text":"ARENA"},{"id":"arsenal","text":"ARSENAL"}]:
		var tab := Button.new()
		tab.text = item.text
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.custom_minimum_size.y = 44
		tab.pressed.connect(_show_tab.bind(item.id))
		tabs.add_child(tab)

	page = VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 12)
	shell.add_child(page)

	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_color_override("font_color", C_MUTED)
	status_label.add_theme_font_size_override("font_size", 11)
	shell.add_child(status_label)
	_refresh_resources()

func _show_tab(tab_id: String) -> void:
	active_tab = tab_id
	for child in page.get_children():
		page.remove_child(child)
		child.queue_free()
	match active_tab:
		"ludus":
			_build_ludus()
		"roster":
			_build_roster()
		"arena":
			_build_arena()
		"arsenal":
			_build_arsenal()
	_refresh_resources()

func _build_ludus() -> void:
	var fighter: Dictionary = roster[selected_index]
	var portrait_panel := _panel()
	var portrait := TextureRect.new()
	portrait.custom_minimum_size = Vector2(0, 340)
	portrait.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var path := str(PORTRAITS.get(str(fighter.get("id", "gannicus")), PORTRAITS["gannicus"]))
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
	stats_panel.add_child(stats)
	for stat in ["speed", "brawn", "vitality"]:
		var row := HBoxContainer.new()
		var label := Label.new()
		label.text = {"speed":"VELOCIDAD","brawn":"FUERZA","vitality":"VITALIDAD"}[stat]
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
		button.text = {"speed":"VELOCIDAD\n+1 · 5 D","brawn":"FUERZA\n+1 · 5 D","vitality":"VITALIDAD\n+1 · 5 D"}[stat]
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 58
		button.pressed.connect(_train.bind(stat))
		training.add_child(button)

	var arena_button := Button.new()
	arena_button.text = "ENTRAR EN LA ARENA"
	arena_button.custom_minimum_size.y = 52
	arena_button.add_theme_color_override("font_color", C_GOLD)
	arena_button.pressed.connect(_show_tab.bind("arena"))
	page.add_child(arena_button)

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
		portrait.texture = load(str(PORTRAITS.get(str(fighter.get("id", "gannicus")), PORTRAITS["gannicus"])))
		row.add_child(portrait)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)
		var name := _heading(str(fighter.get("name", "GLADIATOR")))
		info.add_child(name)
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

func _build_arena() -> void:
	page.add_child(_heading("ARENA DE ENTRENAMIENTO"))
	var fighter: Dictionary = roster[selected_index]
	var intro := Label.new()
	intro.text = "Tu combatiente: %s\nEnergía disponible: %d/%d\nEl combate se resuelve automáticamente. Los valores de rival y recompensas son provisionales." % [
		str(fighter.get("name", "Gladiador")), energy, max_energy]
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.add_theme_color_override("font_color", C_TEXT)
	page.add_child(intro)

	var opponent_panel := _panel()
	var opponent := TextureRect.new()
	opponent.custom_minimum_size = Vector2(0, 270)
	opponent.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	opponent.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	opponent.texture = load(PORTRAITS["caburus"] if str(fighter.get("id")) != "caburus" else PORTRAITS["varro"])
	opponent_panel.add_child(opponent)
	page.add_child(opponent_panel)

	var fight := Button.new()
	fight.text = "COMBATIR · 1 ENERGÍA"
	fight.custom_minimum_size.y = 56
	fight.add_theme_color_override("font_color", C_GOLD)
	fight.disabled = energy < 1
	fight.pressed.connect(_fight)
	page.add_child(fight)

	var recovery := Button.new()
	recovery.text = "RECUPERAR 20 DE SALUD · 8 D"
	recovery.custom_minimum_size.y = 48
	recovery.disabled = int(fighter.get("health", 100)) >= 100 or denarii < 8
	recovery.pressed.connect(_recover)
	page.add_child(recovery)

	var rules := Label.new()
	rules.text = "La lucha es automática, como describen las guías históricas. La interacción de público, heridas permanentes, equipo y progresión histórica siguen pendientes de evidencia y desarrollo."
	rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rules.add_theme_color_override("font_color", C_MUTED)
	page.add_child(rules)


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
	var current := weapons[0]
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
	camera.position = Vector3(3.0, -5.5, 2.2)
	camera.look_at(Vector3(0, 0, 0.65), Vector3.UP)
	camera.current = true
	world.add_child(camera)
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

func _fight() -> void:
	_regenerate_energy()
	if energy < 1:
		_set_status("No tienes energía suficiente.")
		return
	energy -= 1
	var fighter: Dictionary = roster[selected_index]
	var weapon_attack := 0
	if not equipped_weapon_id.is_empty() and equipment_owned.has(equipped_weapon_id):
		var weapon_path := "res://game/data/equipment_catalog_2011_02.json"
		var weapon_file := FileAccess.open(weapon_path, FileAccess.READ)
		if weapon_file:
			var catalog: Dictionary = JSON.parse_string(weapon_file.get_as_text())
			for weapon in catalog.get("categories", {}).get("weapons", []):
				if str(weapon.get("id", "")) == equipped_weapon_id:
					weapon_attack = int(weapon.get("attack", 0))
					break
	var shield := _get_equipment_item("shields", equipped_shield_id)
	var armor := _get_equipment_item("armor", equipped_armor_id)
	var shield_attack := int(shield.get("attack", 0)) if not shield.is_empty() else 0
	var defense_rating := int(shield.get("defense", 0)) + int(armor.get("defense", 0))
	var own_power := float(fighter.get("speed", 1)) + float(fighter.get("brawn", 1)) * 2.0 + float(fighter.get("vitality", 1)) * 0.55 + float(weapon_attack + shield_attack) + randf_range(-4.0, 4.0)
	if not equipped_weapon_id.is_empty() and equipment_owned.has(equipped_weapon_id):
		equipment_owned[equipped_weapon_id] = maxi(0, int(equipment_owned[equipped_weapon_id]) - 1)
		if int(equipment_owned[equipped_weapon_id]) <= 0:
			equipped_weapon_id = ""
	var enemy_power := randf_range(19.0, 29.0)
	var won := own_power >= enemy_power
	var incoming_damage := maxi(3, 18 - defense_rating * 2)
	for equipped_id in [equipped_shield_id, equipped_armor_id]:
		if not equipped_id.is_empty() and equipment_owned.has(equipped_id):
			equipment_owned[equipped_id] = maxi(0, int(equipment_owned[equipped_id]) - 1)
	if int(equipment_owned.get(equipped_shield_id, 0)) <= 0:
		equipped_shield_id = ""
	if int(equipment_owned.get(equipped_armor_id, 0)) <= 0:
		equipped_armor_id = ""
	var result_text := ""
	if won:
		fighter["wins"] = int(fighter.get("wins", 0)) + 1
		denarii += 12
		influence += 2
		fighter["health"] = maxi(1, int(fighter.get("health", 100)) - 5)
		result_text = "VICTORIA\n%s ha vencido. Recompensa: 12 denarios y 2 de influencia. Defensa equipada: %d." % [fighter.name, defense_rating]
	else:
		fighter["losses"] = int(fighter.get("losses", 0)) + 1
		fighter["health"] = maxi(1, int(fighter.get("health", 100)) - incoming_damage)
		result_text = "DERROTA\n%s ha perdido el combate. Daño recibido: %d (defensa %d)." % [fighter.name, incoming_damage, defense_rating]
	roster[selected_index] = fighter
	_save_game()
	_show_tab("arena")
	_set_status(result_text.replace("\n", " · "))

func _recover() -> void:
	var fighter: Dictionary = roster[selected_index]
	if denarii < 8 or int(fighter.get("health", 100)) >= 100:
		return
	denarii -= 8
	fighter["health"] = mini(100, int(fighter.get("health", 100)) + 20)
	roster[selected_index] = fighter
	_save_game()
	_show_tab("arena")
	_set_status("El gladiador ha recuperado 20 puntos de salud.")

func _refresh_resources() -> void:
	if resource_labels.is_empty():
		return
	resource_labels["denarii"].text = "DENARIOS  %d" % denarii
	resource_labels["energy"].text = "ENERGÍA  %d/%d" % [energy, max_energy]
	resource_labels["influence"].text = "INFLUENCIA  %d" % influence
	resource_labels["gladiators"].text = "GLADIADORES  %d/9" % roster.size()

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
