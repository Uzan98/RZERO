class_name AtendimentoUI
extends Panel
## Tela do atendimento: anamnese, exame físico, exames, conduta e prontuário.

signal terminou(resultado: Dictionary)

const ABAS := [
	["anamnese", "Anamnese"],
	["exame_fisico", "Exame"],
	["exames", "Exames"],
	["medidas", "Conduta"],
]
const NOMES_EQUIP := {
	"esfigmomanometro": "esfigmomanômetro",
	"oximetro": "oxímetro",
	"glicosimetro": "glicosímetro",
	"eletrocardiografo": "eletrocardiógrafo",
}

var at: Atendimento
var aba := "anamnese"
var prontuario: Array = []
var _armado := ""

var _relogio: Label
var _acoes: VBoxContainer
var _pront: VBoxContainer
var _rolagem: ScrollContainer


static func criar(atendimento: Atendimento) -> AtendimentoUI:
	var ui := AtendimentoUI.new()
	ui.at = atendimento
	return ui


func _ready() -> void:
	theme = Tema.tema()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margem := MarginContainer.new()
	margem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lado in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 8)
	add_child(margem)
	var papel := Tema.folha()
	margem.add_child(papel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	papel.add_child(col)

	# cabeçalho
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 10)
	col.add_child(topo)
	var pac_retrato: String = at.caso.paciente.get("retrato", "")
	if pac_retrato != "":
		topo.add_child(Tema.retrato_emoldurado(pac_retrato, "dor"))
	var nomes := VBoxContainer.new()
	nomes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nomes.add_theme_constant_override("separation", 0)
	var pac: Dictionary = at.caso.paciente
	nomes.add_child(Tema.titulo_pixel("%s, %d anos" % [pac.nome, int(pac.idade)], 17))
	nomes.add_child(Tema.rotulo("Postinho · %s" % at.caso.titulo, 13, Tema.SUAVE))
	topo.add_child(nomes)
	var caixa_relogio := PanelContainer.new()
	caixa_relogio.add_theme_stylebox_override("panel", Tema.cartao(Tema.VERDE_CLARO, Tema.VERDE))
	caixa_relogio.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var linha_relogio := HBoxContainer.new()
	linha_relogio.add_theme_constant_override("separation", 4)
	linha_relogio.add_child(Tema.icone("relogio"))
	_relogio = Tema.titulo_pixel("0 min", 18, Tema.VERDE_ESCURO)
	_relogio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_relogio.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_relogio.autowrap_mode = TextServer.AUTOWRAP_OFF
	linha_relogio.add_child(_relogio)
	caixa_relogio.add_child(linha_relogio)
	topo.add_child(caixa_relogio)

	# fala do paciente
	var fala := PanelContainer.new()
	var balao := Tema.pixel("balao", 10, 12)
	balao.texture_margin_left = 22  # o rabinho do balão não pode esticar
	balao.texture_margin_bottom = 16
	balao.content_margin_bottom = 20
	fala.add_theme_stylebox_override("panel", balao)
	fala.add_child(Tema.rotulo("“%s”" % pac.queixa, 15))
	col.add_child(fala)

	# abas
	var abas := TabBar.new()
	abas.tab_alignment = TabBar.ALIGNMENT_CENTER
	abas.clip_tabs = false
	for a in ABAS:
		abas.add_tab(a[1])
	abas.tab_changed.connect(func(i):
		aba = ABAS[i][0]
		_armado = ""
		_desenhar_acoes()
		_rolagem.scroll_vertical = 0)
	col.add_child(abas)

	# ações + prontuário, numa rolagem só
	_rolagem = ScrollContainer.new()
	_rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(_rolagem)
	var conteudo := VBoxContainer.new()
	conteudo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	conteudo.add_theme_constant_override("separation", 8)
	_rolagem.add_child(conteudo)

	_acoes = VBoxContainer.new()
	_acoes.add_theme_constant_override("separation", 6)
	conteudo.add_child(_acoes)
	var t := Tema.titulo_pixel("Prontuário", 16)
	t.add_theme_constant_override("line_spacing", 0)
	conteudo.add_child(t)
	_pront = VBoxContainer.new()
	_pront.add_theme_constant_override("separation", 6)
	conteudo.add_child(_pront)

	_desenhar_acoes()
	_desenhar_prontuario()


func _botao_acao(esquerda: String, direita: String, cor_direita := Tema.SUAVE) -> Button:
	var b := Button.new()
	b.custom_minimum_size.y = 44
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var linha := HBoxContainer.new()
	linha.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	linha.offset_left = 12
	linha.offset_right = -12
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l1 := Tema.rotulo(esquerda, 14)
	l1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l1.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l2 := Tema.rotulo(direita, 12, cor_direita)
	l2.autowrap_mode = TextServer.AUTOWRAP_OFF
	l2.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(l1)
	linha.add_child(l2)
	b.add_child(linha)
	# altura acompanha o texto quando ele quebra linha
	l1.resized.connect(func(): b.custom_minimum_size.y = maxf(44, l1.size.y + 16))
	return b


func _desenhar_acoes() -> void:
	for filho in _acoes.get_children():
		_acoes.remove_child(filho)
		filho.queue_free()

	for acao in at.acoes_da_categoria(aba):
		var livre := at.disponivel(acao)
		var feita := at.feita(acao.id)
		var nota := "%d min" % int(acao.tempo)
		var cor := Tema.SUAVE
		if not livre:
			nota = "precisa de " + NOMES_EQUIP[acao.requer]
		elif feita:
			nota = "feito"
			cor = Tema.VERDE
		var b := _botao_acao(acao.rotulo, nota, cor)
		b.name = "acao_" + acao.id
		if feita:
			b.add_theme_stylebox_override("disabled", Tema.caixa(Tema.VERDE_CLARO, 10))
		b.disabled = feita or not livre
		b.pressed.connect(_executar.bind(acao.id))
		_acoes.add_child(b)

	if aba == "medidas":
		var sep := HSeparator.new()
		sep.add_theme_constant_override("separation", 12)
		_acoes.add_child(sep)
		_acoes.add_child(Tema.titulo_pixel("Decisão final", 16))
		_acoes.add_child(Tema.rotulo("Escolher o destino encerra o atendimento. Toque duas vezes para confirmar.", 13, Tema.SUAVE))
		for d in at.caso.destinos:
			var armado: bool = _armado == d.id
			var b := _botao_acao(("Confirmar: " if armado else "") + d.rotulo, "")
			b.name = "destino_" + d.id
			var cor := Tema.AMBAR if armado else Tema.PAPEL
			b.add_theme_stylebox_override("normal", Tema.caixa(cor, 10, Tema.VERDE_ESCURO, 1))
			b.add_theme_stylebox_override("hover", Tema.caixa(Tema.AMBAR_CLARO if not armado else Tema.AMBAR, 10, Tema.VERDE_ESCURO, 1))
			b.pressed.connect(_destino.bind(d.id))
			_acoes.add_child(b)


func _executar(acao_id: String) -> void:
	var acao := at.executar(acao_id)
	if acao.is_empty():
		return
	prontuario.push_front(acao)
	_desenhar_acoes()
	_desenhar_prontuario()


func _destino(destino_id: String) -> void:
	if _armado != destino_id:
		_armado = destino_id
		_desenhar_acoes()
		return
	terminou.emit(at.encerrar(destino_id))


func _desenhar_prontuario() -> void:
	_relogio.text = "%d min" % at.minuto
	var estourado := at.minuto > int(at.caso.tempoIdeal)
	_relogio.add_theme_color_override("font_color", Tema.VERMELHO if estourado else Tema.VERDE_ESCURO)

	for filho in _pront.get_children():
		_pront.remove_child(filho)
		filho.queue_free()
	if prontuario.is_empty():
		_pront.add_child(Tema.rotulo("Nada registrado ainda. Escolha o que fazer acima.", 13, Tema.SUAVE))
		return
	for acao in prontuario:
		var cartao := PanelContainer.new()
		cartao.add_theme_stylebox_override("panel", Tema.cartao())
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 4)
		cartao.add_child(v)
		v.add_child(Tema.rotulo(acao.rotulo, 13, Tema.VERDE, true))
		v.add_child(Tema.rotulo(acao.resposta, 14))
		if acao.has("anexo") and acao.anexo.tipo == "ecg":
			var rol := ScrollContainer.new()
			rol.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			var g := ECGGrafico.criar(acao.anexo.padrao, 3.0)
			rol.custom_minimum_size.y = g.custom_minimum_size.y + 10
			rol.add_child(g)
			v.add_child(rol)
			v.add_child(Tema.rotulo("Arraste para o lado para ver todas as derivações.", 12, Tema.SUAVE))
		_pront.add_child(cartao)
