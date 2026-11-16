class_name LevelCompleteDialog
extends CanvasLayer

## Victory popup shown upon reaching the exit portal.

signal next_chamber_requested
signal retry_chamber_requested

@onready var title_label: Label = $Panel/VBoxContainer/TitleLabel
@onready var stats_label: Label = $Panel/VBoxContainer/StatsLabel
@onready var next_button: Button = $Panel/VBoxContainer/HBoxContainer/NextButton
@onready var retry_button: Button = $Panel/VBoxContainer/HBoxContainer/RetryButton

func _ready() -> void:
	visible = false
	next_button.pressed.connect(_on_next_pressed)
	retry_button.pressed.connect(_on_retry_pressed)

func show_dialog(chamber_name: String, clones_used: int, cycles_count: int, has_next_chamber: bool = true) -> void:
	visible = true
	title_label.text = "✓ " + chamber_name + " SELESAI!"
	stats_label.text = "Klon Aktif: %d  |  Total Putaran Temporal: %d" % [clones_used, cycles_count]
	next_button.visible = has_next_chamber
	if not has_next_chamber:
		title_label.text = "🏆 SELAMAT! SEMUA CHAMBER TELAH DISELESAIKAN!"

func _on_next_pressed() -> void:
	next_chamber_requested.emit()

func _on_retry_pressed() -> void:
	retry_chamber_requested.emit()
