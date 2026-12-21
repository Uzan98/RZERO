extends Control
## Joga o jogo de verdade por toques nos botões e tira capturas:
##   xvfb-run -a godot --path . --audio-driver Dummy --fixed-fps 20 --resolution 390x844 \
##     res://testes/partida.tscn -- <pasta> [iphone] [texto 0-3] [ate=N] [erra] [veterano] [retoma] [semente=N]
## "retoma" sai no meio de cada paciente (na leitura e depois da aposta) e continua.
## Falha se um botão visível for menor que o alvo mínimo, se algo sair da tela
## ou se a partida travar.

const PASSOS_MAXIMOS := 400

var _pasta := ""
var _erra := false
var _retoma := false
var _pausas: Dictionary = {}
var _volta := ""
var _ate := 99
var _foto := 0
var _vistas: Dictionary = {}
var _problemas: Array[String] = []
var _jogo: Jogo


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Progresso.gravar = false
	Progresso.recomecar()
	Progresso.tamanho_texto = 1
	Progresso.som = false
	seed(3)
	for a in OS.get_cmdline_user_args():
		if a == "iphone":
			Tema.seguras_simuladas = Vector4(0, 59, 0, 34)
		elif a == "veterano":
			_envelhecer()
		elif a == "retoma":
			_retoma = true
		elif a == "erra":
			_erra = true
		elif a.begins_with("semente="):
			seed(int(a.trim_prefix("semente=")))
		elif a.begins_with("ate="):
			_ate = int(a.trim_prefix("ate="))
		elif a.is_valid_int():
			Progresso.tamanho_texto = int(a)
		else:
			_pasta = a
	Engine.time_scale = 3.0
	_jogo = load("res://telas/jogo.tscn").instantiate()
	add_child(_jogo)
	await _jogar()
	for p in _problemas:
		printerr("FALHA: " + p)
	print("partida: %d telas diferentes, %d plantões, %d XP, %d problemas" % [_vistas.size(), Progresso.plantoes, Progresso.xp, _problemas.size()])
	get_tree().quit(0 if _problemas.is_empty() else 1)


## Jogador que volta depois de um mês: sequência, XP e doenças para rever.
func _envelhecer() -> void:
	Progresso.plantoes = 2
	Progresso.capitulo = 2
	Progresso.sequencia = 4
	Progresso.ultimo_dia = Calendario.hoje() - 1
	Progresso.xp = 700
	for id: String in ["tep", "hsa", "panico"]:
		Progresso.caderno.registrar(id, true, 2, Calendario.hoje() - 30)


func _jogar() -> void:
	for passo in PASSOS_MAXIMOS:
		await _assentar()
		await _conferir()
		if _retoma and _jogo.tela is TelaInicio:
			Progresso.em_andamento = JSON.parse_string(JSON.stringify(Progresso.em_andamento))
		if _jogo.tela is TelaInicio and Progresso.plantoes >= _ate:
			await _visitar_menus()
			return
		var b := _decidir()
		if b == null:
			await get_tree().create_timer(1.6).timeout
			await _conferir()
			b = _decidir()
		if b == null:
			_problemas.append("sem botão para tocar em %s; na tela: %s" % [_onde(), _botoes().map(func(x: BaseButton) -> String: return x.accessibility_name)])
			return
		_tocar(b)
	_problemas.append("a partida não terminou")


func _visitar_menus() -> void:
	for nome: String in ["Caderno", "Ajustes"]:
		_tocar(_comeca(nome))
		await _assentar()
		await _conferir()
		if nome == "Caderno":
			var primeira: Array = _botoes().filter(func(b: BaseButton) -> bool: return not b.accessibility_name.begins_with("Voltar"))
			_tocar(primeira[0])
			await _assentar()
			await _conferir()
			_tocar(_botao("Voltar ao caderno"))
			await _assentar()
		_tocar(_botao("Voltar"))
		await _assentar()


## Espera a folha e as transições pararem.
func _assentar() -> void:
	await get_tree().create_timer(1.2).timeout


# ------------------------------------------------------------------ decisões

func _decidir() -> BaseButton:
	var t := _jogo.tela
	if t is TelaAtendimento:
		return _decidir_atendimento(t)
	for nome: String in ["Começar o plantão", "Continuar o plantão", "Continuar", "Terminar"]:
		if _botao(nome):
			return _botao(nome)
	var opcoes: Array = _botoes().filter(func(b: BaseButton) -> bool: return b is Botao and not b.accessibility_name in ["Pausar plantão", "Pular a cena", "Ajustes"])
	return opcoes[0] if not opcoes.is_empty() else null


func _decidir_atendimento(t: TelaAtendimento) -> BaseButton:
	var at: Atendimento = t._at
	var ponto := "paciente %d, lidas %s, aposta %s" % [t._plantao.indice, at.lidas, at.aposta]
	if _volta != "":
		if _volta != ponto:
			_anotar("saiu em '%s' e voltou em '%s'" % [_volta, ponto])
		_volta = ""
	if _retoma and not _pausas.has(ponto) and (not at.pendente.is_empty() or _botao("E agora, a conduta")):
		_pausas[ponto] = true
		_volta = ponto
		return _botao("Pausar plantão")
	for nome: String in ["Atender", "Continuar", "E agora, a conduta", "O que aconteceu depois", "Próximo", "Fechar o plantão"]:
		if _botao(nome):
			return _botao(nome)
	if not at.pendente.is_empty():
		if _erra and at.lidas.size() % 2 == 0:
			return _botao("Não muda nada")
		for h: Dictionary in at.caso.hipoteses:
			for sentido: String in LinhaHipotese.SENTIDOS:
				if at.leitura_vale(h.id, sentido):
					return _botao("%s %s" % [sentido.capitalize(), h.nome])
		return _botao("Não muda nada")
	if _botao("Quanta") or _comeca("Palpite"):
		return _comeca("Certeza" if at.probabilidades()[at.caso.diagnostico] > 0.8 else "Provável")
	if _botao("Buscar mais pistas") or (_lista_ligada(t) and not _botao("Fechar diagnóstico")):
		var chute: String = at.caso.hipoteses.filter(func(h: Dictionary) -> bool: return (h.id != at.caso.diagnostico) == _erra)[0].id
		return t._lista._linhas[chute]
	var pistas: Array = at.pistas.filter(at.pode_pedir)
	if _botao("Fechar diagnóstico"):
		if at.lidas.size() >= 4 or pistas.is_empty():
			return _botao("Fechar diagnóstico")
		var ordem := ["Perguntar", "Examinar", "Exames"]
		for i in 3:
			var b := _botao(ordem[(at.lidas.size() + i) % 3])
			if b:
				return b
	for p: Dictionary in pistas:
		if _comeca(p.rotulo):
			return _comeca(p.rotulo)
	for k: Dictionary in at.caso.condutas:
		if (k.qualidade == "ideal") != _erra and _botao(k.texto):
			return _botao(k.texto)
	return null


func _lista_ligada(t: TelaAtendimento) -> bool:
	return t._lista.is_inside_tree() and t._lista._linhas.values().any(func(l: LinhaHipotese) -> bool: return l.interativa)


func _botoes() -> Array:
	return _jogo.find_children("*", "BaseButton", true, false).filter(
		func(b: BaseButton) -> bool: return b.is_visible_in_tree() and not b.disabled and not b.is_queued_for_deletion() and not _saindo(b))


func _saindo(no: Node) -> bool:
	while no:
		if no.is_queued_for_deletion():
			return true
		no = no.get_parent()
	return false


func _botao(nome: String) -> BaseButton:
	for b: BaseButton in _botoes():
		if b.accessibility_name == nome:
			return b
	return null


func _comeca(nome: String) -> BaseButton:
	for b: BaseButton in _botoes():
		if b.accessibility_name.begins_with(nome):
			return b
	return null


## Toque de verdade: passa pela rolagem e pelo sistema de entrada do Godot.
func _tocar(b: BaseButton) -> void:
	if b == null:
		_problemas.append("botão esperado não existe em " + _onde())
		return
	var pai := b.get_parent()
	while pai:
		if pai is ScrollContainer:
			pai.ensure_control_visible(b)
		pai = pai.get_parent()
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_instance_valid(b):
		return
	var ponto: Vector2 = get_viewport().get_screen_transform() * b.get_global_rect().get_center()
	for apertado: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = apertado
		e.position = ponto
		e.global_position = ponto
		Input.parse_input_event(e)
		await get_tree().process_frame


# --------------------------------------------------------------- conferência

func _onde() -> String:
	var t := _jogo.tela
	var nome: String = t.get_script().get_global_name()
	var rotulos: Array = t.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.is_visible_in_tree() and not _saindo(l))
	if t is TelaAtendimento:
		if t._at.caso.condutas.any(func(k: Dictionary) -> bool: return _botao(k.texto) != null):
			return nome + "-conduta"
		nome += "-" + ("leitura" if not t._at.pendente.is_empty() else "")
		for chave: String in ["Atender", "Continuar", "Fechar diagnóstico", "Buscar mais pistas", "Pensar melhor", "E agora, a conduta", "O que aconteceu depois", "Próximo", "Fechar o plantão", "Voltar"]:
			if _botao(chave):
				return nome + chave
	return nome if rotulos.is_empty() else nome


func _conferir() -> void:
	var onde := _onde()
	var tela := get_viewport_rect()
	for b: BaseButton in _botoes():
		if b is LinkButton:
			continue
		if b.size.x < 44 or b.size.y < 44:
			_anotar("%s: '%s' tem %dx%d" % [onde, b.accessibility_name, b.size.x, b.size.y])
		var r := b.get_global_rect()
		if r.position.x < -1 or r.end.x > tela.size.x + 1:
			_anotar("%s: '%s' sai pelos lados" % [onde, b.accessibility_name])
	for l: Label in _jogo.tela.find_children("*", "Label", true, false):
		if l.is_visible_in_tree() and not _saindo(l) and l.get_global_rect().end.x > tela.size.x + 1:
			_anotar("%s: texto '%s' sai da tela" % [onde, l.text.left(30)])
	if _pasta != "" and not _vistas.has(onde):
		await RenderingServer.frame_post_draw
		_foto += 1
		get_viewport().get_texture().get_image().save_png("%s/%02d-%s.png" % [_pasta, _foto, onde.replace(" ", "_")])
	_vistas[onde] = true


func _anotar(p: String) -> void:
	if not _problemas.has(p):
		_problemas.append(p)
