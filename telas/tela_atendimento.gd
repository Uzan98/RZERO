class_name TelaAtendimento
extends Tela
## Um paciente do começo ao fim. As etapas trocam o conteúdo da folha:
## chegada → pistas ⇄ leitura → aposta → revelação → conduta → desfecho.

const TIPOS := {
	"perguntar": ["Perguntar", "fala"], "examinar": ["Examinar", "estetoscopio"], "exame": ["Pedir exame", "exame"],
}
const CERTEZAS := {
	Atendimento.Certeza.PALPITE: ["Palpite", "Certo: +%d  ·  Errado: não custa nada", "secundario"],
	Atendimento.Certeza.PROVAVEL: ["Provável", "Certo: +%d  ·  Errado: −1 fôlego", "verde"],
	Atendimento.Certeza.CERTEZA: ["Certeza", "Certo: +%d  ·  Errado: −3 fôlegos", "primario"],
}
## Explicações do Josué, uma vez cada e em uma linha só.
const DICAS := {
	"pistas": "Cada pista gasta uma ação.",
	"sentido": "Só leitura certa move a barra.",
	"aposta": "Palpite errado sai de graça.",
}
## O achado e as quatro hipóteses precisam aparecer juntos, mesmo no texto Enorme.
const TETO_DA_LEITURA := 1.18
## Depois da leitura a lista de pistas aparece sob o dedo; um toque duplo não pode gastar uma ação.
const TRAVA_APOS_LER := 350
## Exame caro demora a chegar (s); um toque adianta.
const ESPERA_DO_EXAME := 1.2
## Certeza errada: tudo para por este tempo antes da resposta.
const SILENCIO_DO_ERRO := 0.6
const ENTRADA_DO_CHEFE := 1.9
const FRASES_ACERTO := ["Você viu.", "Na mosca.", "Era isso.", "Boa."]

var _plantao: Plantao
var _caso: Dictionary
var _at: Atendimento
var _placar: Placar
var _monitor: Monitor
var _balao: PanelContainer
var _folha: Folha
var _balao_ligado := true
var _folha_alta := false
var _etapa_de_chegada := true
var _lista: ListaHipoteses
var _ordem := RandomNumberGenerator.new()
## Para onde o "voltar" leva dentro do atendimento; vazio pausa o plantão.
var _atras := Callable()
var _lido_em := 0
var _desfecho_visto := false


func _init(plantao: Plantao, caso: Dictionary) -> void:
	_plantao = plantao
	_caso = caso
	_at = plantao.atender(caso)
	_ordem.seed = hash([plantao.semente, plantao.indice, "ordem"])


func montar() -> void:
	var c := area_segura()
	_placar = Placar.new(_plantao)
	_placar.pediu_sair.connect(func() -> void: terminou.emit(null))
	c.add_child(_placar)
	_monitor = Monitor.new()
	_monitor.padrao = _ritmo()
	_monitor.bateu.connect(func() -> void: Som.tocar("bipe"))
	c.add_child(_monitor)
	_folha = Folha.new()
	add_child(_folha)
	_montar_balao()
	_lista = ListaHipoteses.new(_embaralhar(_caso.hipoteses), _at.probabilidades())
	if _at.hipotese_descartada != "":
		_lista.riscar(_at.hipotese_descartada)
	_lista.escolheu.connect(_certeza)
	_lista.leu.connect(_ler)
	palco.mostrar("res://arte/pacientes/%s.webp" % _caso.paciente.arte)
	_atualizar_paciente(false)
	if _at.passos.is_empty() and _plantao.eh_chefe():
		_entrada_do_chefe()
	elif _at.passos.is_empty():
		_chegada()
	else:
		_retomar()


## Volta ao ponto em que o jogador saiu: a aposta feita continua feita.
func _retomar() -> void:
	_etapa_de_chegada = false
	_balao_ligado = false
	if _plantao.eh_chefe():
		palco.luz_de_chefe(false)
	_placar.pontos(_plantao.pontos + _at.pontos)
	_placar.folego(_plantao.folegos - _at.folegos_perdidos)
	if not _at.conduta.is_empty():
		_mostrar_conduta(_at.conduta, false)
	elif not _at.avisadas.is_empty():
		_escolher_conduta()
	elif not _at.aposta.is_empty():
		_mostrar_revelacao(_at.aposta, false)
	elif not _at.pendente.is_empty():
		_mostrar_achado(_at.pendente)
	else:
		_pistas()


## Cada decisão vai para o arquivo na hora em que é tomada.
func _guardar() -> void:
	Progresso.guardar(_plantao)


func _exit_tree() -> void:
	if _lista and not _lista.is_inside_tree():
		_lista.queue_free()


func _process(_delta: float) -> void:
	palco.topo = _monitor.global_position.y + _monitor.size.y - 4
	palco.piso = size.y - _folha.altura
	var b := Tema.bordas(self)
	_balao.offset_left = b.x - 4
	_balao.offset_right = 4 - b.z
	_balao.position.y = palco.piso - _balao.size.y - 10
	# A folha pode subir até encostar no monitor, nunca por cima dele.
	_folha.limite = 1.0 - (palco.topo + 12) / size.y if _folha_alta else 0.68
	# Se não sobra espaço para o rosto, quem fala importa mais que a fala repetida.
	_balao.visible = _balao_ligado and (_etapa_de_chegada or _balao.position.y - palco.topo > 84)


## O monitor já mostra o ritmo do laudo de ECG do caso, se houver um.
func _ritmo() -> String:
	for p: Dictionary in _caso.pistas:
		if p.has("ecg"):
			return p.ecg
	return "normal"


## Monitor, quarto e música seguem o estado do paciente. `avisar` toca o alarme da última ação.
func _atualizar_paciente(avisar := true) -> void:
	var s := _at.sinais()
	_monitor.mostrar(s)
	palco.respiracao = s.fr
	palco.perigo = 1.0 - _at.estabilidade()
	Som.risco(palco.perigo, _plantao.eh_chefe())
	var acabando := _at.acoes_restantes <= 1 and _at.aposta.is_empty()
	if acabando and avisar and not _monitor.alerta:
		Som.tocar("alarme")
	_monitor.alerta = acabando


# ------------------------------------------------------------------ chegada

func _montar_balao() -> void:
	_balao = PanelContainer.new()
	_balao.add_theme_stylebox_override("panel", Tema.caixa(Tema.CREME, 16, Color.TRANSPARENT, 0, Vector2(14, 10)))
	_balao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_balao.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_balao.grow_vertical = Control.GROW_DIRECTION_END
	_balao.add_child(Tema.paragrafo("“%s”" % _caso.paciente.queixa, Tema.T_CORPO, Tema.TINTA))
	add_child(_balao)
	move_child(_balao, _folha.get_index())


## O caso-chefe se anuncia: relâmpago, luz fria e o título do caso. Um toque pula.
func _entrada_do_chefe() -> void:
	_folha.visible = false
	_balao_ligado = false
	palco.luz_de_chefe(true)
	Som.tocar("trovao")
	var faixa := PanelContainer.new()
	var b := Tema.bordas(self)
	var fundo := Tema.caixa(Color(Tema.NOITE, 0.82), 0, Color.TRANSPARENT, 0, Vector2(b.x, 18))
	faixa.add_theme_stylebox_override("panel", fundo)
	faixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	faixa.set_anchors_preset(Control.PRESET_HCENTER_WIDE)
	faixa.anchor_top = 0.62
	faixa.anchor_bottom = 0.62
	faixa.grow_vertical = Control.GROW_DIRECTION_BOTH
	var c := Tema.coluna(2)
	for texto: Array in [["Caso-chefe da noite", Tema.T_CORPO, Tema.CORAL, "negrito"], ["“%s”" % _caso.titulo, 32, Tema.CREME, "titulo"]]:
		var l := Tema.paragrafo(texto[0], texto[1], texto[2], texto[3])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(l)
	faixa.add_child(c)
	add_child(faixa)
	Tema.anunciar(faixa, "Caso-chefe da noite: %s" % _caso.titulo)
	faixa.modulate.a = 0.0
	var seguir := func() -> void:
		faixa.queue_free()
		_folha.visible = true
		_balao_ligado = true
		_chegada()
	var t := faixa.create_tween()
	t.tween_property(faixa, "modulate:a", 1.0, 0.3).set_delay(0.25)
	t.tween_interval(ENTRADA_DO_CHEFE - 0.55)
	t.tween_callback(seguir)
	tocar_para_seguir(seguir, 0.3)


func _chegada() -> void:
	var c := _folha.limpar()
	if _plantao.eh_chefe():
		c.add_child(_etiqueta("Caso-chefe da noite", "alerta", Tema.CORAL))
	var p: Dictionary = _caso.paciente
	c.add_child(Tema.paragrafo("%s, %d anos" % [p.nome, p.idade], Tema.T_TITULO, Tema.CREME, "titulo"))
	c.add_child(_fala_josue(p.chegada))
	_folha.acao(Botao.criar("Atender", _pistas, "primario").som("tab-switch"))
	tocar_para_seguir(_pistas)
	Som.tocar("notification-gentle-bell")


func _fala_josue(texto: String) -> Control:
	var fila := Tema.linha(10)
	fila.add_child(_retrato("josue", 56))
	var textos := Tema.coluna(0)
	textos.add_child(Tema.rotulo("Josué", Tema.T_NOTA, Tema.VERDE, "negrito"))
	textos.add_child(Tema.paragrafo(texto, Tema.T_CORPO, Tema.CREME))
	fila.add_child(textos)
	return fila


func _retrato(quem: String, lado: float) -> Control:
	var moldura := Panel.new()
	moldura.add_theme_stylebox_override("panel", Tema.caixa(Tema.VERDE_FUNDO, int(lado / 4)))
	moldura.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	moldura.custom_minimum_size = Vector2(lado, lado)
	moldura.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var rosto := TextureRect.new()
	rosto.texture = _rosto(quem)
	rosto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rosto.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	rosto.set_anchors_preset(Control.PRESET_FULL_RECT)
	moldura.add_child(rosto)
	return moldura


## Explica a etapa na primeira vez em que ela aparece.
func _dica(c: VBoxContainer, id: String) -> void:
	if Progresso.dicas.has(id):
		return
	Progresso.dicas[id] = true
	var fila := Tema.linha(8)
	fila.add_child(_retrato("josue", 30))
	var texto := Tema.paragrafo(DICAS[id], Tema.T_APOIO, Tema.VERDE, "negrito", TETO_DA_LEITURA)
	texto.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fila.add_child(texto)
	c.add_child(fila)


static func _rosto(quem: String) -> AtlasTexture:
	var a := AtlasTexture.new()
	a.atlas = load("res://arte/elenco/%s.webp" % quem)
	var t := a.atlas.get_size()
	var lado := t.x * 0.42
	a.region = Rect2((t.x - lado) / 2, 0, lado, lado)
	return a


# ------------------------------------------------------------------- pistas

## Começa uma etapa: esvazia a folha e desfaz o que a etapa anterior ligou.
func _etapa(atras := Callable(), alta := false) -> VBoxContainer:
	_etapa_de_chegada = false
	_atras = atras
	_folha_alta = alta
	parar_de_seguir()
	return _folha.limpar([_lista])


func voltar() -> bool:
	for filho in get_children():
		if filho is JanelaECG:
			filho.queue_free()
			return true
	if _atras.is_valid():
		_atras.call()
	else:
		terminou.emit(null)
	return true


## Hipóteses resumidas e todas as pistas da noite numa lista só: um toque pede, outro lê.
## `r` é a leitura que acabou de ser feita.
func _pistas(r: Dictionary = {}) -> void:
	var c := _etapa()
	if not r.is_empty():
		c.add_child(_cartao_da_leitura(r))
	else:
		_dica(c, "pistas")
	c.add_child(_barra_de_acoes(r))
	_lista.resumir()
	c.add_child(_lista)
	if not _at.tem_pista_possivel():
		c.add_child(Tema.paragrafo("Não dá mais para esperar. Decida com o que você tem.", Tema.T_APOIO, Tema.CORAL, "negrito"))
	var ordem := TIPOS.keys()
	var abertas := _at.pistas.filter(func(p: Dictionary) -> bool: return not _at.lidas.has(p.id))
	for tipo: String in ordem:
		for p: Dictionary in abertas.filter(func(q: Dictionary) -> bool: return q.tipo == tipo):
			c.add_child(_botao_da_pista(p))
	if not _at.lidas.is_empty():
		c.add_child(Tema.rotulo("O que você já sabe", Tema.T_NOTA, Tema.SUAVE, "negrito"))
		for id in _at.lidas:
			c.add_child(_achado_lido(Atendimento._por_id(_at.pistas, id)))
	_folha.acao(Botao.criar("Fechar diagnóstico", _apostar, "primario", "alvo").som("tab-switch"))


func _botao_da_pista(p: Dictionary) -> Botao:
	var custo := _at.custo(p)
	var b := Botao.criar(p.rotulo, _pedir.bind(p), "secundario", TIPOS[p.tipo][1], "", false)
	b.disabled = not _at.pode_pedir(p)
	b.anexar(_preco(custo))
	b.accessibility_name = "%s: %s, %s" % [TIPOS[p.tipo][0], p.rotulo, "grátis" if custo == 0 else "custa %d" % custo]
	return b.som("select-item")


func _achado_lido(p: Dictionary) -> Control:
	var cartao := Tema.cartao(Color(Tema.CARTAO, 0.7), Color.TRANSPARENT, Vector2(12, 8))
	var c := Tema.coluna(1)
	c.add_child(Tema.paragrafo(p.rotulo, Tema.T_NOTA, Tema.SUAVE, "negrito"))
	c.add_child(Tema.paragrafo(p.achado, Tema.T_APOIO))
	if p.has("ecg"):
		c.add_child(Botao.criar("Ver o traçado", _abrir_ecg.bind(p.ecg), "secundario", "tracado"))
	cartao.add_child(c)
	return cartao


func _barra_de_acoes(r: Dictionary = {}) -> Control:
	var fila := Tema.linha(5)
	fila.accessibility_name = "%d ações restantes, combo %d" % [_at.acoes_restantes, _at.combo]
	var ultima := _at.acoes_restantes == 1
	fila.add_child(Tema.rotulo("Última ação" if ultima else "Ações", Tema.T_NOTA, Tema.CORAL if ultima else Tema.SUAVE, "negrito"))
	for i in _at.acoes_totais:
		fila.add_child(_Pingo.new(i < _at.acoes_restantes))
	fila.add_child(Tema.espaco_elastico())
	var perdido := _perdeu_combo(r)
	if _at.combo > 0 or perdido:
		var cor := Tema.SUAVE if perdido else Tema.AMBAR
		var chama := Icone.criar("fogo", 18, cor)
		var texto := Tema.rotulo("combo perdido" if perdido else "combo ×%d" % _at.combo, Tema.T_APOIO, cor, "negrito")
		fila.add_child(chama)
		fila.add_child(texto)
		if perdido:
			_apagar(chama)
		elif _encheu_combo(r):
			texto.ready.connect(func() -> void: Tema.saltar(texto, Progresso.movimento_reduzido()))
	return fila


func _perdeu_combo(r: Dictionary) -> bool:
	return not r.is_empty() and r.combo == 0 and r.combo_antes >= 2


func _encheu_combo(r: Dictionary) -> bool:
	return not r.is_empty() and r.combo == Atendimento.COMBO_MAXIMO and r.combo_antes < r.combo


## A chama do combo murcha até a base.
func _apagar(chama: Icone) -> void:
	chama.pivot_offset = Vector2(9, 18)
	if Progresso.movimento_reduzido():
		chama.scale = Vector2(0.7, 0.45)
		return
	chama.ready.connect(func() -> void:
		chama.create_tween().tween_property(chama, "scale", Vector2(0.7, 0.45), 0.6).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT))


func _preco(custo: int) -> Control:
	if custo == 0:
		return Tema.rotulo("grátis", Tema.T_NOTA, Tema.VERDE, "negrito")
	var fila := Tema.linha(3)
	for i in custo:
		fila.add_child(_Pingo.new(true))
	return fila


# ------------------------------------------------------------------ leitura

func _pedir(p: Dictionary) -> void:
	if Time.get_ticks_msec() - _lido_em < TRAVA_APOS_LER or not _at.pedir(p.id):
		return
	_balao_ligado = false
	_guardar()
	_atualizar_paciente()
	if int(p.custo) >= 2:
		_esperar_exame(p)
	else:
		_mostrar_achado(p)


## O exame caro não volta na hora. A pista já está paga e salva; aqui só falta a resposta.
func _esperar_exame(p: Dictionary) -> void:
	var c := _etapa()
	c.add_child(_etiqueta(p.rotulo, "exame", Tema.CREME))
	var barra := BarraXP.new(0.0)
	c.add_child(barra)
	c.add_child(Tema.paragrafo("Esperando o resultado…", Tema.T_APOIO, Tema.SUAVE))
	Som.tocar("exame")
	var tempo := ESPERA_DO_EXAME * (0.5 if Progresso.movimento_reduzido() else 1.0)
	barra.encher(0.0, 1.0, tempo)
	var chegou := func() -> void:
		_mostrar_achado(p)
		Som.tocar("notification-gentle-bell")
		var cartao: Control = _folha.conteudo.get_child(0)
		cartao.modulate = Color(1.6, 1.5, 1.2)
		cartao.create_tween().tween_property(cartao, "modulate", Color.WHITE, 0.6)
	var t := barra.create_tween()
	t.tween_interval(tempo)
	t.tween_callback(chegou)
	tocar_para_seguir(chegou, 0.3)


func _mostrar_achado(p: Dictionary) -> void:
	var c := _etapa(Callable(), true)
	c.add_child(_cartao_do_achado(p))
	_dica(c, "sentido")
	c.add_child(_pergunta_da_leitura())
	_lista.ler(true)
	c.add_child(_lista)
	_folha.acao(Botao.criar("Não muda nada", _ler.bind("", ""), "secundario", "neutra").som(""))


func _cartao_do_achado(p: Dictionary) -> Control:
	var cartao := Tema.cartao(Tema.CARTAO)
	var c := Tema.coluna(4)
	c.add_child(Tema.paragrafo(p.rotulo, Tema.T_NOTA, Tema.SUAVE, "negrito", TETO_DA_LEITURA))
	c.add_child(Tema.paragrafo(p.achado, Tema.T_CORPO, Tema.CREME, "texto", TETO_DA_LEITURA))
	if p.has("ecg"):
		c.add_child(Botao.criar("Ver o traçado", _abrir_ecg.bind(p.ecg), "secundario", "tracado"))
	cartao.add_child(c)
	return cartao


func _pergunta_da_leitura() -> Control:
	var c := Tema.coluna(0)
	c.add_child(Tema.paragrafo("O que esse achado muda?", Tema.T_CORPO, Tema.CREME, "negrito", TETO_DA_LEITURA))
	var fila := HFlowContainer.new()
	fila.add_theme_constant_override("h_separation", 14)
	for sentido: String in LinhaHipotese.SENTIDOS:
		var visual: Array = LinhaHipotese.SENTIDOS[sentido]
		var item := Tema.linha(4)
		item.add_child(Icone.criar(visual[0], 16, visual[1]))
		item.add_child(Tema.rotulo(sentido, Tema.T_NOTA, visual[1], "negrito"))
		fila.add_child(item)
	c.add_child(fila)
	return c


## Leitura errada não conta qual era a certa: isso entregaria o caso. A explicação vem no desfecho.
func _ler(id: String, sentido: String) -> void:
	var r := _at.ler(id, sentido)
	_lido_em = Time.get_ticks_msec()
	_guardar()
	_pistas(r)
	if id != "":
		_lista.marcar(id, "certo" if r.acertou else "errado")
	_lista.animar(r.depois)
	if r.acertou:
		_placar.pontos(_plantao.pontos + _at.pontos)
		flutuar("+%d" % r.ganho if r.combo < 2 else "+%d  ×%d" % [r.ganho, r.combo], Tema.AMBAR)
		if _encheu_combo(r):
			Som.tocar("combo-cheio")
			confete(Tema.AMBAR, 40)
		else:
			Som.tocar("coin-collect", 1.0 + 0.1 * (r.combo - 1))
		if r.virou:
			Som.tocar("virada")
	else:
		Som.tocar("combo-perdido" if _perdeu_combo(r) else "error-soft-thud")
		palco.tremer(0.5)


func _cartao_da_leitura(r: Dictionary) -> Control:
	var cor := Tema.VERDE if r.acertou else Tema.CORAL
	var cartao := Tema.cartao(Tema.CARTAO, cor)
	var c := Tema.coluna(3)
	var titulo := "Virou o jogo" if r.virou else "Boa leitura"
	if not r.acertou:
		titulo = "Tropeço perdoado, combo mantido" if r.perdoado else "Não é por aí"
	var texto: String = r.porque if r.acertou else "A barra não mexeu. A explicação vem no fim."
	c.add_child(_etiqueta(titulo, "certo" if r.acertou else "errado", cor))
	c.add_child(Tema.paragrafo(texto, Tema.T_APOIO))
	cartao.add_child(c)
	Tema.anunciar(cartao, "%s. %s" % [titulo, texto])
	return cartao


func _abrir_ecg(padrao: String) -> void:
	add_child(JanelaECG.new(padrao))


# ------------------------------------------------------------------- aposta

func _apostar() -> void:
	_balao_ligado = false
	var c := _etapa(_pistas, true)
	c.add_child(Tema.paragrafo("Qual é o diagnóstico?", Tema.T_SUBTITULO, Tema.CREME, "titulo"))
	_lista.perguntar(true)
	c.add_child(_lista)
	if _at.tem_pista_possivel():
		_folha.acao(Botao.criar("Buscar mais pistas", _pistas, "secundario", "voltar"))
	else:
		_folha.acao(Botao.criar("Rever os achados", _pistas, "secundario", "voltar"))


func _certeza(id: String) -> void:
	Som.tocar("select-item")
	var c := _etapa(_apostar, true)
	c.add_child(Tema.paragrafo("“%s.”" % _at.hipotese(id).nome, Tema.T_TITULO, Tema.AMBAR, "titulo"))
	_dica(c, "aposta")
	c.add_child(Tema.paragrafo("Quanta certeza você tem?", Tema.T_CORPO, Tema.CREME, "negrito"))
	for nivel: int in CERTEZAS:
		var bonus := {1: _at.mods.valor("bonus_palpite"), 3: _at.mods.valor("bonus_certeza")}
		var ganho: int = Atendimento.PONTOS_CERTEZA[nivel] + bonus.get(nivel, 0)
		var dados: Array = CERTEZAS[nivel]
		c.add_child(Botao.criar(dados[0], _revelar.bind(id, nivel), dados[2], "", dados[1] % ganho).som("confirm-unlock"))
	_folha.acao(Botao.criar("Pensar melhor", _apostar, "secundario", "voltar"))


func _revelar(id: String, nivel: int) -> void:
	var r := _at.apostar(id, nivel)
	_guardar()
	_monitor.alerta = false
	var c := _etapa()
	var frase := Tema.paragrafo(CERTEZAS[nivel][0] + "…", Tema.T_TITULO, Tema.CREME, "titulo")
	frase.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_child(frase)
	palco.escurecer(0.6, 0.8)
	Som.tocar("suspense")
	for i in 1 + nivel:
		Som.tocar("coracao", 1.0 + i * 0.08)
		Tema.saltar(frase, Progresso.movimento_reduzido())
		await get_tree().create_timer(0.42).timeout
		if not is_inside_tree():
			return
	if nivel == Atendimento.Certeza.CERTEZA and not r.acertou:
		await _parar_tudo()
		if not is_inside_tree():
			return
	palco.escurecer(0.0, 0.25)
	_mostrar_revelacao(r)


## Som, chuva, monitor e respiração param: o corpo entende antes de ler.
func _parar_tudo() -> void:
	Som.silenciar(SILENCIO_DO_ERRO)
	palco.congelado = true
	_monitor.set_process(false)
	await get_tree().create_timer(SILENCIO_DO_ERRO).timeout
	if is_inside_tree():
		palco.congelado = false
		_monitor.set_process(true)


## `ao_vivo` é falso quando o jogador só voltou a um plantão pausado: nada comemora nem quebra de novo.
func _mostrar_revelacao(r: Dictionary, ao_vivo := true) -> void:
	var certa := _at.hipotese(_caso.diagnostico)
	var c := _etapa()
	if r.acertou:
		c.add_child(_etiqueta(FRASES_ACERTO[_ordem.randi() % FRASES_ACERTO.size()], "certo", Tema.VERDE))
		c.add_child(Tema.paragrafo(certa.nome, 30, Tema.CREME, "titulo"))
		c.add_child(Tema.paragrafo(certa.porque_nao, Tema.T_CORPO))
		var sobra := _at.acoes_restantes
		if sobra > 0:
			c.add_child(Tema.paragrafo("Inclui bônus por %d %s." % [sobra, "ação que sobrou" if sobra == 1 else "ações que sobraram"], Tema.T_NOTA, Tema.SUAVE))
		if ao_vivo:
			_placar.pontos(_plantao.pontos + _at.pontos)
			flutuar("+%d" % r.ganho, Tema.AMBAR)
			confete(Tema.AMBAR if r.certeza == Atendimento.Certeza.CERTEZA else Tema.VERDE, 26 + 24 * int(r.certeza))
			Som.tocar("success-celebrate" if r.certeza == Atendimento.Certeza.CERTEZA else "success-warm-chime")
	else:
		c.add_child(_etiqueta("Não era %s" % _at.hipotese(r.hipotese).nome, "errado", Tema.CORAL))
		c.add_child(Tema.paragrafo("Era %s" % certa.nome, 28, Tema.CREME, "titulo"))
		if r.protegido:
			c.add_child(Tema.paragrafo("A assinatura da Dra. Helena segurou essa.", Tema.T_APOIO, Tema.AMBAR, "negrito"))
		elif r.folegos > 0:
			_perder_folego(c, r.folegos, ao_vivo)
		c.add_child(Tema.paragrafo(certa.porque_nao, Tema.T_CORPO))
		if ao_vivo:
			Som.tocar("error-soft-thud", 0.85)
			palco.tremer(1.0)
	Tema.anunciar(c, "%s Era %s." % ["Acertou." if r.acertou else "Errou.", certa.nome])
	_folha.acao(Botao.criar("E agora, a conduta", _escolher_conduta, "primario", "seguir"))
	tocar_para_seguir(_escolher_conduta, 0.9)


## Os corações quebram um a um e o placar acompanha. `quantos` já saiu da conta do atendimento.
func _perder_folego(c: VBoxContainer, quantos: int, ao_vivo: bool) -> void:
	var fila := Tema.linha(10)
	var perda := Tema.rotulo("−%d %s" % [quantos, "fôlego" if quantos == 1 else "fôlegos"], Tema.T_APOIO, Tema.CORAL, "negrito")
	perda.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fila.add_child(perda)
	var tinha := maxi(0, _plantao.folegos - _at.folegos_perdidos + quantos)
	var folegos := Folegos.new(tinha, quantos, ao_vivo)
	folegos.quebrou.connect(func(restam: int) -> void:
		_placar.folego(restam)
		_placar.piscar_folego()
		Som.tocar("quebra", 1.0 - 0.07 * (tinha - 1 - restam))
		palco.tremer(0.5))
	folegos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila.add_child(folegos)
	c.add_child(fila)


# ------------------------------------------------------------------ conduta

func _escolher_conduta() -> void:
	var c := _etapa(Callable(), true)
	c.add_child(Tema.paragrafo("O que você faz?", Tema.T_SUBTITULO, Tema.CREME, "titulo"))
	if not _at.avisadas.is_empty():
		c.add_child(_fala_josue("*tosse* … Tem certeza dessa aí?"))
	for k: Dictionary in _embaralhar(_caso.condutas):
		var avisada: bool = _at.avisadas.has(k.id)
		var b := Botao.criar(k.texto, _conduzir.bind(k.id), "secundario", "alerta" if avisada else "", "", false, 1.15)
		b.disabled = avisada
		c.add_child(b.som("confirm-unlock"))


func _conduzir(id: String) -> void:
	var r := _at.conduzir(id)
	_guardar()
	if r.avisado:
		_escolher_conduta()
	else:
		_mostrar_conduta(r)


func _mostrar_conduta(r: Dictionary, ao_vivo := true) -> void:
	var c := _etapa()
	var visual: Array = {
		"ideal": ["Conduta ideal", "certo", Tema.VERDE], "aceitavel": ["Dava para ir além", "duvida", Tema.AMBAR],
		"perigosa": ["Conduta perigosa", "alerta", Tema.CORAL],
	}[r.qualidade]
	c.add_child(_etiqueta(visual[0], visual[1], visual[2]))
	if r.folegos > 0:
		_perder_folego(c, r.folegos, ao_vivo)
	c.add_child(Tema.paragrafo(r.porque, Tema.T_CORPO))
	if r.qualidade != "ideal":
		var ideal: Dictionary = _caso.condutas.filter(func(k: Dictionary) -> bool: return k.qualidade == "ideal")[0]
		var cartao := Tema.cartao(Tema.CARTAO, Color(Tema.VERDE, 0.6))
		var dentro := Tema.coluna(4)
		dentro.add_child(Tema.rotulo("O ideal", Tema.T_NOTA, Tema.VERDE, "negrito"))
		dentro.add_child(Tema.paragrafo(ideal.texto + ".", Tema.T_APOIO, Tema.CREME, "negrito"))
		dentro.add_child(Tema.paragrafo(ideal.porque, Tema.T_APOIO, Tema.SUAVE))
		cartao.add_child(dentro)
		c.add_child(cartao)
	if ao_vivo and r.folegos > 0:
		palco.tremer(0.8)
		Som.tocar("error-soft-thud")
	elif ao_vivo:
		_placar.pontos(_plantao.pontos + _at.pontos)
		flutuar("+%d" % r.ganho, Tema.AMBAR)
		Som.tocar("success-warm-chime")
	Tema.anunciar(c, "%s. %s" % [visual[0], r.porque])
	_folha.acao(Botao.criar("Ver o desfecho", _desfecho, "primario", "seguir"))
	tocar_para_seguir(_desfecho, 0.9)


# ----------------------------------------------------------------- desfecho

func _desfecho() -> void:
	var r := _at.resultado()
	var bem: bool = r.acertou and r.qualidade != "perigosa"
	if not _desfecho_visto:
		_desfecho_visto = true
		_mostrar_estado_final(bem)
	var c := _etapa()
	c.add_child(Tema.paragrafo(_caso.desfecho.acerto if bem else _caso.desfecho.erro, Tema.T_CORPO))
	var perola := Tema.cartao(Color("#33280f"), Color(Tema.AMBAR, 0.7))
	var dentro := Tema.coluna(4)
	dentro.add_child(Tema.rotulo("Para levar", Tema.T_NOTA, Tema.AMBAR, "negrito"))
	dentro.add_child(Tema.paragrafo(_caso.perola, Tema.T_SUBTITULO, Tema.CREME, "titulo"))
	perola.add_child(dentro)
	c.add_child(perola)
	if _at.mal_lidas.is_empty():
		c.add_child(Botao.criar("Saber mais", _saber_mais, "secundario"))
	else:
		c.add_child(Botao.criar("O que passou batido", _saber_mais, "secundario", "duvida"))
	_acao_de_encerrar()
	tocar_para_seguir(_encerrar, 1.2)


## O paciente responde na frente do jogador; no erro, o quarto fecha.
func _mostrar_estado_final(bem: bool) -> void:
	Som.risco(0.0 if bem else 0.8, false)
	if not bem:
		palco.perigo = 0.7
		return
	var sinais := _at.sinais_tratados()
	_monitor.recuperar(sinais)
	palco.respiracao = sinais.fr
	palco.aliviar()
	Som.tocar("alivio")


## Tudo o que ensina além da pérola, para quem quiser: leituras erradas, explicação e referências.
func _saber_mais() -> void:
	var c := _etapa(_desfecho, true)
	c.add_child(Tema.paragrafo(_at.hipotese(_caso.diagnostico).nome, Tema.T_SUBTITULO, Tema.AMBAR, "titulo"))
	_o_que_passou(c)
	c.add_child(Tema.paragrafo(_caso.ensinamento, Tema.T_APOIO, Tema.CREME))
	c.add_child(Tema.rotulo("Por que não era", Tema.T_NOTA, Tema.SUAVE, "negrito"))
	for h: Dictionary in _caso.hipoteses:
		if h.id != _caso.diagnostico:
			c.add_child(Tema.paragrafo("%s: %s" % [h.nome, h.porque_nao], Tema.T_NOTA, Tema.SUAVE))
	c.add_child(FichaDoenca.referencias(_caso))
	_acao_de_encerrar()


func _acao_de_encerrar() -> void:
	var ultimo: bool = _plantao.eh_chefe() or _plantao.folegos <= _at.folegos_perdidos
	_folha.acao(Botao.criar("Fechar o plantão" if ultimo else "Próximo", _encerrar, "primario", "seguir"))


func _encerrar() -> void:
	terminou.emit(_at.resultado())


## Explica as pistas que o jogador leu errado, com o achado de volta à vista.
func _o_que_passou(c: VBoxContainer) -> void:
	if _at.mal_lidas.is_empty():
		return
	c.add_child(Tema.rotulo("O que passou batido", Tema.T_NOTA, Tema.CORAL, "negrito"))
	for id in _at.mal_lidas:
		var p := Atendimento._por_id(_at.pistas, id)
		var cartao := Tema.cartao(Tema.CARTAO)
		var dentro := Tema.coluna(2)
		dentro.add_child(Tema.paragrafo(p.achado, Tema.T_NOTA, Tema.SUAVE))
		dentro.add_child(Tema.paragrafo(p.porque, Tema.T_APOIO))
		cartao.add_child(dentro)
		c.add_child(cartao)


# ------------------------------------------------------------------- comuns

func _etiqueta(texto: String, icone: String, cor: Color) -> Control:
	var fila := Tema.linha(7)
	fila.add_child(Icone.criar(icone, 20, cor))
	fila.add_child(Tema.paragrafo(texto, Tema.T_CORPO, cor, "negrito"))
	return fila


## Ordem estável dentro do atendimento, diferente a cada plantão.
func _embaralhar(lista: Array) -> Array:
	var copia := lista.duplicate()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([_plantao.semente, _plantao.indice, copia.size(), copia[0].id])
	Plantao.embaralhar(copia, rng)
	return copia


## Bolinha de ação: cheia (disponível) ou vazia (gasta).
class _Pingo extends Control:
	var _cheio: bool

	func _init(cheio: bool) -> void:
		_cheio = cheio
		custom_minimum_size = Vector2(12, 12)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		if _cheio:
			draw_circle(size / 2, 5, Tema.AMBAR)
		else:
			draw_arc(size / 2, 4.5, 0, TAU, 20, Tema.LINHA, 1.5, true)
