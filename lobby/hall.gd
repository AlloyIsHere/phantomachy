extends Node2D
# Decoration only: bricks, arches, columns, candles, mist and dust. No physics bodies in here.
# lobby.gd adds it after the walls and before the players, so players always draw in front.

# These match the room built in lobby.gd. They only place the drawing, not the collision.
const LEFT := 32.0
const RIGHT := 1120.0
const FLOOR_Y := 600.0
const VIEW_SIZE := Vector2(1152, 648)
const CORNICE_Y := 204.0
const COLUMN_X := [395.0, 757.0]
const BAY_X := [213.5, 576.0, 938.5]  # middle of the three bays: each fits 2 windows side by side, or 2 stacked

@export var brick_line_color := Color(0.62, 0.6, 0.85, 0.05)
@export var trim_color := Color(0.62, 0.6, 0.85, 0.1)
@export var column_color := Color(0.115, 0.105, 0.18)
@export var joint_color := Color(0.05, 0.04, 0.09, 0.45)
@export var floor_edge_color := Color(0.6, 0.58, 0.74)
@export var candle_color := Color(1.0, 0.58, 0.3)
@export var mist_color := Color(0.7, 0.72, 1.0, 0.06)
@export var mist_speed := 0.12
@export var mist_drift := 50.0
@export var dust_amount := 24
@export var dust_color := Color(0.8, 0.8, 1.0, 0.3)

var time := 0.0
var mist: Array[Sprite2D] = []
var candle_light: Node2D


func _ready() -> void:
	add_candle_light()
	add_mist()
	add_dust()


func _process(delta: float) -> void:
	time += delta
	for i in mist.size():
		mist[i].position.x = 340.0 + i * 157.0 + sin(time * mist_speed + i * 1.7) * mist_drift
	candle_light.modulate.a = 0.9 + 0.1 * sin(time * 4.1)


# Runs once: Godot remembers the drawing, so this costs nothing per frame.
func _draw() -> void:
	draw_back_wall()
	for x: float in BAY_X:
		draw_arch(x)
	for x: float in COLUMN_X:
		draw_column(x)
	draw_floor()
	draw_side_walls()


func draw_back_wall() -> void:
	var width := RIGHT - LEFT
	draw_bricks(Rect2(LEFT, 0, width, FLOOR_Y), Vector2(96, 32), brick_line_color)
	# darker towards the ceiling and the corners
	var dark := Color(0, 0, 0, 0.45)
	var clear := Color(0, 0, 0, 0)
	draw_fade(Rect2(LEFT, 0, width, 200), dark, dark, clear, clear)
	draw_fade(Rect2(LEFT, 0, 130, FLOOR_Y), dark, clear, clear, dark)
	draw_fade(Rect2(RIGHT - 130, 0, 130, FLOOR_Y), clear, dark, dark, clear)
	draw_rect(Rect2(LEFT, CORNICE_Y, width, 8), column_color)
	draw_rect(Rect2(LEFT, CORNICE_Y + 8, width, 3), Color(0, 0, 0, 0.3))


# A faint, empty pointed recess in the wall.
func draw_arch(center_x: float) -> void:
	var points := arch_points(center_x, 140.0, 236.0, 360.0)
	draw_colored_polygon(points, Color(0, 0, 0, 0.28))
	draw_polyline(points, trim_color, 6.0)


# Two circle arcs that meet in a point. Goes from the floor on the left to the floor on the right.
func arch_points(center_x: float, half_width: float, top: float, spring: float) -> PackedVector2Array:
	var radius := half_width * 1.4
	var max_angle := acos((radius - half_width) / radius)
	var left_side := PackedVector2Array()
	for i in 13:
		var angle := max_angle * i / 12.0
		var x := radius * (1.0 - cos(angle)) - half_width
		var y := lerpf(spring, top, sin(angle) / sin(max_angle))
		left_side.append(Vector2(x, y))
	var points := PackedVector2Array([Vector2(center_x - half_width, FLOOR_Y)])
	for p in left_side:
		points.append(Vector2(center_x + p.x, p.y))
	for i in range(left_side.size() - 2, -1, -1):  # mirror it, without repeating the tip
		points.append(Vector2(center_x - left_side[i].x, left_side[i].y))
	points.append(Vector2(center_x + half_width, FLOOR_Y))
	return points


func draw_column(x: float) -> void:
	var top := CORNICE_Y + 8.0
	draw_rect(Rect2(x - 14, top, 28, FLOOR_Y - top), column_color)
	draw_rect(Rect2(x - 14, top, 3, FLOOR_Y - top), Color(1, 1, 1, 0.05))
	draw_rect(Rect2(x + 6, top, 8, FLOOR_Y - top), Color(0, 0, 0, 0.25))
	draw_rect(Rect2(x - 20, top, 40, 12), column_color.lightened(0.05))
	draw_rect(Rect2(x - 20, FLOOR_Y - 16, 40, 16), column_color.lightened(0.05))
	# candle on a small iron bracket (its flame is in add_candle_light)
	draw_rect(Rect2(x - 9, 338, 18, 4), Color(0.04, 0.035, 0.06))
	draw_rect(Rect2(x - 3, 324, 6, 14), Color(0.5, 0.45, 0.42))


func draw_floor() -> void:
	draw_bricks(Rect2(0, FLOOR_Y + 6, VIEW_SIZE.x, 42), Vector2(96, 21), joint_color)
	var dark := Color(0, 0, 0, 0.4)
	var clear := Color(0, 0, 0, 0)
	draw_fade(Rect2(0, FLOOR_Y + 6, VIEW_SIZE.x, 42), clear, clear, dark, dark)
	draw_rect(Rect2(LEFT, FLOOR_Y, RIGHT - LEFT, 4), floor_edge_color)
	draw_rect(Rect2(LEFT, FLOOR_Y + 4, RIGHT - LEFT, 3), joint_color)


func draw_side_walls() -> void:
	draw_bricks(Rect2(0, 0, LEFT, FLOOR_Y), Vector2(32, 40), joint_color)
	draw_bricks(Rect2(RIGHT, 0, 32, FLOOR_Y), Vector2(32, 40), joint_color)
	var dark := Color(0, 0, 0, 0.45)
	var clear := Color(0, 0, 0, 0)
	draw_fade(Rect2(0, 0, LEFT, FLOOR_Y), dark, clear, clear, dark)
	draw_fade(Rect2(RIGHT, 0, 32, FLOOR_Y), clear, dark, dark, clear)
	draw_rect(Rect2(LEFT - 3, 0, 3, FLOOR_Y), Color(floor_edge_color, 0.35))
	draw_rect(Rect2(RIGHT, 0, 3, FLOOR_Y), Color(floor_edge_color, 0.35))


# Mortar lines, with every other row shifted half a brick. One draw call for the whole area.
func draw_bricks(area: Rect2, brick: Vector2, color: Color) -> void:
	var lines := PackedVector2Array()
	var row := 0
	var y := area.position.y
	while y < area.end.y:
		if row > 0:
			lines.append(Vector2(area.position.x, y))
			lines.append(Vector2(area.end.x, y))
		var bottom := minf(y + brick.y, area.end.y)
		var x := area.position.x + brick.x * (0.5 if row % 2 == 0 else 1.0)
		while x < area.end.x:
			lines.append(Vector2(x, y))
			lines.append(Vector2(x, bottom))
			x += brick.x
		y += brick.y
		row += 1
	draw_multiline(lines, color, 2.0)


# A rectangle with one colour per corner: top left, top right, bottom right, bottom left.
func draw_fade(rect: Rect2, tl: Color, tr_color: Color, br: Color, bl: Color) -> void:
	var points := PackedVector2Array([
		rect.position,
		Vector2(rect.end.x, rect.position.y),
		rect.end,
		Vector2(rect.position.x, rect.end.y),
	])
	draw_polygon(points, PackedColorArray([tl, tr_color, br, bl]))


func add_candle_light() -> void:
	candle_light = Node2D.new()
	add_child(candle_light)
	for x: float in COLUMN_X:
		var spot := Vector2(x, 318)
		add_circle(spot, 44.0, Color(candle_color, 0.05))
		add_circle(spot, 24.0, Color(candle_color, 0.09))
		var flame := Polygon2D.new()
		flame.polygon = PackedVector2Array([Vector2(0, -8), Vector2(3, 0), Vector2(2, 5), Vector2(-2, 5), Vector2(-3, 0)])
		flame.position = spot
		flame.color = candle_color.lightened(0.3)
		candle_light.add_child(flame)


func add_circle(spot: Vector2, radius: float, color: Color) -> void:
	var circle := Polygon2D.new()
	var points := PackedVector2Array()
	for s in 24:
		points.append(Vector2.from_angle(TAU * s / 24.0) * radius)
	circle.polygon = points
	circle.position = spot
	circle.color = color
	candle_light.add_child(circle)


# Soft wide blobs just above the floor. _process slides them sideways.
func add_mist() -> void:
	var gradient := Gradient.new()
	gradient.set_color(0, Color.WHITE)
	gradient.set_color(1, Color(1, 1, 1, 0))
	var blob := GradientTexture2D.new()
	blob.gradient = gradient
	blob.width = 128
	blob.height = 64
	blob.fill = GradientTexture2D.FILL_RADIAL
	blob.fill_from = Vector2(0.5, 0.5)
	blob.fill_to = Vector2(1.0, 0.5)
	for i in 4:
		var cloud := Sprite2D.new()
		cloud.texture = blob
		cloud.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR  # the project default is Nearest, which looks blocky here
		cloud.scale = Vector2(4.0, 1.6)
		cloud.position = Vector2(340.0 + i * 157.0, 570.0)
		cloud.modulate = mist_color
		add_child(cloud)
		mist.append(cloud)


func add_dust() -> void:
	var fade := Gradient.new()  # fade in, then out, so specks never pop
	fade.set_color(0, Color(1, 1, 1, 0))
	fade.set_color(1, Color(1, 1, 1, 0))
	fade.add_point(0.5, Color.WHITE)
	var dust := CPUParticles2D.new()
	dust.position = Vector2(576, 320)
	dust.amount = dust_amount
	dust.lifetime = 12.0
	dust.preprocess = 12.0
	dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	dust.emission_rect_extents = Vector2(440, 200)
	dust.spread = 180.0
	dust.gravity = Vector2.ZERO
	dust.initial_velocity_min = 3.0
	dust.initial_velocity_max = 8.0
	dust.scale_amount_min = 2.0
	dust.scale_amount_max = 3.0
	dust.color = dust_color
	dust.color_ramp = fade
	add_child(dust)
