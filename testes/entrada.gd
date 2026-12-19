extends Node
## Teste de entrada real: clica nos botões como um jogador.
##   xvfb-run -a godot --path . --audio-driver Dummy res://testes/entrada.tscn

var cena: Node2D
var falhas := 0


func _ready() -> void:
	Jogo.reiniciar()
	cena = load("res://cenas/postinho.tscn").instantiate()
	add_child(cena)
	await _rodar()
	print("\nentrada: %s" % ("OK" if falhas == 0 else "%d falha(s)" % falhas))
	get_tree().quit(1 if falhas else 0)


func checar(cond: bool, msg: String) -> void:
	print(("  ok   " if cond else "  FALHOU ") + msg)
	if not cond:
		falhas += 1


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
	var tela: Vector2 = cena.get_canvas_transform() * Vector2(120, 170)
	await _clicar(tela)
	await _esperar(1.2)
	checar(cena.jogador.position.distance_to(antes) > 10, "tocar no chão move o jogador")

	# tocar no paciente leva o jogador até ele e libera o botão Atender
	await _clicar(cena.get_canvas_transform() * (cena.paciente.position + Vector2(0, -12)))
	await _esperar(2.5)
	checar(cena._botao.visible, "perto do paciente aparece o botão Atender")
	await _clicar_no(cena._botao)
	await _esperar(0.2)
	checar(cena.fase == "atendendo", "botão Atender abre o atendimento")

	var ui: AtendimentoUI = cena._tela
	await _esperar(0.2)
	var b: Button = ui.find_child("acao_caracterizar-dor", true, false)
	await _clicar_no(b)
	checar(ui.prontuario.size() == 1, "clicar numa ação registra no prontuário")

	var abas: TabBar = ui.find_child("*TabBar*", true, false)
	if abas == null:
		for n in ui.find_children("*", "TabBar", true, false):
			abas = n
	await _clicar(abas.get_global_rect().position + abas.get_tab_rect(3).get_center())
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
	var voltar: Button = res.find_child("voltar", true, false)
	var rol: ScrollContainer = res.get_child(0)
	rol.ensure_control_visible(voltar)
	await _esperar(0.1)
	await _clicar_no(voltar)
	await _esperar(0.2)
	checar(cena._tela == null and cena.fase == "saindo", "Voltar ao postinho fecha o resultado")
