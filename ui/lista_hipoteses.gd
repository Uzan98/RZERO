class_name ListaHipoteses
extends VBoxContainer
## As quatro hipóteses com a barra de quanto as pistas apontam para cada uma.
## Vira lista de botões quando `perguntar` está ligado.

signal escolheu(id: String)

var _linhas: Dictionary = {}


func _init(hipoteses: Array, probabilidades: Dictionary) -> void:
	add_theme_constant_override("separation", 5)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for h: Dictionary in hipoteses:
		var l := LinhaHipotese.new(h.nome, probabilidades[h.id])
		l.pressed.connect(func() -> void: escolheu.emit(h.id))
		_linhas[h.id] = l
		add_child(l)


func perguntar(ligado: bool) -> void:
	for l: LinhaHipotese in _linhas.values():
		l.interativa = ligado and not l.riscada
		l.marca = ""


func animar(probabilidades: Dictionary) -> void:
	for id: String in _linhas:
		_linhas[id].ir_para(probabilidades[id])


## `marca`: "certo", "errado" ou "" (nenhuma).
func marcar(id: String, marca: String) -> void:
	_linhas[id].marca = marca


func riscar(id: String) -> void:
	_linhas[id].riscada = true
