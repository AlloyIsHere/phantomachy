extends Control

const CARD_BG := Color("2a2a40")
const RESULT_TIME := 1.5

var options := []
var voters := []
var cursor := [0, 0, 0, 0]
var voted := [false, false, false, false]
var winner := -1
var result_timer := 0.0

var cards := []
var card_tags := []
var status_label: Label


func _ready() -> void:
	Game.match_started = false
	for s in Game.STAGES:
		options.append(s)
	options.append({"name": "Random", "path": ""})
	for entry in Game.setup:
		voters.append(entry["player_number"])
	if voters.is_empty():
		voters = [1, 2]
	build_ui()
	refresh()


func _process(delta: float) -> void:
	if winner >= 0:
		result_timer -= delta
		if result_timer <= 0.0:
			set_process(false)
			get_tree().change_scene_to_file("res://scenes/stages/main.tscn")
		return
	if Input.is_action_just_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://ui/character_select.tscn")
		return
	for n in voters:
		var i: int = n - 1
		var p := "p%d_" % n
		if voted[i]:
			if Input.is_action_just_pressed(p + "down"):
				voted[i] = false
				refresh()
		else:
			if Input.is_action_just_pressed(p + "left"):
				cursor[i] = wrapi(cursor[i] - 1, 0, options.size())
				refresh()
			elif Input.is_action_just_pressed(p + "right"):
				cursor[i] = wrapi(cursor[i] + 1, 0, options.size())
				refresh()
			elif Input.is_action_just_pressed(p + "shoot"):
				voted[i] = true
				refresh()
	if everyone_voted():
		pick_winner()


func everyone_voted() -> bool:
	for n in voters:
		if not voted[n - 1]:
			return false
	return true


func pick_winner() -> void:
	var counts := []
	counts.resize(options.size())
	counts.fill(0)
	for n in voters:
		counts[cursor[n - 1]] += 1
	var best: int = counts.max()
	var tied := []
	for o in options.size():
		if counts[o] == best:
			tied.append(o)
	winner = tied.pick_random()
	
	var stage: Dictionary = options[winner]
	var is_random := winner == options.size() - 1
	if is_random:
		stage = Game.random_stage()
	Game.stage_was_random = is_random
	Game.stage_path = stage["path"]
	
	var text := "%s wins!" % stage["name"]
	if is_random:
		text = "Random picked %s!" % stage["name"]
	if tied.size() > 1:
		text = "Tie, broken at random. " + text
	status_label.text = text
	result_timer = RESULT_TIME
	refresh()


func refresh() -> void:
	for o in cards.size():
		var style := cards[o].get_theme_stylebox("panel") as StyleBoxFlat
		style.border_color = Color.WHITE if o == winner else CARD_BG
		for old in card_tags[o].get_children():
			old.queue_free()
		for n in voters:
			if cursor[n - 1] != o:
				continue
			var tag := make_label("P%d" % n, 18)
			tag.add_theme_color_override("font_color", Game.PLAYER_COLORS[n - 1])
			tag.modulate.a = 1.0 if voted[n - 1] else 0.4
			card_tags[o].add_child(tag)
	if winner < 0:
		var waiting := PackedStringArray()
		for n in voters:
			if not voted[n - 1]:
				waiting.append("P%d" % n)
		status_label.text = "Waiting for %s to vote" % ", ".join(waiting)


func build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("1b1b2a")
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 24)
	add_child(col)
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	col.add_child(make_label("Vote for a stage", 40))
	
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	col.add_child(row)
	for option in options:
		var card := make_panel(CARD_BG)
		card.custom_minimum_size = Vector2(160, 110)
		row.add_child(card)
		var box := VBoxContainer.new()
		card.add_child(box)
		box.add_child(make_label(option["name"], 26))
		var tags := HBoxContainer.new()
		tags.alignment = BoxContainer.ALIGNMENT_CENTER
		tags.add_theme_constant_override("separation", 8)
		box.add_child(tags)
		cards.append(card)
		card_tags.append(tags)
	
	status_label = make_label("", 22)
	col.add_child(status_label)
	col.add_child(make_label("Left/Right: choose  -  Shoot: vote  -  Down: change vote  -  Esc: back to fighters", 14))




func make_label(text: String, font_size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_size)
	return l


func make_panel(bg_color: Color) -> PanelContainer:
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = bg_color
	s.border_color = bg_color
	s.set_border_width_all(4)
	s.set_corner_radius_all(8)
	s.set_content_margin_all(10)
	p.add_theme_stylebox_override("panel", s)
	return p
