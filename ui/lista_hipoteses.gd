class_name ListaHipoteses
extends GridContainer
## As quatro hipóteses com a barra de quanto as pistas apontam para cada uma.
## `perguntar` transforma cada linha em botão; `ler` mostra as setas de favorece e afasta;
## `resumir` encolhe tudo em duas colunas, para sobrar espaço às pistas.

signal escolheu(id: String)
signal leu(id: String, sentido: String)

var _linhas: Dictionary = {}


func _init(hipoteses: Array, probabilidades: Dictionary) -> void:
	add_theme_constant_override("h_separation", 5)
	add_theme_constant_override("v_separation", 5)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for h: Dictionary in hipoteses:
		var l := LinhaHipotese.new(h.nome, probabilidades[h.id])
		l.pressed.connect(func() -> void: escolheu.emit(h.id))
		l.leu.connect(func(sentido: String) -> void: leu.emit(h.id, sentido))
		_linhas[h.id] = l
		add_child(l)


func resumir() -> void:
	_arrumar(false, true)


func perguntar(ligado: bool) -> void:
	_arrumar(ligado, false)


func _arrumar(ligado: bool, compacta: bool) -> void:
	columns = 2 if compacta else 1
	for l: LinhaHipotese in _linhas.values():
		l.compacta = compacta
		l.interativa = ligado and not l.riscada
		l.lendo = false
		l.marca = ""


func ler(ligado: bool) -> void:
	perguntar(false)
	for l: LinhaHipotese in _linhas.values():
		l.lendo = ligado and not l.riscada


func animar(probabilidades: Dictionary) -> void:
	for id: String in _linhas:
		_linhas[id].ir_para(probabilidades[id])


## `marca`: "certo", "errado" ou "" (nenhuma).
func marcar(id: String, marca: String) -> void:
	_linhas[id].marca = marca


func riscar(id: String) -> void:
	_linhas[id].riscada = true
