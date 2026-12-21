class_name Botao
extends Button
## Botão do jogo: afunda ao toque, com ícone opcional e segunda linha opcional.
## O conteúdo é montado por dentro para o texto quebrar linha e o botão crescer.

const ESTILOS := {
	"primario": [Tema.AMBAR, Tema.AMBAR_ESCURO, Tema.TINTA],
	"secundario": [Tema.CARTAO_ALTO, Color("#122238"), Tema.CREME],
	"perigo": [Tema.CORAL_FUNDO, Color("#4d1a18"), Tema.CREME],
	"verde": [Tema.VERDE_FUNDO, Color("#103f3a"), Tema.CREME],
}
const PROFUNDIDADE := 4

var _corpo: MarginContainer


## `centro` alinha ao meio (ações); sem ele, o texto fica à esquerda (listas).
## `teto` limita o ajuste de texto onde várias opções precisam caber juntas.
static func criar(texto: String, ao_tocar: Callable, estilo := "secundario", icone := "", detalhe := "", centro := true, teto := 9.0) -> Botao:
	var b := Botao.new()
	var cores: Array = ESTILOS[estilo]
	b.accessibility_name = texto if detalhe == "" else "%s. %s" % [texto, detalhe]
	b._vestir(cores[0], cores[1])
	b._corpo = MarginContainer.new()
	b._corpo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b._corpo.set_anchors_preset(Control.PRESET_FULL_RECT)
	for lado: String in ["left", "right"]:
		b._corpo.add_theme_constant_override("margin_" + lado, 14)
	b._corpo.add_theme_constant_override("margin_top", 8)
	b._corpo.add_theme_constant_override("margin_bottom", 8 + PROFUNDIDADE)
	b.add_child(b._corpo)
	var fila := Tema.linha(10)
	fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.alignment = BoxContainer.ALIGNMENT_CENTER if centro else BoxContainer.ALIGNMENT_BEGIN
	b._corpo.add_child(fila)
	if icone != "":
		fila.add_child(Icone.criar(icone, 22, cores[2]))
	var textos := Tema.coluna(0)
	textos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	textos.alignment = BoxContainer.ALIGNMENT_CENTER
	textos.size_flags_horizontal = Control.SIZE_SHRINK_CENTER if centro else Control.SIZE_EXPAND_FILL
	fila.add_child(textos)
	var principal := Tema.rotulo(texto, Tema.T_CORPO, cores[2], "negrito", teto)
	textos.add_child(principal)
	if centro:
		principal.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	else:
		principal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if detalhe != "":
		var l := Tema.rotulo(detalhe, Tema.T_NOTA, Color(cores[2], 0.85), "texto", 1.2 if centro else 9.0)
		if centro:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		else:
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		textos.add_child(l)
	b._corpo.minimum_size_changed.connect(b._ajustar)
	b._ajustar()
	b.pressed.connect(ao_tocar)
	return b


## Botão quadrado só com ícone; `nome` é lido pelo leitor de tela.
static func de_icone(icone: String, nome: String, ao_tocar: Callable) -> Botao:
	var b := Botao.new()
	b.accessibility_name = nome
	b.custom_minimum_size = Vector2(Tema.ALVO, Tema.ALVO)
	for estado: String in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(estado, Tema.caixa(Color(Tema.NOITE, 0.62), 23))
	var i := Icone.criar(icone, 22)
	i.set_anchors_preset(Control.PRESET_CENTER)
	i.offset_left = -11
	i.offset_top = -11
	i.offset_right = 11
	i.offset_bottom = 11
	b.add_child(i)
	b.pressed.connect(ao_tocar)
	return b


func som(id: String) -> Botao:
	set_meta("som", id)
	return self


func esticar() -> Botao:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return self


## Coloca algo na ponta direita da fila (custo, seta).
func anexar(no: Control) -> Botao:
	no.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_corpo.get_child(0).add_child(no)
	return self


## `Button` ignora `_get_minimum_size`; o tamanho segue o conteúdo por aqui.
func _ajustar() -> void:
	var m := _corpo.get_combined_minimum_size()
	custom_minimum_size = Vector2(m.x, maxf(m.y, Tema.ALVO))


func _vestir(cor: Color, sombra: Color) -> void:
	for estado: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		var s := Tema.caixa(cor, 13)
		s.border_color = sombra
		s.border_width_bottom = PROFUNDIDADE
		if estado == "pressed":
			s.bg_color = cor.darkened(0.12)
			s.border_width_bottom = 1
			s.expand_margin_top = -(PROFUNDIDADE - 1)
		elif estado == "focus":
			s.draw_center = false
			s.set_border_width_all(2)
			s.border_color = Tema.CREME
		add_theme_stylebox_override(estado, s)
	button_down.connect(func() -> void: _corpo.position.y = PROFUNDIDADE - 1)
	button_up.connect(func() -> void: _corpo.position.y = 0)


func _notification(o_que: int) -> void:
	if o_que == NOTIFICATION_DRAW and disabled:
		modulate.a = 0.45
