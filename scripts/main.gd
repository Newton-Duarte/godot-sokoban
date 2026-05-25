extends Control

const LEVELS_COUNT: int = 30

const LEVEL_BUTTON = preload("uid://cbquorb8ukr38")

@onready var grid_container: GridContainer = %GridContainer

func _ready() -> void:
	setup_grid()

func setup_grid() -> void:
	for level in range(LEVELS_COUNT):
		var level_button_scene: LevelButton = LEVEL_BUTTON.instantiate()
		var level_number: int = level + 1
		level_button_scene.setup(str(level_number))
		grid_container.add_child(level_button_scene)
