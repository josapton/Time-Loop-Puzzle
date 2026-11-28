class_name LevelCompleteDialog
extends CanvasLayer

## Victory popup shown upon reaching the exit portal, with star rating and progression actions.

signal next_chamber_requested
signal retry_chamber_requested
signal menu_requested

@onready var title_label: Label = $Panel/VBoxContainer/TitleLabel
@onready var stars_label: Label = $Panel/VBoxContainer/StarsLabel
@onready var stats_label: Label = $Panel/VBoxContainer/StatsLabel
@onready var next_button: Button = $Panel/VBoxContainer/HBoxContainer/NextButton
@onready var retry_button: Button = $Panel/VBoxContainer/HBoxContainer/RetryButton
@onready var menu_button: Button = $Panel/VBoxContainer/HBoxContainer/MenuButton

func _ready() -> void:
	visible = false
	next_button.pressed.connect(_on_next_pressed)
	retry_button.pressed.connect(_on_retry_pressed)
	if is_instance_valid(menu_button):
		menu_button.pressed.connect(_on_menu_pressed)

func show_dialog(
	chamber_name: String,
	clones_used: int,
	cycles_count: int,
	has_next_chamber: bool = true,
	stars: int = 3,
	par_clones: int = 1,
	elapsed_time: float = 0.0,
	is_new_best: bool = false
) -> void:
	visible = true
	title_label.text = "✓ " + chamber_name + " SELESAI!"
	if not has_next_chamber:
		title_label.text = "🏆 SELAMAT! SEMUA CHAMBER TELAH DISELESAIKAN!"

	if is_instance_valid(stars_label):
		var star_str := ""
		for i in range(3):
			star_str += "★" if i < stars else "☆"
		var best_tag := "  [REKOR BARU!]" if is_new_best else ""
		stars_label.text = "%s%s" % [star_str, best_tag]
		stars_label.modulate = Color(1.0, 0.85, 0.25) if stars == 3 else Color(0.7, 0.9, 1.0)

	stats_label.text = "Klon: %d (Par ≤ %d)  |  Putaran: %d  |  Waktu: %.2fs" % [
		clones_used,
		par_clones,
		cycles_count,
		elapsed_time
	]
	next_button.visible = has_next_chamber

func _on_next_pressed() -> void:
	next_chamber_requested.emit()

func _on_retry_pressed() -> void:
	retry_chamber_requested.emit()

func _on_menu_pressed() -> void:
	menu_requested.emit()
