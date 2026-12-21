class_name LinhaHipotese
extends Button
## Uma hipótese: nome sobre a barra de probabilidade. Ao fechar o diagnóstico, a linha
## toda é um botão; ao ler uma pista, ela mostra "favorece" e "afasta".

signal leu(sentido: String)

const SENTIDOS := {"favorece": ["sobe", Tema.VERDE], "afasta": ["desce", Tema.CORAL]}
const ALTURA_COMPACTA := 48.0
const TEXTO_NIVEL := ["quase descartada", "pouco provável", "possível", "provável", "muito provável"]

var interativa := false:
	set(v):
		interativa = v
		disabled = not v
		queue_redraw()
var lendo := false:
	set(v):
		lendo = v
		_setas.visible = v
		_rotulo.offset_right = -(Tema.ALVO * 2 + 14) if v else -40.0
## Meia largura, com o nome em até duas linhas menores.
var compacta := false:
	set(v):
		compacta = v
		custom_minimum_size.y = ALTURA_COMPACTA if v else Tema.ALVO
		_rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if v else TextServer.AUTOWRAP_OFF
		_rotulo.max_lines_visible = 2 if v else -1
		_rotulo.add_theme_font_size_override("font_size", Tema.tam(Tema.T_NOTA + 1, 1.1) if v else Tema.tam(Tema.T_CORPO, 1.2))
		_rotulo.offset_left = 10.0 if v else 14.0
		_rotulo.offset_right = -10.0 if v else -40.0
var marca := "":
	set(v):
		marca = v
		_icone.mudar({"certo": "certo", "errado": "errado"}.get(v, ""), Tema.VERDE if v == "certo" else Tema.CORAL)
		queue_redraw()
## Na frente das outras: ganha uma fita âmbar à esquerda.
var lider := false:
	set(v):
		lider = v
		_descrever()
		queue_redraw()
var riscada := false:
	set(v):
		riscada = v
		_descrever()
		queue_redraw()

var _valor := 0.0
var _nome := ""
var _rotulo: Label
var _icone: Icone
var _setas: HBoxContainer


func _init(nome: String, valor: float) -> void:
	_nome = nome
	_valor = valor
	set_meta("som", "")
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	custom_minimum_size.y = Tema.ALVO
	for estado: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(estado, StyleBoxEmpty.new())
	_rotulo = Tema.rotulo(nome, Tema.T_CORPO, Tema.CREME, "negrito", 1.2)
	_rotulo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rotulo.offset_left = 14
	_rotulo.offset_right = -40
	_rotulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_rotulo.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	add_child(_rotulo)
	_icone = Icone.criar("", 22)
	_icone.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	_icone.offset_left = -36
	_icone.offset_right = -14
	_icone.offset_top = -11
	_icone.offset_bottom = 11
	add_child(_icone)
	_setas = Tema.linha(4)
	_setas.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	_setas.offset_left = -(Tema.ALVO * 2 + 4)
	_setas.visible = false
	for sentido: String in SENTIDOS:
		_setas.add_child(_seta(sentido))
	add_child(_setas)
	disabled = true
	_descrever()


func _seta(sentido: String) -> Button:
	var b := Button.new()
	var cor: Color = SENTIDOS[sentido][1]
	b.accessibility_name = "%s %s" % [sentido.capitalize(), _nome]
	b.custom_minimum_size = Vector2(Tema.ALVO, Tema.ALVO)
	b.set_meta("som", "")
	for estado: String in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(estado, Tema.caixa(Color(cor, 0.4 if estado == "pressed" else 0.16), 12, cor, 2))
	var i := Icone.criar(SENTIDOS[sentido][0], 22, cor)
	i.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 11)
	b.add_child(i)
	b.pressed.connect(func() -> void: leu.emit(sentido))
	return b


func ir_para(valor: float) -> void:
	var antes := _valor
	create_tween().tween_method(_mudar, antes, valor, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _mudar(v: float) -> void:
	_valor = clampf(v, 0.0, 1.0)
	_descrever()
	queue_redraw()


func _descrever() -> void:
	var nivel: String = "descartada" if riscada else TEXTO_NIVEL[clampi(int(_valor * 5.0), 0, 4)]
	accessibility_name = "%s, %s%s" % [_nome, nivel, ", na frente" if lider else ""]


func _draw() -> void:
	var area := Rect2(Vector2.ZERO, size)
	var borda := Color.TRANSPARENT
	if marca == "certo":
		borda = Tema.VERDE
	elif marca == "errado":
		borda = Tema.CORAL
	elif interativa:
		borda = Color(Tema.AMBAR, 0.75)
	draw_style_box(Tema.caixa(Tema.CARTAO_ALTO if interativa else Tema.CARTAO, 12), area)
	if not riscada:
		var largura := maxf(size.x * _valor, 12.0)
		draw_style_box(Tema.caixa(Tema.VERDE_FUNDO.lerp(Color("#2f9183"), _valor), 12), Rect2(0, 0, largura, size.y))
	if lider:
		draw_style_box(Tema.caixa(Tema.AMBAR, 2), Rect2(3, 10, 4, size.y - 20))
	if borda.a > 0:
		var contorno := Tema.caixa(Color.TRANSPARENT, 12, borda, 2)
		contorno.draw_center = false
		draw_style_box(contorno, area)
	_rotulo.modulate.a = 0.55 if riscada else 1.0
	if riscada:
		draw_line(Vector2(14, size.y / 2), Vector2(size.x - 14 if compacta else minf(size.x - 40, 14 + _rotulo.get_minimum_size().x), size.y / 2), Tema.SUAVE, 2)
