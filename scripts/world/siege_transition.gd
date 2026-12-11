extends Node
signal wave_requested
signal alarm_started
signal recovery_started
signal mix_changed(darkness: float, dawn_seconds: float)
@export var solar: Node3D
@export var civilians: Node
@export var alarm_audio: AudioStreamPlayer
enum State { DAY, SUNSET, SIEGE, DAWN }
var state: int = State.DAY
var elapsed: float = 0.0
var start_hour: float = 12.0
var alarm_sent := false
func request_wave() -> bool:
	if state != State.DAY:
		return false
	start_hour = clampf(float(solar.get("hour")),6.0,18.0) if solar else 12.0
	state = State.SUNSET
	elapsed = 0.0
	alarm_sent = false
	return true
func _process(delta: float) -> void:
	elapsed += delta
	if state == State.SUNSET:
		_set_hour(lerpf(start_hour,18.0,smoothstep(0.0,12.0,elapsed)))
		if elapsed >= 12.0:
			state = State.SIEGE
			elapsed = 0.0
			if civilians: civilians.alarm()
			if alarm_audio and alarm_audio.stream: alarm_audio.play()
			alarm_started.emit()
			wave_requested.emit()
	elif state == State.SIEGE:
		var darkness := smoothstep(3.0,24.0,elapsed)
		_set_hour(18.0+darkness*4.0)
		mix_changed.emit(darkness,52.0)
		if darkness >= 1.0 and civilians: civilians.set_phase(3)
	elif state == State.DAWN:
		_set_hour(lerpf(5.0,8.0,smoothstep(14.0,52.0,elapsed)))
		mix_changed.emit(1.0-smoothstep(0.0,52.0,elapsed),elapsed)
		if elapsed >= 52.0:
			state = State.DAY
			if civilians: civilians.set_phase(1)
func complete_wave() -> void:
	if state != State.SIEGE: return
	state = State.DAWN
	elapsed = 0.0
	if civilians: civilians.all_clear()
	recovery_started.emit()
func _set_hour(value: float) -> void:
	if solar:
		solar.set("preview_cycle",false)
		solar.call("apply_hour",value)
