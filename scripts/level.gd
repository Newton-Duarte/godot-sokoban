extends Node2D

@onready var tile_layers: Node2D = $TileLayers
@onready var floor_tiles: TileMapLayer = $TileLayers/Floor
@onready var walls_tiles: TileMapLayer = $TileLayers/Walls
@onready var targets_tiles: TileMapLayer = $TileLayers/Targets
@onready var boxes_tiles: TileMapLayer = $TileLayers/Boxes

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("exit"):
		GameManager.load_main_scene()
	
	if event.is_action_pressed("reload"):
		get_tree().reload_current_scene()

func _ready() -> void:
	print("Level loaded: %s" % GameManager.get_level_selected())


func placeholder() -> void:
	pass
