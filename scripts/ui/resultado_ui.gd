class_name ResultadoUI
extends Panel
## Tela de resultado do atendimento: estrelas, nota, ganhos, desfecho (com
## ilustração) e o que acertou, faltou ou atrasou.

signal fechou

## Ilustração de cada destino (arte/hd/ilustracoes); sem entrada = sem imagem.
const ILUSTRACOES := {
	"samu": "desfecho_ambulancia",
	"retorno-exames": "desfecho_a_pe",
	"liberar": "desfecho_a_pe",
}

var caso: Dictionary
var r: Dictionary


static func criar(caso_: Dictionary, resultado: Dictionary) -> ResultadoUI:
	var ui := ResultadoUI.new()
	ui.caso = caso_
	ui.r = resultado
	return ui


func _ready() -> void:
	theme = Tema.tema()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var rol := ScrollContainer.new()
	rol.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rol.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(rol)
	var margem := MarginContainer.new()
	margem.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Tema.margem_segura(margem, Tema.seguras(self), Vector4(8, 6, 8, 8))
	rol.add_child(margem)
	var painel := PanelContainer.new()
	painel.add_theme_stylebox_override("panel", Tema.peca("painel_resultado", 0.3, [18.0, 12.0, 18.0, 20.0]))
	margem.add_child(painel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	painel.add_child(col)

	# faixa do título
	var faixa := Tema.imagem_ui("faixa_titulo", 300)
	faixa.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var titulo := Tema.contornado(Tema.titulo_pixel("ATENDIMENTO CONCLUÍDO!", 15, Color("#fff4cf"), Tema.TETO_FIXO), Color("#1d4a45"), 6)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	titulo.autowrap_mode = TextServer.AUTOWRAP_OFF
	titulo.set_anchors_preset(Control.PRESET_FULL_RECT)
	titulo.offset_bottom = -6
	faixa.add_child(titulo)
	col.add_child(faixa)

	# placar
	var estrelas := Estrelas.criar(int(r.estrelas), 54)
	col.add_child(estrelas)
	estrelas.animar()
	var n_estrelas := int(r.estrelas)
	var depois := 0.35 + 0.28 * n_estrelas
	Som.tocar("success-celebrate" if n_estrelas == 3 else "success-warm-chime" if n_estrelas >= 1 else "error-soft-thud", depois)
	if int(r.moedas) > 0:
		Som.tocar("coin-collect", depois + 0.5)
	var nota := Tema.contornado(Tema.titulo_pixel("%d/100" % int(r.nota), 40, Tema.OURO, Tema.TETO_FIXO), Color("#5a3510"), 10)
	nota.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nota.accessibility_name = "Nota %d de 100" % int(r.nota)
	col.add_child(nota)
	var frases := ["Revise o caso com calma", "Dá para melhorar", "Bom atendimento!", "Desempenho perfeito!"]
	var sub := PanelContainer.new()
	sub.add_theme_stylebox_override("panel", Tema.peca("fita", 0.24, [16.0, 3.0, 16.0, 3.0]))
	sub.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sub.add_child(Tema.titulo_pixel(String(frases[clampi(int(r.estrelas), 0, 3)]).to_upper(), 13))
	col.add_child(sub)

	# ganhos: quatro quadrinhos
	var ganhos := HBoxContainer.new()
	ganhos.add_theme_constant_override("separation", 4)
	var rep: int = r.reputacao
	for g in [["XP", "+%d" % int(r.xp), "estrela"], ["MOEDAS", "+%d" % int(r.moedas), "moeda"],
			["REPUTAÇÃO", ("+%d" % rep) if rep > 0 else str(rep), "coracao"], ["TEMPO", "%d min" % int(r.tempo_total), "relogio"]]:
		var p := PanelContainer.new()
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.add_theme_stylebox_override("panel", EstiloHD.vertical("quadro_recompensa", 90, 40, [4.0, 3.0, 4.0, 8.0]))
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 3)
		var cab := Tema.titulo_pixel(g[0], 10, Tema.MADEIRA_ESCURA, Tema.TETO_FIXO)
		cab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cab.autowrap_mode = TextServer.AUTOWRAP_OFF
		v.add_child(cab)
		var ic := Tema.icone(g[2], 26)
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(ic)
		var n := Tema.titulo_pixel(g[1], 13, Tema.TINTA, Tema.TETO_FIXO)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		n.autowrap_mode = TextServer.AUTOWRAP_OFF
		v.add_child(n)
		p.add_child(v)
		p.accessibility_name = "%s: %s" % [String(g[0]).capitalize(), g[1]]
		ganhos.add_child(p)
	col.add_child(ganhos)
	# os quadros saltam um a um depois das estrelas (eased pop, sem mexer no layout)
	var inicio := 0.35 + 0.28 * int(r.estrelas) + 0.25
	var reduzido := Jogo.movimento_reduzido()
	for i in ganhos.get_child_count():
		var q: Control = ganhos.get_child(i)
		q.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_interval(inicio + 0.12 * i)
		if reduzido:
			tw.tween_property(q, "modulate:a", 1.0, 0.2)
			continue
		tw.tween_callback(func():
			q.pivot_offset = q.size / 2.0
			q.scale = Vector2(0.6, 0.6))
		tw.tween_property(q, "modulate:a", 1.0, 0.1)
		tw.parallel().tween_property(q, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# o que aconteceu (com ilustração)
	var destino: Dictionary = r.destino
	var caixa := _caixa_com_aba("O QUE ACONTECEU")
	var miolo: VBoxContainer = caixa.get_meta("miolo")
	if ILUSTRACOES.has(destino.id):
		var ilu := Tema.textura("res://arte/hd/ilustracoes/%s.jpg" % ILUSTRACOES[destino.id])
		ilu.custom_minimum_size = Vector2(0, 150)
		miolo.add_child(ilu)
	miolo.add_child(Tema.rotulo(destino.desfecho, Tema.T_CORPO))
	miolo.add_child(Tema.rotulo(destino.porque, Tema.T_APOIO, Tema.SUAVE))
	col.add_child(caixa)

	_faixa(col, "Você acertou", r.acertos, "verde", "certo")
	_faixa(col, "Faltou", r.faltou, "vermelha", "alerta")
	_faixa(col, "Erros", r.erros, "vermelha", "errado")
	_faixa(col, "Fora do prazo", r.atrasos, "amarela", "relogio")
	_faixa(col, "Sem o equipamento", r.trancadas, "amarela", "cadeado")

	var levar := _caixa_com_aba("PARA LEVAR")
	(levar.get_meta("miolo") as VBoxContainer).add_child(Tema.rotulo(caso.ensinamento, Tema.T_CORPO))
	col.add_child(levar)
	var refs: Array = caso.referencias.map(func(x): return "• " + x.texto)
	col.add_child(Tema.rotulo("Referências", Tema.T_APOIO, Tema.TINTA, true))
	for t in refs:
		col.add_child(Tema.rotulo(t, Tema.T_NOTA, Tema.SUAVE))
	if caso.revisao.status == "rascunho":
		col.add_child(Tema.rotulo("Caso em rascunho, aguardando revisão médica. Conteúdo educacional; não substitui orientação médica.", Tema.T_NOTA, Tema.SUAVE))

	var voltar := Tema.botao_laranja("Voltar ao postinho")
	voltar.name = "voltar"
	voltar.custom_minimum_size = Vector2(240, 46)
	voltar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	voltar.set_meta("som", "modal-close-fall")
	voltar.pressed.connect(func(): fechou.emit())
	col.add_child(voltar)


func _caixa_com_aba(titulo: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", EstiloHD.vertical("caixa_aconteceu", 90, 40, [14.0, 4.0, 14.0, 12.0]))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	var t := Tema.titulo_pixel(titulo, 13, Tema.MADEIRA_ESCURA, Tema.TETO_FIXO)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.autowrap_mode = TextServer.AUTOWRAP_OFF
	v.add_child(t)
	var espaco := Control.new()
	espaco.custom_minimum_size.y = 2
	v.add_child(espaco)
	p.add_child(v)
	p.set_meta("miolo", v)
	return p


func _faixa(col: VBoxContainer, titulo: String, itens: Array, cor: String, icone: String) -> void:
	if itens.is_empty():
		return
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Tema.peca("faixa_" + cor, 0.3, [12.0, 9.0, 12.0, 10.0]))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	p.add_child(h)
	var ic := Tema.icone(icone, 26)
	ic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	h.add_child(ic)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 8)
	h.add_child(v)
	v.add_child(Tema.titulo_pixel(titulo.to_upper(), 14, Tema.TINTA, Tema.TETO_FIXO))
	for item in itens:
		var rt := RichTextLabel.new()
		rt.bbcode_enabled = true
		rt.fit_content = true
		rt.scroll_active = false
		rt.add_theme_font_size_override("normal_font_size", Tema.tam(Tema.T_APOIO))
		rt.add_theme_font_size_override("bold_font_size", Tema.tam(Tema.T_APOIO))
		var rotulo: String = item.rotulo
		if not (rotulo.ends_with(".") or rotulo.ends_with("?")):
			rotulo += "."
		rt.text = "[b]%s[/b] %s" % [rotulo.replace("[", "[lb]"), String(item.porque).replace("[", "[lb]")]
		v.add_child(rt)
	col.add_child(p)
