class_name TelaMelhoria
extends Tela
## Entre dois pacientes: escolha 1 de 3 melhorias. Emite o id escolhido.

var _plantao: Plantao


func _init(plantao: Plantao) -> void:
	_plantao = plantao


func montar() -> void:
	palco.mostrar("")
	palco.perigo = 0.0
	palco.escurecer(0.4)
	var c := area_segura()
	var placar := Placar.new(_plantao)
	placar.pediu_sair.connect(func() -> void: terminou.emit(null))
	c.add_child(placar)
	c.add_child(Tema.espaco_elastico())
	c.add_child(_centrado("Respira. O próximo já vem.", Tema.T_APOIO, Tema.SUAVE, "texto"))
	c.add_child(_centrado("Escolha uma melhoria", Tema.T_TITULO, Tema.CREME, "titulo"))
	var ofertas := _plantao.ofertas(Conteudo.melhorias)
	for i in ofertas.size():
		var carta := _carta(ofertas[i])
		c.add_child(carta)
		_entrar(carta, i, ofertas[i].raridade)
	if not _plantao.melhorias.is_empty():
		c.add_child(_bolso())


## O que já está com o jogador neste plantão.
func _bolso() -> Control:
	var fila := Tema.linha(10)
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_child(Tema.rotulo("Com você", Tema.T_NOTA, Tema.SUAVE, "negrito"))
	var nomes: PackedStringArray = []
	for id: String in _plantao.melhorias:
		var m := Conteudo.melhoria(id)
		nomes.append(m.nome)
		fila.add_child(Icone.criar(m.icone, 20, Tema.RARIDADES[m.raridade]))
	fila.accessibility_name = "Com você: " + ", ".join(nomes)
	return fila


func voltar() -> bool:
	terminou.emit(null)
	return true


func _exit_tree() -> void:
	palco.escurecer(0.0)


func _centrado(texto: String, tamanho: float, cor: Color, papel: String) -> Label:
	var l := Tema.paragrafo(texto, tamanho, cor, papel)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _carta(m: Dictionary) -> Botao:
	var cor: Color = Tema.RARIDADES[m.raridade]
	var b := Botao.criar(m.nome, func() -> void: terminou.emit(m.id), "secundario", m.icone, m.descricao, false)
	b.som("confirm-unlock")
	b.anexar(Tema.rotulo(Tema.NOMES_RARIDADE[m.raridade], Tema.T_NOTA, cor, "negrito"))
	for estado: String in ["normal", "hover", "pressed"]:
		var s: StyleBoxFlat = b.get_theme_stylebox(estado).duplicate()
		s.set_border_width_all(2)
		s.border_width_bottom = Botao.PROFUNDIDADE
		s.border_color = cor if m.raridade != "comum" else Tema.LINHA
		b.add_theme_stylebox_override(estado, s)
	return b


## As cartas chegam uma a uma; a lendária demora mais e avisa com som próprio.
func _entrar(carta: Control, ordem: int, raridade: String) -> void:
	carta.modulate.a = 0.0
	var espera := 0.12 + ordem * 0.16 + (0.35 if raridade == "lendaria" else 0.0)
	var t := create_tween()
	t.tween_interval(espera)
	t.tween_callback(func() -> void:
		Som.tocar("success-warm-chime" if raridade == "lendaria" else "popover-pop", 1.0 + ordem * 0.08)
		Tema.saltar(carta, Progresso.movimento_reduzido()))
	t.tween_property(carta, "modulate:a", 1.0, 0.18)
