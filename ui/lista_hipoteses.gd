class_name ListaHipoteses
extends GridContainer
## As quatro hipóteses com a barra de quanto as pistas apontam para cada uma.
## `perguntar` transforma cada linha em botão; `ler` mostra as setas de favorece e afasta;
## `resumir` encolhe tudo em duas colunas, para sobrar espaço às pistas.

signal escolheu(id: String)
signal leu(id: String, sentido: String)

const TEMPO_DA_TROCA := 0.55

var _linhas: Dictionary = {}
var _lider := ""
## De onde a moldura parte quando a liderança troca; sobrevive a um empate.
var _ultimo_lider := ""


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
	_marcar_lider(Atendimento.lider(probabilidades))
	_ultimo_lider = _lider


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
	var novo := Atendimento.lider(probabilidades)
	if novo == _lider:
		return
	var antes := _ultimo_lider
	if novo != "":
		_ultimo_lider = novo
	if antes in ["", novo] or novo == "" or Progresso.movimento_reduzido():
		_marcar_lider(novo)
		if novo != "":
			Tema.saltar(_linhas[novo], Progresso.movimento_reduzido())
		return
	_marcar_lider("")
	_lider = novo
	# As linhas acabaram de mudar de tamanho; a moldura parte delas já arrumadas.
	await get_tree().process_frame
	if not is_inside_tree():
		_marcar_lider(novo)
		return
	var m := _Moldura.new(_linhas[antes], _linhas[novo])
	add_child(m)
	m.chegou.connect(func() -> void:
		_marcar_lider(_lider)
		if _lider == novo and is_inside_tree():
			Tema.saltar(_linhas[novo], false))


func _marcar_lider(id: String) -> void:
	_lider = id
	for outra: String in _linhas:
		_linhas[outra].lider = outra == id


## `marca`: "certo", "errado" ou "" (nenhuma).
func marcar(id: String, marca: String) -> void:
	_linhas[id].marca = marca


func riscar(id: String) -> void:
	_linhas[id].riscada = true


## Moldura que viaja da hipótese que liderava até a nova. É Node2D para a grade não a arrumar.
class _Moldura extends Node2D:
	signal chegou

	var _de: Rect2
	var _para: Rect2
	var _x := 0.0

	func _init(de: Control, para: Control) -> void:
		_de = de.get_rect()
		_para = para.get_rect()

	func _ready() -> void:
		var t := create_tween()
		t.tween_method(_andar, 0.0, 1.0, TEMPO_DA_TROCA).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		t.tween_callback(chegou.emit)
		t.tween_property(self, "modulate:a", 0.0, 0.35)
		t.tween_callback(queue_free)

	func _exit_tree() -> void:
		if _x < 1.0:
			chegou.emit()
		queue_free()

	func _andar(x: float) -> void:
		_x = x
		queue_redraw()

	func _draw() -> void:
		var caixa := Tema.caixa(Color(Tema.AMBAR, 0.18), 12, Tema.AMBAR, 3)
		draw_style_box(caixa, Rect2(_de.position.lerp(_para.position, _x), _de.size.lerp(_para.size, _x)))
