extends Node

## Global sound manager for procedural sound effects and audio events.

var sfx_jump: AudioStreamWAV
var sfx_land: AudioStreamWAV
var sfx_switch_on: AudioStreamWAV
var sfx_switch_off: AudioStreamWAV
var sfx_tick_normal: AudioStreamWAV
var sfx_tick_urgent: AudioStreamWAV
var sfx_rewind: AudioStreamWAV
var sfx_paradox: AudioStreamWAV
var sfx_win: AudioStreamWAV
var _ambient_player: AudioStreamPlayer

var _players: Array[AudioStreamPlayer] = []
const MAX_PLAYERS := 8

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_inputs()
	_init_sounds()
	_init_players()
	_init_ambient()

func _setup_inputs() -> void:
	_register_action_key("move_left", [KEY_A, KEY_LEFT])
	_register_action_key("move_right", [KEY_D, KEY_RIGHT])
	_register_action_key("jump", [KEY_SPACE, KEY_W, KEY_UP])
	_register_action_key("interact", [KEY_E, KEY_F])
	_register_action_key("rewind", [KEY_R])
	_register_action_key("undo_clone", [KEY_Z])
	_register_action_key("restart_level", [KEY_X])

func _register_action_key(action: StringName, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)

func _init_sounds() -> void:
	sfx_jump = ProceduralAudio.create_jump()
	sfx_land = ProceduralAudio.create_land()
	sfx_switch_on = ProceduralAudio.create_switch(true)
	sfx_switch_off = ProceduralAudio.create_switch(false)
	sfx_tick_normal = ProceduralAudio.create_tick(false)
	sfx_tick_urgent = ProceduralAudio.create_tick(true)
	sfx_rewind = ProceduralAudio.create_rewind_whoosh()
	sfx_paradox = ProceduralAudio.create_paradox()
	sfx_win = ProceduralAudio.create_win()

func _init_players() -> void:
	for i in range(MAX_PLAYERS):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)

func _init_ambient() -> void:
	_ambient_player = AudioStreamPlayer.new()
	_ambient_player.stream = ProceduralAudio.create_ambient_pad()
	_ambient_player.volume_db = -18.0
	add_child(_ambient_player)
	_ambient_player.play()

func _play_stream(stream: AudioStream, pitch_scale: float = 1.0, volume_db: float = 0.0) -> void:
	if stream == null:
		return
	for p in _players:
		if not p.playing:
			p.stream = stream
			p.pitch_scale = pitch_scale
			p.volume_db = volume_db
			p.play()
			return
	# If all busy, use the first one
	_players[0].stream = stream
	_players[0].pitch_scale = pitch_scale
	_players[0].volume_db = volume_db
	_players[0].play()

func play_jump() -> void:
	_play_stream(sfx_jump, randf_range(0.95, 1.05), -2.0)

func play_land() -> void:
	_play_stream(sfx_land, randf_range(0.9, 1.1), -3.0)

func play_switch(pressed: bool) -> void:
	_play_stream(sfx_switch_on if pressed else sfx_switch_off, 1.0, 0.0)

func play_tick(urgent: bool = false) -> void:
	_play_stream(sfx_tick_urgent if urgent else sfx_tick_normal, 1.0, -6.0)

func play_rewind() -> void:
	_play_stream(sfx_rewind, 1.0, 2.0)

func play_paradox() -> void:
	_play_stream(sfx_paradox, 1.0, 3.0)

func play_win() -> void:
	_play_stream(sfx_win, 1.0, 1.0)
