class_name MainMenu
extends Control

signal start_requested()
signal difficulty_changed(diff_id: String)
signal custom_theme_changed(theme_id: String)
signal topic_changed(path: String)

var difficulties = [
	{"id": "mixed", "name": "Mezcla (Progresiva)"},
	{"id": "easy", "name": "Fácil"},
	{"id": "medium", "name": "Medio"},
	{"id": "hard", "name": "Difícil"}
]
var current_diff_idx = 0

var themes = [
	{"id": "arcane", "name": "Cristal Arcano"},
	{"id": "stellar", "name": "Noche Estelar"},
	{"id": "emerald", "name": "Esmeralda Corrupta"}
]
var current_theme_idx = 0

var topics = [
	{"id": "programming", "name": "Programación", "path": "res://quiz_questions.json"},
	{"id": "interactive", "name": "Crear Banco Interactivo...", "path": "user://custom_interactive.json"},
	{"id": "custom", "name": "Cargar JSON Propio...", "path": ""}
]
var current_topic_idx = 0

var btn_diff: Button
var btn_theme: Button
var btn_topic: Button
var how_to_panel: PanelContainer
var custom_json_dialog: FileDialog
var custom_json_info: PanelContainer

# --- Interactive Editor Variables ---
var editor_panel: PanelContainer
var cat_name_input: LineEdit
var q_input: TextEdit
var opt_inputs: Array[LineEdit] = []
var correct_opt_btn: OptionButton
var diff_btn: OptionButton
var status_label: Label
var custom_bank_data: Dictionary = {"easy": [], "medium": [], "hard": []}

var category_selector_panel: PanelContainer
var category_buttons_container: VBoxContainer
	
var particles_container: Control
var particle_timer: float = 0.0

func _style_menu_button(btn: Button, is_main_action: bool = false):
	btn.add_theme_font_size_override("font_size", 28 if is_main_action else 24)
	btn.custom_minimum_size = Vector2(400, 60)
	
	var font_color = Color("#FFFFFF") if is_main_action else Color("#10375C")
	btn.add_theme_color_override("font_color", font_color)
	
	if is_main_action:
		btn.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.5))
		btn.add_theme_constant_override("shadow_offset_x", 1)
		btn.add_theme_constant_override("shadow_offset_y", 1)
	
	var style = StyleBoxFlat.new()
	var base_bg = Color("#FF9F29") if is_main_action else Color("#52D3D8")
	base_bg.a = (150.0 / 255.0) if is_main_action else (90.0 / 255.0)
	
	style.bg_color = base_bg
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color("#B9EDDD")
	style.corner_radius_top_left = 10
	style.corner_radius_top_right = 10
	style.corner_radius_bottom_left = 10
	style.corner_radius_bottom_right = 10
	btn.add_theme_stylebox_override("normal", style)
	
	var style_hover = style.duplicate()
	style_hover.bg_color.a = 180.0 / 255.0
	style_hover.border_color = Color(1, 1, 1, 1) # Borde más brillante en hover
	btn.add_theme_stylebox_override("hover", style_hover)
	
	var style_pressed = style.duplicate()
	style_pressed.bg_color.a = 200.0 / 255.0
	btn.add_theme_stylebox_override("pressed", style_pressed)

func _ready():
	print("--- MENU START ---")
	# IMPORTANTE: Forzamos al nodo raíz (MainMenu) a ocupar toda la pantalla
	size = Vector2(1200, 700)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	
	# 1. Crear el fondo de respaldo (Color sólido)
	var fallback_bg = ColorRect.new()
	fallback_bg.color = Color(0.05, 0.05, 0.1, 1.0) 
	fallback_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fallback_bg)
	
	# 2. Crear el TextureRect para la imagen
	var bg = TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(bg)
	
	# 3. Intentar cargar la imagen
	var bg_path = "res://assets/background.png"
	var global_path = ProjectSettings.globalize_path(bg_path)
	
	print("Intentando cargar fondo desde: ", global_path)
	if FileAccess.file_exists(global_path):
		var img = Image.load_from_file(global_path)
		if img:
			var tex = ImageTexture.create_from_image(img)
			bg.texture = tex
			print("Fondo cargado OK.")
	
	# 4. Center everything (botones y título)
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	print("Contenedor central añadido.")

	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 30)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(vbox)
	
	# Title
	var title = Label.new()
	title.text = "CONNECT-A-MIND"
	title.add_theme_font_size_override("font_size", 72) # Un poquito más grande para compensar que es una sola línea larga
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	# Estilo del Título pedido
	title.add_theme_color_override("font_color", Color("#002B5B"))
	title.add_theme_color_override("font_outline_color", Color("#FFFFFF"))
	title.add_theme_constant_override("outline_size", 3)
	title.add_theme_color_override("font_shadow_color", Color("#000000"))
	title.add_theme_constant_override("shadow_offset_x", 3)
	title.add_theme_constant_override("shadow_offset_y", 3)
	
	vbox.add_child(title)
	
	# Space
	var spacer = Control.new()
	spacer.custom_minimum_size = Vector2(0, 40)
	vbox.add_child(spacer)
	
	# Buttons
	var btn_start = Button.new()
	btn_start.text = "▶ NUEVA PARTIDA"
	_style_menu_button(btn_start, true) # is_main_action = true
	btn_start.pressed.connect(func(): start_requested.emit())
	vbox.add_child(btn_start)
	
	btn_theme = Button.new()
	_style_menu_button(btn_theme)
	btn_theme.pressed.connect(_on_theme_toggled)
	vbox.add_child(btn_theme)
	_update_theme_btn()
	
	btn_topic = Button.new()
	_style_menu_button(btn_topic)
	btn_topic.pressed.connect(_on_topic_toggled)
	vbox.add_child(btn_topic)
	_update_topic_btn()
	
	btn_diff = Button.new()
	_style_menu_button(btn_diff)
	btn_diff.pressed.connect(_on_diff_toggled)
	vbox.add_child(btn_diff)
	_update_diff_btn()
	
	var btn_how = Button.new()
	btn_how.text = "📖 CÓMO JUGAR"
	_style_menu_button(btn_how)
	btn_how.pressed.connect(_show_how_to)
	vbox.add_child(btn_how)
	
	var btn_exit = Button.new()
	btn_exit.text = "✖ SALIR"
	_style_menu_button(btn_exit)
	# Le daremos un toque especial al de salir cambiando su texto a rojo oscuro
	btn_exit.add_theme_color_override("font_color", Color(0.5, 0, 0)) 
	btn_exit.pressed.connect(func(): get_tree().quit())
	vbox.add_child(btn_exit)
	
	_create_how_to_panel()
	_create_custom_json_info()
	_create_editor_panel()
	_create_category_selector_panel()
	_create_file_dialog()
	
	# Restaurar categorías guardadas por el usuario
	_load_user_banks()

func _load_user_banks():
	# Buscamos en el directorio de usuario si hay bancos personalizados
	var dir = DirAccess.open("user://")
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if file_name.ends_with(".interactive.json"):
				var file = FileAccess.open("user://" + file_name, FileAccess.READ)
				var text = file.get_as_text()
				var json = JSON.new()
				if json.parse(text) == OK:
					var data = json.get_data()
					if typeof(data) == TYPE_DICTIONARY and data.has("_meta_name"):
						var cat_name = data["_meta_name"]
						var new_topic = {
							"id": "user_" + cat_name.to_lower(),
							"name": cat_name,
							"path": "user://" + file_name
						}
						# Evitar duplicados si el menú se recarga
						var found = false
						for t in topics:
							if t["path"] == new_topic["path"]:
								found = true
								break
						if not found:
							topics.insert(1, new_topic) # Lo insertamos después de Programación
			file_name = dir.get_next()
		_update_topic_btn()

func _on_theme_toggled():
	current_theme_idx = (current_theme_idx + 1) % themes.size()
	_update_theme_btn()
	custom_theme_changed.emit(themes[current_theme_idx]["id"])

func _update_theme_btn():
	btn_theme.text = "🎨 Diseño Visual: " + themes[current_theme_idx]["name"]

func _on_diff_toggled():
	current_diff_idx = (current_diff_idx + 1) % difficulties.size()
	_update_diff_btn()
	difficulty_changed.emit(difficulties[current_diff_idx]["id"])

func _update_diff_btn():
	btn_diff.text = "⚙️ Dificultad: " + difficulties[current_diff_idx]["name"]

func _on_topic_toggled():
	_refresh_category_buttons()
	category_selector_panel.show()

func _update_topic_btn():
	btn_topic.text = "📚 Banco de Preguntas: " + topics[current_topic_idx]["name"]

func _create_how_to_panel():
	how_to_panel = PanelContainer.new()
	how_to_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0.9)
	how_to_panel.add_theme_stylebox_override("panel", style)
	how_to_panel.hide()
	add_child(how_to_panel)
	
	var center = CenterContainer.new()
	how_to_panel.add_child(center)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 20)
	center.add_child(vbox)
	
	var text = RichTextLabel.new()
	text.bbcode_enabled = true
	text.custom_minimum_size = Vector2(800, 450)
	text.add_theme_font_size_override("normal_font_size", 20)
	text.text = "[center][b][color=cyan]CÓMO JUGAR - CONNECT-A-MIND[/color][/b][/center]\n\n"
	text.text += "El objetivo es conectar 4 fichas en línea (horizontal, vertical o diagonal).\n\n"
	text.text += "[b]1.[/b] En tu turno, selecciona una columna. Antes de que caiga tu ficha, deberás responder una pregunta.\n"
	text.text += "[b]2.[/b] Si aciertas, tu ficha cae. Si fallas, pierdes el turno.\n\n"
	text.text += "[b][color=yellow]🎨 TEMAS Y BANCOS DE PREGUNTAS 📚[/color][/b]\n"
	text.text += "Desde el menú principal, puedes personalizar tu experiencia:\n"
	text.text += " - [b]Diseño Visual:[/b] Cambia la paleta de colores de las fichas y el tablero.\n"
	text.text += " - [b]Banco de Preguntas:[/b] Juega con el banco de Programación o [b]crea los tuyos propios[/b] con el editor interactivo o cargando un archivo .json.\n\n"
	text.text += "[b][color=magenta]⚡ PUNTOS Y SUPERPODERES ⚡[/color][/b]\n"
	text.text += "[b][color=gray](Disponibles únicamente en el banco de preguntas de 'Programación')[/color][/b]\n"
	text.text += "Acumula 6 Puntos (XP) acertando preguntas para habilitar un reto de superpoder en tu próximo turno:\n"
	text.text += " - [b]Doble Ficha:[/b] Juega otra vez de inmediato.\n"
	text.text += " - [b]Eliminar:[/b] Destruye la ficha superior de cualquier columna.\n"
	text.text += " - [b]Bloquear:[/b] Congela una columna por un turno para tu rival.\n\n"
	text.text += "[color=gray]¡Elige tu tema, desafía tu mente y conecta 4 para ganar![/color]"
	vbox.add_child(text)
	
	var btn_close = Button.new()
	btn_close.text = "ENTENDIDO"
	btn_close.add_theme_font_size_override("font_size", 24)
	btn_close.custom_minimum_size = Vector2(200, 50)
	btn_close.pressed.connect(func(): how_to_panel.hide())
	vbox.add_child(btn_close)

func _show_how_to():
	how_to_panel.show()

func _create_custom_json_info():
	custom_json_info = PanelContainer.new()
	custom_json_info.set_anchors_preset(Control.PRESET_FULL_RECT)
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0.95)
	custom_json_info.add_theme_stylebox_override("panel", style)
	custom_json_info.hide()
	add_child(custom_json_info)
	
	var center = CenterContainer.new()
	custom_json_info.add_child(center)
	
	var vbox = VBoxContainer.new()
	vbox.name = "VBox" # Le damos un nombre para encontrarlo
	vbox.add_theme_constant_override("separation", 20)
	center.add_child(vbox)
	
	var text = RichTextLabel.new()
	text.bbcode_enabled = true
	text.custom_minimum_size = Vector2(800, 450)
	text.add_theme_font_size_override("normal_font_size", 18)
	text.text = "[center][b][color=yellow]CARGAR PREGUNTAS PERSONALIZADAS[/color][/b][/center]\n\n"
	text.text += "Puedes jugar Connect-4 con tus propias preguntas. Crea un archivo [b].json[/b] con el siguiente formato:\n\n"
	text.text += "[code]\n{\n"
	text.text += "  \"easy\": [\n"
	text.text += "    {\"question\": \"Pregunta 1\", \"options\": [\"A\", \"B\", \"C\", \"D\"], \"correct_index\": 0}\n"
	text.text += "  ],\n"
	text.text += "  \"medium\": [...],\n"
	text.text += "  \"hard\": [...]\n"
	text.text += "}\n[/code]\n\n"
	text.text += "[color=cyan]* Asegúrate de incluir las tres dificultades ('easy', 'medium', 'hard') para que la progresión funcione correctamente.[/color]"
	vbox.add_child(text)
	
	var btn_browse = Button.new()
	btn_browse.text = "📁 BUSCAR ARCHIVO .JSON"
	btn_browse.add_theme_font_size_override("font_size", 24)
	btn_browse.modulate = Color.GREEN
	btn_browse.custom_minimum_size = Vector2(300, 60)
	btn_browse.pressed.connect(func(): custom_json_dialog.popup_centered())
	vbox.add_child(btn_browse)
	
	var btn_cancel = Button.new()
	btn_cancel.text = "Volver a Programación"
	btn_cancel.add_theme_font_size_override("font_size", 20)
	btn_cancel.modulate = Color.GRAY
	btn_cancel.pressed.connect(func(): 
		custom_json_info.hide()
		current_topic_idx = 0
		_update_topic_btn()
		topic_changed.emit(topics[0]["path"])
	)
	vbox.add_child(btn_cancel)

func _create_category_selector_panel():
	category_selector_panel = PanelContainer.new()
	category_selector_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color("#52D3D8")
	style.bg_color.a = 245.0 / 255.0 # Casi opaco para que se lea bien
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color("#B9EDDD")
	category_selector_panel.add_theme_stylebox_override("panel", style)
	
	category_selector_panel.hide()
	add_child(category_selector_panel)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	category_selector_panel.add_child(center)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 20)
	center.add_child(vbox)
	
	var title = Label.new()
	title.text = "SELECCIONA UN BANCO DE PREGUNTAS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", Color("#002B5B"))
	title.add_theme_color_override("font_shadow_color", Color.BLACK)
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 2)
	vbox.add_child(title)
	
	category_buttons_container = VBoxContainer.new()
	category_buttons_container.add_theme_constant_override("separation", 15)
	vbox.add_child(category_buttons_container)
	
	var btn_close = Button.new()
	btn_close.text = "CERRAR"
	_style_menu_button(btn_close)
	btn_close.pressed.connect(func(): category_selector_panel.hide())
	vbox.add_child(btn_close)

func _refresh_category_buttons():
	for child in category_buttons_container.get_children():
		child.queue_free()
		
	for i in range(topics.size()):
		var topic = topics[i]
		var btn = Button.new()
		
		# Le damos un look diferente a los botones de acción
		if topic["id"] == "interactive" or topic["id"] == "custom":
			btn.text = "➕ " + topic["name"]
			_style_menu_button(btn, true) # Lo hacemos naranja
		else:
			btn.text = topic["name"]
			_style_menu_button(btn)
			
		btn.pressed.connect(func(): _on_category_selected(i))
		category_buttons_container.add_child(btn)

func _on_category_selected(idx: int):
	current_topic_idx = idx
	_update_topic_btn()
	category_selector_panel.hide()
	
	var selected_topic = topics[idx]
	if selected_topic["id"] == "interactive":
		editor_panel.show()
	elif selected_topic["id"] == "custom":
		custom_json_info.show()
	else:
		topic_changed.emit(selected_topic["path"])


func _create_file_dialog():
	custom_json_dialog = FileDialog.new()
	custom_json_dialog.access = FileDialog.ACCESS_FILESYSTEM
	custom_json_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	custom_json_dialog.filters = ["*.json ; JSON Files"]
	custom_json_dialog.title = "Selecciona un archivo de preguntas"
	var base_size = get_viewport_rect().size
	custom_json_dialog.size = Vector2(base_size.x * 0.7, base_size.y * 0.7)
	add_child(custom_json_dialog)
	
	custom_json_dialog.file_selected.connect(_on_custom_file_selected)

func _on_custom_file_selected(path: String):
	var file = FileAccess.open(path, FileAccess.READ)
	if not file:
		# Actualizar un label de error en el panel de info
		return
		
	var text = file.get_as_text()
	var json = JSON.new()
	var error = json.parse(text)
	
	if error != OK:
		# Actualizar label de error
		print("Error de parseo de JSON")
		return
		
	var data = json.get_data()
	var validation_error = _validate_custom_json(data)
	
	if validation_error != "":
		# Mostramos el error en el panel de información
		var error_label = custom_json_info.get_node_or_null("VBox/ErrorLabel")
		if not error_label:
			error_label = Label.new()
			error_label.name = "ErrorLabel"
			error_label.add_theme_color_override("font_color", Color.RED)
			error_label.add_theme_font_size_override("font_size", 22)
			custom_json_info.get_node("VBox").add_child(error_label)
		
		error_label.text = "Error: " + validation_error
		custom_json_info.show() # Aseguramos que el panel sea visible
		return

	# Si todo está bien, cerramos el panel de info y procedemos
	custom_json_info.hide()
	
	# Añadimos o actualizamos el topic dinámicamente
	var file_name = path.get_file()
	var new_topic = {
		"id": "user_" + file_name.to_lower(),
		"name": file_name,
		"path": path
	}
	var found = false
	for i in range(topics.size()):
		if topics[i]["path"] == new_topic["path"]:
			topics[i] = new_topic
			current_topic_idx = i
			found = true
			break
	if not found:
		topics.insert(1, new_topic)
		current_topic_idx = 1
	
	_update_topic_btn()
	topic_changed.emit(path)

func _validate_custom_json(data: Dictionary) -> String:
	if not data.has("easy") or not data.has("medium") or not data.has("hard"):
		return "El JSON debe contener las claves 'easy', 'medium' y 'hard'."
	
	for difficulty in ["easy", "medium", "hard"]:
		if not typeof(data[difficulty]) == TYPE_ARRAY:
			return "La clave '%s' debe ser un Array de preguntas." % difficulty
			
		# Validamos la primera pregunta de cada categoría como muestra
		if data[difficulty].size() > 0:
			var sample_q = data[difficulty][0]
			if not typeof(sample_q) == TYPE_DICTIONARY:
				return "Cada elemento en '%s' debe ser un Diccionario." % difficulty
			if not sample_q.has("question") or not typeof(sample_q["question"]) == TYPE_STRING:
				return "Cada pregunta debe tener una clave 'question' (String)."
			if not sample_q.has("options") or not typeof(sample_q["options"]) == TYPE_ARRAY:
				return "Cada pregunta debe tener una clave 'options' (Array)."
			if sample_q["options"].size() != 4:
				return "La clave 'options' debe contener exactamente 4 elementos."
			if not sample_q.has("correct_index") or not typeof(sample_q["correct_index"]) == TYPE_INT:
				return "Cada pregunta debe tener una clave 'correct_index' (Int)."
			if not sample_q["correct_index"] in range(4):
				return "El 'correct_index' debe ser un número entre 0 y 3."
				
	return "" # String vacío significa que es válido


func _create_editor_panel():
	editor_panel = PanelContainer.new()
	editor_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	
	# Estilo Glassmorphism para el panel principal del editor
	var style = StyleBoxFlat.new()
	style.bg_color = Color("#52D3D8")
	style.bg_color.a = 240.0 / 255.0 # Un poco más opaco para que se pueda leer bien el formulario
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color("#B9EDDD")
	style.corner_radius_top_left = 15
	style.corner_radius_top_right = 15
	style.corner_radius_bottom_left = 15
	style.corner_radius_bottom_right = 15
	editor_panel.add_theme_stylebox_override("panel", style)
	
	editor_panel.hide()
	add_child(editor_panel)
	
	var scroll = ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	editor_panel.add_child(scroll)
	
	var center = CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 15)
	vbox.custom_minimum_size = Vector2(800, 0)
	center.add_child(vbox)
	
	var title = Label.new()
	title.text = "CREAR BANCO INTERACTIVO"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color.YELLOW)
	vbox.add_child(title)
	
	cat_name_input = LineEdit.new()
	cat_name_input.placeholder_text = "Nombre de la Categoría (ej: Geografía, Harry Potter)"
	cat_name_input.add_theme_font_size_override("font_size", 20)
	vbox.add_child(cat_name_input)
	
	q_input = TextEdit.new()
	q_input.placeholder_text = "Escribe la pregunta aquí..."
	q_input.custom_minimum_size = Vector2(0, 80)
	q_input.add_theme_font_size_override("font_size", 20)
	q_input.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	vbox.add_child(q_input)
	
	opt_inputs.clear()
	for i in range(4):
		var opt = LineEdit.new()
		opt.placeholder_text = "Opción " + str(i + 1)
		opt.add_theme_font_size_override("font_size", 18)
		vbox.add_child(opt)
		opt_inputs.append(opt)
	
	var hbox_settings = HBoxContainer.new()
	hbox_settings.add_theme_constant_override("separation", 20)
	vbox.add_child(hbox_settings)
	
	var correct_lbl = Label.new()
	correct_lbl.text = "Opción Correcta:"
	hbox_settings.add_child(correct_lbl)
	
	correct_opt_btn = OptionButton.new()
	for i in range(4):
		correct_opt_btn.add_item("Opción " + str(i + 1), i)
	hbox_settings.add_child(correct_opt_btn)
	
	var diff_lbl = Label.new()
	diff_lbl.text = "Dificultad:"
	hbox_settings.add_child(diff_lbl)
	
	diff_btn = OptionButton.new()
	diff_btn.add_item("Fácil", 0)
	diff_btn.set_item_metadata(0, "easy")
	diff_btn.add_item("Medio", 1)
	diff_btn.set_item_metadata(1, "medium")
	diff_btn.add_item("Difícil", 2)
	diff_btn.set_item_metadata(2, "hard")
	hbox_settings.add_child(diff_btn)
	
	status_label = Label.new()
	status_label.text = ""
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(status_label)
	
	var hbox_actions = HBoxContainer.new()
	hbox_actions.add_theme_constant_override("separation", 20)
	hbox_actions.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(hbox_actions)
	
	var btn_add = Button.new()
	btn_add.text = "➕ AGREGAR PREGUNTA"
	_style_menu_button(btn_add, true)
	btn_add.pressed.connect(_on_add_question_pressed)
	hbox_actions.add_child(btn_add)
	
	var btn_fin = Button.new()
	btn_fin.text = "✔️ FINALIZAR Y USAR"
	_style_menu_button(btn_fin)
	btn_fin.pressed.connect(_on_finalize_editor_pressed)
	hbox_actions.add_child(btn_fin)
	
	var btn_can = Button.new()
	btn_can.text = "❌ CANCELAR"
	_style_menu_button(btn_can)
	btn_can.add_theme_color_override("font_color", Color(0.5, 0, 0))
	btn_can.pressed.connect(_on_cancel_editor_pressed)
	hbox_actions.add_child(btn_can)

func _on_add_question_pressed():
	status_label.remove_theme_color_override("font_color")
	
	if q_input.text.strip_edges() == "":
		status_label.text = "Error: La pregunta no puede estar vacía."
		status_label.add_theme_color_override("font_color", Color.RED)
		return
	
	var opts = []
	for i in range(4):
		var txt = opt_inputs[i].text.strip_edges()
		if txt == "":
			status_label.text = "Error: La opción " + str(i + 1) + " no puede estar vacía."
			status_label.add_theme_color_override("font_color", Color.RED)
			return
		opts.append(txt)
		
	var diff_idx = diff_btn.get_selected_id()
	var diff_str = diff_btn.get_item_metadata(diff_idx)
	var correct_idx = correct_opt_btn.get_selected_id()
	
	var q_obj = {
		"question": q_input.text.strip_edges(),
		"options": opts,
		"correct_index": correct_idx
	}
	
	custom_bank_data[diff_str].append(q_obj)
	
	q_input.text = ""
	for opt in opt_inputs:
		opt.text = ""
	correct_opt_btn.select(0)
	
	var total_q = custom_bank_data["easy"].size() + custom_bank_data["medium"].size() + custom_bank_data["hard"].size()
	status_label.text = "¡Pregunta agregada! Total: " + str(total_q)
	status_label.add_theme_color_override("font_color", Color.GREEN)

func _on_finalize_editor_pressed():
	status_label.remove_theme_color_override("font_color")
	var total_q = custom_bank_data["easy"].size() + custom_bank_data["medium"].size() + custom_bank_data["hard"].size()
	
	if total_q == 0:
		status_label.text = "Error: Debes agregar al menos una pregunta."
		status_label.add_theme_color_override("font_color", Color.RED)
		return
		
	var c_name = cat_name_input.text.strip_edges()
	if c_name == "":
		status_label.text = "Error: Debes darle un nombre a la categoría."
		status_label.add_theme_color_override("font_color", Color.RED)
		return
		
	custom_bank_data["_meta_name"] = c_name
	
	# Usamos un nombre de archivo sanitizado para evitar problemas
	var file_name = c_name.to_lower().replace(" ", "_") + ".interactive.json"
	
	var json_str = JSON.stringify(custom_bank_data, "\t")
	var file = FileAccess.open("user://" + file_name, FileAccess.WRITE)
	if file:
		file.store_string(json_str)
		file.close()
	
	editor_panel.hide()
	
	# Añadimos la nueva categoría a la lista dinámicamente
	var new_topic = {
		"id": "user_" + c_name.to_lower(),
		"name": c_name,
		"path": "user://" + file_name
	}
	# Evitamos duplicados
	var found = false
	for i in range(topics.size()):
		if topics[i]["path"] == new_topic["path"]:
			topics[i] = new_topic # Actualizamos por si cambió algo
			current_topic_idx = i
			found = true
			break
	if not found:
		topics.insert(1, new_topic)
		current_topic_idx = 1
	
	_update_topic_btn()
	
	# Emitir el path
	topic_changed.emit("user://" + file_name)

func _on_cancel_editor_pressed():
	editor_panel.hide()
	current_topic_idx = 0
	_update_topic_btn()
	topic_changed.emit(topics[0]["path"])
