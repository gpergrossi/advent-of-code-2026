@tool
class_name TickControls extends PanelContainer

@export var progress := 0
@export var max_progress := 100
@export var indeterminate := false

@export_enum("Not Ready", "Error", "Ready", "Playing", "Paused", "Finished") var state: int = State.NOT_READY:
	set(s):
		_state_exit()
		state = s
		if is_node_ready(): 
			_state_enter()
			_update_ui()

@export var error: String = "Bad Input!":
	set(e):
		error = e
		if is_node_ready(): _update_ui()

@export_group("References")
@export var label: Label
@export var progress_bar: ProgressBar
@export var progress_label: Label
@export var error_bg: Panel
@export var btn_rewind: Button
@export var btn_play: Button
@export var btn_skip: Button
@export var tick_slider: HSlider
@export var tick_label: Label

signal reset()
signal tick(i: int)
signal complete()

const ICON_STOP = "■"
const ICON_PLAY = "▶"
const icon_pause = "❚❚"
const icon_rewind = "❚◀"
const icon_skip = "▶❚"

var _timer := 0.0
var _tick_speed: int = 1
var _time_per_tick: float = 1.0
const TICK_SPEEDS: PackedInt32Array = [
	1, 2, 5, 10, 50, 100, 500, 1000, 2000, 5000, 10000, 20000, 50000, 100000, 200000, 500000, 1000000
]
const MAX_MS_PER_FRAME = 1000

enum State {
	NOT_READY,
	ERROR,
	READY,
	PLAYING,
	PAUSED,
	FINISHED
}


func _ready() -> void:
	_update_ui()
	if not tick_slider.value_changed.is_connected(_on_slider_change):
		tick_slider.value_changed.connect(_on_slider_change)
	if not btn_rewind.pressed.is_connected(do_reset):
		btn_rewind.pressed.connect(do_reset)
	if not btn_play.pressed.is_connected(do_pause_play):
		btn_play.pressed.connect(do_pause_play)
	if not btn_skip.pressed.is_connected(do_skip):
		btn_skip.pressed.connect(do_skip)
	_on_slider_change(tick_slider.value)


func _process(delta: float) -> void:
	_timer += delta
	var iters := floori(_timer / _time_per_tick)
	var start := Time.get_ticks_msec()
	for i in range(iters):
		do_tick()
		_timer -= _time_per_tick
		if (Time.get_ticks_msec() - start) > MAX_MS_PER_FRAME:
			break


func _on_slider_change(val: float) -> void:
	if not is_node_ready(): return
	var slider_index := clampi(roundi(val), 0, 16)
	_tick_speed = TICK_SPEEDS[slider_index]
	_time_per_tick = 1.0 / _tick_speed
	tick_label.text = str(_tick_speed) + " Hz"


func _update_ui() -> void:
	match state:
		State.NOT_READY:
			_disable_buttons()
			progress_bar.indeterminate = false
			progress_bar.max_value = 100
			progress_bar.value = 0
			error_bg.visible = false
			progress_label.text = "Waiting for input..."
		State.ERROR:
			_disable_buttons()
			progress_bar.indeterminate = false
			progress_bar.max_value = 100
			progress_bar.value = 0
			error_bg.visible = true
			progress_label.text = error
		State.READY:
			_ready_buttons()
			progress_bar.indeterminate = false
			progress_bar.max_value = max_progress
			progress_bar.value = 0
			error_bg.visible = false
			progress_label.text = "0 / " + str(maxi(0, max_progress))
		State.PLAYING:
			_playing_buttons()
			progress_bar.max_value = max_progress
			if indeterminate: 
				progress_bar.indeterminate = true
			else: 
				progress_bar.indeterminate = false
				progress_bar.value = progress
			error_bg.visible = false
			progress_label.text = str(maxi(0, progress)) + " / " + str(maxi(0, max_progress))
		State.PAUSED:
			_paused_buttons()
			progress_bar.max_value = max_progress
			progress_bar.indeterminate = false
			progress_bar.value = progress
			error_bg.visible = false
			progress_label.text = str(maxi(0, progress)) + " / " + str(maxi(0, max_progress))
		State.FINISHED:
			_finished_buttons()
			progress_bar.indeterminate = false
			progress_bar.max_value = max_progress
			progress_bar.value = max_progress
			error_bg.visible = false
			progress_label.text = str(maxi(0, max_progress)) + " / " + str(maxi(0, max_progress))

func _disable_buttons() -> void:
	btn_rewind.disabled = true
	btn_play.text = ICON_PLAY
	btn_play.disabled = true
	btn_skip.disabled = true

func _ready_buttons() -> void:
	btn_rewind.disabled = true
	btn_play.text = ICON_PLAY
	btn_play.disabled = false
	btn_skip.disabled = false

func _playing_buttons() -> void:
	btn_rewind.disabled = false
	btn_play.text = icon_pause
	btn_play.disabled = false
	btn_skip.disabled = false

func _paused_buttons() -> void:
	btn_rewind.disabled = false
	btn_play.text = ICON_PLAY
	btn_play.disabled = false
	btn_skip.disabled = false

func _finished_buttons() -> void:
	btn_rewind.disabled = false
	btn_play.text = ICON_PLAY
	btn_play.disabled = true
	btn_skip.disabled = true

func _state_enter() -> void:
	match state:
		State.READY:
			_timer = 0
			progress = 0
			if indeterminate: 
				max_progress = 10
		State.PAUSED:
			_timer = 0
			if indeterminate: 
				max_progress = progress + 10
		State.PLAYING:
			if indeterminate: 
				max_progress = progress + 10

func _state_exit() -> void:
	pass

func do_reset() -> void:
	match state:
		State.PLAYING, State.PAUSED, State.FINISHED:
			reset.emit()
			state = State.READY
			_update_ui()

func do_pause_play() -> void:
	match state:
		State.READY, State.PAUSED:
			do_play()
		State.PLAYING:
			do_pause()

func do_pause() -> void:
	match state:
		State.PLAYING:
			state = State.PAUSED

func do_play() -> void:
	match state:
		State.READY, State.PAUSED:
			state = State.PLAYING

func do_skip() -> void:
	match state:
		State.READY, State.PLAYING, State.PAUSED:
			if state != State.PLAYING:
				do_pause_play()
			while progress < max_progress:
				do_tick()

func do_tick() -> void:
	if state != State.PLAYING: return
	tick.emit(progress)
	progress += 1
	if indeterminate:
		max_progress = progress + 10
	elif progress >= max_progress:
		_internal_finish()
	else:
		_update_ui()

func declare_finished() -> void:
	if not indeterminate:
		push_error("Should be using indeterminate mode if you're going to call declare_finished!")
	max_progress = progress
	_internal_finish()

func _internal_finish() -> void:
	state = State.FINISHED
	complete.emit()

func connect_all(_reset: Callable, _tick: Callable, _complete: Callable) -> void:
	if not reset.is_connected(_reset):
		reset.connect(_reset)
	if not tick.is_connected(_tick):
		tick.connect(_tick)
	if not complete.is_connected(_complete):
		complete.connect(_complete)
