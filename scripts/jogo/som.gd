extends Node
## Efeitos sonoros (autoload "Som"). Os arquivos vêm da biblioteca SoundWeaver
## (MIT) e ficam em res://audio/sfx/. Todo botão toca um clique ao ser apertado;
## para trocar o som de um botão, use b.set_meta("som", "id") e, para calar,
## b.set_meta("som", "").

const VOLUMES := {
	"click-soft-tap": 0.35, "tab-switch": 0.32, "select-item": 0.35,
	"modal-open-rise": 0.34, "modal-close-fall": 0.32, "notification-gentle-bell": 0.42,
	"success-celebrate": 0.5, "success-warm-chime": 0.48, "error-soft-thud": 0.4,
	"popover-pop": 0.35, "coin-collect": 0.42, "xp-up": 0.4, "confirm-unlock": 0.45,
}
const VOLUME_GERAL := 0.6
## Vibração que acompanha cada som: [duração em ms, intensidade 0..1].
## Sentido fixo (HIG): seleção = toque leve; resultado bom = mais firme;
## erro = batida grave e curta. O clique comum não vibra, para não cansar.
const VIBRACOES := {
	"tab-switch": [12, 0.25], "select-item": [12, 0.3], "confirm-unlock": [30, 0.6],
	"notification-gentle-bell": [25, 0.45], "popover-pop": [15, 0.35], "coin-collect": [12, 0.3],
	"success-celebrate": [45, 0.8], "success-warm-chime": [35, 0.6], "error-soft-thud": [60, 0.9],
}
const VOZES := 6

## O silêncio fica salvo junto com o jogo (Jogo.som_ligado).
var mudo: bool:
	get: return not Jogo.som_ligado
var _sons := {}
var _vozes: Array[AudioStreamPlayer] = []
var _proxima := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for id in VOLUMES:
		_sons[id] = load("res://audio/sfx/%s.wav" % id)
	for i in VOZES:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_vozes.append(p)
	get_tree().node_added.connect(_ao_entrar_no)


## Toca o som `id` e a vibração que o acompanha. O som segue o botão de efeitos
## sonoros; a vibração segue o seu próprio botão (quem joga sem som ainda sente).
func tocar(id: String, atraso := 0.0) -> void:
	if id == "" or not _sons.has(id):
		return
	if atraso > 0.0:
		await get_tree().create_timer(atraso).timeout
	vibrar(id)
	if mudo:
		return
	var p := _vozes[_proxima]
	_proxima = (_proxima + 1) % VOZES
	p.stream = _sons[id]
	p.volume_db = linear_to_db(VOLUMES[id] * VOLUME_GERAL)
	p.play()


func vibrar(id: String) -> void:
	if not Jogo.vibracao_ligada or not VIBRACOES.has(id):
		return
	var v: Array = VIBRACOES[id]
	# no Android a exportação precisa da permissão VIBRATE
	Input.vibrate_handheld(int(v[0]), float(v[1]))


func alternar_mudo() -> void:
	Jogo.som_ligado = not Jogo.som_ligado
	Jogo.salvar()


func _ao_entrar_no(no: Node) -> void:
	if no is BaseButton:
		no.pressed.connect(func(): tocar(String(no.get_meta("som", "click-soft-tap"))))
