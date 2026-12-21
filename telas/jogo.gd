class_name Jogo
extends Control
## Raiz do jogo: dona do palco e da ordem das telas.

## Acertos na passagem de plantão que rendem um fôlego a mais.
const CERTAS_PARA_BONUS := 2

var tela: Tela

@onready var palco := Palco.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_aplicar_texto()
	Progresso.preferencias_mudaram.connect(_aplicar_texto)
	add_child(palco)
	_rodar()


## Voltar fecha o que está aberto ou pausa; só sai do jogo na tela inicial.
func _notification(o_que: int) -> void:
	if o_que == NOTIFICATION_WM_GO_BACK_REQUEST and tela and not tela.voltar() and tela is TelaInicio:
		get_tree().quit()


func _unhandled_key_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("ui_cancel") and tela:
		tela.voltar()


func _aplicar_texto() -> void:
	Tema.fator_texto = Tema.FATORES_TEXTO[clampi(Progresso.tamanho_texto, 0, 3)]


func _rodar() -> void:
	if Progresso.cena_pendente > 0:
		await _cena_depois()
	while true:
		match await _abrir(TelaInicio.new()):
			"plantao":
				await _plantao(Plantao.montar(Conteudo.casos, Progresso.caderno, Calendario.hoje(), randi(), Progresso.plantoes == 0))
			"do_dia":
				await _plantao(Plantao.do_dia_de(Conteudo.casos, Calendario.hoje()))
			"continuar":
				await _continuar()
			"caderno":
				await _abrir(TelaCaderno.new())
			"ajustes":
				await _abrir(TelaAjustes.new())


## Mostra uma tela e espera ela terminar.
func _abrir(nova: Tela) -> Variant:
	if tela:
		tela.queue_free()
	tela = nova
	tela.palco = palco
	palco.calmar()
	Som.risco(0.0)
	add_child(tela)
	if not Progresso.movimento_reduzido():
		tela.modulate.a = 0.0
		tela.create_tween().tween_property(tela, "modulate:a", 1.0, 0.22)
	return await tela.terminou


func _plantao(p: Plantao, comecando := true) -> void:
	if comecando:
		if not p.do_dia and Progresso.plantoes > 0:
			await _cena(Progresso.capitulo + 1, "antes")
			await _passagem(p)
		_guardar(p)
	while not p.acabou():
		if _deve_apresentar(p):
			await _cena(1, "antes")
			Progresso.dicas["equipe"] = true
			_guardar(p)
		if _deve_melhoria(p):
			var escolha: Variant = await _abrir(TelaMelhoria.new(p))
			if escolha == null:
				return
			p.pegar(Conteudo.melhoria(escolha))
			_guardar(p)
		var r: Variant = await _abrir(TelaAtendimento.new(p, Conteudo.caso(p.caso_atual())))
		if r == null:
			return
		r.carimbo = Progresso.registrar_atendimento(r)
		p.registrar(r)
		_guardar(p)
	var mudancas := Progresso.concluir(p)
	await _abrir(TelaResumo.new(p, mudancas))
	if not p.do_dia:
		await _cena_depois()


## A cena que fecha o plantão. Fica pendente no jogo salvo até ser vista.
func _cena_depois() -> void:
	await _cena(Progresso.cena_pendente, "depois")
	Progresso.cena_pendente = 0
	Progresso.salvar()


## Retoma o plantão salvo. Se um caso saiu do jogo numa atualização, descarta.
func _continuar() -> void:
	var p := Plantao.de_dicionario(Progresso.em_andamento)
	if p.casos.any(func(id: String) -> bool: return Conteudo.caso(id).is_empty()):
		Progresso.em_andamento = {}
		return
	await _plantao(p, false)


## Uma melhoria entre cada dois pacientes: 0 antes do primeiro, 1 antes do segundo…
func _deve_melhoria(p: Plantao) -> bool:
	return p.melhorias.size() < p.indice


## Na primeira noite o jogo abre no paciente; a equipe se apresenta depois dele.
func _deve_apresentar(p: Plantao) -> bool:
	return Progresso.plantoes == 0 and p.indice == 1 and not p.do_dia and not Progresso.dicas.has("equipe")


func _cena(numero: int, momento: String) -> void:
	var cena := Conteudo.cena(numero, momento)
	if not cena.is_empty():
		await _abrir(TelaHistoria.new(cena))


func _passagem(p: Plantao) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = p.semente
	var perguntas := TelaPassagem.sortear(rng, p.casos)
	if perguntas.is_empty():
		return
	var certas: int = await _abrir(TelaPassagem.new(perguntas))
	if certas >= mini(CERTAS_PARA_BONUS, perguntas.size()):
		p.folegos += 1


func _guardar(p: Plantao) -> void:
	Progresso.guardar(p)
