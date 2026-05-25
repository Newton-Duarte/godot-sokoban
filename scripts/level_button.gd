class_name LevelButton

extends NinePatchRect

@onready var level_label: Label = $LevelLabel
@onready var check_mark: TextureRect = $CheckMark

var _level_number: String = "99"

func _ready() -> void:
	level_label.text = _level_number
	check_mark.visible = GameManager.has_level_score(_level_number)

func setup(level_number: String) -> void:
	_level_number = level_number

func _on_gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("select"):
		GameManager.load_level_scene(_level_number)
