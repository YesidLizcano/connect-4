class_name QuizService

var _repo: QuestionRepo
var _questions: Dictionary
var _ide_challenges: Array

func _init(repo: QuestionRepo, path: String):
	_repo = repo
	_questions = _repo.load_questions(path)
	_ide_challenges = _repo.load_ide_challenges("res://ide_challenges.json")

func get_random_question(difficulty: String) -> Dictionary:
	if not _questions.has(difficulty) or _questions[difficulty].is_empty():
		return {}
	
	var questions_list = _questions[difficulty]
	randomize()
	return questions_list[randi() % questions_list.size()]

func check_answer(question: Dictionary, answer_index: int) -> bool:
	if not question.has("correct_index"):
		return false
	return question["correct_index"] == answer_index

func get_ide_challenge() -> Dictionary:
	if _ide_challenges.is_empty():
		return {}
	randomize()
	return _ide_challenges[randi() % _ide_challenges.size()]
