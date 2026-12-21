class_name TelaAjustes
extends Tela
## Preferências, créditos e recomeço.


var _confirmando := false


func montar() -> void:
	_confirmando = false
	palco.mostrar("")
	palco.escurecer(0.6)
	var fora := area_segura()
	cabecalho(fora, "Ajustes")
	var c := rolagem(fora)
	c.add_child(_chave("Música", "Fica tensa quando o paciente piora", "musica"))
	c.add_child(_chave("Sons", "Efeitos, monitor e chuva", "som"))
	c.add_child(_chave("Vibração", "Acompanha acertos e erros", "vibracao"))
	c.add_child(_chave("Menos movimento", "Desliga tremor, confete, relâmpago e balanço", "menos_movimento"))
	c.add_child(Tema.rotulo("Tamanho do texto", Tema.T_CORPO, Tema.CREME, "negrito"))
	var grade := GridContainer.new()
	grade.columns = 2
	for i in Tema.NOMES_TEXTO.size():
		var ativo := i == Progresso.tamanho_texto
		grade.add_child(Botao.criar(Tema.NOMES_TEXTO[i], _mudar_texto.bind(i), "verde" if ativo else "secundario", "certo" if ativo else "").esticar())
	c.add_child(grade)
	c.add_child(Tema.rotulo("Sobre", Tema.T_CORPO, Tema.CREME, "negrito"))
	c.add_child(Tema.paragrafo("RZERO é um jogo educativo para estudantes de medicina. Os casos são fictícios. O conteúdo não substitui orientação médica nem protocolo do seu serviço.", Tema.T_APOIO, Tema.SUAVE))
	c.add_child(Tema.paragrafo("Seu progresso fica só neste aparelho. O jogo não coleta dados.", Tema.T_APOIO, Tema.SUAVE))
	c.add_child(Tema.paragrafo("Feito com Godot. Letras Atkinson Hyperlegible e Bricolage Grotesque (OFL). Sons de interface SoundWeaver (MIT). Ilustrações geradas por IA e editadas.", Tema.T_NOTA, Tema.SUAVE))
	c.add_child(Botao.criar("Apagar meu progresso", _confirmar, "perigo"))


func _exit_tree() -> void:
	palco.escurecer(0.0)


func _chave(nome: String, detalhe: String, campo: String) -> Botao:
	var ligado: bool = Progresso.get(campo)
	var b := Botao.criar(nome, func() -> void:
		Progresso.mudar_preferencia(campo, not ligado)
		remontar(), "secundario", "", detalhe, false)
	b.anexar(Tema.rotulo("Ligado" if ligado else "Desligado", Tema.T_APOIO, Tema.VERDE if ligado else Tema.SUAVE, "negrito"))
	b.accessibility_name = "%s, %s" % [nome, "ligado" if ligado else "desligado"]
	return b


func _mudar_texto(i: int) -> void:
	Progresso.mudar_preferencia("tamanho_texto", i)
	remontar()


func voltar() -> bool:
	if _confirmando:
		remontar()
	else:
		terminou.emit(null)
	return true


func _confirmar() -> void:
	_confirmando = true
	for filho in get_children():
		filho.queue_free()
	var c := area_segura()
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	c.add_child(Tema.paragrafo("Apagar todo o progresso?", Tema.T_TITULO, Tema.CREME, "titulo"))
	c.add_child(Tema.paragrafo("XP, caderno e história voltam ao começo. Não dá para desfazer.", Tema.T_CORPO, Tema.SUAVE))
	c.add_child(Botao.criar("Manter progresso", remontar, "secundario"))
	c.add_child(Botao.criar("Apagar tudo", func() -> void:
		Progresso.recomecar()
		terminou.emit(null), "perigo"))
