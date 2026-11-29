extends Control

const NEXT_SCENE_PATH := "res://asset/main_menu.tscn"
const SKIP_GRACE_SEC := 0.45
const FAILSAFE_TIMEOUT_SEC := 12.0

@onready var video_player: VideoStreamPlayer = %IntroVideo
@onready var skip_hint: Label = %SkipHint
@onready var fade_overlay: ColorRect = %FadeOverlay

var _elapsed: float = 0.0
var _is_leaving: bool = false

func _ready() -> void:
	if fade_overlay:
		fade_overlay.visible = true
		fade_overlay.color = Color(0, 0, 0, 1)
		var ft := create_tween()
		ft.tween_property(fade_overlay, "color:a", 0.0, 0.25)

	if skip_hint:
		skip_hint.modulate = Color(1, 1, 1, 0)
		var st := create_tween()
		st.tween_interval(1.0)
		st.tween_property(skip_hint, "modulate:a", 0.68, 0.45)

	if video_player and video_player.stream:
		video_player.finished.connect(_go_to_main_menu)
		video_player.play()
	else:
		call_deferred("_go_to_main_menu")

func _process(delta: float) -> void:
	if _is_leaving:
		return
	_elapsed += delta
	if _elapsed >= FAILSAFE_TIMEOUT_SEC:
		_go_to_main_menu()

func _input(event: InputEvent) -> void:
	if _is_leaving or _elapsed < SKIP_GRACE_SEC:
		return
	var wants_skip := false
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		wants_skip = true
	elif event is InputEventScreenTouch and event.pressed:
		wants_skip = true
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]:
			wants_skip = true
	if wants_skip:
		get_viewport().set_input_as_handled()
		_go_to_main_menu()

func _go_to_main_menu() -> void:
	if _is_leaving or not is_inside_tree():
		return
	_is_leaving = true
	if fade_overlay:
		var t := create_tween()
		t.set_parallel(true)
		t.tween_property(fade_overlay, "color:a", 1.0, 0.35)
		if video_player and video_player.is_playing():
			t.tween_property(video_player, "volume_db", -40.0, 0.32)
		t.chain().tween_callback(func():
			if video_player:
				video_player.stop()
			if is_inside_tree():
				get_tree().change_scene_to_file(NEXT_SCENE_PATH)
		)
	else:
		if video_player:
			video_player.stop()
		get_tree().change_scene_to_file(NEXT_SCENE_PATH)
