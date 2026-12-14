extends Node

const FADE_TIME := 1.5
const SILENT_DB := -80.0

var tracks := {
	&"floor1": preload("res://sounds/music/i_knew_a_guy.mp3"),
	&"barroom": preload("res://sounds/music/bar_room.mp3"),
	&"floor2": preload("res://sounds/music/floor_2.mp3"),
	&"floor3": preload("res://sounds/music/floor_3.mp3"),
	&"reveal": preload("res://sounds/music/reveal.mp3")
}

var players := {}
var tweens := {}
var current: StringName = &""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for track_name in tracks:
		var p := AudioStreamPlayer.new()
		p.stream = tracks[track_name]
		p.bus = &"Music"
		p.volume_db = SILENT_DB
		add_child(p)
		players[track_name] = p


func play_track(track_name: StringName) -> void:
	if track_name == current:
		return
	if current != &"":
		_fade(current, SILENT_DB, true)
	current = track_name
	_fade(track_name, -5, false)


func _fade(track_name: StringName, target_db: float, pause_when_done: bool) -> void:
	var p: AudioStreamPlayer = players[track_name]

	if tweens.has(track_name) and tweens[track_name].is_valid():
		tweens[track_name].kill()

	if not pause_when_done:
		if not p.playing:
			p.play()
		p.stream_paused = false

	var t := create_tween()
	t.tween_property(p, "volume_db", target_db, FADE_TIME)
	if pause_when_done:
		t.tween_callback(func(): p.stream_paused = true)
	tweens[track_name] = t
