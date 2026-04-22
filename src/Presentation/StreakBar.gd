class_name StreakBar extends Control

signal superpower_selected(power_name: String)

var turn_label: Label
var difficulty_label: Label
var p1_streak_label: Label
var p2_streak_label: Label
var p1_streak_progress: ProgressBar
var p2_streak_progress: ProgressBar
var powerups_container: GridContainer
var btn_doble: Button
var btn_eliminar: Button
var btn_bloquear: Button

func _init():
	# Hacemos que ocupe un espacio de panel lateral
	custom_minimum_size = Vector2(280, 600)
	
	var margin = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 25)
	margin.add_child(vbox)
	
	# 1. SECTOR DE TURNO (ARRIBA)
	var turn_vbox = VBoxContainer.new()
	vbox.add_child(turn_vbox)
	
	turn_label = Label.new()
	turn_label.text = "TURNO ACTUAL"
	turn_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	turn_label.add_theme_font_size_override("font_size", 28)
	turn_vbox.add_child(turn_label)
	
	difficulty_label = Label.new()
	difficulty_label.text = "Nivel: -"
	difficulty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	difficulty_label.add_theme_font_size_override("font_size", 18)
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
	p1_box.add_child(p1_streak_label)
	p1_streak_progress = _create_progress_bar(Color.RED)
	p1_box.add_child(p1_streak_progress)
	points_vbox.add_child(p1_box)
	
	# Jugador 2
	var p2_box = VBoxContainer.new()
	p2_streak_label = Label.new()
	p2_streak_label.text = "Puntos P2: 0/6"
	p2_box.add_child(p2_streak_label)
	p2_streak_progress = _create_progress_bar(Color.YELLOW)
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
	power_title.modulate = Color.GRAY
	powers_vbox.add_child(power_title)
	
	powerups_container = GridContainer.new()
	powerups_container.columns = 1 # Lista vertical para que quepa mejor
	powerups_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	powerups_container.add_theme_constant_override("v_separation", 10)
	powers_vbox.add_child(powerups_container)
	
	btn_doble = _create_power_button("⚡ DOBLE FICHA", "doble")
	btn_eliminar = _create_power_button("💥 ELIMINAR FICHA", "eliminar")
	btn_bloquear = _create_power_button("🔒 BLOQUEAR COL.", "bloquear")
	
	update_powerups_state(false)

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
	btn.custom_minimum_size = Vector2(0, 50)
	btn.add_theme_font_size_override("font_size", 18)
	btn.pressed.connect(func(): superpower_selected.emit(power_id))
	powerups_container.add_child(btn)
	return btn

func _create_separator() -> ColorRect:
	var sep = ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 2)
	sep.color = Color(1, 1, 1, 0.1)
	return sep

func update_powerups_state(active: bool):
	var btns = [btn_doble, btn_eliminar, btn_bloquear]
	for btn in btns:
		if btn:
			btn.disabled = !active
			btn.modulate = Color.RED if active else Color.GRAY

func on_turn_changed(player: Player):
	if player:
		turn_label.text = player.player_name.to_upper()
		difficulty_label.text = "Nivel: " + player.get_difficulty_name()
		
		var p_color = Color.RED if player.id == 1 else Color.YELLOW
		turn_label.modulate = p_color
		difficulty_label.modulate = p_color
		
		update_powerups_state(player.power_points >= 6)

func update_points(player_id: int, points: int):
	if player_id == 1:
		p1_streak_label.text = "XP P1: " + str(points) + "/6"
		p1_streak_progress.value = points
	else:
		p2_streak_label.text = "XP P2: " + str(points) + "/6"
		p2_streak_progress.value = points
