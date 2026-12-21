class_name AtendimentoUI
extends Panel
## Tela do atendimento: uma prancheta sobre a mesa, com o paciente, as abas
## (anamnese, exame, exames, conduta), as ações e o prontuário.

signal terminou(resultado: Dictionary)

const ABAS := [
	["anamnese", "Anamnese"],
	["exame_fisico", "Exame"],
	["exames", "Exames"],
	["medidas", "Conduta"],
]
const ICONES_ABA := {"anamnese": "prancheta", "exame_fisico": "estetoscopio", "exames": "lupa", "medidas": "comprimido"}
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
var _icone_relogio: TextureRect
var _acoes: VBoxContainer
var _pront: VBoxContainer
var _rolagem: ScrollContainer
var _botoes_aba := {}


static func criar(atendimento: Atendimento) -> AtendimentoUI:
	var ui := AtendimentoUI.new()
	ui.at = atendimento
	return ui


func _ready() -> void:
	theme = Tema.tema()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margem := MarginContainer.new()
	margem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(margem)
	Tema.margem_segura(margem, Tema.seguras(self), Vector4(6, 4, 6, 6))
	var prancheta := PanelContainer.new()
	prancheta.add_theme_stylebox_override("panel", EstiloHD.vertical("prancheta", 200, 70, [24.0, 82.0, 24.0, 26.0]))
	margem.add_child(prancheta)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	prancheta.add_child(col)

	# cabeçalho: foto, nome, idade e relógio
	var pac: Dictionary = at.caso.paciente
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 8)
	col.add_child(topo)
	var foto := Tema.polaroid(pac.get("retrato", "seu_antonio"), "dor", 64)
	topo.add_child(foto)
	var direita := VBoxContainer.new()
	direita.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	direita.add_theme_constant_override("separation", 4)
	topo.add_child(direita)
	var linha_nome := HBoxContainer.new()
	direita.add_child(linha_nome)
	var nomes := VBoxContainer.new()
	nomes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nomes.add_theme_constant_override("separation", -4)
	nomes.add_child(Tema.titulo_pixel(String(pac.nome).to_upper(), 17, Tema.TINTA, Tema.TETO_FIXO))
	var idade := HBoxContainer.new()
	idade.add_theme_constant_override("separation", 3)
	idade.add_child(Tema.icone("coracao", 14))
	idade.add_child(Tema.titulo_pixel("%d ANOS" % int(pac.idade), Tema.T_LEGENDA, Tema.SUAVE, Tema.TETO_FIXO))
	nomes.add_child(idade)
	linha_nome.add_child(nomes)
	var relogio := HBoxContainer.new()
	relogio.add_theme_constant_override("separation", 3)
	relogio.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_icone_relogio = Tema.icone("relogio", 18)
	relogio.add_child(_icone_relogio)
	_relogio = Tema.titulo_pixel("0 min", 14, Tema.TINTA, Tema.TETO_FIXO)
	_relogio.autowrap_mode = TextServer.AUTOWRAP_OFF
	relogio.add_child(_relogio)
	linha_nome.add_child(relogio)

	# fala do paciente num balão
	var fala := PanelContainer.new()
	fala.add_theme_stylebox_override("panel", Tema.peca("balao", 0.27, [17.0, 7.0, 10.0, 8.0]))
	fala.add_child(Tema.rotulo("“%s”" % pac.queixa, Tema.T_CORPO))
	direita.add_child(fala)

	# abas coloridas
	var abas := HBoxContainer.new()
	abas.name = "abas"
	abas.add_theme_constant_override("separation", 2)
	col.add_child(abas)
	for a in ABAS:
		var b := Button.new()
		b.name = "aba_" + a[0]
		b.text = String(a[1]).to_upper()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = Tema.ALVO
		b.add_theme_font_override("font", Tema.fonte_pixel)
		# abas têm largura fixa: o rótulo não passa do tamanho padrão
		b.add_theme_font_size_override("font_size", Tema.tam(15 * 1.35, 1.0))
		for estado in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
			b.add_theme_color_override(estado, Color.WHITE)
		b.add_theme_color_override("font_outline_color", Tema.TINTAS_ABA[Tema.CORES_ABA[a[0]]].darkened(0.3))
		b.add_theme_constant_override("outline_size", 5)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		b.set_meta("som", "tab-switch")
		b.pressed.connect(_trocar_aba.bind(a[0]))
		abas.add_child(b)
		_botoes_aba[a[0]] = b
	_pintar_abas()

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
	var titulo := PanelContainer.new()
	titulo.add_theme_stylebox_override("panel", Tema.peca("fita", 0.26, [14.0, 4.0, 14.0, 4.0]))
	titulo.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	titulo.add_child(Tema.titulo_pixel("PRONTUÁRIO", 15, Tema.TINTA, Tema.TETO_FIXO))
	conteudo.add_child(titulo)
	_pront = VBoxContainer.new()
	_pront.add_theme_constant_override("separation", 8)
	conteudo.add_child(_pront)

	_desenhar_acoes()
	_desenhar_prontuario()


func _trocar_aba(nova: String) -> void:
	aba = nova
	_armado = ""
	_pintar_abas()
	_desenhar_acoes()
	_rolagem.scroll_vertical = 0


func _pintar_abas() -> void:
	for chave in _botoes_aba:
		var cor: String = Tema.CORES_ABA[chave]
		var b: Button = _botoes_aba[chave]
		var ativa: bool = chave == aba
		# não só a cor: a aba escolhida é mais alta e as outras ficam mais claras
		b.custom_minimum_size.y = Tema.ALVO + (8 if ativa else 0)
		b.size_flags_vertical = Control.SIZE_SHRINK_END
		b.modulate = Color.WHITE if ativa else Color(1, 1, 1, 0.72)
		b.accessibility_name = "Aba %s%s" % [b.text.capitalize(), " (aberta)" if ativa else ""]
		var est := Tema.peca("aba_%s%s" % [cor, "" if ativa else "_off"], 0.3, [4.0, 6.0 if ativa else 7.0, 4.0, 5.0])
		for estado in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(estado, est if estado != "hover" else est.copia_com_tom(Color(1.06, 1.06, 1.06)))


func _botao_acao(icone: String, esquerda: String, direita: String, cor_direita := Tema.SUAVE, relogio := true) -> Button:
	var b := Button.new()
	b.custom_minimum_size.y = Tema.ALVO
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var cor: String = Tema.CORES_ABA[aba]
	var est := Tema.peca("linha_" + cor, 0.26, [12.0, 8.0, 12.0, 9.0])
	b.add_theme_stylebox_override("normal", est)
	b.add_theme_stylebox_override("hover", est.copia_com_tom(Color(1.04, 1.04, 1.0)))
	b.add_theme_stylebox_override("pressed", est.copia_com_tom(Color(0.86, 0.86, 0.84)))
	b.add_theme_stylebox_override("disabled", est.copia_com_tom(Color(1, 1, 1, 0.5)))
	var linha := HBoxContainer.new()
	linha.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	linha.offset_left = 12
	linha.offset_right = -12
	linha.add_theme_constant_override("separation", 6)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if icone != "":
		linha.add_child(Tema.icone(icone, 22))
	var l1 := Tema.rotulo(esquerda, Tema.T_DESTAQUE, Tema.TINTA, true)
	l1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l1.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	linha.add_child(l1)
	if direita != "":
		if relogio:
			linha.add_child(Tema.icone("relogio", 14))
		var l2 := Tema.rotulo(direita, Tema.T_NOTA, cor_direita, true, Tema.TETO_FIXO)
		l2.autowrap_mode = TextServer.AUTOWRAP_OFF
		l2.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		linha.add_child(l2)
	b.add_child(linha)
	# altura acompanha o texto quando ele quebra linha
	l1.resized.connect(func(): b.custom_minimum_size.y = maxf(Tema.ALVO, l1.size.y + 18))
	return b


func _desenhar_acoes() -> void:
	for filho in _acoes.get_children():
		_acoes.remove_child(filho)
		filho.queue_free()

	for acao in at.acoes_da_categoria(aba):
		var livre := at.disponivel(acao)
		var feita := at.feita(acao.id)
		var nota := "+%d min" % int(acao.tempo)
		var cor := Tema.SUAVE
		var icone: String = ICONES_ABA[aba]
		var com_relogio := true
		if not livre:
			nota = "precisa de " + NOMES_EQUIP[acao.requer]
			icone = "cadeado"
			com_relogio = false
		elif feita:
			nota = "feito"
			cor = Tema.VERDE
			icone = "certo"
			com_relogio = false
		var b := _botao_acao(icone, acao.rotulo, nota, cor, com_relogio)
		b.name = "acao_" + acao.id
		b.disabled = feita or not livre
		b.set_meta("som", "select-item")
		b.pressed.connect(_executar.bind(acao.id))
		_acoes.add_child(b)

	if aba == "medidas":
		var sep := HSeparator.new()
		sep.add_theme_constant_override("separation", 10)
		_acoes.add_child(sep)
		_acoes.add_child(Tema.titulo_pixel("DECISÃO FINAL", 16, Tema.TINTA, Tema.TETO_FIXO))
		_acoes.add_child(Tema.rotulo("Escolher o destino encerra o atendimento. Toque duas vezes para confirmar.", Tema.T_APOIO, Tema.SUAVE))
		for d in at.caso.destinos:
			var armado: bool = _armado == d.id
			var b := _botao_acao("alerta" if armado else "ambulancia" if d.id == "samu" else "casa",
				("Confirmar: " if armado else "") + d.rotulo, "")
			b.name = "destino_" + d.id
			if armado:
				var ouro := Tema.peca("botao_dourado", 0.3, [14.0, 8.0, 14.0, 10.0])
				b.add_theme_stylebox_override("normal", ouro)
				b.add_theme_stylebox_override("hover", ouro)
			b.pressed.connect(_destino.bind(d.id))
			_acoes.add_child(b)


func _executar(acao_id: String) -> void:
	var acao := at.executar(acao_id)
	if acao.is_empty():
		return
	prontuario.push_front(acao)
	_desenhar_acoes()
	_desenhar_prontuario()
	# a anotação nova "cai" no prontuário com um pequeno pop
	if _pront.get_child_count() > 0:
		var nova: Control = _pront.get_child(0)
		nova.modulate = Color(1, 1, 1, 0)
		var tw := create_tween()
		tw.tween_property(nova, "modulate:a", 1.0, 0.18)


func _destino(destino_id: String) -> void:
	if _armado != destino_id:
		_armado = destino_id
		_desenhar_acoes()
		return
	terminou.emit(at.encerrar(destino_id))


func _desenhar_prontuario() -> void:
	_relogio.text = "%d min" % at.minuto
	var estourado := at.minuto > int(at.caso.tempoIdeal)
	_relogio.add_theme_color_override("font_color", Tema.VERMELHO if estourado else Tema.TINTA)
	# não só a cor: passou do tempo ideal, o relógio vira um alerta
	_icone_relogio.texture = load("res://arte/hd/icones/%s.png" % ("alerta" if estourado else "relogio"))
	_relogio.accessibility_name = "%d minutos%s" % [at.minuto, ", passou do tempo ideal" if estourado else ""]

	for filho in _pront.get_children():
		_pront.remove_child(filho)
		filho.queue_free()
	if prontuario.is_empty():
		_pront.add_child(Tema.rotulo("Nada registrado ainda. Escolha o que fazer acima.", Tema.T_APOIO, Tema.SUAVE))
		return
	for acao in prontuario:
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 2)
		var cat: String = Tema.CORES_ABA.get(acao.get("categoria", aba), "verde")
		v.add_child(Tema.rotulo("• " + acao.rotulo, Tema.T_APOIO, Tema.TINTAS_ABA[cat], true))
		v.add_child(Tema.rotulo(acao.resposta, Tema.T_CORPO))
		if acao.has("anexo") and acao.anexo.tipo == "ecg":
			var rol := ScrollContainer.new()
			rol.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			var g := ECGGrafico.criar(acao.anexo.padrao, 3.0)
			rol.custom_minimum_size.y = g.custom_minimum_size.y + 10
			rol.add_child(g)
			v.add_child(rol)
			v.add_child(Tema.rotulo("Arraste para o lado para ver todas as derivações.", Tema.T_NOTA, Tema.SUAVE))
		_pront.add_child(v)
