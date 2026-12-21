class_name Monitor
extends PanelContainer
## Monitor à beira do leito: traçado correndo na frequência do caso e os sinais vitais.

const VELOCIDADE := 62.0  ## unidades por segundo
const LACUNA := 16.0
const MOLDURA := Color(Tema.VERDE, 0.25)

var padrao := "normal"
var perigo := 0.0
var parado := false
## Resta no máximo uma ação: a moldura pulsa em coral.
var alerta := false:
	set(v):
		if v != alerta:
			alerta = v
			_tempo_de_alerta = 0.0

var _tela: Control
var _valores: Dictionary = {}
var _amostras := PackedFloat32Array()
var _cursor := 0.0
var _fase := 0.0
var _batida := 0
var _fc := 72.0
var _caixa: StyleBoxFlat
var _sinais: Dictionary = {}
var _tempo_de_alerta := 0.0

signal bateu


func _init() -> void:
	_caixa = Tema.caixa(Color("#04100fd9"), 12, MOLDURA, 1, Vector2(10, 4))
	add_theme_stylebox_override("panel", _caixa)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fila := Tema.linha(12)
	add_child(fila)
	_tela = Control.new()
	_tela.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tela.custom_minimum_size = Vector2(80, 42)
	_tela.clip_contents = true
	_tela.draw.connect(_desenhar)
	fila.add_child(_tela)
	for campo: Array in [["fc", "FC", Tema.VERDE], ["pa", "PA", Tema.CREME], ["sat", "SAT", Color("#7fc8ff")]]:
		var c := Tema.coluna(-4)
		c.size_flags_horizontal = Control.SIZE_SHRINK_END
		c.alignment = BoxContainer.ALIGNMENT_CENTER
		c.add_child(Tema.rotulo(campo[1], 11, Color(campo[2], 0.8), "negrito", Tema.TETO_FIXO))
		var v := Tema.rotulo("--", 20, campo[2], "titulo", Tema.TETO_FIXO)
		c.add_child(v)
		_valores[campo[0]] = v
		fila.add_child(c)


## Atualiza os sinais. `perigo` (0 a 1) pinta o que está saindo do normal.
func mostrar(sinais: Dictionary) -> void:
	_sinais = sinais
	_fc = clampf(sinais.fc, 25.0, 190.0)
	_valores.fc.text = "%d" % roundi(sinais.fc)
	_valores.pa.text = "%d/%d" % [roundi(sinais.pas), roundi(sinais.pad)]
	_valores.sat.text = "%d%%" % roundi(sinais.sat)
	_pintar("fc", sinais.fc < 50 or sinais.fc > 110, Tema.VERDE)
	_pintar("pa", sinais.pas < 95 or sinais.pas > 175, Tema.CREME)
	_pintar("sat", sinais.sat < 93, Color("#7fc8ff"))
	accessibility_name = "Monitor: frequência %s, pressão %s, saturação %s" % [_valores.fc.text, _valores.pa.text, _valores.sat.text]


## Os números caminham até `sinais`, como num paciente que responde ao tratamento.
func recuperar(sinais: Dictionary, tempo := 1.6) -> void:
	alerta = false
	if Progresso.movimento_reduzido():
		mostrar(sinais)
		return
	var antes := _sinais
	create_tween().tween_method(func(x: float) -> void:
		var agora := {}
		for chave: String in sinais:
			agora[chave] = lerpf(antes[chave], sinais[chave], x)
		mostrar(agora), 0.0, 1.0, tempo).set_trans(Tween.TRANS_SINE)


func _pintar(campo: String, alterado: bool, normal: Color) -> void:
	_valores[campo].add_theme_color_override("font_color", Tema.CORAL if alterado else normal)


func _pulsar(delta: float) -> void:
	_tempo_de_alerta += delta
	var brilho := 1.0 if Progresso.movimento_reduzido() else 0.55 + 0.45 * cos(_tempo_de_alerta * TAU * 0.8)
	var cor := Color(Tema.CORAL, brilho) if alerta else MOLDURA
	if _caixa.border_color != cor:
		_caixa.border_color = cor
		_caixa.set_border_width_all(2 if alerta else 1)


func _process(delta: float) -> void:
	_pulsar(delta)
	var largura := int(_tela.size.x)
	if largura <= 0:
		return
	if _amostras.size() != largura:
		_amostras.resize(largura)
		_amostras.fill(0.0)
		_cursor = 0.0
	var ondas := ECG.ondas(padrao, "DII")
	var passos := VELOCIDADE * delta
	var dt := delta / maxf(passos, 0.001)
	var alvo := _cursor + passos
	while _cursor < alvo:
		_fase += dt
		var rr := ECG.intervalo_rr(padrao, _batida) * float(ECG.LAUDOS[padrao].fc) / _fc
		if _fase >= rr:
			_fase -= rr
			_batida += 1
			bateu.emit()
		_amostras[int(_cursor) % largura] = 0.0 if parado else ECG.voltagem(_fase * minf(1.0, 0.75 / rr + 0.35), ondas)
		_cursor += 1.0
	_tela.queue_redraw()


func _desenhar() -> void:
	var h := _tela.size.y
	var largura := _amostras.size()
	if largura == 0:
		return
	var cabeca := int(_cursor) % largura
	var trecho := PackedVector2Array()
	for x in largura:
		var distancia := posmod(x - cabeca, largura)
		if distancia < LACUNA:
			_riscar(trecho)
			trecho = PackedVector2Array()
			continue
		trecho.append(Vector2(x, h * 0.66 - _amostras[x] * h * 0.42))
	_riscar(trecho)


func _riscar(pontos: PackedVector2Array) -> void:
	if pontos.size() < 2:
		return
	_tela.draw_polyline(pontos, Color(Tema.VERDE, 0.22), 5.0, true)
	_tela.draw_polyline(pontos, Tema.VERDE, 1.7, true)
