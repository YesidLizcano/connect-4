class_name ResultUI
extends Control

signal restart_requested
signal main_menu_requested

var winner_label: Label
var restart_button: Button
var menu_button: Button

func _ready():
	# Forzamos que este Control tome todo el tamaño de la ventana
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	
	# Asegurar que cubra toda la pantalla tomando la resolución del viewport
	var viewport_size = get_viewport_rect().size
	custom_minimum_size = viewport_size
	
	# Usamos un Panel o ColorRect semi-transparente como fondo para oscurecer el juego
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bg.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bg.custom_minimum_size = viewport_size
	bg.color = Color(0, 0, 0, 0.8) # Negro con 80% de opacidad para que tape el tablero
	add_child(bg)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center.custom_minimum_size = viewport_size
	add_child(center)

	var main_vbox = VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 30)
	center.add_child(main_vbox)
	
	var title = Label.new()
	title.text = "¡JUEGO TERMINADO!"
	title.add_theme_font_size_override("font_size", 50)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.modulate = Color.YELLOW
	main_vbox.add_child(title)
	
	winner_label = Label.new()
	winner_label.add_theme_font_size_override("font_size", 36)
	winner_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	winner_label.custom_minimum_size = Vector2(500, 0)
	winner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	main_vbox.add_child(winner_label)
	
	restart_button = Button.new()
	restart_button.text = "Volver a Jugar"
	restart_button.add_theme_font_size_override("font_size", 28)
	restart_button.custom_minimum_size = Vector2(250, 70)
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.5, 0.2)
	style.corner_radius_top_left = 15
	style.corner_radius_top_right = 15
	style.corner_radius_bottom_left = 15
	style.corner_radius_bottom_right = 15
	restart_button.add_theme_stylebox_override("normal", style)
	
	var style_hover = style.duplicate()
	style_hover.bg_color = Color(0.2, 0.7, 0.3)
	restart_button.add_theme_stylebox_override("hover", style_hover)
	
	restart_button.pressed.connect(_on_restart_pressed)
	main_vbox.add_child(restart_button)
	
	menu_button = Button.new()
	menu_button.text = "Menú Principal"
	menu_button.add_theme_font_size_override("font_size", 28)
	menu_button.custom_minimum_size = Vector2(250, 70)
	
	var style_menu = StyleBoxFlat.new()
	style_menu.bg_color = Color(0.6, 0.2, 0.2)
	style_menu.corner_radius_top_left = 15
	style_menu.corner_radius_top_right = 15
	style_menu.corner_radius_bottom_left = 15
	style_menu.corner_radius_bottom_right = 15
	menu_button.add_theme_stylebox_override("normal", style_menu)
	
	var style_menu_hover = style_menu.duplicate()
	style_menu_hover.bg_color = Color(0.7, 0.3, 0.3)
	menu_button.add_theme_stylebox_override("hover", style_menu_hover)
	
	menu_button.pressed.connect(_on_menu_pressed)
	main_vbox.add_child(menu_button)

func setup(winner_name: String):
	# Detener la música de fondo del main si está sonando
	var main_node = get_node_or_null("/root/main")
	if main_node and main_node.get("bgm_player") != null:
		var bgm = main_node.bgm_player
		if bgm and bgm.playing:
			bgm.stop()

	if winner_name == "Draw":
		winner_label.text = "Empate"
	else:
		winner_label.text = "Victoria del Jugador " + winner_name
		
		# REPRODUCIR SONIDO DE VICTORIA
		var audio_player = AudioStreamPlayer.new()
		audio_player.stream = load("res://assets/you_win.mp3")
		audio_player.volume_db = 0.0
		add_child(audio_player)
		audio_player.play()

func _on_restart_pressed():
	restart_requested.emit()
	queue_free()

func _on_menu_pressed():
	main_menu_requested.emit()
	queue_free()
