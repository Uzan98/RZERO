extends Node2D
## Cena do postinho em visão isométrica: sala, móveis, jogador, paciente e o
## fluxo do plantão. A arte vem de arte/hd/ e a disposição dos móveis, da área
## andável e dos pontos do caminho vem de content/mapas/postinho.json
## (coordenadas em pixels da imagem da sala, 1125x2000).

const CASO := "res://content/casos/postinho-dor-toracica.json"
const MAPA := "res://content/mapas/postinho.json"
const LARGURA_SALA := 1125.0
const ALTURA_SALA := 2000.0
## Desce a câmera para a barra de cima cobrir o teto e sobrar chão acima da caixa de fala.
const DESLOCAMENTO_CAMERA := 110.0
const DISTANCIA_ATENDER := 190.0
const POSES := "res://arte/hd/personagens/antonio_%s.png"
## Como o leitor de tela descreve cada retrato.
const HUMORES := {"neutro": "tranquilo", "dor": "com dor", "preocupado": "preocupado", "aliviado": "aliviado"}

var mapa: Dictionary
var pontos := {}
var andavel := PackedVector2Array()
## [polígono, sprite] de cada móvel que bloqueia o caminho
var obstaculos: Array = []
var objetos: Node2D
var jogador: Personagem
var paciente: Personagem
var balao: Sprite2D
var camera: Camera2D
var ecg_carrinho: Sprite2D
var longarina_paciente: Sprite2D

var hud: CanvasLayer
var _rotulo_dia: Label
var _rotulo_unidade: Label
var _rotulo_moedas: Label
var _rotulo_rep: Label
var _rotulo_xp: Label
var _dica: Label
var _nome_dica: Label
var _retrato_dica: TextureRect
var _caixa_dica: Control
var _desfecho_bom := true
var _botao: Button
var _tela: Control
var _raiz: Control
var _fala_atual := ["", ""]
var _tw_balao: Tween
var _balao_y0 := 0.0

var caso: Dictionary
## "chegando", "esperando", "atendendo", "saindo", "fim"
var fase := "chegando"


func _ready() -> void:
	caso = Casos.carregar(CASO)
	mapa = Casos.carregar(MAPA)
	for nome in mapa.pontos:
		pontos[nome] = Vector2(mapa.pontos[nome][0], mapa.pontos[nome][1])
	for p in mapa.andavel:
		andavel.append(Vector2(p[0], p[1]))
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_montar_sala()
	_montar_luz()
	_montar_personagens()
	_montar_camera()
	_montar_hud()
	Jogo.mudou.connect(_atualizar_hud)
	_atualizar_hud()
	_novo_paciente()


# ------------------------------------------------------------------ mundo

func _montar_sala() -> void:
	var sala := Sprite2D.new()
	sala.texture = load(mapa.sala)
	sala.centered = false
	sala.name = "sala"
	add_child(sala)

	var parede := Node2D.new()
	parede.name = "parede"
	add_child(parede)
	objetos = Node2D.new()
	objetos.name = "objetos"
	objetos.y_sort_enabled = true
	add_child(objetos)

	for mv in mapa.moveis:
		var s := Sprite2D.new()
		s.texture = load("res://arte/hd/mundo/%s.png" % mv.nome)
		s.centered = false
		s.offset = Vector2(-s.texture.get_width() / 2.0, -s.texture.get_height())
		var e: float = mv.get("escala", 1.0)
		s.scale = Vector2(e, e)
		s.flip_h = mv.get("espelhar", false)
		s.position = Vector2(mv.x, mv.y)
		s.name = mv.get("id", mv.nome)
		(parede if mv.get("parede", false) else objetos).add_child(s)
		if mv.has("pe"):
			obstaculos.append([_diamante(s.position, mv.pe), s])
		if mv.get("requer", "") == "eletrocardiografo":
			ecg_carrinho = s
		if s.name == "longarina_paciente":
			longarina_paciente = s


## Base de um móvel no chão isométrico: losango com centro deslocado de `pe[0..1]`
## e meias-larguras `pe[2]` (ao longo do eixo que desce para a direita) e `pe[3]`.
static func _diamante(base: Vector2, pe: Array) -> PackedVector2Array:
	var c := base + Vector2(pe[0], pe[1])
	var u := Vector2(1, 0.5) * float(pe[2])
	var v := Vector2(-1, 0.5) * float(pe[3])
	return PackedVector2Array([c + u + v, c + u - v, c - u - v, c - u + v])


func _montar_luz() -> void:
	# poeira dançando na luz das janelas
	for centro in [Vector2(170, 760), Vector2(370, 700)]:
		var poeira := CPUParticles2D.new()
		poeira.position = centro
		poeira.amount = 7
		poeira.lifetime = 5.0
		poeira.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		poeira.emission_rect_extents = Vector2(70, 120)
		poeira.gravity = Vector2.ZERO
		poeira.direction = Vector2(0.5, 1)
		poeira.initial_velocity_min = 4.0
		poeira.initial_velocity_max = 10.0
		poeira.scale_amount_min = 3.0
		poeira.scale_amount_max = 5.0
		poeira.color = Color(1, 0.95, 0.75, 0.5)
		poeira.z_index = 2
		add_child(poeira)

	# vinheta suave nas bordas da tela
	var camada := CanvasLayer.new()
	camada.layer = 1
	add_child(camada)
	var vinheta := TextureRect.new()
	var grad := Gradient.new()
	grad.set_color(0, Color(0, 0, 0, 0))
	grad.set_color(1, Color(0.05, 0.03, 0.05, 0.35))
	grad.add_point(0.6, Color(0, 0, 0, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.05, 1.05)
	vinheta.texture = tex
	vinheta.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vinheta.stretch_mode = TextureRect.STRETCH_SCALE
	vinheta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	camada.add_child(vinheta)


func _montar_personagens() -> void:
	var esc: float = mapa.get("escala_personagens", 1.6)
	jogador = Personagem.criar("medica", esc)
	jogador.name = "jogador"
	jogador.position = pontos.jogador
	jogador.livre = livre
	objetos.add_child(jogador)
	jogador.olhar("baixo")

	paciente = Personagem.criar("seu_antonio", esc)
	paciente.name = "paciente"
	paciente.velocidade = 210.0
	paciente.visible = false
	objetos.add_child(paciente)

	balao = Sprite2D.new()
	balao.texture = load("res://arte/hd/icones/alerta.png")
	balao.scale = Vector2(0.75, 0.75)
	balao.visible = false
	balao.z_index = 5
	paciente.add_child(balao)


func _montar_camera() -> void:
	camera = Camera2D.new()
	add_child(camera)
	_enquadrar()
	get_viewport().size_changed.connect(_enquadrar)


func _enquadrar() -> void:
	# preenche a tela sem distorcer: em telas mais altas (19.5:9) corta um pouco
	# das laterais em vez de mostrar o vazio acima e abaixo da sala
	var tela := get_viewport_rect().size
	var z := maxf(tela.x / LARGURA_SALA, tela.y / ALTURA_SALA)
	camera.zoom = Vector2(z, z)
	camera.position = Vector2(LARGURA_SALA / 2.0, ALTURA_SALA / 2.0 + DESLOCAMENTO_CAMERA)


func livre(p: Vector2) -> bool:
	if not Geometry2D.is_point_in_polygon(p, andavel):
		return false
	for o in obstaculos:
		if o[1].visible and Geometry2D.is_point_in_polygon(p, o[0]):
			return false
	return true


func ponto(nome: String) -> Vector2:
	return pontos[nome]


## Onde tocar para "clicar" no paciente sentado (coordenadas do mundo).
func ponto_toque_paciente() -> Vector2:
	return pontos.assento + Vector2(0, -paciente.altura() * 0.5)


# ------------------------------------------------------------------ paciente

func _sentar(tex_pose: String) -> void:
	# o nó fica logo à frente da longarina (para ser desenhado por cima dela) e a
	# pose é desenhada no assento
	paciente.position = Vector2(pontos.assento.x, longarina_paciente.position.y + 2)
	paciente.mostrar_pose(load(POSES % tex_pose), pontos.assento - paciente.position)
	balao.position = pontos.assento - paciente.position + Vector2(30, -paciente.altura() - 30)


func _levantar(tex_pose: String) -> void:
	paciente.position = pontos.antes_de_sentar
	paciente.mostrar_pose(load(POSES % tex_pose))


func _novo_paciente() -> void:
	fase = "chegando"
	_atualizar_hud()
	paciente.voltar_a_andar()
	paciente.visible = true
	paciente.position = pontos.porta
	paciente.livre = func(_p): return true
	balao.visible = false
	_falar("", "Alguém está chegando...")
	_botao.visible = false
	var caminho: Array[Vector2] = [pontos.entrada, pontos.antes_de_sentar]
	paciente.seguir(caminho)
	await paciente.chegou
	_sentar("sentado_dor")
	balao.visible = true
	Som.tocar("notification-gentle-bell")
	fase = "esperando"
	_falar("dor", "Seu Antônio parece mal. Vá até ele.")
	_tremer_balao()


## Faz o balão de alerta flutuar; com menos movimento, ele fica parado.
## Pode ser chamada de novo (ex.: ao mudar o ajuste) sem acumular animações.
func _tremer_balao() -> void:
	if _tw_balao:
		_tw_balao.kill()
		_tw_balao = null
		balao.position.y = _balao_y0
	_balao_y0 = balao.position.y
	if Jogo.movimento_reduzido():
		return
	var y0 := _balao_y0
	var tw := create_tween().set_loops()
	_tw_balao = tw
	tw.tween_property(balao, "position:y", y0 - 12, 0.45).set_trans(Tween.TRANS_SINE)
	tw.tween_property(balao, "position:y", y0, 0.45).set_trans(Tween.TRANS_SINE)


func _process(delta: float) -> void:
	if _tela:
		return
	var v := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if v != Vector2.ZERO:
		jogador.mover(v, delta)
	if fase == "esperando":
		var perto := jogador.position.distance_to(pontos.perto_paciente) < DISTANCIA_ATENDER
		_botao.visible = perto
		_botao.text = "ATENDER"
		_falar("dor", "Toque em Atender." if perto else "Seu Antônio parece mal. Vá até ele.")


func _unhandled_input(evento: InputEvent) -> void:
	if _tela:
		return
	var toque: bool = evento is InputEventScreenTouch and evento.pressed
	var clique: bool = evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT
	if toque or clique:
		var alvo: Vector2 = get_canvas_transform().affine_inverse() * evento.position
		if fase == "esperando" and alvo.distance_to(ponto_toque_paciente()) < paciente.altura() * 0.5:
			alvo = pontos.perto_paciente
		jogador.andar_para(_mais_proximo_livre(alvo))


func _mais_proximo_livre(p: Vector2) -> Vector2:
	if livre(p):
		return p
	for raio in range(30, 300, 30):
		for k in 16:
			var q := p + Vector2.RIGHT.rotated(k * TAU / 16.0) * raio
			if livre(q):
				return q
	return jogador.position


func atender() -> void:
	if fase != "esperando":
		return
	fase = "atendendo"
	jogador.parar()
	_botao.visible = false
	balao.visible = false
	var at := Atendimento.new(caso, Jogo.equipamentos)
	var ui := AtendimentoUI.criar(at)
	ui.name = "atendimento"
	ui.terminou.connect(_ao_terminar)
	_abrir(ui)
	Som.tocar("modal-open-rise")


func _ao_terminar(r: Dictionary) -> void:
	_desfecho_bom = r.destino.resultado in ["ideal", "aceitavel"]
	Jogo.registrar_resultado(caso.id, r)
	var ui := ResultadoUI.criar(caso, r)
	ui.name = "resultado"
	ui.fechou.connect(_ao_fechar_resultado)
	_abrir(ui)


func _ao_fechar_resultado() -> void:
	_fechar()
	fase = "saindo"
	_levantar("aliviado" if _desfecho_bom else "em_pe_dor")
	_falar("aliviado" if _desfecho_bom else "preocupado",
		"Obrigado, doutor(a)!" if _desfecho_bom else "Seu Antônio vai embora...")
	await get_tree().create_timer(1.2).timeout
	paciente.voltar_a_andar()
	var caminho: Array[Vector2] = [pontos.entrada, pontos.porta]
	paciente.seguir(caminho)
	await paciente.chegou
	paciente.visible = false
	fase = "fim"
	_falar("", "Fim do plantão do dia %d." % Jogo.dia)
	_botao.text = "DIA %d" % (Jogo.dia + 1)
	_botao.visible = true


func _ao_botao() -> void:
	match fase:
		"esperando":
			atender()
		"fim":
			Jogo.dia += 1
			Jogo.salvar()
			_atualizar_hud()
			_novo_paciente()


# ------------------------------------------------------------------ interface

func _abrir(tela: Control) -> void:
	_fechar()
	_tela = tela
	hud.add_child(tela)


func _fechar() -> void:
	if _tela:
		_tela.queue_free()
		_tela = null


## Rótulo posicionado numa fração de uma peça de interface (as peças têm tamanho fixo).
func _em(pai: Control, filho: Control, x0: float, y0: float, x1: float, y1: float) -> Control:
	filho.anchor_left = x0
	filho.anchor_top = y0
	filho.anchor_right = x1
	filho.anchor_bottom = y1
	pai.add_child(filho)
	return filho


func _rotulo_hud(tamanho := 15, cor := Color.WHITE) -> Label:
	var l := Tema.contornado(Tema.titulo_pixel("", tamanho, cor, Tema.TETO_FIXO), Tema.MADEIRA_ESCURA, 7)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l


func _encaixe(barra: Control, x0: float, x1: float, icone: String) -> Label:
	# encaixes da barra de cima (frações medidas em arte/hd/ui/barra_topo.png)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 3)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_em(barra, h, x0, 0.12, x1, 0.5)
	h.add_child(Tema.icone(icone, 18))
	var l := _rotulo_hud(14)
	h.add_child(l)
	return l


func _montar_hud() -> void:
	hud = CanvasLayer.new()
	hud.layer = 10
	add_child(hud)
	_montar_controles_hud()


## Monta barra, botões e caixa de fala dentro da área segura. É chamada de novo
## quando o jogador muda o tamanho do texto.
func _montar_controles_hud() -> void:
	var botao_antes := [false, "ATENDER"]
	if _raiz:
		botao_antes = [_botao.visible, _botao.text]
		_raiz.queue_free()
	var raiz := Control.new()
	raiz.name = "raiz_hud"
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.theme = Tema.tema()
	hud.add_child(raiz)
	hud.move_child(raiz, 0)
	_raiz = raiz
	# nada importante sob a Dynamic Island, os cantos ou o indicador de Home
	var s := Tema.seguras(self)
	raiz.offset_left = s.x
	raiz.offset_top = s.y
	raiz.offset_right = -s.z
	raiz.offset_bottom = -s.w

	# barra de cima: dia + unidade, moedas, reputação, XP
	var barra := Tema.imagem_ui("barra_topo", 344)
	barra.set_anchors_preset(Control.PRESET_CENTER_TOP)
	barra.offset_left = -172
	barra.offset_right = 172
	barra.offset_top = 8
	barra.offset_bottom = 8 + barra.custom_minimum_size.y
	raiz.add_child(barra)
	_rotulo_dia = _rotulo_hud(13)
	_rotulo_dia.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_em(barra, _rotulo_dia, 0.016, 0.08, 0.25, 0.42)
	_rotulo_unidade = Tema.titulo_pixel("Postinho", 12, Tema.MADEIRA_ESCURA, Tema.TETO_FIXO)
	_rotulo_unidade.autowrap_mode = TextServer.AUTOWRAP_OFF
	_rotulo_unidade.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rotulo_unidade.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_em(barra, _rotulo_unidade, 0.016, 0.44, 0.25, 0.85)
	_rotulo_moedas = _encaixe(barra, 0.28, 0.486, "moeda")
	_rotulo_rep = _encaixe(barra, 0.516, 0.738, "coracao")
	_rotulo_xp = _encaixe(barra, 0.765, 0.976, "estrela")

	# botões quadrados de madeira à direita: loja e ajustes
	var topo := 8 + barra.size.y + 4
	var loja := _botao_quadrado("loja", "loja", "Loja", topo)
	loja.pressed.connect(_abrir_loja)
	raiz.add_child(loja)
	var ajustes := _botao_quadrado("ajustes", "engrenagem", "Ajustes", topo + 48 + 8)
	ajustes.pressed.connect(_abrir_ajustes)
	raiz.add_child(ajustes)

	# caixa de fala embaixo: retrato, plaquinha com o nome e a dica. Estica para
	# cima quando o texto cresce.
	_caixa_dica = PanelContainer.new()
	_caixa_dica.name = "caixa_dica"
	_caixa_dica.add_theme_stylebox_override("panel", Tema.peca("caixa_dialogo", 344.0 / 1142.0, [18.0, 15.0, 12.0, 13.0]))
	_caixa_dica.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_caixa_dica.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_caixa_dica.custom_minimum_size = Vector2(344, 106)
	_caixa_dica.offset_left = -172
	_caixa_dica.offset_right = 172
	_caixa_dica.offset_bottom = -(_botao_altura() + 4)
	_caixa_dica.offset_top = _caixa_dica.offset_bottom - 106
	_caixa_dica.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(_caixa_dica)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 11)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caixa_dica.add_child(linha)
	var janela := ColorRect.new()
	janela.color = Color("#a9d6cc")
	janela.custom_minimum_size = Vector2(74, 0)
	janela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(janela)
	_retrato_dica = Tema.retrato("seu_antonio", "dor")
	_retrato_dica.set_anchors_preset(Control.PRESET_FULL_RECT)
	janela.add_child(_retrato_dica)
	var texto := VBoxContainer.new()
	texto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texto.add_theme_constant_override("separation", 3)
	texto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(texto)
	_nome_dica = Tema.contornado(Tema.titulo_pixel("", 13, Color.WHITE, Tema.TETO_FIXO), Tema.MADEIRA_ESCURA, 6)
	_nome_dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_nome_dica.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_nome_dica.autowrap_mode = TextServer.AUTOWRAP_OFF
	_nome_dica.custom_minimum_size = Vector2(133, 21)
	_nome_dica.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	texto.add_child(_nome_dica)
	_dica = Tema.rotulo("", Tema.T_CORPO)
	# o leitor de tela lê a fala nova sem o jogador precisar procurar
	_dica.accessibility_live = AccessibilityServer.AccessibilityLiveMode.LIVE_POLITE
	texto.add_child(_dica)

	# botão principal embaixo, à direita, logo abaixo da caixa
	_botao = Tema.botao_primario("Atender")
	_botao.name = "botao_principal"
	_botao.visible = false
	_botao.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_botao.offset_right = -14
	_botao.offset_left = -14 - 150
	_botao.offset_bottom = -2
	_botao.offset_top = -2 - _botao_altura()
	_botao.pressed.connect(_ao_botao)
	raiz.add_child(_botao)
	_botao.visible = botao_antes[0]
	_botao.text = botao_antes[1]
	_falar(_fala_atual[0], _fala_atual[1])


func _botao_altura() -> float:
	return maxf(46, Tema.ALVO)


func _botao_quadrado(nome: String, icone: String, dica: String, topo: float) -> Button:
	var b := Button.new()
	b.name = nome
	b.tooltip_text = dica
	b.accessibility_name = dica
	b.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	b.offset_left = -56
	b.offset_right = -8
	b.offset_top = topo
	b.offset_bottom = topo + 48
	var q := Tema.peca("botao_quadrado", 0.29, [6.0, 6.0, 6.0, 8.0])
	b.add_theme_stylebox_override("normal", q)
	b.add_theme_stylebox_override("hover", q.copia_com_tom(Color(1.05, 1.05, 1.05)))
	b.add_theme_stylebox_override("pressed", Tema.peca("botao_quadrado_apertado", 0.29, [6.0, 6.0, 6.0, 8.0]))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var ic := Tema.icone(icone, 30)
	ic.set_anchors_preset(Control.PRESET_CENTER)
	ic.offset_left = -15
	ic.offset_right = 15
	ic.offset_top = -17
	ic.offset_bottom = 13
	b.add_child(ic)
	return b


## Atualiza a caixa de fala. `humor` vazio = sem paciente (mostra o ícone do postinho).
func _falar(humor: String, texto: String) -> void:
	_fala_atual = [humor, texto]
	_dica.text = texto
	if humor == "":
		_nome_dica.text = "Postinho"
		_retrato_dica.texture = load("res://arte/hd/icones/hospital.png")
		_retrato_dica.accessibility_name = "Postinho"
	else:
		_nome_dica.text = caso.paciente.nome
		_retrato_dica.texture = load("res://arte/hd/retratos/%s_%s.png" % [caso.paciente.retrato, humor])
		_retrato_dica.accessibility_name = "%s, %s" % [caso.paciente.nome, HUMORES.get(humor, humor)]


func _atualizar_hud() -> void:
	_rotulo_dia.text = "DIA %d" % Jogo.dia
	_rotulo_moedas.text = str(Jogo.moedas)
	_rotulo_rep.text = str(Jogo.reputacao)
	_rotulo_xp.text = str(Jogo.xp)
	if ecg_carrinho:
		ecg_carrinho.visible = Jogo.tem("eletrocardiografo")


func _abrir_loja() -> void:
	if fase == "atendendo":
		return
	var painel := Panel.new()
	painel.name = "loja_painel"
	painel.theme = Tema.tema()
	painel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	painel.add_child(m)
	Tema.margem_segura(m, Tema.seguras(self), Vector4(10, 10, 10, 10))
	var folha := PanelContainer.new()
	folha.add_theme_stylebox_override("panel", Tema.peca("painel_resultado", 0.3, [22.0, 22.0, 22.0, 22.0]))
	m.add_child(folha)
	# conteúdo rola se não couber (texto enorme em tela pequena); Voltar fica sempre à vista
	var corpo := VBoxContainer.new()
	corpo.add_theme_constant_override("separation", 10)
	folha.add_child(corpo)
	var rol := ScrollContainer.new()
	rol.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rol.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	corpo.add_child(rol)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 10)
	rol.add_child(col)
	var t := Tema.titulo_pixel("Equipar o postinho", 22, Tema.TINTA, Tema.TETO_FIXO)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(t)
	var saldo := HBoxContainer.new()
	saldo.alignment = BoxContainer.ALIGNMENT_CENTER
	saldo.add_child(Tema.icone("moeda", 22))
	saldo.add_child(Tema.titulo_pixel("%d moedas" % Jogo.moedas, 16, Tema.MADEIRA_ESCURA, Tema.TETO_FIXO))
	col.add_child(saldo)
	col.add_child(Tema.rotulo("Cada equipamento libera exames nos atendimentos.", Tema.T_APOIO, Tema.SUAVE))
	var itens := {
		"oximetro": ["Oxímetro", "Mede a saturação de O₂.", "oximetro"],
		"glicosimetro": ["Glicosímetro", "Libera a glicemia capilar.", "glicosimetro"],
		"eletrocardiografo": ["Eletrocardiógrafo", "Libera o ECG de 12 derivações.", "monitor"],
	}
	for chave in itens:
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", Tema.peca("linha_verde", 0.26, [14.0, 10.0, 12.0, 12.0]))
		# nome na linha de cima (cabe inteiro mesmo com texto grande); descrição e preço embaixo
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 2)
		p.add_child(v)
		var cima := HBoxContainer.new()
		cima.add_theme_constant_override("separation", 8)
		cima.add_child(Tema.icone(itens[chave][2], 34))
		var nome := Tema.rotulo(itens[chave][0], Tema.T_DESTAQUE, Tema.TINTA, true)
		nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nome.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cima.add_child(nome)
		v.add_child(cima)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		var desc := Tema.rotulo(itens[chave][1], Tema.T_APOIO, Tema.SUAVE)
		desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(desc)
		v.add_child(h)
		var b := Tema.botao_dourado("%d" % Jogo.PRECOS[chave])
		b.name = "comprar_" + chave
		b.custom_minimum_size = Vector2(78, Tema.ALVO)
		b.add_theme_font_size_override("font_size", Tema.tam(20, Tema.TETO_FIXO))
		if Jogo.tem(chave):
			# já comprado: um "certo" verde no lugar do preço
			b.text = ""
			b.tooltip_text = "Comprado"
			b.accessibility_name = "%s: já comprado" % itens[chave][0]
			b.disabled = true
			var certo := Tema.icone("certo", 26)
			certo.set_anchors_preset(Control.PRESET_CENTER)
			certo.offset_left = -13
			certo.offset_right = 13
			certo.offset_top = -15
			certo.offset_bottom = 11
			b.add_child(certo)
		else:
			b.disabled = Jogo.moedas < Jogo.PRECOS[chave]
			b.accessibility_name = "Comprar %s por %d moedas" % [itens[chave][0], Jogo.PRECOS[chave]]
			if b.disabled:
				b.accessibility_description = "Moedas insuficientes"
			b.set_meta("som", "confirm-unlock")
			b.pressed.connect(func():
				Jogo.comprar(chave)
				_abrir_loja())
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(b)
		col.add_child(p)
	var fechar := Tema.botao_laranja("Voltar")
	fechar.name = "fechar_loja"
	fechar.set_meta("som", "modal-close-fall")
	fechar.pressed.connect(_fechar)
	corpo.add_child(fechar)
	_abrir(painel)


## Ajustes: só o que é do jogo (o resto segue o sistema). Fase 3 amplia.
func _abrir_ajustes() -> void:
	if fase == "atendendo":
		return
	var painel := Panel.new()
	painel.name = "ajustes_painel"
	painel.theme = Tema.tema()
	painel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	painel.add_child(m)
	Tema.margem_segura(m, Tema.seguras(self), Vector4(10, 10, 10, 10))
	var folha := PanelContainer.new()
	folha.add_theme_stylebox_override("panel", Tema.peca("painel_resultado", 0.3, [22.0, 22.0, 22.0, 22.0]))
	m.add_child(folha)
	# conteúdo rola se não couber (texto enorme em tela pequena); Voltar fica sempre à vista
	var corpo := VBoxContainer.new()
	corpo.add_theme_constant_override("separation", 10)
	folha.add_child(corpo)
	var rol := ScrollContainer.new()
	rol.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rol.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	corpo.add_child(rol)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 12)
	rol.add_child(col)
	var t := Tema.titulo_pixel("Ajustes", Tema.T_TITULO, Tema.TINTA, Tema.TETO_FIXO)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(t)

	# chaves: botões que funcionam como liga/desliga (verde = ligado, laranja = desligado,
	# e a palavra diz o estado)
	col.add_child(_linha_chave("Efeitos sonoros", "alternar_som", Jogo.som_ligado, "Ligados", "Desligados", func():
		Som.alternar_mudo()))
	col.add_child(_linha_chave("Vibração", "alternar_vibracao", Jogo.vibracao_ligada, "Ligada", "Desligada", func():
		Jogo.vibracao_ligada = not Jogo.vibracao_ligada
		Jogo.salvar()
		Som.vibrar("select-item")))
	var pelo_sistema := Jogo.movimento_reduzido_pelo_sistema()
	var mov := _linha_chave("Menos movimento", "alternar_movimento", Jogo.movimento_reduzido(), "Ligado", "Desligado", func():
		Jogo.movimento_reduzido_forcado = not Jogo.movimento_reduzido_forcado
		Jogo.salvar()
		if balao.visible:
			_tremer_balao())
	if pelo_sistema:
		# o iPhone já pede menos movimento: não dá para desligar aqui
		(mov.find_child("alternar_movimento", true, false) as Button).disabled = true
	col.add_child(mov)
	col.add_child(Tema.rotulo("Já ligado pelo sistema (Reduzir Movimento)." if pelo_sistema
		else "Troca quiques e flutuações por transições suaves.", Tema.T_NOTA, Tema.SUAVE))

	# tamanho do texto
	col.add_child(Tema.rotulo("Tamanho do texto", Tema.T_CORPO, Tema.TINTA, true))
	var tamanhos := HBoxContainer.new()
	tamanhos.add_theme_constant_override("separation", 8)
	var nomes := ["Pequeno", "Padrão", "Grande", "Enorme"]
	for i in Tema.FATORES_TEXTO.size():
		# o tamanho escolhido fica preenchido de verde; os outros, em papel
		var ativo: bool = i == Jogo.tamanho_texto
		var b := Tema.botao_primario("A") if ativo else Button.new()
		b.name = "texto_%d" % i
		b.text = "A"
		b.tooltip_text = nomes[i]
		b.accessibility_name = "Texto %s%s" % [nomes[i].to_lower(), " (escolhido)" if ativo else ""]
		b.custom_minimum_size = Vector2(Tema.ALVO + 12, Tema.ALVO + 8)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", roundi(16 * Tema.FATORES_TEXTO[i] * (1.5 if ativo else 1.2)))
		b.set_meta("som", "select-item")
		b.pressed.connect(func():
			Jogo.mudar_tamanho_texto(i)
			_montar_controles_hud()
			_abrir_ajustes())
		tamanhos.add_child(b)
	col.add_child(tamanhos)
	col.add_child(Tema.rotulo("%s. Exemplo: “Seu Antônio parece mal. Vá até ele.”" % nomes[Jogo.tamanho_texto], Tema.T_CORPO, Tema.SUAVE))

	var fechar := Tema.botao_laranja("Voltar")
	fechar.name = "fechar_ajustes"
	fechar.set_meta("som", "modal-close-fall")
	fechar.pressed.connect(_fechar)
	corpo.add_child(fechar)
	_abrir(painel)


func _linha_chave(rotulo: String, nome: String, ligado: bool, texto_on: String, texto_off: String, ao_tocar: Callable) -> HBoxContainer:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 8)
	var r := Tema.rotulo(rotulo, Tema.T_CORPO, Tema.TINTA, true)
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	linha.add_child(r)
	var b := Tema.botao_primario(texto_on) if ligado else Tema.botao_laranja(texto_off)
	b.name = nome
	b.custom_minimum_size.x = 132
	b.accessibility_name = "%s: %s" % [rotulo, texto_on if ligado else texto_off]
	b.set_meta("som", "select-item")
	b.pressed.connect(func():
		ao_tocar.call()
		_abrir_ajustes())
	linha.add_child(b)
	return linha
