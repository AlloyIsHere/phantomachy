extends Control

const CARD_BG := Color("2a2a40")
const RESULT_TIME := 1.5
const ROLL_TIME := 2.5
const ROLL_STEPS := 15

var options := []
var joined := [false, false, false, false]
var cursor := [0, 0, 0, 0]
var voted := [false, false, false, false]
var winner := -1
var result_timer := 0.0
var result_text := ""
var roll_cards := []
var roll_target := 0
var roll_steps := 0
var roll_timer := 0.0

var cards := []
var card_tags := []
var status_label: Label
var settings_open := false
var settings_panel: PanelContainer
var settings_label: Label
var settings_row := 0


func _ready() -> void:
	Game.match_started = false
	for s in Game.STAGES:
		options.append(s)
	options.append({"name": "Random", "path": ""})
	for n in Game.joined_players:
		joined[n - 1] = true
	build_ui()
	refresh()


func _process(delta: float) -> void:
	if winner >= 0:
		if roll_timer > 0.0:
			roll_timer -= delta
			update_roll()
			return
		result_timer -= delta
		if result_timer <= 0.0:
			set_process(false)
			get_tree().change_scene_to_file("res://ui/character_select.tscn")
		return
	
	if Input.is_action_just_pressed("ui_cancel"):
		settings_open = not settings_open
		settings_panel.visible = settings_open
		if not settings_open:
			Game.save_settings()
	if settings_open:
		if Input.is_action_just_pressed("ui_up"):
			settings_row = wrapi(settings_row - 1, 0, 2)
		if Input.is_action_just_pressed("ui_down"):
			settings_row = wrapi(settings_row + 1, 0, 2)
		
		var dir := 0
		if Input.is_action_just_pressed("ui_left"):
			dir = -1
		if Input.is_action_just_pressed("ui_right"):
			dir = 1
		if dir != 0:
			if settings_row == 0:
				Game.stocks = clampi(Game.stocks + dir, 1, 9)
			else:
				Game.shake_index = clampi(Game.shake_index + dir, 0, Game.SHAKE_LEVELS.size() - 1)
		var mark := ["  ", "  "]
		mark[settings_row] = "> "
		settings_label.text = "SETTINGS\n\n%sLives:  < %d >\n%sScreen shake:  < %s >\n\nUp/Down choose  -  Left/Right change  -  Esc/Backspace close" % [mark[0], Game.stocks, mark[1], Game.SHAKE_NAMES[Game.shake_index]]
		return
	
	for i in 4:
		var p := "p%d_" % (i + 1)
		if not joined[i]:
			for a in ["left", "right", "jump", "down"]:
				if Input.is_action_just_pressed(p + a):
					joined[i] = true
					refresh()
					break
			continue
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
			elif Input.is_action_just_pressed(p + "down"):
				joined[i] = false
				refresh()
	if everyone_voted():
		pick_winner()


func everyone_voted() -> bool:
	if joined.count(true) < 2:
		return false
	for i in 4:
		if joined[i] and not voted[i]:
			return false
	return true


func pick_winner() -> void:
	var counts := []
	counts.resize(options.size())
	counts.fill(0)
	for i in 4:
		if joined[i]:
			counts[cursor[i]] += 1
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
	result_text = text
	if is_random:
		start_roll(range(Game.STAGES.size()), Game.STAGES.find(stage), "Random wins! Picking a stage...")
	elif tied.size() > 1:
		start_roll(tied, winner, "It's a tie! Picking winner...")
	
	Game.joined_players.clear()
	for i in 4:
		if joined[i]:
			Game.joined_players.append(i + 1)
	refresh()


func start_roll(between: Array, target_card: int, text: String) -> void:
	roll_cards = between
	roll_target = roll_cards.find(target_card)
	roll_steps = ROLL_STEPS + randi() % roll_cards.size()
	roll_timer = ROLL_TIME
	status_label.text = text
	update_roll()


func update_roll() -> void:
	var t := maxf(roll_timer / ROLL_TIME, 0.0)
	var steps_left := ceili(roll_steps * t * t)
	var lit: int = roll_cards[posmod(roll_target - steps_left, roll_cards.size())]
	if lit != winner:
		winner = lit
		refresh()
	if roll_timer <= 0.0:
		status_label.text = result_text


func refresh() -> void:
	for o in cards.size():
		var style := cards[o].get_theme_stylebox("panel") as StyleBoxFlat
		style.border_color = Color.WHITE if o == winner else CARD_BG
		for old in card_tags[o].get_children():
			old.queue_free()
		for i in 4:
			if not joined[i] or cursor[i] != o:
				continue
			var tag := make_label("P%d" % (i + 1), 18)
			tag.add_theme_color_override("font_color", Game.PLAYER_COLORS[i])
			tag.modulate.a = 1.0 if voted[i] else 0.4
			card_tags[o].add_child(tag)
	if winner < 0:
		var joined_count: int = joined.count(true)
		if joined_count < 2:
			status_label.text = "Need at least 2 players (%d joined)" % joined_count
		else:
			var waiting := PackedStringArray()
			for i in 4:
				if joined[i] and not voted[i]:
					waiting.append("P%d" % (i + 1))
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
	col.add_child(make_label("Join: any of your direction keys  -  Left/Right: choose  -  Shoot: vote  -  Down: change vote / leave  -  Esc/Backspace: settings", 14))
	
	settings_panel = make_panel(Color("101018"))
	add_child(settings_panel)
	settings_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	settings_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	settings_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	settings_label = make_label("", 26)
	settings_panel.add_child(settings_label)
	settings_panel.hide()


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
