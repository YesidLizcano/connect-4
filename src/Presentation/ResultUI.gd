class_name ResultUI
extends Control

signal restart_requested

var winner_label: Label
var restart_button: Button

func _ready():
	set_anchors_preset(Control.PRESET_FULL_RECT)
	
	var margin = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 750)
	margin.add_theme_constant_override("margin_top", 50)
	margin.add_theme_constant_override("margin_right", 50)
	add_child(margin)

	var main_vbox = VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 20)
	margin.add_child(main_vbox)
	
	winner_label = Label.new()
	winner_label.add_theme_font_size_override("font_size", 24)
	winner_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	winner_label.custom_minimum_size = Vector2(200, 0)
	winner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	main_vbox.add_child(winner_label)
	
	restart_button = Button.new()
	restart_button.text = "Reiniciar Juego"
	restart_button.add_theme_font_size_override("font_size", 20)
	restart_button.pressed.connect(_on_restart_pressed)
	main_vbox.add_child(restart_button)

func setup(winner_name: String):
	if winner_name == "Draw":
		winner_label.text = "Empate"
	else:
		winner_label.text = "Victoria del Jugador " + winner_name

func _on_restart_pressed():
	restart_requested.emit()
	queue_free()
