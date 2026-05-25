class_name GameManager extends Node

var board: Board
var player1: Player
var player2: Player
var current_player: Player

var quiz_service: QuizService
var board_view: BoardView2D
var streak_bars: Array[StreakBar] = []

signal game_over(winner_id)
signal turn_changed(player, color)
signal quiz_ui_created(quiz_instance)
signal game_cancelled() # Señal para cuando el usuario se arrepiente de empezar
signal actual_game_started() # Se dispara cuando los jugadores dan a ¡A JUGAR!

var start_ui_scene = preload("res://src/Presentation/StartUI.tscn")
var canvas_layer: CanvasLayer

var extra_turn_active = false
var pending_column: int = -1
var is_powerup_phase: bool = false
var selected_superpower: String = ""
var pending_action: String = ""
var blocked_column: int = -1
var blocked_by_player: int = -1
var difficulty_mode: String = "mixed" # mixed, easy, medium, hard
var visual_theme: String = "arcane" # Tema por defecto
var current_topic_path: String = "res://quiz_questions.json" # Tema por defecto

func get_player_color(player_id: int) -> Color:
	match visual_theme:
		"stellar":
			return Color("#0033cc") if player_id == 1 else Color("#9900ff") # Zafiro y Amatista
		"emerald":
			return Color("#00ff66") if player_id == 1 else Color("#ff3300") # Jade y Fuego
		"arcane", _:
			return Color("#cc0022") if player_id == 1 else Color("#ffb700") # Rubí y Ámbar (Default)

	var current_topic_path = "" # Variable para saber el tema actual

func set_visual_theme(theme_id: String):
	visual_theme = theme_id
	print("Tema visual cambiado a: ", theme_id)

func set_topic(path: String):
	current_topic_path = path
	print("Banco de preguntas cambiado a: ", path)

func _ready():
	print("¡GameManager se inicializo correctamente!")
	board = Board.new()
	
	# Connect game_over signal to handle UI
	game_over.connect(_on_game_over)
	
	# YA NO INICIAMOS AUTOMÁTICAMENTE, ESPERAMOS AL MENÚ
	#_show_start_ui()

func start_new_game():
	_show_start_ui()

func set_difficulty_mode(mode: String):
	difficulty_mode = mode
	print("Dificultad cambiada a: ", mode)

func _show_start_ui():
	if not canvas_layer:
		canvas_layer = CanvasLayer.new()
		canvas_layer.layer = 100 
		add_child(canvas_layer)
	
	if canvas_layer.get_child_count() > 0:
		for child in canvas_layer.get_children():
			child.queue_free()
	
	# Cargamos el SCRIPT directamente, saltándonos el .tscn
	var start_ui_script = load("res://src/Presentation/StartUI.gd")
	var start_ui_instance = start_ui_script.new()
	canvas_layer.add_child(start_ui_instance)
	start_ui_instance.start_game.connect(_on_start_game)
	start_ui_instance.back_requested.connect(func(): game_cancelled.emit())

func _on_start_game(name1: String, name2: String):
	print("recibiendo nombres")
	player1 = Player.new(1, name1)
	player2 = Player.new(2, name2)
	current_player = player1
	
	# --- Lógica de activación de Superpoderes ---
	var powerups_are_on = (current_topic_path == "res://quiz_questions.json")
	
	# Enviamos los nombres y el estado de los poderes a las barras de racha
	if streak_bars.size() > 0:
		for bar in streak_bars:
			if bar.has_method("set_powerups_enabled"):
				bar.set_powerups_enabled(powerups_are_on)
			if bar.has_method("setup_players"):
				var c1 = get_player_color(1)
				var c2 = get_player_color(2)
				bar.setup_players(player1.player_name, player2.player_name, c1, c2)
	
	# Emitimos que cambió el turno para actualizar la UI desde el inicio
	turn_changed.emit(current_player, get_player_color(current_player.id))
	
	# Despausar el tablero de forma segura (para evitar clics residuales del botón "A JUGAR")
	if board_view:
		board_view.set_deferred("is_paused", false)
		
	actual_game_started.emit()
		
	print("Game started with players: ", player1.player_name, " and ", player2.player_name)

func connect_board_view(view: BoardView2D):
	board_view = view
	board_view.column_selected.connect(play_turn)

func connect_streak_bar(bar: StreakBar):
	if not streak_bars.has(bar):
		streak_bars.append(bar)
		bar.superpower_selected.connect(_on_superpower_selected)

func reset_game():
	board.reset() # CAMBIÉ ESTO PARA NO RE-CREAR EL TABLERO, SINO VACIAR EL EXISTENTE
	
	if player1:
		player1.power_points = 0
		player1.chips_placed = 0
	if player2:
		player2.power_points = 0
		player2.chips_placed = 0
		
	extra_turn_active = false
	is_powerup_phase = false
	pending_action = ""
	pending_column = -1
	blocked_column = -1
	blocked_by_player = -1
	current_player = player1
	# Clear the board view as well
	if board_view:
		for child in board_view.get_children():
			if child is BoardView2D.Chip:
				child.queue_free()
		# Al reiniciar, el tablero vuelve a estar activo
		board_view.clear_blocked_column()
		board_view.is_paused = false
		
	# FORZAR limpieza de cualquier UI de retos restante (Quiz/IDE)
	quiz_ui_created.emit(null)
	if canvas_layer:
		for child in canvas_layer.get_children():
			child.queue_free()
			
	if streak_bars.size() > 0:
		for bar in streak_bars:
			bar.update_points(1, 0)
			bar.update_points(2, 0)
			bar.update_powerups_state(false)
	
	# Solo emitimos la señal si el juego se había iniciado y hay jugadores
	if current_player:
		turn_changed.emit(current_player, get_player_color(current_player.id))
	print("Game reset.")

func _on_game_over(winner_id: int):
	var result_ui = ResultUI.new()
	
	if not canvas_layer:
		canvas_layer = CanvasLayer.new()
		canvas_layer.layer = 100
		add_child(canvas_layer)
		
	canvas_layer.add_child(result_ui)
	
	var winner_name = "Draw"
	if winner_id == 1:
		winner_name = player1.player_name
	elif winner_id == 2:
		winner_name = player2.player_name
	
	result_ui.setup(winner_name)
	result_ui.restart_requested.connect(reset_game)
	result_ui.main_menu_requested.connect(func(): game_cancelled.emit())

func play_turn(column: int):
	# Si no se ha iniciado el juego (current_player es nulo), ignorar el clic
	if current_player == null:
		print("El juego aún no ha iniciado.")
		return

	if pending_action == "eliminar":
		if column == blocked_column:
			print("¡No puedes eliminar fichas de una columna bloqueada!")
			return
			
		if board.remove_chip(column):
			board_view.remove_top_chip_visual(column)
			print("Ficha eliminada de la columna ", column)
			pending_action = ""
			_switch_turn()
		else:
			print("Columna vacía, elige otra.")
		return

	if pending_action == "bloquear":
		if column == blocked_column:
			print("¡Esta columna ya se encuentra bloqueada! Elige otra.")
			return
			
		blocked_column = column
		blocked_by_player = current_player.id
		if board_view:
			board_view.set_blocked_column(column)
		print("Columna ", column, " bloqueada.")
		pending_action = ""
		_switch_turn()
		return

	if column == blocked_column:
		print("¡Esta columna está bloqueada temporalmente!")
		return

	if not board.can_place(column):
		print("Columna llena, intenta en otra.")
		return

	# Nuevo flujo: si los botones estaban en rojo (6 puntos) y el jugador decidió hacer clic en una columna normal
	if current_player.power_points >= 6:
		print("El jugador ignoró los superpoderes. Turno normal y pierde los puntos.")
		current_player.power_points = 0
		if streak_bars.size() > 0:
			for bar in streak_bars:
				bar.update_points(current_player.id, 0)
				bar.update_powerups_state(false)

	print("GameManager recibió clic en la columna: ", column)
	
	# Trigger quiz before every turn
	pending_column = column # LO PONEMOS ANTES DEL TRIGGER PARA QUE NO SE PIERDA
	_trigger_quiz(current_player)

func on_quiz_completed(correct: bool):
	if board_view:
		board_view.is_paused = false
	
	if correct:
		print("Correct! Placing chip.")
		
		# Aumentar progreso de fichas y nivel
		current_player.chips_placed += 1
		var diff_level = current_player.get_difficulty_level()
		print(current_player.player_name, " ahora tiene ", current_player.chips_placed, " fichas. Nivel: ", current_player.get_difficulty_name())
		
		# Actualizar el texto del nivel en la UI inmediatamente
		if streak_bars.size() > 0:
			var p_color = get_player_color(current_player.id)
			for bar in streak_bars:
				bar.on_turn_changed(current_player, p_color)
		
		# Agregar XP según la dificultad de la pregunta contestada
		var trigger_ide = current_player.add_power_points(diff_level)
		
		if streak_bars.size() > 0:
			for bar in streak_bars:
				bar.update_points(current_player.id, current_player.power_points)
		
		# Ya NO lanzamos superpoderes inmediatamente. Solo colocamos ficha y pasamos turno.
		if trigger_ide:
			print("¡XP máxima alcanzada para ", current_player.player_name, ". El poder estará disponible en su próximo turno.")
		
		_place_chip_in_board(pending_column, true) # True = Cambiar de turno automáticamente
	else:
		print("Incorrect! Turn lost. Nivel se mantiene en ", current_player.get_difficulty_name())
		current_player.power_points = 0
		current_player.inventory -= 1 # Se pierde la ficha del inventario
		if streak_bars.size() > 0:
			for bar in streak_bars:
				bar.update_points(current_player.id, 0)
				bar.update_powerups_state(false)
		_switch_turn()

func _on_quiz_timeout():
	print("El jugador no respondió a tiempo. Se asume como fallo y se pierde una ficha.")
	on_quiz_completed(false)

func _switch_turn():
	current_player = player2 if current_player == player1 else player1
	
	if current_player.id == blocked_by_player:
		blocked_column = -1
		blocked_by_player = -1
		if board_view:
			board_view.clear_blocked_column()
			
	turn_changed.emit(current_player, get_player_color(current_player.id))

func _place_chip_in_board(column: int, auto_switch_turn: bool = true):
	var row = board.place_chip(column, current_player.id)
	if row != -1:
		# Obtenemos el color dinámico según el tema
		var color = get_player_color(current_player.id)
		board_view.drop_chip_animation(column, row, color)
		
		var winner = board.check_winner()
		if winner != 0:
			if board_view:
				board_view.is_paused = true
			if streak_bars.size() > 0:
				for bar in streak_bars:
					bar.update_powerups_state(false)
			game_over.emit(winner)
		else:
			if auto_switch_turn:
				if extra_turn_active:
					extra_turn_active = false
					turn_changed.emit(current_player, get_player_color(current_player.id))
				else:
					_switch_turn()

func _on_superpower_selected(power: String):
	if current_player.power_points >= 6:
		selected_superpower = power
		_trigger_ide_challenge()

func _trigger_ide_challenge():
	var challenge = quiz_service.get_ide_challenge()
	
	if challenge.is_empty():
		print("¡No quedan retos! Obtienes el poder automáticamente.")
		_on_ide_completed(true)
		return
	
	# OCULTAMOS EL JUEGO PRINCIPAL PARA SIMULAR CAMBIO DE ESCENA
	if board_view:
		board_view.hide()
		board_view.is_paused = true
	if streak_bars.size() > 0:
		for bar in streak_bars:
			bar.hide()
	
	var ide_ui = load("res://src/Presentation/IdeUI.gd").new() 
	
	if not canvas_layer:
		canvas_layer = CanvasLayer.new()
		canvas_layer.layer = 100
		add_child(canvas_layer)
		
	canvas_layer.add_child(ide_ui)
	ide_ui.setup(challenge)
	ide_ui.challenge_completed.connect(_on_ide_completed)

func _on_ide_completed(success: bool):
	# VOLVEMOS A MOSTRAR EL JUEGO
	if board_view:
		board_view.show()
		board_view.is_paused = false
	if streak_bars.size() > 0:
		for bar in streak_bars:
			bar.show()
		
	current_player.power_points = 0 # Siempre se resetea la XP al intentar el IDE
	if streak_bars.size() > 0:
		for bar in streak_bars:
			bar.update_points(current_player.id, 0)
			bar.update_powerups_state(false)
		
	if success:
		print("¡Reto superado! " + current_player.player_name + " ejecuta el poder: " + selected_superpower)
		if selected_superpower == "doble":
			extra_turn_active = true
			print("¡Jugador tiene turno extra por superar el IDE!")
			turn_changed.emit(current_player, get_player_color(current_player.id))
		elif selected_superpower == "eliminar":
			pending_action = "eliminar"
			print("Haz clic en una columna para eliminar la ficha superior.")
			# El turno NO cambia hasta que elimine la ficha
		elif selected_superpower == "bloquear":
			pending_action = "bloquear"
			print("Haz clic en una columna para bloquearla por un turno.")
	else:
		print("¡Reto fallido! Pierde la oportunidad de superpoder y el turno.")
		_switch_turn()

func _trigger_quiz(_player: Player):
	var difficulty = difficulty_mode
	if difficulty == "mixed":
		difficulty = _player.get_difficulty_level()
		
	var time_limit = _player.get_time_limit()
	var question = quiz_service.get_random_question(difficulty)
	
	if question.is_empty():
		# Si no hay preguntas para esa dificultad, intentamos jugar igual
		_place_chip_in_board(pending_column)
		return
	
	if board_view:
		board_view.is_paused = true
	
	var quiz_ui = QuizUI.new()
	quiz_ui_created.emit(quiz_ui)
	quiz_ui.setup(question, time_limit, _player.powerups)
	quiz_ui.answer_selected.connect(on_quiz_completed)
	quiz_ui.timeout_reached.connect(_on_quiz_timeout)
	
	# --- CONEXIÓN DE SEÑALES DE COMODINES ---
	
	quiz_ui.change_question_requested.connect(func():
		_player.powerups["change_question"] -= 1
		quiz_ui.disable_powerup("change_question")
		
		var new_q = quiz_service.get_random_question(difficulty)
		if new_q.is_empty():
			print("¡No hay más preguntas disponibles! Obtienes el pase libre.")
			quiz_ui.answer_selected.emit(true)
			quiz_ui.queue_free()
			return
		
		# Se actualiza con la misma dificultad y se reinicia el tiempo límite original
		quiz_ui.update_question(new_q, time_limit)
	)
	
	quiz_ui.fifty_fifty_requested.connect(func():
		_player.powerups["fifty_fifty"] -= 1
		quiz_ui.disable_powerup("fifty_fifty")
		
		var current_q = quiz_ui.get_current_question()
		var correct_idx = current_q.get("correct_index", -1)
		var options_size = current_q.get("options", []).size()
		
		var incorrects = []
		for i in range(options_size):
			if i != correct_idx:
				incorrects.append(i)
		
		incorrects.shuffle()
		var to_remove = []
		if incorrects.size() >= 2:
			to_remove = [incorrects[0], incorrects[1]]
		elif incorrects.size() == 1:
			to_remove = [incorrects[0]]
			
		var time_bonus = float(time_limit) / 3.0
		quiz_ui.apply_fifty_fifty(to_remove, time_bonus)
	)
	
	quiz_ui.call_friend_requested.connect(func():
		_player.powerups["call_friend"] -= 1
		quiz_ui.disable_powerup("call_friend")
		
		var time_bonus = float(time_limit) / 4.0
		quiz_ui.start_call_friend(time_bonus)
	)
