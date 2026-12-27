extends Node2D
# Decoration for one player slot: the lantern's metalwork and light, and the carved plaque.
# lobby.gd puts it at (plaque middle, plaque top), over its own rects and under the label.
# (0, 0) is the middle of the plaque's top edge, so the lantern has negative y values.

const LIGHT_POS := Vector2(0, -38)
const PANEL := Rect2(-74, 5, 148, 50)

@export var metal_color := Color("544e6c")
@export var metal_dark := Color("1f1c2c")
@export var panel_color := Color("12101a")
@export var halo_strength := 1.0
@export var flicker_amount := 0.12
@export var flicker_speed := 1.0
@export var fade_in_time := 0.35

var player_color := Color.WHITE  # set by lobby.gd before add_child
var brightness := 1.0  # for later: raise this (about 1.8) when the player is settled at a window
var lit := false
var level := 0.0  # 0 to 1 while the light fades in
var time := randf() * 10.0  # random start, so the lanterns don't flicker together
var halo: Node2D
var flame: Polygon2D


func _ready() -> void:
	halo = Node2D.new()
	halo.position = LIGHT_POS
	halo.show_behind_parent = true  # the glow sits behind the metalwork
	add_child(halo)
	add_circle(80.0, 0.05)
	add_circle(56.0, 0.09)

	flame = Polygon2D.new()
	flame.position = Vector2(0, -27)  # the bottom of the flame, so it stretches upward
	flame.polygon = PackedVector2Array([
		Vector2(0, -21), Vector2(4, -11), Vector2(5, -5), Vector2(3, 0),
		Vector2(-3, 0), Vector2(-5, -5), Vector2(-4, -11),
	])
	flame.color = player_color.lerp(Color.WHITE, 0.75)
	add_child(flame)

	halo.visible = lit
	flame.visible = lit
	set_process(lit)


func _process(delta: float) -> void:
	time += delta * flicker_speed
	level = move_toward(level, 1.0, delta / fade_in_time)
	var flicker := 1.0 + flicker_amount * (0.6 * sin(time * 5.3) + 0.4 * sin(time * 8.7))
	halo.modulate.a = level * flicker * halo_strength * brightness
	flame.modulate.a = level
	flame.scale.y = flicker


# Called from update_slot() in lobby.gd every time someone joins or leaves.
func set_lit(on: bool) -> void:
	if on == lit:
		return
	lit = on
	level = 0.0
	halo.modulate.a = 0.0
	flame.modulate.a = 0.0
	halo.visible = lit
	flame.visible = lit
	set_process(lit)  # an empty slot does no work
	queue_redraw()  # the plaque's rim depends on lit


func _draw() -> void:
	draw_lantern()
	draw_plaque()


func draw_lantern() -> void:
	for y in range(int(-position.y), -74, 9):  # chain links up to the ceiling
		draw_rect(Rect2(-3, y, 6, 7), metal_color, false, 2.0)
	draw_colored_polygon(PackedVector2Array([Vector2(-19, -58), Vector2(-8, -70), Vector2(8, -70), Vector2(19, -58)]), metal_color)
	draw_rect(Rect2(-19, -58, 38, 3), metal_dark)
	draw_rect(Rect2(-14, -55, 2, 37), metal_color)
	draw_rect(Rect2(12, -55, 2, 37), metal_color)
	draw_rect(Rect2(-9, -39, 18, 2), metal_dark)  # window bars across the glass
	draw_rect(Rect2(-1, -53, 2, 30), metal_dark)
	draw_line(Vector2(-7, -44), Vector2(-3, -51), Color(1, 1, 1, 0.12), 2.0)  # glint
	draw_rect(Rect2(-17, -20, 34, 5), metal_color)
	draw_rect(Rect2(-17, -15, 34, 2), metal_dark)
	draw_colored_polygon(PackedVector2Array([Vector2(-5, -13), Vector2(5, -13), Vector2(0, -6)]), metal_color)


func draw_plaque() -> void:
	draw_rect(Rect2(-76, 60, 152, 5), Color(0, 0, 0, 0.35))  # shadow on the wall
	draw_rect(Rect2(-80, 0, 160, 2), Color(1, 1, 1, 0.22))  # light catches the top and left edges
	draw_rect(Rect2(-80, 2, 2, 58), Color(1, 1, 1, 0.1))
	draw_rect(Rect2(-80, 57, 160, 3), Color(0, 0, 0, 0.35))
	draw_rect(Rect2(78, 2, 2, 55), Color(0, 0, 0, 0.3))
	draw_rect(PANEL, panel_color)  # carved-in panel, dark so the text stands out
	draw_rect(Rect2(PANEL.position, Vector2(PANEL.size.x, 3)), Color(0, 0, 0, 0.5))
	draw_rect(Rect2(PANEL.position.x, PANEL.end.y - 1, PANEL.size.x, 1), Color(1, 1, 1, 0.18))
	if lit:
		draw_rect(PANEL, Color(player_color, 0.7), false, 2.0)


func add_circle(radius: float, alpha: float) -> void:
	var circle := Polygon2D.new()
	var points := PackedVector2Array()
	for s in 24:
		points.append(Vector2.from_angle(TAU * s / 24.0) * radius)
	circle.polygon = points
	circle.color = Color(player_color, alpha)
	halo.add_child(circle)
