class_name StreakBar extends MarginContainer
	
signal superpower_selected(power_name: String)
signal main_menu_requested()

var p1_name_cached: String = "P1"
var p2_name_cached: String = "P2"

var turn_label: Label
var difficulty_label: Label

func setup_players(name1: String, name2: String, color1: Color = Color("#cc0022"), color2: Color = Color("#ffb700")):
	p1_name_cached = name1
	p2_name_cached = name2
	
	# Pintamos las barras con los colores del tema actual
	p1_streak_progress.modulate = color1
	p2_streak_progress.modulate = color2
	
	# Actualizamos inmediatamente los labels vacíos
	update_points(1, 0)
	update_points(2, 0)
var p1_streak_label: Label
var p2_streak_label: Label
var p1_streak_progress: ProgressBar
var p2_streak_progress: ProgressBar
var powerups_container: GridContainer
var btn_doble: Button
var btn_eliminar: Button
var btn_bloquear: Button
var are_powerups_enabled: bool = true # Por defecto, están activos

func set_powerups_enabled(is_enabled: bool):
	are_powerups_enabled = is_enabled
	if not is_enabled:
		update_powerups_state(false) # Si se desactivan, forzamos el apagado visual

func _init():
	self.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	# Agregamos márgenes internos para que no se pegue a la pared
	add_theme_constant_override("margin_left", 30)
	add_theme_constant_override("margin_right", 30)
	add_theme_constant_override("margin_top", 20)
	add_theme_constant_override("margin_bottom", 20)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 25)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL # Que ocupe el ancho
	add_child(vbox)
	
	# Sombra compartida
	var shadow_color = Color("#000000")
	var shadow_offset = Vector2(2, 2)
	
	# 1. SECTOR DE TURNO (ARRIBA)
	var turn_vbox = VBoxContainer.new()
	vbox.add_child(turn_vbox)
	
	turn_label = Label.new()
	turn_label.text = "TURNO ACTUAL"
	turn_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	turn_label.add_theme_font_size_override("font_size", 28)
	turn_label.add_theme_color_override("font_color", Color("#002B5B"))
	turn_label.add_theme_color_override("font_shadow_color", shadow_color)
	turn_label.add_theme_constant_override("shadow_offset_x", shadow_offset.x)
	turn_label.add_theme_constant_override("shadow_offset_y", shadow_offset.y)
	turn_vbox.add_child(turn_label)
	
	difficulty_label = Label.new()
	difficulty_label.text = "Nivel: -"
	difficulty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	difficulty_label.add_theme_font_size_override("font_size", 18)
	difficulty_label.add_theme_color_override("font_color", Color("#002B5B"))
	difficulty_label.add_theme_color_override("font_shadow_color", shadow_color)
	difficulty_label.add_theme_constant_override("shadow_offset_x", shadow_offset.x)
	difficulty_label.add_theme_constant_override("shadow_offset_y", shadow_offset.y)
	turn_vbox.add_child(difficulty_label)
	
	# Separador visual
	vbox.add_child(_create_separator())
	
	# 2. SECTOR DE PUNTOS XP (CENTRO)
	var points_vbox = VBoxContainer.new()
	points_vbox.add_theme_constant_override("separation", 15)
	vbox.add_child(points_vbox)
	
	# Jugador 1
	var p1_box = VBoxContainer.new()
	p1_streak_label = Label.new()
	p1_streak_label.text = "Puntos P1: 0/6"
	p1_streak_label.add_theme_color_override("font_color", Color("#002B5B")) 
	p1_streak_label.add_theme_color_override("font_shadow_color", shadow_color)
	p1_streak_label.add_theme_constant_override("shadow_offset_x", shadow_offset.x)
	p1_streak_label.add_theme_constant_override("shadow_offset_y", shadow_offset.y)
	p1_box.add_child(p1_streak_label)
	p1_streak_progress = _create_progress_bar(Color("#cc0022")) # Rubí
	p1_box.add_child(p1_streak_progress)
	points_vbox.add_child(p1_box)
	
	# Jugador 2
	var p2_box = VBoxContainer.new()
	p2_streak_label = Label.new()
	p2_streak_label.text = "Puntos P2: 0/6"
	p2_streak_label.add_theme_color_override("font_color", Color("#002B5B")) 
	p2_streak_label.add_theme_color_override("font_shadow_color", shadow_color)
	p2_streak_label.add_theme_constant_override("shadow_offset_x", shadow_offset.x)
	p2_streak_label.add_theme_constant_override("shadow_offset_y", shadow_offset.y)
	p2_box.add_child(p2_streak_label)
	p2_streak_progress = _create_progress_bar(Color("#ffb700")) # Ámbar
	p2_box.add_child(p2_streak_progress)
	points_vbox.add_child(p2_box)
	
	# Separador visual
	vbox.add_child(_create_separator())
	
	# 3. SECTOR DE SUPERPODERES (ABAJO)
	var powers_vbox = VBoxContainer.new()
	vbox.add_child(powers_vbox)
	
	var power_title = Label.new()
	power_title.text = "SUPERPODERES"
	power_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	power_title.add_theme_color_override("font_color", Color("#FFFFFF")) # Blanco puro para alto contraste
	power_title.add_theme_color_override("font_shadow_color", Color("#000000", 0.8))
	power_title.add_theme_constant_override("shadow_offset_x", shadow_offset.x)
	power_title.add_theme_constant_override("shadow_offset_y", shadow_offset.y)
	powers_vbox.add_child(power_title)
	
	powerups_container = GridContainer.new()
	powerups_container.columns = 1 # Lista vertical para que quepa mejor
	powerups_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	powerups_container.add_theme_constant_override("v_separation", 15) # Más espacio entre botones glass
	powers_vbox.add_child(powerups_container)
	
	btn_doble = _create_power_button("⚡ DOBLE FICHA", "doble")
	btn_eliminar = _create_power_button("💥 ELIMINAR FICHA", "eliminar")
	btn_bloquear = _create_power_button("🔒 BLOQUEAR COL.", "bloquear")
	
	update_powerups_state(false)
	
	# Separador visual antes del botón de menú
	vbox.add_child(_create_separator())
	
	# Botón de volver al menú
	var btn_menu = Button.new()
	btn_menu.text = "🏠 MENÚ PRINCIPAL"
	btn_menu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_menu.custom_minimum_size = Vector2(0, 50)
	btn_menu.add_theme_font_size_override("font_size", 16)
	btn_menu.add_theme_color_override("font_color", Color("#FFFFFF"))
	
	# Un estilo más discreto, tipo botón de peligro o escape
	var style_menu = StyleBoxFlat.new()
	style_menu.bg_color = Color(0.8, 0.2, 0.2, 0.5) # Rojo pálido/transparente
	style_menu.corner_radius_top_left = 8
	style_menu.corner_radius_top_right = 8
	style_menu.corner_radius_bottom_left = 8
	style_menu.corner_radius_bottom_right = 8
	style_menu.border_width_bottom = 2
	style_menu.border_color = Color(0.5, 0.1, 0.1, 0.8)
	btn_menu.add_theme_stylebox_override("normal", style_menu)
	
	var style_menu_hover = style_menu.duplicate()
	style_menu_hover.bg_color = Color(0.9, 0.3, 0.3, 0.7)
	btn_menu.add_theme_stylebox_override("hover", style_menu_hover)
	
	btn_menu.pressed.connect(func(): main_menu_requested.emit())
	vbox.add_child(btn_menu)

func _create_progress_bar(color: Color) -> ProgressBar:
	var pb = ProgressBar.new()
	pb.max_value = 6
	pb.value = 0
	pb.custom_minimum_size = Vector2(0, 25)
	pb.show_percentage = false
	pb.modulate = color
	return pb

func _create_power_button(text: String, power_id: String) -> Button:
	var btn = Button.new()
	btn.text = text
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0, 50)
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
	
	var style_hover = style.duplicate()
	style_hover.bg_color.a = 150.0 / 255.0 # Más opaco al pasar mouse
	btn.add_theme_stylebox_override("hover", style_hover)
	
	var style_pressed = style.duplicate()
	style_pressed.bg_color.a = 200.0 / 255.0
	style_pressed.expand_margin_left = 1
	style_pressed.expand_margin_right = 1
	style_pressed.expand_margin_top = 1
	style_pressed.expand_margin_bottom = 1 # Se hunde el glow
	btn.add_theme_stylebox_override("pressed", style_pressed)
	
	var style_disabled = style.duplicate()
	style_disabled.bg_color = Color(0.5, 0.5, 0.5, 0.2) # Gris transparente
	style_disabled.border_color = Color(0.7, 0.7, 0.7, 0.3)
	btn.add_theme_stylebox_override("disabled", style_disabled)
	
	btn.pressed.connect(func(): superpower_selected.emit(power_id))
	powerups_container.add_child(btn)
	return btn

func _create_separator() -> ColorRect:
	var sep = ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 2)
	sep.color = Color(1, 1, 1, 0.1)
	return sep

func update_powerups_state(active: bool):
	# Los superpoderes solo se activan si están permitidos en este tema
	var final_state = active and are_powerups_enabled
	
	var btns = [btn_doble, btn_eliminar, btn_bloquear]
	for btn in btns:
		if btn:
			btn.disabled = not final_state
			
			# Efecto visual: si los poderes están desactivados, se ven más grises aún
			if not are_powerups_enabled:
				btn.modulate = Color(0.2, 0.2, 0.2, 0.5)
			else:
				btn.modulate = Color.WHITE if final_state else Color.GRAY

func on_turn_changed(player: Player, p_color: Color = Color.WHITE):
	if player:
		turn_label.text = player.player_name.to_upper()
		difficulty_label.text = "Nivel: " + player.get_difficulty_name()
		
		turn_label.add_theme_color_override("font_color", p_color)
		difficulty_label.add_theme_color_override("font_color", p_color)
		
		# Si los poderes están permitidos, actualizamos el estado basado en los puntos
		if are_powerups_enabled:
			update_powerups_state(player.power_points >= 6)

func update_points(player_id: int, points: int):
	if player_id == 1:
		p1_streak_label.text = "XP " + p1_name_cached + ": " + str(points) + "/6"
		p1_streak_progress.value = points
	else:
		p2_streak_label.text = "XP " + p2_name_cached + ": " + str(points) + "/6"
		p2_streak_progress.value = points
