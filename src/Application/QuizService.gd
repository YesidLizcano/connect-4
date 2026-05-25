class_name QuizService

var _repo: QuestionRepo
var _questions: Dictionary
var _ide_challenges: Array

# Copias de seguridad para recargar cuando se vacíen
var _original_questions: Dictionary
var _original_ide_challenges: Array

func _init(repo: QuestionRepo, path: String):
	_repo = repo
	_questions = _repo.load_questions(path)
	_original_questions = _questions.duplicate(true) # Copia profunda
	
	_ide_challenges = _repo.load_ide_challenges("res://ide_challenges.json")
	_original_ide_challenges = _ide_challenges.duplicate(true) # Copia profunda
	
	_validate_banks()

func _validate_banks():
	# El tablero tiene 42 casillas. Repartido en 3 niveles de dificultad (Fácil, Medio, Difícil),
	# da 14 fichas por nivel. Le sumamos 5 de margen para el uso de comodines (cambiar pregunta).
	# Total sugerido: 19 preguntas por nivel.
	var min_questions = 19
	var min_challenges = 5
	
	for diff in _questions.keys():
		var count = _questions[diff].size()
		if count < min_questions:
			print("Nota: La dificultad '", diff, "' tiene ", count, " preguntas (se sugieren ", min_questions, ").")
			
	if _ide_challenges.size() < min_challenges:
		print("Nota: Tienes ", _ide_challenges.size(), " retos IDE (se sugieren ", min_challenges, ").")

func get_random_question(difficulty: String) -> Dictionary:
	if not _questions.has(difficulty):
		return {}
		
	if _questions[difficulty].is_empty():
		# Si se acabaron las preguntas, recargamos la lista original de esa dificultad
		if _original_questions.has(difficulty) and not _original_questions[difficulty].is_empty():
			print("¡Preguntas de nivel '", difficulty, "' agotadas! Recargando banco...")
			_questions[difficulty] = _original_questions[difficulty].duplicate(true)
		else:
			return {}
	
	var questions_list = _questions[difficulty]
	randomize()
	var index = randi() % questions_list.size()
	var question = questions_list[index]
	questions_list.remove_at(index)
	return question

func check_answer(question: Dictionary, answer_index: int) -> bool:
	if not question.has("correct_index"):
		return false
	return question["correct_index"] == answer_index

func get_ide_challenge() -> Dictionary:
	if _ide_challenges.is_empty():
		if not _original_ide_challenges.is_empty():
			print("¡Retos IDE agotados! Recargando banco...")
			_ide_challenges = _original_ide_challenges.duplicate(true)
		else:
			return {}
			
	randomize()
	var index = randi() % _ide_challenges.size()
	var challenge = _ide_challenges[index]
	_ide_challenges.remove_at(index)
	return challenge
