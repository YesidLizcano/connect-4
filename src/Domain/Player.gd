class_name Player

var id: int
var player_name: String
var power_points: int = 0
var chips_placed: int = 0
var inventory: int = 21 # Cada jugador arranca con 21 fichas (42 huecos / 2)

var powerups: Dictionary

func _init(_id: int, _name: String):
	id = _id
	player_name = _name
	power_points = 0
	chips_placed = 0
	inventory = 21
	powerups = {
		"change_question": 1,
		"fifty_fifty": 1,
		"call_friend": 1
	}

func add_power_points(difficulty: String) -> bool:
	if difficulty == "easy":
		power_points += 1
	elif difficulty == "medium":
		power_points += 2
	elif difficulty == "hard":
		power_points += 3
		
	# Cap the power points at 6 max
	if power_points > 6:
		power_points = 6
		
	return power_points >= 6

func get_difficulty_level() -> String:
	if chips_placed <= 7:
		return "easy"
	elif chips_placed <= 14:
		return "medium"
	else:
		return "hard"

func get_difficulty_name() -> String:
	if chips_placed <= 7:
		return "Principiante"
	elif chips_placed <= 14:
		return "Intermedio"
	else:
		return "Experto"

func get_time_limit() -> int:
	if chips_placed <= 7:
		return 10
	elif chips_placed <= 14:
		return 15
	else:
		return 25
