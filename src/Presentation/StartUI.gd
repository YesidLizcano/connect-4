class_name StartUI
extends Control

signal start_game(name1: String, name2: String)
signal back_requested() # Nueva señal para volver

var name1_input: LineEdit
var name2_input: LineEdit
var start_button: Button

func _ready():
	print("StartUI initializing...")
	
	# 1. Configuración de Base
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size = get_viewport_rect().size
	mouse_filter = Control.MOUSE_FILTER_STOP
	
	# 2. Fondo de Respaldo Negro
	var fallback = ColorRect.new()
	fallback.color = Color(0.05, 0.05, 0.05, 1.0)
	fallback.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fallback)
	
	# 3. Imagen de Fondo (Avatares) - CARGA DIRECTA
	var bg = TextureRect.new()
	var bg_path = "res://assets/start_bg.png"
	var global_path = ProjectSettings.globalize_path(bg_path)
	
	if FileAccess.file_exists(global_path):
		var img = Image.load_from_file(global_path)
		if img:
			var tex = ImageTexture.create_from_image(img)
			bg.texture = tex
			print("Imagen de fondo cargada satisfactoriamente.")
	
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	
	# 4. Estilo de los inputs (Paleta de Colores Solicitada)
	var style_empty = StyleBoxEmpty.new()
	
	# Jugador 1 (Izquierda - Cian Oscuro)
	name1_input = LineEdit.new()
	name1_input.placeholder_text = "Escribe nombre..."
	name1_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	name1_input.add_theme_font_size_override("font_size", 32)
	name1_input.add_theme_color_override("font_color", Color("#003d3d"))
	name1_input.add_theme_color_override("font_placeholder_color", Color("#003d3d", 0.5))
	name1_input.add_theme_stylebox_override("normal", style_empty)
	name1_input.add_theme_stylebox_override("focus", style_empty)
	add_child(name1_input)
	# Movido más a la izquierda (de 107 a 85)
	name1_input.position = Vector2(85, 590)
	name1_input.size = Vector2(340, 70)
	
	# Jugador 2 (Derecha - Bronce Oscuro)
	name2_input = LineEdit.new()
	name2_input.placeholder_text = "Escribe nombre..."
	name2_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	name2_input.add_theme_font_size_override("font_size", 32)
	name2_input.add_theme_color_override("font_color", Color("#4a3200"))
	name2_input.add_theme_color_override("font_placeholder_color", Color("#4a3200", 0.5))
	name2_input.add_theme_stylebox_override("normal", style_empty)
	name2_input.add_theme_stylebox_override("focus", style_empty)
	add_child(name2_input)
	# Movido un poco más a la derecha (de 775 a 790)
	name2_input.position = Vector2(790, 590)
	name2_input.size = Vector2(340, 70)
	
	# 5. Botón Iniciar (Color Azul más fuerte)
	start_button = Button.new()
	start_button.text = "¡A JUGAR!"
	start_button.add_theme_font_size_override("font_size", 30)
	var btn_style = StyleBoxFlat.new()
	btn_style.bg_color = Color(0, 0.4, 0.8, 0.6) # Azul más oscuro y saturado
	btn_style.corner_radius_top_left = 10
	btn_style.corner_radius_top_right = 10
	btn_style.corner_radius_bottom_left = 10
	btn_style.corner_radius_bottom_right = 10
	start_button.add_theme_stylebox_override("normal", btn_style)
	
	add_child(start_button)
	# Centro absoluto (600) -> 600 - (200/2) = 500
	start_button.position = Vector2(500, 600)
	start_button.size = Vector2(200, 60)
	start_button.pressed.connect(_on_start_pressed)
	
	# 6. Botón Volver (Esquina superior izquierda)
	var back_button = Button.new()
	back_button.text = "⬅ VOLVER"
	back_button.add_theme_font_size_override("font_size", 20)
	
	var back_style = StyleBoxFlat.new()
	back_style.bg_color = Color(0.1, 0.1, 0.1, 0.5) # Gris oscuro casi transparente
	back_style.corner_radius_top_left = 5
	back_style.corner_radius_top_right = 5
	back_style.corner_radius_bottom_left = 5
	back_style.corner_radius_bottom_right = 5
	back_button.add_theme_stylebox_override("normal", back_style)
	
	var back_hover = back_style.duplicate()
	back_hover.bg_color = Color(0.8, 0.2, 0.2, 0.6) # Se pone rojizo al pasar el mouse
	back_button.add_theme_stylebox_override("hover", back_hover)
	
	add_child(back_button)
	back_button.position = Vector2(30, 30)
	back_button.size = Vector2(120, 40)
	back_button.pressed.connect(func(): back_requested.emit(); queue_free())
	
	name1_input.grab_focus()

func _on_start_pressed():
	var n1 = name1_input.text if not name1_input.text.is_empty() else "Jugador 1"
	var n2 = name2_input.text if not name2_input.text.is_empty() else "Jugador 2"
	start_game.emit(n1, n2)
	queue_free()
