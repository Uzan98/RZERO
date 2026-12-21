extends Node
## Autoload "Som": efeitos, ambiente e vibração.
## Todo botão toca um clique; troque com b.set_meta("som", "id") ou cale com "".

## volume (0 a 1) e vibração opcional [ms, força] de cada som.
const SONS := {
	"click-soft-tap": [0.35], "tab-switch": [0.32, 12, 0.25], "select-item": [0.35, 12, 0.3],
	"modal-open-rise": [0.34], "modal-close-fall": [0.32], "notification-gentle-bell": [0.42, 25, 0.45],
	"success-celebrate": [0.5, 45, 0.8], "success-warm-chime": [0.48, 35, 0.6],
	"error-soft-thud": [0.4, 60, 0.9], "popover-pop": [0.35, 15, 0.35], "coin-collect": [0.42, 12, 0.3],
	"xp-up": [0.4], "confirm-unlock": [0.45, 30, 0.6],
	"coracao": [0.7, 20, 0.5], "suspense": [0.45], "bipe": [0.1],
}
const DE_AMBIENTE := ["coracao", "suspense", "bipe"]
const VOLUME_CHUVA := 0.16
const VOZES := 8

var _streams: Dictionary = {}
var _vozes: Array[AudioStreamPlayer] = []
var _proxima := 0
var _chuva: AudioStreamPlayer


func _ready() -> void:
	for id: String in SONS:
		_streams[id] = load("res://audio/%s/%s.wav" % ["ambiente" if id in DE_AMBIENTE else "sfx", id])
	for i in VOZES:
		_vozes.append(_tocador())
	_chuva = _tocador()
	var trilha: AudioStreamWAV = load("res://audio/ambiente/chuva.wav")
	trilha.loop_mode = AudioStreamWAV.LOOP_FORWARD
	trilha.loop_end = int(trilha.get_length() * trilha.mix_rate)
	_chuva.stream = trilha
	_chuva.volume_db = linear_to_db(VOLUME_CHUVA)
	Progresso.preferencias_mudaram.connect(_seguir_preferencia)
	_seguir_preferencia()
	get_tree().node_added.connect(_ao_entrar)


## `tom` acima de 1 deixa mais agudo (o combo sobe uma escala).
func tocar(id: String, tom := 1.0) -> void:
	if not SONS.has(id):
		return
	var s: Array = SONS[id]
	if Progresso.vibracao and s.size() == 3:
		Input.vibrate_handheld(s[1], s[2])
	if not Progresso.som:
		return
	var v := _vozes[_proxima]
	_proxima = (_proxima + 1) % VOZES
	v.stream = _streams[id]
	v.pitch_scale = tom
	v.volume_db = linear_to_db(s[0] * 0.7)
	v.play()


func _tocador() -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	add_child(p)
	return p


func _seguir_preferencia() -> void:
	if Progresso.som and not _chuva.playing:
		_chuva.play()
	elif not Progresso.som:
		_chuva.stop()


func _ao_entrar(no: Node) -> void:
	if no is BaseButton:
		no.pressed.connect(func() -> void: tocar(String(no.get_meta("som", "click-soft-tap"))))
