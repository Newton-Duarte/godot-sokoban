extends Node2D

const SOURCE_ID: int = 1

@onready var tile_layers: Node2D = $TileLayers
@onready var floor_tiles: TileMapLayer = $TileLayers/Floor
@onready var walls_tiles: TileMapLayer = $TileLayers/Walls
@onready var targets_tiles: TileMapLayer = $TileLayers/Targets
@onready var boxes_tiles: TileMapLayer = $TileLayers/Boxes
@onready var camera_2d: Camera2D = $Camera2D
@onready var player: AnimatedSprite2D = $Player
@onready var game_ui: GameUI = $CanvasLayer2/GameUI

var _tile_size: int = 0
var _player_tile: Vector2i = Vector2i.ZERO
var _game_over: bool = false
var _level_selected: String = "1"
var _moves_made: int = 0

func get_input_direction() -> Vector2i:
	var move_direction: Vector2i = Vector2i.ZERO
	
	if Input.is_action_just_pressed("ui_left"):
		move_direction = Vector2i.LEFT
		player.flip_h = true
	elif Input.is_action_just_pressed("ui_right"):
		move_direction = Vector2i.RIGHT
		player.flip_h = false
	elif Input.is_action_just_pressed("ui_up"):
		move_direction = Vector2i.UP
	elif Input.is_action_just_pressed("ui_down"):
		move_direction = Vector2i.DOWN
	
	return move_direction

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("exit"):
		GameManager.load_main_scene()
	
	if event.is_action_pressed("reload"):
		get_tree().reload_current_scene()
	
	if _game_over:
		return
	
	var move_direction: Vector2i = get_input_direction()
	
	if move_direction != Vector2i.ZERO:
		player_move(move_direction)

func cell_is_wall(cell: Vector2i) -> bool:
	return cell in walls_tiles.get_used_cells()

func cell_is_box(cell: Vector2i) -> bool:
	return cell in boxes_tiles.get_used_cells()

func cell_is_empty(cell: Vector2i) -> bool:
	return !cell_is_wall(cell) and !cell_is_box(cell)

func box_can_move(box_tile: Vector2i, direction: Vector2i) -> bool:
	return cell_is_empty(box_tile + direction)

func move_box(box_tile: Vector2i, move_direction: Vector2i) -> void:
	var destination: Vector2i = box_tile + move_direction
	
	boxes_tiles.erase_cell(box_tile)
	var target_layer_type: TileLayers.LayerType = TileLayers.LayerType.Boxes
	
	if destination in targets_tiles.get_used_cells():
		target_layer_type = TileLayers.LayerType.TargetBoxes
	
	boxes_tiles.set_cell(destination, SOURCE_ID, get_atlas_coords(target_layer_type))

func check_game_over() -> void:
	for tile in targets_tiles.get_used_cells():
		if !cell_is_box(tile):
			return
	
	_game_over = true
	var was_best_score: bool = GameManager.level_completed(_level_selected, _moves_made)
	game_ui.show_game_over(_moves_made, was_best_score)

func player_move(move_direction: Vector2i) -> void:
	var destination: Vector2i = _player_tile + move_direction
	
	if cell_is_wall(destination): return
	if cell_is_box(destination) and !box_can_move(destination, move_direction): return
	if cell_is_box(destination):
		move_box(destination, move_direction)
	
	place_player_on_tile(destination)
	_moves_made += 1
	game_ui.set_moves_label(_moves_made)
	check_game_over()

func _ready() -> void:
	_tile_size = floor_tiles.tile_set.tile_size.x
	game_ui.set_moves_label(_moves_made)
	setup_level()

func place_player_on_tile(tile_coords: Vector2i) -> void:
	player.position = Vector2(tile_coords * _tile_size)
	_player_tile = tile_coords

func get_atlas_coords(layer_type: TileLayers.LayerType) -> Vector2i:
	match layer_type:
		TileLayers.LayerType.Floor:
			return Vector2i(randi_range(3, 8), 0)
		TileLayers.LayerType.Walls:
			return Vector2i(2, 0)
		TileLayers.LayerType.Targets:
			return Vector2i(9, 0)
		TileLayers.LayerType.TargetBoxes:
			return Vector2i(0, 0)
		TileLayers.LayerType.Boxes:
			return Vector2i(1, 0)
		_:
			return Vector2i.ZERO

func add_tile(
	layer_type: TileLayers.LayerType,
	tile_coords: Vector2i,
	map: TileMapLayer
) -> void:
	var atlas_coords: Vector2i = get_atlas_coords(layer_type)
	map.set_cell(tile_coords, SOURCE_ID, atlas_coords)
	

func setup_layer(
	layer_type: TileLayers.LayerType,
	map: TileMapLayer,
	level_layout: LevelLayout
) -> void:
	var tiles: Array[Vector2i] = level_layout.get_tiles_for_layer(layer_type)
	for tile_coord in tiles:
		add_tile(layer_type, tile_coord, map)

func clear_tiles() -> void:
	for tile in tile_layers.get_children():
		tile.clear()

func move_camera() -> void:
	var tile_map_rect: Rect2i = floor_tiles.get_used_rect()
	camera_2d.position = tile_map_rect.get_center() * _tile_size

func setup_level() -> void:
	_level_selected = GameManager.get_level_selected()
	var level_layout: LevelLayout = LevelData.get_level_data(_level_selected)
	clear_tiles()
	
	setup_layer(TileLayers.LayerType.Floor, floor_tiles, level_layout)
	setup_layer(TileLayers.LayerType.Walls, walls_tiles, level_layout)
	setup_layer(TileLayers.LayerType.Targets, targets_tiles, level_layout)
	setup_layer(TileLayers.LayerType.Boxes, boxes_tiles, level_layout)
	setup_layer(TileLayers.LayerType.TargetBoxes, boxes_tiles, level_layout)
	
	place_player_on_tile(level_layout.get_player_start())
	
	move_camera()

func placeholder() -> void:
	pass
