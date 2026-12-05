extends MinigameBase

@onready var score_label: Label = $UI/VBox/ScoreLabel

func on_game_start() -> void:
	_update_ui()

func _update_ui() -> void:
	if score_label:
		score_label.text = "SCORE: %06d" % current_score

func _on_test_score_pressed() -> void:
	Haptics.pulse_light()
	add_score(150)
	_update_ui()

func _on_exit_pressed() -> void:
	Haptics.pulse_medium()
	request_exit()
