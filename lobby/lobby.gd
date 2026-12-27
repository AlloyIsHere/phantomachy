extends Node2D

const PLAYER_SCENE := preload("res://player/player.tscn")
const HALL := preload("res://lobby/hall.gd")
const SLOT_ART := preload("res://lobby/slot_art.gd")
const SPAWN_X := [576.0, 416.0, 736.0, 256.0]
const PLAQUE_X := [276.0, 476.0, 676.0, 876.0]

@export var lobby_fighter: FighterData = preload("res://fighters/crash.tres")
@export_range(0, 4) var player_count: int = 0
@export var spawn_y: float = 500.0
@export var back_color: Color = Color("14121f")
@export var stone_color: Color = Color("3a3550")
var players: Array = [null, null, null, null]
var plaque_labels: Array = []
var lantern_glasses: Array = []
var lantern_glows: Array = []
var slot_arts: Array = []
@export var plaque_y: float = 130.0
@export var unlit_color: Color = Color("18161f")


func _ready() -> void:
	add_rect(Rect2(0, 0, 1152, 648), back_color)
	add_wall(Rect2(0, 600, 1152, 48))
	add_wall(Rect2(0, 0, 32, 600))
	add_wall(Rect2(1120, 0, 32, 600))
	add_child(HALL.new())  # decoration, behind the plaques and players
	add_spawn_points()
	for i in 4:
		add_plaque(i)
	Game.match_started = true
	for i in player_count:
		add_player(i)


func _exit_tree() -> void:
	Game.match_started = false


func _process(_delta: float) -> void:
	for i in 4:
		if players[i] == null and Input.is_action_just_pressed("p%d_jump" % (i + 1)):
			add_player(i)


func add_spawn_points() -> void:
	for x in SPAWN_X:
		var spawn := Marker2D.new()
		spawn.position = Vector2(x, spawn_y)
		spawn.add_to_group("spawn_points")
		add_child(spawn)


func add_player(index: int) -> void:
	var p = PLAYER_SCENE.instantiate()
	p.player_number = index + 1
	p.fighter = lobby_fighter
	p.in_lobby = true
	add_child(p)
	players[index] = p
	update_slot(index)


func add_plaque(index: int) -> void:
	var x: float = PLAQUE_X[index]
	var color: Color = Game.PLAYER_COLORS[index]
	
	add_rect(Rect2(x - 1, 0, 2, plaque_y - 60), stone_color)
	
	var glow := Polygon2D.new()
	var points := PackedVector2Array()
	for s in 16:
		points.append(Vector2.from_angle(TAU * s / 16.0) * 34.0)
	glow.polygon = points
	glow.position = Vector2(x, plaque_y - 38)
	glow.color = Color(color, 0.25)
	add_child(glow)
	lantern_glows.append(glow)
	
	add_rect(Rect2(x - 14, plaque_y - 60, 28, 44), stone_color)
	lantern_glasses.append(add_rect(Rect2(x - 9, plaque_y - 53, 18, 30), unlit_color))
	
	add_rect(Rect2(x - 80, plaque_y, 160, 60), stone_color)
	var art := SLOT_ART.new()  # decoration, over the rects and under the text
	art.position = Vector2(x, plaque_y)
	art.player_color = color
	add_child(art)
	slot_arts.append(art)
	var label := Label.new()
	label.position = Vector2(x - 80, plaque_y)
	label.size = Vector2(160, 60)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 4)
	add_child(label)
	plaque_labels.append(label)
	
	update_slot(index)


func update_slot(index: int) -> void:
	var joined: bool = players[index] != null
	if joined:
		plaque_labels[index].text = "P%d\nJoined" % (index + 1)
	else:
		plaque_labels[index].text = "P%d\nPress %s to join" % [index + 1, Game.KEYS[index]["jump"]]
	lantern_glasses[index].color = Game.PLAYER_COLORS[index] if joined else unlit_color
	lantern_glows[index].visible = joined
	slot_arts[index].set_lit(joined)


func add_rect(rect: Rect2, color: Color) -> ColorRect:
	var look := ColorRect.new()
	look.position = rect.position
	look.size = rect.size
	look.color = color
	look.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(look)
	return look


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
