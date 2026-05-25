class_name GameUI

extends Control

@onready var level_label: Label = $MC/VB/HB/LevelLabel
@onready var moves_label: Label = $MC/VB/HB2/MovesLabel
@onready var best_label: Label = $MC/VB/HB3/BestLabel

func _ready() -> void:
	var level_number: String = GameManager.get_level_selected()
	level_label.text = level_number
	
	if GameManager.has_level_score(level_number):
		best_label.text = str(GameManager.get_best_score(level_number))

func set_moves_label(moves: int) -> void:
	moves_label.text = str(moves)
