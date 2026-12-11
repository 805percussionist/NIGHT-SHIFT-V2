extends Node
signal wave_requested
signal alarm_started
signal recovery_started
signal mix_changed(darkness: float, dawn_seconds: float)
@export var solar: Node3D
@export var civilians: Node
@export var alarm_audio: AudioStreamPlayer
@export var seconds_per_day: float = 360.0
@export var fast_forward_multiplier: float = 20.0
var hour: float = 8.0
var active_waves: int = 0
var pending_requests: int = 0
var fast_forward := false
func request_wave() -> bool:
	if active_waves > 0:
		_launch()
	else:
		pending_requests += 1
		fast_forward = true
	return true
func _ready() -> void:
	if solar:
		hour = float(solar.get("hour"))
		solar.set("preview_cycle",false)
func _process(delta: float) -> void:
	var old := hour
	var advance := delta*24.0/maxf(seconds_per_day,1.0)
	if fast_forward: advance *= fast_forward_multiplier
	var to_alarm := fposmod(18.0-old,24.0)
	if to_alarm < 0.00001: to_alarm = 24.0
	if advance >= to_alarm and active_waves == 0:
		hour = 18.0
		fast_forward = false
		if civilians: civilians.alarm()
		if alarm_audio and alarm_audio.stream: alarm_audio.play()
		alarm_started.emit()
		var count := maxi(1,pending_requests)
		pending_requests = 0
		for i in range(count): _launch()
	else:
		hour = fposmod(old+advance,24.0)
	if solar: solar.call("apply_hour",hour)
	var darkness := 1.0-smoothstep(-0.12,0.28,sin((hour-6.0)*TAU/24.0))
	mix_changed.emit(darkness,clampf(fposmod(hour-5.0,24.0)*seconds_per_day/24.0,0.0,52.0))
func _launch() -> void:
	active_waves += 1
	wave_requested.emit()
func complete_wave() -> void:
	if active_waves <= 0: return
	active_waves -= 1
	if active_waves == 0:
		if civilians: civilians.all_clear()
		recovery_started.emit()
