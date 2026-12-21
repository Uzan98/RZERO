class_name TelaInicio
extends Tela
## Tela inicial. Emite "plantao", "continuar", "do_dia", "caderno" ou "ajustes".


func montar() -> void:
	palco.mostrar("")
	palco.perigo = 0.0
	var c := area_segura(20)
	var topo := Tema.linha()
	topo.add_child(_sequencia())
	topo.add_child(Tema.espaco_elastico())
	topo.add_child(Botao.de_icone("engrenagem", "Ajustes", func() -> void: terminou.emit("ajustes")))
	c.add_child(topo)
	c.add_child(Tema.espaco_elastico())

	var marca := Tema.rotulo("RZERO", Tema.T_MARCA, Tema.CREME, "titulo", 1.0)
	marca.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	marca.add_child(_brilho())
	c.add_child(marca)
	var lema := Tema.paragrafo("O ano zero de quem vai ser R1.", Tema.T_CORPO, Tema.CREME)
	lema.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_child(lema)
	c.add_child(Tema.espaco_elastico())

	c.add_child(_carreira())
	if Progresso.em_andamento.is_empty():
		c.add_child(Botao.criar("Começar o plantão", terminou.emit.bind("plantao"), "primario", "lua").som("confirm-unlock"))
	else:
		c.add_child(Botao.criar("Continuar o plantão", terminou.emit.bind("continuar"), "primario", "lua").som("confirm-unlock"))
	if Progresso.plantoes > 0:
		var fila := HFlowContainer.new()
		fila.add_theme_constant_override("h_separation", 8)
		fila.add_theme_constant_override("v_separation", 8)
		var feito := Progresso.ja_jogou_o_do_dia()
		var ocupado := not Progresso.em_andamento.is_empty()
		var estado := "Feito. Volta amanhã" if feito else ("Termine o atual" if ocupado else "Igual para todos")
		var do_dia := Botao.criar("Plantão do dia", terminou.emit.bind("do_dia"), "secundario", "", estado).esticar()
		do_dia.disabled = feito or ocupado
		fila.add_child(do_dia)
		var vencidas := Progresso.caderno.vencidas(Calendario.hoje()).size()
		var detalhe := "%d para rever" % vencidas if vencidas > 0 else "Tudo em dia"
		fila.add_child(Botao.criar("Caderno", terminou.emit.bind("caderno"), "secundario", "", detalhe).esticar())
		c.add_child(fila)
	var aviso := Tema.paragrafo("Conteúdo educacional. Não substitui orientação médica.", Tema.T_NOTA, Tema.SUAVE)
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_child(aviso)


## Halo quente atrás da marca, como a luminária da sala.
func _brilho() -> Control:
	var g := GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(0.5, 0.0)
	g.gradient = Gradient.new()
	g.gradient.colors = PackedColorArray([Color(Tema.AMBAR, 0.34), Color(Tema.AMBAR, 0.0)])
	var t := TextureRect.new()
	t.texture = g
	t.show_behind_parent = true
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	t.offset_top = -50
	t.offset_bottom = 50
	return t


func _sequencia() -> Control:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Tema.caixa(Color(Tema.NOITE, 0.62), 18, Color.TRANSPARENT, 0, Vector2(12, 7)))
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.visible = Progresso.sequencia > 1
	var fila := Tema.linha(6)
	fila.add_child(Icone.criar("fogo", 18, Tema.AMBAR))
	fila.add_child(Tema.rotulo("%d noites" % Progresso.sequencia, Tema.T_APOIO, Tema.CREME, "negrito", Tema.TETO_FIXO))
	p.add_child(fila)
	return p


func _carreira() -> Control:
	var a := Progresso.avanco()
	var cartao := PanelContainer.new()
	cartao.add_theme_stylebox_override("panel", Tema.caixa(Tema.PAINEL, 14, Color.TRANSPARENT, 0, Vector2(14, 10)))
	var c := Tema.coluna(6)
	var fila := HFlowContainer.new()
	var titulo := Tema.rotulo(Progresso.titulo(), Tema.T_CORPO, Tema.CREME, "negrito")
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila.add_child(titulo)
	if a.proximo != "":
		fila.add_child(Tema.rotulo("%d de %d XP" % [a.atual, a.alvo], Tema.T_NOTA, Tema.SUAVE))
	c.add_child(fila)
	c.add_child(BarraXP.new(float(a.atual) / a.alvo))
	cartao.add_child(c)
	return cartao
