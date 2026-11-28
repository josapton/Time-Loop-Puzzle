extends Control

## Main title screen for Time-Loop Puzzle with animated temporal grid backdrop.

@onready var play_button: Button = $CenterContainer/Card/VBox/PlayButton
@onready var select_button: Button = $CenterContainer/Card/VBox/SelectButton
@onready var reset_button: Button = $CenterContainer/Card/VBox/ResetButton
@onready var quit_button: Button = $CenterContainer/Card/VBox/QuitButton
@onready var progress_label: Label = $CenterContainer/Card/VBox/ProgressLabel

var _anim_t: float = 0.0

func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	select_button.pressed.connect(_on_select_pressed)
	reset_button.pressed.connect(_on_reset_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	_refresh_progress()

func _process(delta: float) -> void:
	_anim_t += delta
	queue_redraw()

func _refresh_progress() -> void:
	var total := SaveManager.CHAMBERS.size()
	var cleared := 0
	var total_stars := 0
	for c in SaveManager.CHAMBERS:
		var st := SaveManager.get_chamber_stats(c["id"])
		if bool(st.get("completed", false)):
			cleared += 1
			total_stars += int(st.get("stars", 0))
	progress_label.text = "Progres: %d / %d Chamber  |  Bintang: %d / %d ★" % [
		cleared, total, total_stars, total * 3
	]
	if cleared > 0:
		var target_idx := mini(SaveManager.unlocked_index, total - 1)
		play_button.text = "▶ Lanjutkan (Chamber %d)" % (target_idx + 1)
	else:
		play_button.text = "▶ Mulai Permainan"

func _on_play_pressed() -> void:
	SoundManager.play_switch(true)
	var idx := mini(SaveManager.unlocked_index, SaveManager.CHAMBERS.size() - 1)
	get_tree().change_scene_to_file(SaveManager.CHAMBERS[idx]["scene"])

func _on_select_pressed() -> void:
	SoundManager.play_switch(true)
	get_tree().change_scene_to_file("res://scenes/ui/ChamberSelect.tscn")

func _on_reset_pressed() -> void:
	SoundManager.play_switch(false)
	SaveManager.reset_save()
	_refresh_progress()

func _on_quit_pressed() -> void:
	get_tree().quit()

func _draw() -> void:
	var sz := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, sz), Color(0.06, 0.08, 0.13, 1.0))

	# Subtle animated temporal grid
	var step := 64.0
	var offset_x := fmod(_anim_t * 16.0, step)
	var grid_col := Color(0.15, 0.28, 0.42, 0.22)
	var x := offset_x - step
	while x < sz.x:
		draw_line(Vector2(x, 0), Vector2(x, sz.y), grid_col, 1.0)
		x += step
	var y := 0.0
	while y < sz.y:
		draw_line(Vector2(0, y), Vector2(sz.x, y), grid_col, 1.0)
		y += step

	# Decorative rotating chrono-rings in background
	var center := sz * 0.5
	for i in range(3):
		var r := 220.0 + float(i) * 55.0
		var a := _anim_t * (0.25 if i % 2 == 0 else -0.18) + float(i)
		draw_arc(center, r, a, a + PI * 1.15, 48, Color(0.2, 0.85, 1.0, 0.08), 2.0)
