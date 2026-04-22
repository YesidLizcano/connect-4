class_name IdeUI
extends ColorRect

signal challenge_completed(success: bool)

var instructions_label: RichTextLabel
var code_editor: CodeEdit
var console_output: RichTextLabel
var time_label: Label

var _challenge_data: Dictionary

func _ready():
	# Hacemos que este nodo sea el fondo negro absoluto de toda la pantalla
	color = Color(0.05, 0.05, 0.05, 1.0)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	
	# Usaremos un diseño que deje el centro libre para el tablero (opcionalmente) 
	# o que ocupe todo. Según tu pedido, mantenemos el IDE ocupando todo pero 
	# con márgenes internos centrados.
	var padding_margin = MarginContainer.new()
	padding_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	padding_margin.add_theme_constant_override("margin_left", 40)
	padding_margin.add_theme_constant_override("margin_top", 40)
	padding_margin.add_theme_constant_override("margin_right", 40)
	padding_margin.add_theme_constant_override("margin_bottom", 40)
	add_child(padding_margin)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 20)
	padding_margin.add_child(vbox)
	
	# --- ENCABEZADO ---
	var header_hbox = HBoxContainer.new()
	vbox.add_child(header_hbox)
	
	var title = Label.new()
	title.text = "⚡ MODO CONSOLA: RETO DE PODER ⚡"
	title.add_theme_font_size_override("font_size", 40)
	title.modulate = Color.CYAN
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_hbox.add_child(title)
	
	time_label = Label.new()
	time_label.add_theme_font_size_override("font_size", 36)
	time_label.modulate = Color.GREEN
	time_label.text = "Tiempo: Ilimitado"
	header_hbox.add_child(time_label)
	
	# --- INSTRUCCIONES ---
	instructions_label = RichTextLabel.new()
	instructions_label.bbcode_enabled = true
	instructions_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	instructions_label.add_theme_font_size_override("normal_font_size", 26)
	instructions_label.custom_minimum_size = Vector2(0, 80)
	vbox.add_child(instructions_label)
	
	# --- EDITOR DE CÓDIGO (EL PROTAGONISTA) ---
	code_editor = CodeEdit.new()
	code_editor.size_flags_vertical = Control.SIZE_EXPAND_FILL # Se expandirá para ocupar el espacio restante
	code_editor.custom_minimum_size = Vector2(0, 300) # Altura razonable que no empuja los botones
	
	code_editor.gutters_draw_line_numbers = true
	code_editor.indent_use_spaces = true
	code_editor.indent_size = 4
	code_editor.highlight_current_line = true
	code_editor.auto_brace_completion_enabled = true
	
	var highlighter = CodeHighlighter.new()
	highlighter.number_color = Color(0.7, 0.9, 0.6)
	highlighter.symbol_color = Color.WHITE
	highlighter.function_color = Color(0.9, 0.8, 0.4)
	highlighter.member_variable_color = Color.WHITE
	
	var color_control = Color.PINK
	for kw in ["if", "elif", "else", "for", "while", "break", "continue", "return", "yield", "try", "except", "finally", "with", "as", "pass", "match", "case"]:
		highlighter.add_keyword_color(kw, color_control)
		
	var color_def = Color.CYAN
	for kw in ["def", "class", "lambda", "global", "nonlocal", "async", "await"]:
		highlighter.add_keyword_color(kw, color_def)
		
	var color_op = Color.ORANGE
	for kw in ["and", "or", "not", "in", "is", "import", "from", "del", "assert"]:
		highlighter.add_keyword_color(kw, color_op)
		
	highlighter.add_keyword_color("True", Color.GREEN)
	highlighter.add_keyword_color("False", Color.RED)
	highlighter.add_keyword_color("None", Color.ORANGE)
	
	var color_builtin = Color(0.6, 0.6, 1.0)
	for kw in ["print", "len", "range", "enumerate", "zip", "open", "type", "str", "int", "float", "list", "dict", "set", "tuple", "bool", "super", "sorted", "sum", "min", "max"]:
		highlighter.add_keyword_color(kw, color_builtin)
	
	highlighter.add_color_region("\"", "\"", Color.LIGHT_YELLOW)
	highlighter.add_color_region("'", "'", Color.LIGHT_YELLOW)
	highlighter.add_color_region("#", "", Color.DARK_GRAY)
	
	code_editor.syntax_highlighter = highlighter
	code_editor.add_theme_font_size_override("font_size", 22) # Letra normal/cómoda
	code_editor.add_theme_color_override("font_color", Color.WHITE)
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.08, 0.12, 1) # Un azul muy oscuro estilo VS Code
	code_editor.add_theme_stylebox_override("normal", style)
	
	vbox.add_child(code_editor)
	
	# --- BOTONERA Y CONSOLA INFERIOR ---
	var bottom_hbox = HBoxContainer.new()
	bottom_hbox.add_theme_constant_override("separation", 20)
	bottom_hbox.size_flags_vertical = Control.SIZE_SHRINK_END # Asegurar que se quede abajo pero visible
	vbox.add_child(bottom_hbox)
	
	var btn_run = Button.new()
	btn_run.text = " ▶ EJECUTAR "
	btn_run.add_theme_font_size_override("font_size", 22)
	btn_run.modulate = Color.GREEN
	btn_run.custom_minimum_size = Vector2(250, 60) # Botón proporcionado
	btn_run.pressed.connect(_on_run_pressed)
	bottom_hbox.add_child(btn_run)
	
	console_output = RichTextLabel.new()
	console_output.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	console_output.custom_minimum_size = Vector2(0, 60)
	console_output.bbcode_enabled = true
	console_output.text = "\n[color=gray]> Esperando ejecución...[/color]"
	
	# Fondo para la consola simulando una terminal
	var console_bg = PanelContainer.new()
	console_bg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var console_style = StyleBoxFlat.new()
	console_style.bg_color = Color.BLACK
	console_bg.add_theme_stylebox_override("panel", console_style)
	console_bg.add_child(console_output)
	
	bottom_hbox.add_child(console_bg)

func setup(challenge: Dictionary):
	_challenge_data = challenge
	var title_text = challenge.get("title", "Reto")
	instructions_label.text = "[b]" + title_text + "[/b]\n" + challenge.get("instructions", "Resuelve el problema.")
	
	if challenge.has("hint"):
		instructions_label.text += "\n[color=gray]Pista: " + challenge.get("hint") + "[/color]"
	
	var loaded_code = challenge.get("initial_code", challenge.get("base_code", ""))
	code_editor.text = loaded_code
	code_editor.grab_focus()

func _validate_code(user_code: String, correct_code: String) -> bool:
	var clean_user = user_code.replace(" ", "").replace("\t", "").replace("\r", "").strip_edges()
	var clean_correct = correct_code.replace(" ", "").replace("\t", "").replace("\r", "").strip_edges()
	return clean_user == clean_correct

func _on_run_pressed():
	var user_code = code_editor.text.strip_edges()
	var correct_code = _challenge_data.get("correct_code", "").strip_edges()
	
	var success = _validate_code(user_code, correct_code)
	
	if success:
		console_output.text = "\n[color=green]> ✔ Ejecución exitosa. ¡Código validado![/color]"
		await get_tree().create_timer(1.5).timeout
		challenge_completed.emit(true)
		queue_free()
	else:
		console_output.text = "\n[color=red]> ✖ Error: El código no es correcto.[/color]"
		await get_tree().create_timer(2.0).timeout
		challenge_completed.emit(false)
		queue_free()

func _on_timeout():
	console_output.text = "[color=red]✖ ¡Tiempo Agotado![/color]"
	await get_tree().create_timer(1.5).timeout
	challenge_completed.emit(false)
	queue_free()
