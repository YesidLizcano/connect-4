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
	{"id": "classic", "name": "Madera Clásica"},
	{"id": "dark", "name": "Oscuro Minimalista"},
	{"id": "neon", "name": "Cyber Neón"}
]
var current_theme_idx = 0

var topics = [
	{"id": "programming", "name": "Programación", "path": "res://quiz_questions.json"},
	{"id": "custom", "name": "Cargar JSON Propio...", "path": ""}
]
var current_topic_idx = 0

var btn_diff: Button
var btn_theme: Button
var btn_topic: Button
var how_to_panel: PanelContainer
var custom_json_dialog: FileDialog
var custom_json_info: PanelContainer

var particles_container: Control
var particle_timer: float = 0.0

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
	title.text = "CONNECT-4 \nPOWER QUIZ"
	title.add_theme_font_size_override("font_size", 64)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.modulate = Color.CYAN
	vbox.add_child(title)
	
	# Space
	var spacer = Control.new()
	spacer.custom_minimum_size = Vector2(0, 40)
	vbox.add_child(spacer)
	
	# Buttons
	var btn_start = Button.new()
	btn_start.text = "▶ NUEVA PARTIDA"
	btn_start.add_theme_font_size_override("font_size", 28)
	btn_start.modulate = Color.GREEN
	btn_start.custom_minimum_size = Vector2(400, 60)
	btn_start.pressed.connect(func(): start_requested.emit())
	vbox.add_child(btn_start)
	
	btn_theme = Button.new()
	btn_theme.add_theme_font_size_override("font_size", 24)
	btn_theme.custom_minimum_size = Vector2(400, 60)
	btn_theme.pressed.connect(_on_theme_toggled)
	vbox.add_child(btn_theme)
	_update_theme_btn()
	
	btn_topic = Button.new()
	btn_topic.add_theme_font_size_override("font_size", 24)
	btn_topic.custom_minimum_size = Vector2(400, 60)
	btn_topic.pressed.connect(_on_topic_toggled)
	vbox.add_child(btn_topic)
	_update_topic_btn()
	
	btn_diff = Button.new()
	btn_diff.add_theme_font_size_override("font_size", 24)
	btn_diff.custom_minimum_size = Vector2(400, 60)
	btn_diff.pressed.connect(_on_diff_toggled)
	vbox.add_child(btn_diff)
	_update_diff_btn()
	
	var btn_how = Button.new()
	btn_how.text = "📖 CÓMO JUGAR"
	btn_how.add_theme_font_size_override("font_size", 24)
	btn_how.modulate = Color.YELLOW
	btn_how.custom_minimum_size = Vector2(400, 60)
	btn_how.pressed.connect(_show_how_to)
	vbox.add_child(btn_how)
	
	var btn_exit = Button.new()
	btn_exit.text = "✖ SALIR"
	btn_exit.add_theme_font_size_override("font_size", 24)
	btn_exit.modulate = Color.RED
	btn_exit.custom_minimum_size = Vector2(400, 60)
	btn_exit.pressed.connect(func(): get_tree().quit())
	vbox.add_child(btn_exit)
	
	_create_how_to_panel()
	_create_custom_json_info()
	_create_file_dialog()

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
	current_topic_idx = (current_topic_idx + 1) % topics.size()
	_update_topic_btn()
	if topics[current_topic_idx]["id"] == "custom":
		custom_json_info.show()
	else:
		topic_changed.emit(topics[current_topic_idx]["path"])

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
	text.text = "[center][b][color=cyan]CÓMO JUGAR[/color][/b][/center]\n\n"
	text.text += "1. En tu turno, selecciona una columna para tirar tu ficha.\n"
	text.text += "2. [color=yellow]Aparecerá una pregunta de programación.[/color] Si aciertas, la ficha cae.\n"
	text.text += "3. Si fallas o se acaba el tiempo, pierdes el turno y una ficha de tu inventario.\n\n"
	text.text += "[b][color=magenta]⚡ PUNTOS Y SUPERPODERES ⚡[/color][/b]\n"
	text.text += "Acumula 6 Puntos (XP) acertando preguntas para habilitar poderes.\n"
	text.text += " - [b]Doble Ficha:[/b] Juega otra vez de inmediato.\n"
	text.text += " - [b]Eliminar:[/b] Destruye la ficha superior de cualquier columna.\n"
	text.text += " - [b]Bloquear:[/b] Congela una columna por un turno rival.\n\n"
	text.text += "[color=gray]Gana quien logre conectar 4 fichas en línea.[/color]"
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
	custom_json_info.hide()
	btn_topic.text = "📚 Banco de Preguntas: Personalizado"
	topic_changed.emit(path)
