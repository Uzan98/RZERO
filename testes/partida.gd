extends Control
## Joga o jogo de verdade por toques nos botões e tira capturas:
##   xvfb-run -a godot --path . --audio-driver Dummy --fixed-fps 20 --resolution 390x844 \
##     res://testes/partida.tscn -- <pasta> [iphone] [texto 0-3] [ate=N] [erra] [veterano] [retoma] [livre] [parado] [devagar] [chefe] [caro] [semente=N]
## "retoma" sai no meio de cada paciente (na leitura e depois da aposta), pelo voltar do Android, e continua.
## "livre" segue tocando fora dos botões sempre que a tela permite.
## "parado" liga o ajuste Menos movimento. "devagar" joga na velocidade real, com som, para gravar com
## --write-movie. "chefe" começa no caso-chefe. "caro" pede primeiro os exames de 2 ações.
## Falha se um botão visível for menor que o alvo mínimo, se algo sair da tela
## ou encostar na borda, ou se a partida travar.

const PASSOS_POR_PLANTAO := 400

var _pasta := ""
var _erra := false
var _caro := false
var _velocidade := 3.0
var _retoma := false
var _livre := false
var _testou_voltar := false
var _toques := 0
var _toques_ate_decidir := -1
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
		elif a == "livre":
			_livre = true
		elif a == "parado":
			Progresso.menos_movimento = true
		elif a == "devagar":
			_velocidade = 1.0
			Progresso.som = true
		elif a == "caro":
			_caro = true
		elif a == "chefe":
			_ir_ao_chefe()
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
	Engine.time_scale = _velocidade
	_jogo = load("res://telas/jogo.tscn").instantiate()
	add_child(_jogo)
	await _jogar()
	for p in _problemas:
		printerr("FALHA: " + p)
	print("partida: %d telas diferentes, primeira decisão no toque %d, %d plantões, %d XP, %d problemas" % [_vistas.size(), _toques_ate_decidir, Progresso.plantoes, Progresso.xp, _problemas.size()])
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


## Deixa salvo um plantão em que só falta o chefe.
func _ir_ao_chefe() -> void:
	_envelhecer()
	var p := Plantao.montar(Conteudo.casos, Progresso.caderno, Calendario.hoje(), 5)
	for i in Plantao.PACIENTES:
		p.registrar(Atendimento.new(Conteudo.caso(p.caso_atual())).resultado())
		p.melhorias.append("feita")
	Progresso.guardar(p)


func _jogar() -> void:
	for passo in PASSOS_POR_PLANTAO * maxi(1, _ate):
		await _assentar()
		await _conferir()
		if _retoma and _jogo.tela is TelaInicio:
			Progresso.em_andamento = JSON.parse_string(JSON.stringify(Progresso.em_andamento))
		if _jogo.tela is TelaInicio and Progresso.plantoes >= _ate:
			await _visitar_menus()
			return
		var b := _decidir()
		if b == null:
			await get_tree().create_timer(2.6).timeout
			await _conferir()
			b = _decidir()
		if b == null:
			_problemas.append("sem botão para tocar em %s; na tela: %s" % [_onde(), _botoes().map(func(x: BaseButton) -> String: return x.accessibility_name)])
			return
		if _retoma and not _testou_voltar and _botao("Pensar melhor"):
			await _conferir_voltar()
			continue
		if _retoma and b.accessibility_name == "Pausar plantão":
			_jogo.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
		elif _livre and _jogo.tela._ao_seguir.is_valid() and _pode_seguir(b):
			_tocar_fora()
		else:
			_tocar(b)
		_toques += 1
		if _toques_ate_decidir < 0 and _jogo.tela is TelaAtendimento and b.accessibility_name.contains(": "):
			_toques_ate_decidir = _toques
	_problemas.append("a partida não terminou")


## Da certeza o voltar vai para as hipóteses e delas para as pistas, sem sair do paciente.
func _conferir_voltar() -> void:
	_testou_voltar = true
	for esperado: String in ["Buscar mais pistas", "Fechar diagnóstico"]:
		_jogo.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
		await _assentar()
		if not _botao(esperado) and not (esperado.begins_with("Buscar") and _botao("Rever os achados")):
			_anotar("voltar não levou a '%s'" % esperado)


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
	if _tem_convite() and not _vistas.has("TelaAtendimento-saber_mais"):
		return _botao("Saber mais") if _botao("Saber mais") else _botao("O que passou batido")
	for nome: String in ["Atender", "Continuar", "E agora, a conduta", "Ver o desfecho", "Próximo", "Fechar o plantão"]:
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
	if _lista_ligada(t):
		var chute: String = at.caso.hipoteses.filter(func(h: Dictionary) -> bool: return (h.id != at.caso.diagnostico) == _erra)[0].id
		return t._lista._linhas[chute]
	var pistas: Array = at.pistas.filter(at.pode_pedir)
	if _botao("Fechar diagnóstico"):
		if at.lidas.size() >= 4 or pistas.is_empty():
			return _botao("Fechar diagnóstico")
		var p: Dictionary = pistas[(at.lidas.size() * 2) % pistas.size()]
		if _caro:
			for q: Dictionary in pistas:
				p = q if q.custo > p.custo else p
		return _comeca("%s: %s" % [TelaAtendimento.TIPOS[p.tipo][0], p.rotulo])
	for k: Dictionary in at.caso.condutas:
		if (k.qualidade == "ideal") != _erra and _botao(k.texto):
			return _botao(k.texto)
	return null


func _tem_convite() -> bool:
	return _botao("Saber mais") != null or _botao("O que passou batido") != null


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


## O botão que o toque livre substitui: só os de seguir em frente.
func _pode_seguir(b: BaseButton) -> bool:
	return b.accessibility_name in ["Atender", "Continuar", "E agora, a conduta", "Ver o desfecho", "Próximo", "Fechar o plantão"]


func _tocar_fora() -> void:
	await _clicar(get_viewport().get_screen_transform() * Vector2(get_viewport_rect().size.x / 2, 130))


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
	await _clicar(get_viewport().get_screen_transform() * b.get_global_rect().get_center())


func _clicar(ponto: Vector2) -> void:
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
		if not t._folha.visible:
			return nome + "-entrada_do_chefe"
		if t._at.caso.condutas.any(func(k: Dictionary) -> bool: return _botao(k.texto) != null):
			return nome + "-conduta"
		nome += "-" + ("leitura" if not t._at.pendente.is_empty() else "")
		if _botao("Fechar diagnóstico") and not t._at.lidas.is_empty():
			return nome + ("depois_de_errar" if t._at.mal_lidas.has(t._at.lidas[-1]) else "depois_de_ler")
		if _botao("Próximo") and not _tem_convite():
			return nome + "saber_mais"
		for chave: String in ["Atender", "Continuar", "Fechar diagnóstico", "Buscar mais pistas", "Pensar melhor", "E agora, a conduta", "Ver o desfecho", "Próximo", "Fechar o plantão", "Voltar"]:
			if _botao(chave):
				return nome + chave
	return nome if rotulos.is_empty() else nome


func _conferir() -> void:
	var onde := _onde()
	var tela := get_viewport_rect()
	var bordas := Tema.bordas(self)
	for b: BaseButton in _botoes():
		if b.size.x < 44 or b.size.y < 44:
			_anotar("%s: '%s' tem %dx%d" % [onde, b.accessibility_name, b.size.x, b.size.y])
		var r := b.get_global_rect()
		if r.position.x < -1 or r.end.x > tela.size.x + 1:
			_anotar("%s: '%s' sai pelos lados" % [onde, b.accessibility_name])
		if b.scale != Vector2.ONE:
			continue
		if r.position.x < bordas.x - 1 or r.end.x > tela.size.x - bordas.z + 1:
			_anotar("%s: '%s' encosta na lateral" % [onde, b.accessibility_name])
		if _solto(b) and (r.position.y < bordas.y - 1 or r.end.y > tela.size.y - bordas.w + 1):
			_anotar("%s: '%s' encosta no topo ou na base" % [onde, b.accessibility_name])
	for l: Label in _jogo.tela.find_children("*", "Label", true, false):
		if l.is_visible_in_tree() and not _saindo(l) and l.get_global_rect().end.x > tela.size.x + 1:
			_anotar("%s: texto '%s' sai da tela" % [onde, l.text.left(30)])
	if _pasta != "" and not _vistas.has(onde):
		await RenderingServer.frame_post_draw
		_foto += 1
		get_viewport().get_texture().get_image().save_png("%s/%02d-%s.png" % [_pasta, _foto, onde.replace(" ", "_")])
	_vistas[onde] = true


## Fora de rolagem e já parado, um botão precisa estar inteiro dentro da área segura.
func _solto(no: Control) -> bool:
	var pai := no.get_parent()
	while pai and pai != _jogo:
		if pai is ScrollContainer or (pai is Folha and pai.altura < pai.size.y - 1):
			return false
		pai = pai.get_parent()
	return true


func _anotar(p: String) -> void:
	if not _problemas.has(p):
		_problemas.append(p)
