@tool
class_name TickControls extends PanelContainer

@export var progress := 0:
	set(val):
		progress = val
		if is_node_ready():
			_update_ui()

@export var max_progress := 100:
	set(val):
		max_progress = val
		if is_node_ready():
			_update_ui()

@export var indeterminate := false:
	set(val):
		indeterminate = val
		if is_node_ready():
			_update_ui()

@export_enum("Not Ready", "Error", "Ready", "Playing", "Paused", "Finished") var state: int = State.NOT_READY:
	set(s):
		if state == s: return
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
@export var btn_step: Button
@export var btn_finish: Button
@export var tick_slider: HSlider
@export var tick_label: Label

signal reset()
signal tick(i: int)
signal complete()

const ICON_STOP = "■"  # not used
const ICON_PLAY = "▶"
const ICON_PAUSE = "❚❚"
const ICON_STEP = "❚▶"
const ICON_REWIND = "❚◀"
const ICON_FINISH = "▶❚"

var _timer := 0.0
var _tick_speed: int = 1
var _time_per_tick: float = 1.0
const TICK_SPEEDS: PackedInt32Array = [
	1, 2, 5, 10, 50, 100, 500, 1000, 2000, 5000, 10000, 20000, 50000, 100000, 200000, 500000, 1000000
]
const MAX_MS_PER_FRAME = 100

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
	if not btn_step.pressed.is_connected(do_step):
		btn_step.pressed.connect(do_step)
	if not btn_finish.pressed.is_connected(do_finish):
		btn_finish.pressed.connect(do_finish)
	_on_slider_change(tick_slider.value)
	btn_step.text = ICON_STEP
	btn_rewind.text = ICON_REWIND
	btn_finish.text = ICON_FINISH


func _process(delta: float) -> void:
	if state == State.PLAYING:
		_timer += delta
		var iters := floori(_timer / _time_per_tick)
		var start := Time.get_ticks_msec()
		for i in range(iters):
			do_tick()
			_timer -= _time_per_tick
			if (Time.get_ticks_msec() - start) > MAX_MS_PER_FRAME:
				break
			if state != State.PLAYING:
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
			progress_bar.max_value = 100
			progress_bar.value = 0
			error_bg.visible = false
			progress_label.text = "Waiting for input..."
		State.ERROR:
			_disable_buttons()
			progress_bar.max_value = 100
			progress_bar.value = 0
			error_bg.visible = true
			progress_label.text = error
		State.READY:
			_ready_buttons()
			progress_bar.max_value = max_progress
			progress_bar.value = 0
			error_bg.visible = false
			progress_label.text = "0 / " + str(maxi(0, max_progress))
		State.PLAYING:
			_playing_buttons()
			progress_bar.max_value = max_progress
			progress_bar.value = progress
			error_bg.visible = false
			progress_label.text = str(maxi(0, progress)) + " / " + str(maxi(0, max_progress))
		State.PAUSED:
			_paused_buttons()
			progress_bar.max_value = max_progress
			progress_bar.value = progress
			error_bg.visible = false
			progress_label.text = str(maxi(0, progress)) + " / " + str(maxi(0, max_progress))
		State.FINISHED:
			_finished_buttons()
			progress_bar.max_value = max_progress
			progress_bar.value = max_progress
			error_bg.visible = false
			progress_label.text = str(maxi(0, max_progress)) + " / " + str(maxi(0, max_progress))

func _disable_buttons() -> void:
	btn_rewind.disabled = true
	btn_play.text = ICON_PLAY
	btn_play.disabled = true
	btn_step.disabled = true
	btn_finish.disabled = true

func _ready_buttons() -> void:
	btn_rewind.disabled = true
	btn_play.text = ICON_PLAY
	btn_play.disabled = false
	btn_step.disabled = false
	btn_finish.disabled = false

func _playing_buttons() -> void:
	btn_rewind.disabled = false
	btn_play.text = ICON_PAUSE
	btn_play.disabled = false
	btn_step.disabled = false
	btn_finish.disabled = false

func _paused_buttons() -> void:
	btn_rewind.disabled = false
	btn_play.text = ICON_PLAY
	btn_play.disabled = false
	btn_step.disabled = false
	btn_finish.disabled = false

func _finished_buttons() -> void:
	btn_rewind.disabled = false
	btn_play.text = ICON_PLAY
	btn_play.disabled = true
	btn_step.disabled = true
	btn_finish.disabled = true

func _state_enter() -> void:
	match state:
		State.READY:
			_timer = 0
			progress = 0
		State.PAUSED:
			_timer = 0

func _state_exit() -> void:
	pass

func do_reset() -> void:
	reset.emit()
	match state:
		State.PLAYING, State.PAUSED, State.FINISHED:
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

func do_step() -> void:
	print("Stepping")
	match state:
		State.READY, State.PLAYING, State.PAUSED:
			do_tick()
			state = State.PAUSED

func do_finish() -> void:
	match state:
		State.READY, State.PLAYING, State.PAUSED:
			if state != State.PLAYING:
				do_pause_play()
			if state == State.PLAYING:
				var start := Time.get_ticks_msec()
				while progress < max_progress:
					do_tick()
					var now := Time.get_ticks_msec()
					if (now - start) > MAX_MS_PER_FRAME:
						await get_tree().process_frame
						start = now

func do_tick() -> void:
	tick.emit(progress)
	progress += 1
	if not indeterminate and progress >= max_progress:
		_internal_finish()
	else:
		_update_ui()

func declare_finished() -> void:
	if not indeterminate:
		push_error("Should be using indeterminate mode if you're going to call declare_finished!")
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
