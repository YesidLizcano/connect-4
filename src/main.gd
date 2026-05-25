extends Node2D

const LEFT_PANEL_WIDTH = 300
const RIGHT_PANEL_WIDTH = 300


@onready var game_manager = get_node_or_null("GameManager")
@onready var board_view = get_node_or_null("BoardView2D")

var main_menu
var bgm_player: AudioStreamPlayer

func _ready():
	print("--- MAIN START ---")
	# Forzar pantalla completa al iniciar
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	
	if not game_manager:
		printerr("¡Error: No se encontró el nodo GameManager!")
		return

	if not board_view:
		printerr("¡Error: No se encontró el nodo BoardView2D!")
		return
	
	print("Nodos encontrados. Ocultando tablero.")
	board_view.hide()
	
	# --- Capa de Fondo para el Juego ---
	var bg_layer = CanvasLayer.new()
	bg_layer.name = "BackgroundLayer"
	bg_layer.layer = -1 # Detrás de todo
	add_child(bg_layer)
	
	var game_bg = TextureRect.new()
	var bg_path = "res://assets/game_bg.png"
	var global_path = ProjectSettings.globalize_path(bg_path)
	
	if FileAccess.file_exists(global_path):
		var img = Image.load_from_file(global_path)
		if img:
			game_bg.texture = ImageTexture.create_from_image(img)
			print("Imagen de juego cargada: ", global_path)
			
	game_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	game_bg.stretch_mode = TextureRect.STRETCH_SCALE # FORZAMOS ESCALA PARA COORDENADAS FIJAS
	game_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	game_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	game_bg.hide()
	bg_layer.add_child(game_bg)
	
	# --- Capa de Menú ---
	print("Instanciando Menú Principal.")
	var menu_layer = CanvasLayer.new()
	menu_layer.name = "MenuLayer"
	menu_layer.layer = 50 
	add_child(menu_layer)
	
	main_menu = load("res://src/Presentation/MainMenu.gd").new()
	menu_layer.add_child(main_menu)
	
	# Conexiones del Menú
	main_menu.start_requested.connect(_on_start_requested)
	main_menu.custom_theme_changed.connect(game_manager.set_visual_theme)
	main_menu.difficulty_changed.connect(game_manager.set_difficulty_mode)
	main_menu.topic_changed.connect(game_manager.set_topic)
	main_menu.topic_changed.connect(_on_topic_changed)

	# --- Conexiones del Juego ---
	game_manager.connect_board_view(board_view)
	game_manager.game_cancelled.connect(_on_return_to_menu)
	game_manager.actual_game_started.connect(_on_actual_game_started)
	
	var hud_layer = CanvasLayer.new()
	hud_layer.hide() 
	hud_layer.name = "HUDLayer"
	hud_layer.layer = 10 
	add_child(hud_layer)
	
	var ui_root = _create_ui_containers()
	hud_layer.add_child(ui_root)
	
	# --- Lógica del Panel Izquierdo (Jugadores) ---
	var left_vbox = ui_root.get_node("LeftPanel/LeftVBox")

	# Buscamos la StreakBar o la creamos de cero
	var main_streak_bar = get_node_or_null("Player1StreakBar")
	if not main_streak_bar:
		main_streak_bar = StreakBar.new()
		main_streak_bar.name = "Player1StreakBar"
		
	# Lo metemos al VBox de forma segura
	if main_streak_bar.get_parent() == left_vbox:
		pass # Ya está donde debe
	elif main_streak_bar.get_parent() != null:
		main_streak_bar.reparent(left_vbox)
	else:
		left_vbox.add_child(main_streak_bar)
	
	main_streak_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL # Ocupa el ancho para no correrse
	main_streak_bar.size_flags_vertical = 0 # NO se expande vertical, deja que VBox centre

	# Borramos cualquier duplicado basura
	var basura = get_node_or_null("Player2StreakBar")
	if basura: 
		basura.queue_free()

	# --- Conexiones Generales ---
	game_manager.quiz_ui_created.connect(_on_quiz_ui_created)
	
	if main_streak_bar:
		game_manager.connect_streak_bar(main_streak_bar)
		game_manager.turn_changed.connect(main_streak_bar.on_turn_changed)
		main_streak_bar.main_menu_requested.connect(_on_return_to_menu)
	
	var repo = QuestionRepo.new()
	var path = "res://quiz_questions.json"
	game_manager.quiz_service = QuizService.new(repo, path)
	
	# --- Música de Fondo ---
	bgm_player = AudioStreamPlayer.new()
	bgm_player.stream = load("res://assets/In Motion Trent Reznor and Atticus Ross The Social Network.mp3")
	bgm_player.volume_db = -10.0 # Bajar un poco el volumen para que no tape los efectos
	# Habilitamos el loop de la canción programáticamente en caso de que no esté seteado en el editor
	if bgm_player.stream is AudioStreamMP3:
		bgm_player.stream.loop = true
	add_child(bgm_player)
	
	print("--- MAIN READY ---")

func _on_quiz_ui_created(quiz_instance: QuizUI):
	var hud = get_node_or_null("HUDLayer")
	if hud:
		var right_vbox = hud.get_node_or_null("UIRoot/RightPanel/RightVBox")
		if right_vbox:
			for child in right_vbox.get_children():
				child.queue_free()
			
			if quiz_instance:
				right_vbox.add_child(quiz_instance)

func _on_topic_changed(new_path: String):
	if game_manager and game_manager.quiz_service:
		var repo = QuestionRepo.new()
		game_manager.quiz_service = QuizService.new(repo, new_path)
		print("Tema de preguntas actualizado desde: ", new_path)

func _on_start_requested():
	var menu = get_node_or_null("MenuLayer")
	if menu:
		menu.queue_free() 
	
	var bg_layer = get_node_or_null("BackgroundLayer")
	if bg_layer:
		var game_bg = bg_layer.get_child(0)
		if game_bg:
			game_bg.show()
		
	var hud = get_node_or_null("HUDLayer")
	if hud:
		hud.show()
		
	# Centrar el tablero manualmente (Enfoque correcto para Node2D)
	if board_view:
		board_view.show() 
		var screen_size = get_viewport_rect().size
		var board_size = board_view.get_board_size()
		# Lo centramos en la pantalla
		board_view.global_position = (screen_size / 2.0) - (board_size / 2.0)
			
	game_manager.start_new_game()

func _on_actual_game_started():
	if bgm_player and not bgm_player.playing:
		bgm_player.play()

func _on_return_to_menu():
	print("Volviendo al menú principal (Nueva Partida)...")
	
	# 1. Ocultamos el tablero y el HUD
	if board_view:
		board_view.hide()
	
	var hud = get_node_or_null("HUDLayer")
	if hud:
		hud.hide()
		# Limpiamos el quiz abierto si lo hay
		var right_vbox = hud.get_node_or_null("UIRoot/RightPanel/RightVBox")
		if right_vbox:
			for child in right_vbox.get_children():
				child.queue_free()
	
	# 2. Le decimos al GameManager que limpie su estado y oculte StartUI si está abierta
	game_manager.reset_game()
	if game_manager.canvas_layer:
		for child in game_manager.canvas_layer.get_children():
			child.queue_free() # Matamos la StartUI (pantalla de nombres)
			
	# Detener la música si volvemos al menú
	if bgm_player and bgm_player.playing:
		bgm_player.stop()
	
	# 3. Volvemos a instanciar el MainMenu original
	var menu_layer = get_node_or_null("MenuLayer")
	if not menu_layer:
		menu_layer = CanvasLayer.new()
		menu_layer.name = "MenuLayer"
		menu_layer.layer = 50
		add_child(menu_layer)
	else:
		for child in menu_layer.get_children():
			child.queue_free() # Limpieza por las dudas
		
	main_menu = load("res://src/Presentation/MainMenu.gd").new()
	menu_layer.add_child(main_menu)
	
	# Reconectamos las señales esenciales del menú
	main_menu.start_requested.connect(_on_start_requested)
	main_menu.custom_theme_changed.connect(game_manager.set_visual_theme)
	main_menu.custom_theme_changed.connect(board_view.apply_theme) # <-- Reconectado
	main_menu.difficulty_changed.connect(game_manager.set_difficulty_mode)
	main_menu.topic_changed.connect(_on_topic_changed)
	
	# 4. Aseguramos que la imagen de fondo vuelva al estado de menú si es que cambia
	var bg_layer = get_node_or_null("BackgroundLayer")
	if bg_layer:
		var game_bg = bg_layer.get_child(0)
		if game_bg:
			game_bg.hide() # Ocultamos el fondo del juego para que se vea el del MainMenu
			
	# Detener la música si volvemos al menú
	if bgm_player and bgm_player.playing:
		bgm_player.stop()

func _create_ui_containers():
	var ui_root = HBoxContainer.new()
	ui_root.name = "UIRoot"
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.alignment = BoxContainer.ALIGNMENT_CENTER 
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE 
	
	# Le damos aire a toda la UI (20px de margen a los costados)
	ui_root.add_theme_constant_override("separation", 20) 

	var style_empty = StyleBoxEmpty.new()
	style_empty.content_margin_left = 0
	style_empty.content_margin_right = 0
	style_empty.content_margin_top = 0
	style_empty.content_margin_bottom = 0

	var left_panel = PanelContainer.new()
	left_panel.name = "LeftPanel"
	left_panel.custom_minimum_size.x = LEFT_PANEL_WIDTH
	left_panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN 
	left_panel.size_flags_vertical = Control.SIZE_FILL # <-- Ocupa toda la altura
	left_panel.add_theme_stylebox_override("panel", style_empty)

	var left_vbox = VBoxContainer.new()
	left_vbox.name = "LeftVBox"
	left_vbox.alignment = BoxContainer.ALIGNMENT_CENTER # Centra Verticalmente
	left_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL # OBLIGATORIO PARA QUE ALIGNMENT_CENTER FUNCIONE
	left_panel.add_child(left_vbox)

	# El Spacer empuja los paneles a los extremos
	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	var right_panel = PanelContainer.new()
	right_panel.name = "RightPanel"
	right_panel.custom_minimum_size.x = RIGHT_PANEL_WIDTH
	right_panel.size_flags_horizontal = Control.SIZE_SHRINK_END 
	right_panel.size_flags_vertical = Control.SIZE_FILL # Ocupa toda la altura
	right_panel.add_theme_stylebox_override("panel", style_empty)
	
	var right_vbox = VBoxContainer.new()
	right_vbox.name = "RightVBox"
	right_vbox.alignment = BoxContainer.ALIGNMENT_CENTER # Centra Verticalmente
	right_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL # OBLIGATORIO PARA QUE ALIGNMENT_CENTER FUNCIONE
	right_panel.add_child(right_vbox)

	ui_root.add_child(left_panel)
	ui_root.add_child(spacer) # El espacio vacío en el medio
	ui_root.add_child(right_panel)
	
	return ui_root
