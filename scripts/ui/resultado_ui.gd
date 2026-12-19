class_name ResultadoUI
extends Panel
## Tela de resultado do atendimento: nota, ganhos, desfecho e feedback.

signal fechou

var caso: Dictionary
var r: Dictionary


static func criar(caso_: Dictionary, resultado: Dictionary) -> ResultadoUI:
	var ui := ResultadoUI.new()
	ui.caso = caso_
	ui.r = resultado
	return ui


func _ready() -> void:
	theme = Tema.tema()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var rol := ScrollContainer.new()
	rol.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rol.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(rol)
	var margem := MarginContainer.new()
	margem.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for lado in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 8)
	rol.add_child(margem)
	var papel := Tema.folha()
	margem.add_child(papel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	papel.add_child(col)

	# placar
	col.add_child(Estrelas.criar(int(r.estrelas), 36))
	var nota := Tema.titulo_pixel("%d/100" % int(r.nota), 40)
	nota.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(nota)

	var ganhos := GridContainer.new()
	ganhos.columns = 2
	ganhos.add_theme_constant_override("h_separation", 6)
	ganhos.add_theme_constant_override("v_separation", 6)
	var rep: int = r.reputacao
	for g in [["+%d" % int(r.xp), "XP", "estrela"], ["+%d" % int(r.moedas), "moedas", "moeda"], [("+%d" % rep) if rep > 0 else str(rep), "reputação", "coracao"], [str(int(r.tempo_total)), "minutos", "relogio"]]:
		var p := PanelContainer.new()
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.add_theme_stylebox_override("panel", Tema.cartao())
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		h.add_child(Tema.icone(g[2]))
		var n := Tema.titulo_pixel(g[0], 18)
		n.autowrap_mode = TextServer.AUTOWRAP_OFF
		n.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		h.add_child(n)
		var l := Tema.rotulo(g[1], 12, Tema.SUAVE)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		h.add_child(l)
		p.add_child(h)
		ganhos.add_child(p)
	col.add_child(ganhos)

	# desfecho
	var destino: Dictionary = r.destino
	var cor_borda := Tema.VERDE if destino.resultado == "ideal" else Tema.AMBAR if destino.resultado == "aceitavel" else Tema.VERMELHO
	var est := Tema.cartao()
	est.border_width_left = 4
	est.border_color = cor_borda
	col.add_child(_bloco("O que aconteceu", [destino.desfecho, destino.porque], est))

	_lista(col, "Faltou", r.faltou, Tema.VERMELHO_CLARO)
	_lista(col, "Erros", r.erros, Tema.VERMELHO_CLARO)
	_lista(col, "Fora do prazo", r.atrasos, Tema.AMBAR_CLARO)
	_lista(col, "Você acertou", r.acertos, Tema.VERDE_CLARO)
	_lista(col, "Sem o equipamento", r.trancadas, Tema.FUNDO)

	col.add_child(_bloco("Para levar", [caso.ensinamento], Tema.cartao(Color("#fffaf0"), Tema.VERDE)))
	var refs: Array = caso.referencias.map(func(x): return "• " + x.texto)
	col.add_child(_bloco("Referências", refs, Tema.cartao(), 12))
	if caso.revisao.status == "rascunho":
		col.add_child(Tema.rotulo("Caso em rascunho, aguardando revisão médica. Conteúdo educacional; não substitui orientação médica.", 12, Tema.SUAVE))

	var voltar := Tema.botao_primario("Voltar ao postinho")
	voltar.name = "voltar"
	voltar.pressed.connect(func(): fechou.emit())
	col.add_child(voltar)


func _bloco(titulo: String, textos: Array, estilo: StyleBox, tamanho := 14) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", estilo)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.add_child(Tema.rotulo(titulo, 15, Tema.TINTA, true))
	for i in textos.size():
		v.add_child(Tema.rotulo(textos[i], tamanho, Tema.TINTA if i == 0 else Tema.SUAVE))
	p.add_child(v)
	return p


func _lista(col: VBoxContainer, titulo: String, itens: Array, cor: Color) -> void:
	if itens.is_empty():
		return
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Tema.caixa(cor, 10, Color.TRANSPARENT, 0, 12))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	v.add_child(Tema.rotulo(titulo, 15, Tema.TINTA, true))
	for item in itens:
		var rt := RichTextLabel.new()
		rt.bbcode_enabled = true
		rt.fit_content = true
		rt.scroll_active = false
		rt.add_theme_font_size_override("normal_font_size", 14)
		rt.add_theme_font_size_override("bold_font_size", 14)
		var rotulo: String = item.rotulo
		if not (rotulo.ends_with(".") or rotulo.ends_with("?")):
			rotulo += "."
		rt.text = "[b]%s[/b] %s" % [rotulo.replace("[", "[lb]"), String(item.porque).replace("[", "[lb]")]
		v.add_child(rt)
	p.add_child(v)
	col.add_child(p)
