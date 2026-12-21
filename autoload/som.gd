extends Node
## Autoload "Som": efeitos, ambiente, música e vibração.
## Todo botão toca um clique; troque com b.set_meta("som", "id") ou cale com "".

## volume (0 a 1) e vibração opcional [ms, força] de cada som.
const SONS := {
	"click-soft-tap": [0.35], "tab-switch": [0.32, 12, 0.25], "select-item": [0.35, 12, 0.3],
	"modal-open-rise": [0.34], "modal-close-fall": [0.32], "notification-gentle-bell": [0.42, 25, 0.45],
	"success-celebrate": [0.5, 45, 0.8], "success-warm-chime": [0.48, 35, 0.6],
	"error-soft-thud": [0.4, 60, 0.9], "popover-pop": [0.35, 15, 0.35], "coin-collect": [0.42, 12, 0.3],
	"xp-up": [0.4], "confirm-unlock": [0.45, 30, 0.6],
	"coracao": [0.7, 20, 0.5], "suspense": [0.45], "bipe": [0.1],
	"quebra": [0.6, 70, 1.0], "virada": [0.4, 25, 0.5], "combo-cheio": [0.45, 50, 0.8], "combo-perdido": [0.35, 30, 0.4],
	"alarme": [0.32, 80, 0.7], "exame": [0.4], "trovao": [0.8, 160, 1.0], "alivio": [0.45, 40, 0.4], "carimbo": [0.6, 35, 0.9],
}
const DE_AMBIENTE := [
	"coracao", "suspense", "bipe", "quebra", "virada", "combo-cheio", "combo-perdido",
	"alarme", "exame", "trovao", "alivio", "carimbo",
]
const VOLUME_CHUVA := 0.16
const VOZES := 8
## Volume de cada camada quando está toda aberta. Tocam juntas e em sincronia; só o volume muda.
const CAMADAS := {"calma": 0.4, "tensa": 0.42, "chefe": 0.36}
const TROCA_DE_CAMADA := 1.6
## Abaixo disto a camada está calada.
const MUDO := 0.0001

var _streams: Dictionary = {}
var _vozes: Array[AudioStreamPlayer] = []
var _proxima := 0
var _chuva: AudioStreamPlayer
var _camadas: Dictionary = {}
var _troca: Tween
var _silencio: Tween
## Multiplica chuva e música; vai a zero nos momentos de silêncio.
var _geral := 1.0
var _aberturas := {"calma": 1.0, "tensa": 0.0, "chefe": 0.0}
var _na_pagina: JavaScriptObject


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
	for nome: String in CAMADAS:
		var faixa: AudioStreamOggVorbis = load("res://audio/musica/%s.ogg" % nome)
		faixa.loop = true
		_camadas[nome] = _tocador()
		_camadas[nome].stream = faixa
		# Na web, decodificar entre um play e outro tiraria as camadas de sincronia.
		if OS.has_feature("web"):
			AudioServer.register_stream_as_sample(faixa)
	_acertar_volumes()
	Progresso.preferencias_mudaram.connect(_seguir_preferencia)
	_seguir_preferencia()
	get_tree().node_added.connect(_ao_entrar)
	_calar_com_a_pagina_escondida()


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


## Mistura as camadas da música: `risco` vai de 0 (paciente estável) a 1.
func risco(quanto: float, chefe := false) -> void:
	var alvo := camadas_do_risco(quanto, chefe)
	if _troca:
		_troca.kill()
	_troca = create_tween().set_parallel()
	for nome: String in alvo:
		_troca.tween_method(_abrir_camada.bind(nome), _aberturas[nome], alvo[nome], TROCA_DE_CAMADA)


## Quanto cada camada fica aberta (0 a 1). A calma nunca some: é ela que segura a harmonia.
static func camadas_do_risco(quanto: float, chefe: bool) -> Dictionary:
	return {
		"calma": 1.0 - 0.45 * clampf(quanto, 0.0, 1.0),
		"tensa": smoothstep(0.15, 0.8, quanto),
		"chefe": 0.7 + 0.3 * clampf(quanto, 0.0, 1.0) if chefe else 0.0,
	}


## Tudo cala de uma vez e volta devagar.
func silenciar(segundos: float) -> void:
	for v in _vozes:
		v.stop()
	if _silencio:
		_silencio.kill()
	_mudar_geral(0.0)
	_silencio = create_tween()
	_silencio.tween_interval(segundos)
	_silencio.tween_method(_mudar_geral, 0.0, 1.0, 1.5)


func _abrir_camada(quanto: float, nome: String) -> void:
	_aberturas[nome] = quanto
	_acertar_volumes()


func _mudar_geral(quanto: float) -> void:
	_geral = quanto
	_acertar_volumes()


func _acertar_volumes() -> void:
	_chuva.volume_db = linear_to_db(maxf(VOLUME_CHUVA * _geral, MUDO))
	for nome: String in _camadas:
		_camadas[nome].volume_db = linear_to_db(maxf(CAMADAS[nome] * _aberturas[nome] * _geral, MUDO))


func _tocador() -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	add_child(p)
	return p


func _seguir_preferencia() -> void:
	_ligar(_chuva, Progresso.som)
	# As camadas começam no mesmo instante; por isso ligam e desligam juntas.
	for p: AudioStreamPlayer in _camadas.values():
		_ligar(p, Progresso.musica)


func _ligar(p: AudioStreamPlayer, ligado: bool) -> void:
	if ligado and not p.playing:
		p.play()
	elif not ligado:
		p.stop()


## Na web a página escondida continuaria tocando com o jogo parado.
func _calar_com_a_pagina_escondida() -> void:
	if not OS.has_feature("web"):
		return
	var documento := JavaScriptBridge.get_interface("document")
	_na_pagina = JavaScriptBridge.create_callback(func(_args: Array) -> void:
		var escondida: bool = documento.hidden
		for p: AudioStreamPlayer in [_chuva] + _camadas.values():
			p.stream_paused = escondida)
	documento.addEventListener("visibilitychange", _na_pagina)


func _ao_entrar(no: Node) -> void:
	if no is BaseButton:
		no.pressed.connect(func() -> void: tocar(String(no.get_meta("som", "click-soft-tap"))))
