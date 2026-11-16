class_name ChamberHUD
extends CanvasLayer

## In-game heads-up display showing timer, clone quotas, state prompts, and keybindings.

@onready var timer_label: Label = $TopBar/TimerContainer/TimerLabel
@onready var timer_bar: ProgressBar = $TopBar/TimerContainer/TimerBar
@onready var chamber_title: Label = $TopBar/ChamberTitle
@onready var clone_quota_label: Label = $TopBar/CloneContainer/CloneQuotaLabel
@onready var clone_pips_container: HBoxContainer = $TopBar/CloneContainer/ClonePips
@onready var status_banner: Label = $StatusBanner
@onready var paradox_banner: Label = $ParadoxBanner
@onready var keybinds_bar: Label = $KeybindsBar

const CLONE_COLORS: Array[Color] = [
	Color(0.2, 0.85, 1.0),
	Color(1.0, 0.35, 0.85),
	Color(0.3, 1.0, 0.5),
	Color(1.0, 0.75, 0.2)
]

func _ready() -> void:
	paradox_banner.visible = false

func set_chamber_info(title: String, max_clones: int) -> void:
	if is_instance_valid(chamber_title):
		chamber_title.text = title
	_setup_clone_pips(max_clones)

func _setup_clone_pips(max_clones: int) -> void:
	for child in clone_pips_container.get_children():
		child.queue_free()
		
	for i in range(max_clones):
		var pip := ColorRect.new()
		pip.custom_minimum_size = Vector2(16, 16)
		pip.color = Color(0.25, 0.3, 0.4, 0.5) # uncharged pip
		clone_pips_container.add_child(pip)

func update_time(current_time: float, max_time: float, is_waiting: bool) -> void:
	if is_waiting:
		timer_label.text = "00.00"
		timer_label.modulate = Color(0.4, 0.9, 1.0)
		timer_bar.value = 100.0
		status_banner.visible = true
		status_banner.text = "⏸ WAKTU MEMBEKU — TEKAN TOMBOL GERAK UNTUK MEMULAI PUTARAN"
		var blink := int(Time.get_ticks_msec() / 400) % 2 == 0
		status_banner.modulate.a = 1.0 if blink else 0.4
	else:
		status_banner.visible = false
		var remaining := maxf(0.0, max_time - current_time)
		timer_label.text = "%.2fs" % remaining
		timer_bar.value = (remaining / max_time) * 100.0
		
		if remaining <= 3.0:
			timer_label.modulate = Color(1.0, 0.25, 0.25)
			# Pulse when low time
			var pulse := sin(Time.get_ticks_msec() * 0.02) * 0.15
			timer_label.scale = Vector2(1.0 + pulse, 1.0 + pulse)
		else:
			timer_label.modulate = Color.WHITE
			timer_label.scale = Vector2.ONE

func update_clones(used_clones: int, max_clones: int) -> void:
	clone_quota_label.text = "KLON: %d / %d" % [used_clones, max_clones]
	var pips := clone_pips_container.get_children()
	for i in range(pips.size()):
		var pip := pips[i] as ColorRect
		if pip != null:
			if i < used_clones:
				pip.color = CLONE_COLORS[i % CLONE_COLORS.size()]
			else:
				pip.color = Color(0.2, 0.24, 0.32, 0.6)

func show_paradox_warning(show_it: bool) -> void:
	paradox_banner.visible = show_it
	if show_it:
		var blink := int(Time.get_ticks_msec() / 250) % 2 == 0
		paradox_banner.modulate = Color(1.0, 0.3, 0.3, 1.0 if blink else 0.5)
