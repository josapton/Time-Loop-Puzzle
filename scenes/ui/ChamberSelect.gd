extends Control

## Chamber selection screen displaying all 7 chambers, lock state, stars, and best records.

@onready var grid: GridContainer = $MarginContainer/VBox/ScrollContainer/Grid
@onready var back_button: Button = $MarginContainer/VBox/Header/BackButton

func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)
	_populate_chambers()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_back_pressed()
		get_viewport().set_input_as_handled()

func _populate_chambers() -> void:
	for child in grid.get_children():
		child.queue_free()

	for i in range(SaveManager.CHAMBERS.size()):
		var info := SaveManager.CHAMBERS[i]
		var unlocked := SaveManager.is_chamber_unlocked(i)
		var stats := SaveManager.get_chamber_stats(info["id"])

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(340, 145)
		grid.add_child(card)

		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 6)
		card.add_child(vbox)

		var title := Label.new()
		title.text = "CHAMBER %d: %s" % [int(info["number"]), info["title"]]
		title.add_theme_font_size_override("font_size", 17)
		title.add_theme_color_override(
			"font_color",
			Color(0.25, 0.9, 1.0) if unlocked else Color(0.5, 0.55, 0.65)
		)
		vbox.add_child(title)

		var sub := Label.new()
		sub.text = info["subtitle"]
		sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sub.add_theme_font_size_override("font_size", 13)
		sub.add_theme_color_override("font_color", Color(0.75, 0.8, 0.88))
		vbox.add_child(sub)

		var record_lbl := Label.new()
		record_lbl.add_theme_font_size_override("font_size", 13)
		if bool(stats.get("completed", false)):
			var stars := int(stats.get("stars", 1))
			var star_str := ""
			for s in range(3):
				star_str += "★" if s < stars else "☆"
			record_lbl.text = "%s  |  Klon Terbaik: %d  |  %.2fs" % [
				star_str,
				int(stats.get("best_clones", 0)),
				float(stats.get("best_time", 0.0))
			]
			record_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		elif unlocked:
			record_lbl.text = "☆☆☆  |  Target Par: ≤ %d Klon" % int(info["par_clones"])
			record_lbl.add_theme_color_override("font_color", Color(0.65, 0.75, 0.85))
		else:
			record_lbl.text = "🔒 Terkunci — Selesaikan Chamber %d" % i
			record_lbl.add_theme_color_override("font_color", Color(0.5, 0.5, 0.58))
		vbox.add_child(record_lbl)

		var btn := Button.new()
		btn.text = "▶ Mainkan" if unlocked else "🔒 Terkunci"
		btn.disabled = not unlocked
		btn.custom_minimum_size = Vector2(0, 34)
		var scene_path: String = info["scene"]
		btn.pressed.connect(func() -> void:
			SoundManager.play_switch(true)
			get_tree().change_scene_to_file(scene_path)
		)
		vbox.add_child(btn)

func _on_back_pressed() -> void:
	SoundManager.play_switch(false)
	get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), Color(0.06, 0.08, 0.13, 1.0))
