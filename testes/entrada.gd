extends Node
## Teste de entrada real: clica nos botões como um jogador.
##   xvfb-run -a godot --path . --audio-driver Dummy res://testes/entrada.tscn

var cena: Node2D
var falhas := 0


func _ready() -> void:
	Jogo.reiniciar()
	Jogo.mudar_tamanho_texto(1)
	Jogo.movimento_reduzido_forcado = false
	Jogo.vibracao_ligada = true
	cena = load("res://cenas/postinho.tscn").instantiate()
	add_child(cena)
	if not "fase" in cena:
		checar(false, "a cena do postinho carregou o script (erro de sintaxe?)")
		get_tree().quit(1)
		return
	await _rodar()
	print("\nentrada: %s" % ("OK" if falhas == 0 else "%d falha(s)" % falhas))
	get_tree().quit(1 if falhas else 0)


func checar(cond: bool, msg: String) -> void:
	print(("  ok   " if cond else "  FALHOU ") + msg)
	if not cond:
		falhas += 1


## HIG: todo botão visível precisa de pelo menos 44×44 pt (1 unidade ≈ 1 pt).
func checar_alvos(raiz: Node, onde: String) -> void:
	var pequenos: Array[String] = []
	for no in raiz.find_children("*", "BaseButton", true, false):
		var b := no as BaseButton
		if b.is_visible_in_tree() and (b.size.x < Tema.ALVO - 0.5 or b.size.y < Tema.ALVO - 0.5):
			pequenos.append("%s %dx%d" % [b.name, b.size.x, b.size.y])
	checar(pequenos.is_empty(), "alvos de toque ≥ 44 em %s %s" % [onde, "" if pequenos.is_empty() else str(pequenos)])


func _esperar(seg: float) -> void:
	await get_tree().create_timer(seg).timeout


func _clicar(pos: Vector2) -> void:
	# pos vem em coordenadas do jogo (360x640); o evento precisa estar nas da janela
	pos = get_tree().root.get_final_transform() * pos
	for apertado in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = apertado
		e.position = pos
		e.global_position = pos
		Input.parse_input_event(e)
		await get_tree().process_frame
	await get_tree().process_frame


func _clicar_no(c: Control) -> void:
	await _clicar(c.get_global_rect().get_center())


func _rodar() -> void:
	while cena.fase != "esperando":
		await _esperar(0.2)

	# tocar no chão faz o jogador andar
	var antes: Vector2 = cena.jogador.position
	var tela: Vector2 = cena.get_canvas_transform() * Vector2(700, 1180)
	await _clicar(tela)
	await _esperar(1.2)
	checar(cena.jogador.position.distance_to(antes) > 10, "tocar no chão move o jogador")

	# tocar no paciente leva o jogador até ele e libera o botão Atender
	await _clicar(cena.get_canvas_transform() * cena.ponto_toque_paciente())
	await _esperar(2.5)
	checar(cena._botao.visible, "perto do paciente aparece o botão Atender")
	checar_alvos(cena.hud, "HUD")
	await _clicar_no(cena._botao)
	await _esperar(0.2)
	checar(cena.fase == "atendendo", "botão Atender abre o atendimento")

	var ui: AtendimentoUI = cena._tela
	await _esperar(0.2)
	for a in ["anamnese", "exame_fisico", "exames", "medidas"]:
		ui._trocar_aba(a)
		await _esperar(0.1)
		checar_alvos(ui, "atendimento/" + a)
	ui._trocar_aba("anamnese")
	await _esperar(0.1)
	var b: Button = ui.find_child("acao_caracterizar-dor", true, false)
	await _clicar_no(b)
	checar(ui.prontuario.size() == 1, "clicar numa ação registra no prontuário")

	await _clicar_no(ui.find_child("aba_medidas", true, false))
	await _esperar(0.1)
	checar(ui.aba == "medidas", "tocar na aba Conduta troca de aba")

	var d: Button = ui.find_child("destino_samu", true, false)
	ui._rolagem.ensure_control_visible(d)
	await _esperar(0.1)
	await _clicar_no(d)
	checar(ui._armado == "samu", "primeiro toque no destino arma a escolha")
	d = ui.find_child("destino_samu", true, false)
	await _esperar(0.1)
	ui._rolagem.ensure_control_visible(d)
	await _esperar(0.1)
	await _clicar_no(d)
	await _esperar(0.2)
	checar(cena._tela is ResultadoUI, "segundo toque encerra e mostra o resultado")

	var res: ResultadoUI = cena._tela
	await _esperar(0.3)
	checar_alvos(res, "resultado")
	var voltar: Button = res.find_child("voltar", true, false)
	var rol: ScrollContainer = res.get_child(0)
	rol.ensure_control_visible(voltar)
	await _esperar(0.1)
	await _clicar_no(voltar)
	await _esperar(0.2)
	checar(cena._tela == null and cena.fase == "saindo", "Voltar ao postinho fecha o resultado")

	# loja e ajustes
	await _clicar_no(cena.hud.find_child("loja", true, false))
	await _esperar(0.2)
	checar(cena._tela != null and cena._tela.name == "loja_painel", "botão da loja abre a loja")
	checar_alvos(cena._tela, "loja")
	cena._fechar()
	await _esperar(0.1)
	await _clicar_no(cena.hud.find_child("ajustes", true, false))
	await _esperar(0.2)
	checar(cena._tela != null and cena._tela.name == "ajustes_painel", "engrenagem abre os ajustes")
	checar_alvos(cena._tela, "ajustes")
	var som_antes: bool = Jogo.som_ligado
	await _clicar_no(cena._tela.find_child("alternar_som", true, false))
	await _esperar(0.1)
	checar(Jogo.som_ligado != som_antes, "botão de efeitos sonoros alterna o som")
	await _clicar_no(cena._tela.find_child("alternar_som", true, false))
	await _esperar(0.1)
	var vib_antes: bool = Jogo.vibracao_ligada
	await _clicar_no(cena._tela.find_child("alternar_vibracao", true, false))
	await _esperar(0.1)
	checar(Jogo.vibracao_ligada != vib_antes, "botão de vibração alterna a vibração")
	await _clicar_no(cena._tela.find_child("alternar_vibracao", true, false))
	await _esperar(0.1)
	await _clicar_no(cena._tela.find_child("alternar_movimento", true, false))
	await _esperar(0.1)
	checar(Jogo.movimento_reduzido(), "botão Menos movimento liga o modo reduzido")
	checar_alvos(cena._tela, "ajustes com tudo")
	await _clicar_no(cena._tela.find_child("alternar_movimento", true, false))
	await _esperar(0.1)
	checar(not Jogo.movimento_reduzido(), "e desliga de novo")
	await _clicar_no(cena._tela.find_child("texto_3", true, false))
	await _esperar(0.2)
	checar(Jogo.tamanho_texto == 3 and is_equal_approx(Tema.fator_texto, 1.41), "escolher Enorme aumenta o texto")
	checar(cena._dica.get_theme_font_size("font_size") == Tema.tam(Tema.T_CORPO), "a caixa de fala usa o texto novo")
	checar_alvos(cena.hud, "HUD com texto enorme")
	await _clicar_no(cena._tela.find_child("texto_1", true, false))
	await _esperar(0.2)
	checar(Jogo.tamanho_texto == 1, "voltar ao tamanho padrão")
	await _clicar_no(cena._tela.find_child("fechar_ajustes", true, false))
	await _esperar(0.1)
	checar(cena._tela == null, "Voltar fecha os ajustes")

	# menos movimento: estrelas aparecem com fade, sem quique; balão parado
	Jogo.movimento_reduzido_forcado = true
	var e := Estrelas.criar(3)
	add_child(e)
	e.animar(0.0)
	await _esperar(0.1)
	var sem_quique := true
	for t in e.get_children():
		sem_quique = sem_quique and (t as Control).scale == Vector2.ONE
	checar(sem_quique, "com menos movimento as estrelas não quicam")
	cena._tremer_balao()
	var y0: float = cena.balao.position.y
	await _esperar(0.3)
	checar(is_equal_approx(cena.balao.position.y, y0), "com menos movimento o balão não flutua")
	Jogo.movimento_reduzido_forcado = false
	e.queue_free()
	await _esperar(0.6)  # deixa o último som terminar antes de sair
