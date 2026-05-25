class_name QuizUI
extends MarginContainer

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

var call_actions_hbox: VBoxContainer
var btn_answer: Button
var btn_decline: Button
var btn_end_call: Button
var call_attempts: int = 1

var _current_question: Dictionary

func _style_button(btn: Button):
	btn.add_theme_font_size_override("font_size", 18)
	btn.add_theme_color_override("font_color", Color("#FFFFFF")) # Texto blanco puro
	
	# Estilo Glassmorphism
	var style = StyleBoxFlat.new()
	style.bg_color = Color("#52D3D8")
	style.bg_color.a = 100.0 / 255.0 # Transparencia Glass
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color("#B9EDDD")
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_left = 12
	style.corner_radius_bottom_right = 12
	style.expand_margin_left = 3
	style.expand_margin_right = 3
	style.expand_margin_top = 3
	style.expand_margin_bottom = 3 # Glow effect
	btn.add_theme_stylebox_override("normal", style)
	
	# Variante más brillante para el hover
	var style_hover = style.duplicate()
	style_hover.bg_color.a = 150.0 / 255.0
	btn.add_theme_stylebox_override("hover", style_hover)
	
	# Variante hundida para el click
	var style_pressed = style.duplicate()
	style_pressed.bg_color.a = 200.0 / 255.0
	style_pressed.expand_margin_left = 1
	style_pressed.expand_margin_right = 1
	style_pressed.expand_margin_top = 1
	style_pressed.expand_margin_bottom = 1 # Se hunde el glow
	btn.add_theme_stylebox_override("pressed", style_pressed)
	
	# Variante opaca para el disabled
	var style_disabled = style.duplicate()
	style_disabled.bg_color = Color(0.5, 0.5, 0.5, 0.2)
	style_disabled.border_color = Color(0.7, 0.7, 0.7, 0.3)
	btn.add_theme_stylebox_override("disabled", style_disabled)

func _ready():
	# Hacemos que el QuizUI se expanda para llenar el panel horizontalmente
	self.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	self.size_flags_vertical = 0 # DEJA QUE SU PADRE LO CENTRE
	
	# Agregamos márgenes internos para simetría con el panel izquierdo
	add_theme_constant_override("margin_left", 30)
	add_theme_constant_override("margin_right", 30)
	add_theme_constant_override("margin_top", 20)
	add_theme_constant_override("margin_bottom", 20)
	
	var main_vbox = VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 20)
	add_child(main_vbox)
	
	# Timer Visual Label
	var shadow_color = Color("#000000")
	var shadow_offset = Vector2(2, 2)
	
	time_label = Label.new()
	time_label.add_theme_font_size_override("font_size", 30)
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	time_label.add_theme_color_override("font_color", Color("#FF9F29")) # Naranja pedido
	time_label.add_theme_color_override("font_shadow_color", shadow_color)
	time_label.add_theme_constant_override("shadow_offset_x", shadow_offset.x)
	time_label.add_theme_constant_override("shadow_offset_y", shadow_offset.y)
	main_vbox.add_child(time_label)
	
	# Powerups VBox (Apilados para que no ensanchen el panel)
	var powerups_container = VBoxContainer.new()
	powerups_container.alignment = BoxContainer.ALIGNMENT_CENTER
	powerups_container.add_theme_constant_override("separation", 10)
	main_vbox.add_child(powerups_container)

	btn_change = Button.new()
	btn_change.text = "🔄 Cambiar Pregunta"
	_style_button(btn_change)
	btn_change.pressed.connect(func(): change_question_requested.emit())
	powerups_container.add_child(btn_change)

	btn_fifty = Button.new()
	btn_fifty.text = "⚖️ 50:50"
	_style_button(btn_fifty)
	btn_fifty.pressed.connect(func(): fifty_fifty_requested.emit())
	powerups_container.add_child(btn_fifty)

	btn_call = Button.new()
	btn_call.text = "📞 Llamar Amigo"
	_style_button(btn_call)
	btn_call.pressed.connect(func(): call_friend_requested.emit())
	powerups_container.add_child(btn_call)
	
	# Call Status Label
	call_status_label = Label.new()
	call_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	call_status_label.add_theme_color_override("font_color", Color("#50C878")) # Verde claro legible (Esmeralda)
	call_status_label.add_theme_color_override("font_shadow_color", Color("#000000", 0.8))
	call_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	call_status_label.custom_minimum_size = Vector2(150, 0) # Forzar que se envuelva el texto en lugar de expandir el panel
	main_vbox.add_child(call_status_label)
	
	# Call Actions VBox (Answer / Decline) - Apilados para no ensanchar
	call_actions_hbox = VBoxContainer.new()
	call_actions_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	call_actions_hbox.add_theme_constant_override("separation", 10)
	call_actions_hbox.hide()
	main_vbox.add_child(call_actions_hbox)
	
	btn_answer = Button.new()
	btn_answer.text = "✅ Contestar"
	btn_answer.modulate = Color("#50c878") # Verde esmeralda
	btn_answer.pressed.connect(_on_answer_pressed)
	call_actions_hbox.add_child(btn_answer)
	
	btn_decline = Button.new()
	btn_decline.text = "❌ No Contestar"
	btn_decline.modulate = Color("#cc0022") # Rojo rubí
	btn_decline.pressed.connect(_on_decline_pressed)
	call_actions_hbox.add_child(btn_decline)
	
	btn_end_call = Button.new()
	btn_end_call.text = "⏹️ Terminar Llamada"
	btn_end_call.modulate = Color("#ffaa00")
	btn_end_call.pressed.connect(_on_end_call_pressed)
	btn_end_call.hide()
	main_vbox.add_child(btn_end_call)
	
	# Call Timer Node
	call_timer = Timer.new()
	call_timer.one_shot = true
	add_child(call_timer)
	call_timer.timeout.connect(_on_call_timeout)
	
	question_label = Label.new()
	question_label.add_theme_font_size_override("font_size", 20)
	question_label.add_theme_color_override("font_color", Color("#FFFFFF")) # Blanco puro para alto contraste
	question_label.add_theme_color_override("font_shadow_color", Color("#000000"))
	question_label.add_theme_constant_override("shadow_offset_x", 2)
	question_label.add_theme_constant_override("shadow_offset_y", 2)
	question_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	question_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	question_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	main_vbox.add_child(question_label)
	
	options_container = VBoxContainer.new()
	options_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	options_container.add_theme_constant_override("separation", 10)
	main_vbox.add_child(options_container) # Se agrega directo al VBox principal, sin Scroll
	
	# Godot Timer Node
	quiz_timer = Timer.new()
	quiz_timer.one_shot = true
	add_child(quiz_timer)
	quiz_timer.timeout.connect(_on_timeout)

func _process(_delta):
	if is_calling:
		var call_time = ceil(call_timer.time_left)
		time_label.text = "Consulta: " + str(call_time) + "s"
		time_label.add_theme_color_override("font_color", Color("#50C878")) # Verde claro legible (Esmeralda)
	elif not quiz_timer.is_stopped():
		var time_left = ceil(quiz_timer.time_left)
		time_label.text = "Tiempo: " + str(time_left) + "s"
		
		# Cambiar color si queda poco tiempo (ej: menos de 5s)
		if time_left <= 5:
			time_label.add_theme_color_override("font_color", Color("#cc0022")) # Rojo
		else:
			time_label.add_theme_color_override("font_color", Color("#FF9F29")) # Naranja pedido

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
			button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART # Que los botones también bajen de línea
			button.custom_minimum_size = Vector2(100, 50) # Altura mínima para que el texto respire
			_style_button(button)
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
	
	btn_change.hide()
	btn_fifty.hide()
	btn_call.hide()
	
	for child in options_container.get_children():
		child.disabled = true
	
	call_attempts = 1
	call_status_label.text = "¿El otro jugador contesta la llamada? (Intento 1)"
	call_actions_hbox.show()

func _on_answer_pressed():
	call_actions_hbox.hide()
	btn_end_call.show()
	call_status_label.text = "¡Conectado! El amigo está analizando la pregunta..."
	call_timer.start(30.0)

func _on_end_call_pressed():
	call_timer.stop()
	_on_call_timeout()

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
	
	btn_change.show()
	btn_fifty.show()
	btn_call.show()
	
	# Re-enable valid options
	for child in options_container.get_children():
		if "Eliminada" not in child.text:
			child.disabled = false
	quiz_timer.start(paused_time) # Se regresa sin bono de tiempo

func _on_call_timeout():
	is_calling = false
	btn_end_call.hide()
	call_status_label.text = "Llamada finalizada. +" + str(snapped(call_time_bonus, 0.1)) + "s de bono."
	
	btn_change.show()
	btn_fifty.show()
	btn_call.show()
	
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
