extends Node2D

const LEFT_PANEL_WIDTH = 300
const RIGHT_PANEL_WIDTH = 300


@onready var game_manager = get_node_or_null("GameManager")
@onready var board_view = get_node_or_null("BoardView2D")

var main_menu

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
	main_menu.custom_theme_changed.connect(board_view.apply_theme)
	main_menu.difficulty_changed.connect(game_manager.set_difficulty_mode)
	main_menu.topic_changed.connect(_on_topic_changed)

	# --- Conexiones del Juego ---
	game_manager.connect_board_view(board_view)
	
	var hud_layer = CanvasLayer.new()
	hud_layer.hide() 
	hud_layer.name = "HUDLayer"
	hud_layer.layer = 10 
	add_child(hud_layer)
	
	var ui_root = _create_ui_containers()
	hud_layer.add_child(ui_root)
	
	var streak_bar = StreakBar.new()
	var left_panel = ui_root.get_node("LeftPanel")
	left_panel.add_child(streak_bar)
	
	game_manager.connect_streak_bar(streak_bar)
	game_manager.turn_changed.connect(streak_bar.on_turn_changed)
	game_manager.quiz_ui_created.connect(_on_quiz_ui_created)
	
	var repo = QuestionRepo.new()
	var path = "res://quiz_questions.json"
	game_manager.quiz_service = QuizService.new(repo, path)
	print("--- MAIN READY ---")

func _on_quiz_ui_created(quiz_instance: QuizUI):
	var hud = get_node_or_null("HUDLayer")
	if hud:
		var right_panel = hud.get_node_or_null("UIRoot/RightPanel")
		if right_panel:
			right_panel.add_child(quiz_instance)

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
		
	board_view.show() 
	
	var hud = get_node_or_null("HUDLayer")
	if hud:
		hud.show()
		# Align board view with the center panel
		var center_panel = hud.get_node_or_null("UIRoot/CenterPanel")
		if center_panel:
			await get_tree().process_frame # Wait one frame for containers to settle
			var center_pos = center_panel.get_global_rect().get_center()
			board_view.global_position = center_pos - board_view.get_rect().size / 2
			
	game_manager.start_new_game() 

func _create_ui_containers():
	var ui_root = HBoxContainer.new()
	ui_root.name = "UIRoot"
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ui_root.size_flags_vertical = Control.SIZE_EXPAND_FILL

	var left_panel = PanelContainer.new()
	left_panel.name = "LeftPanel"
	left_panel.custom_minimum_size.x = LEFT_PANEL_WIDTH
	left_panel.size_flags_horizontal = Control.SHRINK_BEGIN

	var center_panel = CenterContainer.new()
	center_panel.name = "CenterPanel"
	center_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	var right_panel = PanelContainer.new()
	right_panel.name = "RightPanel"
	right_panel.custom_minimum_size.x = RIGHT_PANEL_WIDTH
	right_panel.size_flags_horizontal = Control.SHRINK_END

	ui_root.add_child(left_panel)
	ui_root.add_child(center_panel)
	ui_root.add_child(right_panel)
	
	return ui_root

