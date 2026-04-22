class_name QuizUI
extends Control

signal answer_selected(is_correct: bool)
signal timeout_reached()

signal change_question_requested()
signal fifty_fifty_requested()
signal call_friend_requested()

var question_label: Label
var options_container: VBoxContainer
var time_label: Label
var quiz_timer: Timer

var btn_change: Button
var btn_fifty: Button
var btn_call: Button

var call_timer: Timer
var call_status_label: Label
var is_calling: bool = false
var paused_time: float = 0.0
var call_time_bonus: float = 0.0

var call_actions_hbox: HBoxContainer
var btn_answer: Button
var btn_decline: Button
var call_attempts: int = 1

var _current_question: Dictionary

func _ready():
	set_anchors_preset(Control.PRESET_FULL_RECT)
	
	var margin = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 910) # A la DERECHA del tablero
	margin.add_theme_constant_override("margin_top", 100)
	margin.add_theme_constant_override("margin_right", 30) # Espacio pequeño al borde derecho
	margin.add_theme_constant_override("margin_bottom", 30)
	add_child(margin)

	var main_vbox = VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 20)
	margin.add_child(main_vbox)
	
	# Timer Visual Label
	time_label = Label.new()
	time_label.add_theme_font_size_override("font_size", 30)
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	time_label.modulate = Color(1, 0.5, 0) # Naranja
	main_vbox.add_child(time_label)
	
	# Powerups HBox
	var powerups_hbox = HBoxContainer.new()
	powerups_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	powerups_hbox.add_theme_constant_override("separation", 10)
	main_vbox.add_child(powerups_hbox)

	btn_change = Button.new()
	btn_change.text = "🔄 Cambiar Pregunta"
	btn_change.pressed.connect(func(): change_question_requested.emit())
	powerups_hbox.add_child(btn_change)

	btn_fifty = Button.new()
	btn_fifty.text = "⚖️ 50:50"
	btn_fifty.pressed.connect(func(): fifty_fifty_requested.emit())
	powerups_hbox.add_child(btn_fifty)

	btn_call = Button.new()
	btn_call.text = "📞 Llamar Amigo"
	btn_call.pressed.connect(func(): call_friend_requested.emit())
	powerups_hbox.add_child(btn_call)
	
	# Call Status Label
	call_status_label = Label.new()
	call_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	call_status_label.modulate = Color.GREEN
	main_vbox.add_child(call_status_label)
	
	# Call Actions HBox (Answer / Decline)
	call_actions_hbox = HBoxContainer.new()
	call_actions_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	call_actions_hbox.add_theme_constant_override("separation", 20)
	call_actions_hbox.hide()
	main_vbox.add_child(call_actions_hbox)
	
	btn_answer = Button.new()
	btn_answer.text = "✅ Contestar"
	btn_answer.modulate = Color.GREEN
	btn_answer.pressed.connect(_on_answer_pressed)
	call_actions_hbox.add_child(btn_answer)
	
	btn_decline = Button.new()
	btn_decline.text = "❌ No Contestar"
	btn_decline.modulate = Color.RED
	btn_decline.pressed.connect(_on_decline_pressed)
	call_actions_hbox.add_child(btn_decline)
	
	# Call Timer Node
	call_timer = Timer.new()
	call_timer.one_shot = true
	add_child(call_timer)
	call_timer.timeout.connect(_on_call_timeout)
	
	question_label = Label.new()
	question_label.add_theme_font_size_override("font_size", 20)
	question_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	question_label.custom_minimum_size = Vector2(200, 0)
	question_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	main_vbox.add_child(question_label)
	
	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 200) # Un espacio mínimo para las opciones
	main_vbox.add_child(scroll)
	
	options_container = VBoxContainer.new()
	options_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	options_container.add_theme_constant_override("separation", 10)
	scroll.add_child(options_container)
	
	# Godot Timer Node
	quiz_timer = Timer.new()
	quiz_timer.one_shot = true
	add_child(quiz_timer)
	quiz_timer.timeout.connect(_on_timeout)

func _process(_delta):
	if is_calling:
		var call_time = ceil(call_timer.time_left)
		time_label.text = "Consulta: " + str(call_time) + "s"
		time_label.modulate = Color.GREEN
	elif not quiz_timer.is_stopped():
		var time_left = ceil(quiz_timer.time_left)
		time_label.text = "Tiempo: " + str(time_left) + "s"
		
		# Cambiar color si queda poco tiempo (ej: menos de 5s)
		if time_left <= 5:
			time_label.modulate = Color.RED
		else:
			time_label.modulate = Color(1, 0.5, 0)

# Setup the UI with a question dictionary from QuizService, time limit, and available powerups
func setup(question: Dictionary, time_limit: int, available_powerups: Dictionary):
	if available_powerups.get("change_question", 0) <= 0: btn_change.disabled = true
	if available_powerups.get("fifty_fifty", 0) <= 0: btn_fifty.disabled = true
	if available_powerups.get("call_friend", 0) <= 0: btn_call.disabled = true
	
	update_question(question, time_limit)

func update_question(new_question: Dictionary, time_limit: int):
	_current_question = new_question
	question_label.text = new_question["question"]
	
	# Configure and start timer
	time_label.text = "Tiempo: " + str(time_limit) + "s"
	quiz_timer.start(time_limit)
	
	# Clear existing option buttons
	for child in options_container.get_children():
		child.queue_free()
	
	# Create buttons for options dynamically
	if new_question.has("options"):
		for i in range(new_question["options"].size()):
			var button = Button.new()
			button.text = new_question["options"][i]
			button.pressed.connect(_on_option_pressed.bind(i))
			options_container.add_child(button)

func disable_powerup(p_name: String):
	if p_name == "change_question": btn_change.disabled = true
	if p_name == "fifty_fifty": btn_fifty.disabled = true
	if p_name == "call_friend": btn_call.disabled = true

func get_current_question() -> Dictionary:
	return _current_question

func apply_fifty_fifty(to_remove_indices: Array, time_bonus: float):
	var children = options_container.get_children()
	for idx in to_remove_indices:
		if idx < children.size():
			children[idx].disabled = true
			children[idx].text = "--- Eliminada ---"
	
	var current_time = quiz_timer.time_left
	if current_time > 0:
		quiz_timer.start(current_time + time_bonus)

func start_call_friend(time_bonus: float):
	call_time_bonus = time_bonus
	paused_time = quiz_timer.time_left
	quiz_timer.stop()
	
	is_calling = true
	btn_change.disabled = true
	btn_fifty.disabled = true
	
	for child in options_container.get_children():
		child.disabled = true
		
	call_attempts = 1
	call_status_label.text = "¿El otro jugador contesta la llamada? (Intento 1)"
	call_actions_hbox.show()

func _on_answer_pressed():
	call_actions_hbox.hide()
	call_status_label.text = "¡Conectado! El amigo está analizando la pregunta..."
	call_timer.start(30.0)

func _on_decline_pressed():
	if call_attempts == 1:
		call_attempts = 2
		call_status_label.text = "No contestó. ¿Reintentar llamada? (Intento 2)"
	else:
		call_actions_hbox.hide()
		call_status_label.text = "Llamada fallida. Regresando a la pregunta..."
		var timer = get_tree().create_timer(1.5)
		timer.timeout.connect(_fail_call)

func _fail_call():
	is_calling = false
	call_status_label.text = ""
	# Re-enable valid options
	for child in options_container.get_children():
		if "Eliminada" not in child.text:
			child.disabled = false
	quiz_timer.start(paused_time) # Se regresa sin bono de tiempo

func _on_call_timeout():
	is_calling = false
	call_status_label.text = "Llamada finalizada. +" + str(snapped(call_time_bonus, 0.1)) + "s de bono."
	
	# Re-enable valid options
	for child in options_container.get_children():
		if "Eliminada" not in child.text:
			child.disabled = false
			
	quiz_timer.start(paused_time + call_time_bonus)

func _on_option_pressed(index: int):
	quiz_timer.stop() # Parar el tiempo al responder
	var is_correct = (index == _current_question.get("correct_index", -1))
	answer_selected.emit(is_correct)
	queue_free() # Clean up UI after answer

func _on_timeout():
	print("¡Tiempo agotado!")
	timeout_reached.emit()
	queue_free()
