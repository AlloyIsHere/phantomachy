extends Node2D

const PLAYER_SCENE := preload("res://player/player.tscn")
const SPAWN_X := [576.0, 416.0, 736.0, 256.0]

@export var lobby_fighter: FighterData = preload("res://fighters/crash.tres")
@export_range(1, 4) var player_count: int = 1
@export var spawn_y: float = 500.0
@export var back_color: Color = Color("14121f")
@export var stone_color: Color = Color("3a3550")


func _ready() -> void:
	add_rect(Rect2(0, 0, 1152, 648), back_color)
	add_wall(Rect2(0, 600, 1152, 48))
	add_wall(Rect2(0, 0, 32, 600))
	add_wall(Rect2(1120, 0, 32, 600))
	Game.match_started = true
	for i in player_count:
		add_player(i)


func _exit_tree() -> void:
	Game.match_started = false


func add_player(index: int) -> void:
	var spawn := Marker2D.new()
	spawn.position = Vector2(SPAWN_X[index], spawn_y)
	spawn.add_to_group("spawn_points")
	add_child(spawn)
	
	var p = PLAYER_SCENE.instantiate()
	p.player_number = index + 1
	p.fighter = lobby_fighter
	p.in_lobby = true
	add_child(p)


func add_rect(rect: Rect2, color: Color) -> void:
	var look := ColorRect.new()
	look.position = rect.position
	look.size = rect.size
	look.color = color
	look.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(look)


func add_wall(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = rect.get_center()
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	shape.shape = box
	body.add_child(shape)
	add_child(body)
	add_rect(rect, stone_color)
