class_name GameUI

extends Control

@onready var level_label: Label = $MC/VB/HB/LevelLabel
@onready var moves_label: Label = $MC/VB/HB2/MovesLabel
@onready var best_label: Label = $MC/VB/HB3/BestLabel
@onready var game_over_ui: NinePatchRect = $GameOver
@onready var took_moves_label: Label = $GameOver/MC/VB/VB/TookMovesLabel
@onready var new_record_label: Label = $GameOver/MC/VB/VB/NewRecordLabel

func _ready() -> void:
	game_over_ui.hide()
	var level_number: String = GameManager.get_level_selected()
	level_label.text = level_number
	
	if GameManager.has_level_score(level_number):
		best_label.text = str(GameManager.get_best_score(level_number))

func set_moves_label(moves: int) -> void:
	moves_label.text = str(moves)

func show_game_over(moves_made: int, was_best_score: bool) -> void:
	took_moves_label.text = "YOU TOOK %s MOVES" % moves_made
	new_record_label.visible = was_best_score
	game_over_ui.show()
