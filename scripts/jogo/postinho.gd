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
	var tela := get_viewport_rect().size
	var z := tela.x / LARGURA_SALA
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


func _tremer_balao() -> void:
	var y0 := balao.position.y
	var tw := create_tween().set_loops()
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
	var l := Tema.contornado(Tema.titulo_pixel("", tamanho, cor), Tema.MADEIRA_ESCURA, 7)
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
	var raiz := Control.new()
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.theme = Tema.tema()
	hud.add_child(raiz)

	# barra de cima: dia + unidade, moedas, reputação, XP
	var barra := Tema.imagem_ui("barra_topo", 344)
	barra.position = Vector2(8, 8)
	barra.size = barra.custom_minimum_size
	raiz.add_child(barra)
	_rotulo_dia = _rotulo_hud(13)
	_rotulo_dia.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_em(barra, _rotulo_dia, 0.016, 0.08, 0.25, 0.42)
	_rotulo_unidade = Tema.titulo_pixel("Postinho", 12, Tema.MADEIRA_ESCURA)
	_rotulo_unidade.autowrap_mode = TextServer.AUTOWRAP_OFF
	_rotulo_unidade.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rotulo_unidade.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_em(barra, _rotulo_unidade, 0.016, 0.44, 0.25, 0.85)
	_rotulo_moedas = _encaixe(barra, 0.28, 0.486, "moeda")
	_rotulo_rep = _encaixe(barra, 0.516, 0.738, "coracao")
	_rotulo_xp = _encaixe(barra, 0.765, 0.976, "estrela")

	# botão da loja (quadrado de madeira) logo abaixo, à direita
	var loja := Button.new()
	loja.name = "loja"
	loja.tooltip_text = "Loja"
	loja.custom_minimum_size = Vector2(48, 47)
	loja.size = loja.custom_minimum_size
	loja.position = Vector2(360 - 8 - 48, 8 + barra.size.y + 2)
	loja.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	loja.offset_left = -56
	loja.offset_right = -8
	loja.offset_top = 8 + barra.size.y + 2
	loja.offset_bottom = loja.offset_top + 47
	var q := Tema.peca("botao_quadrado", 0.29, [6.0, 6.0, 6.0, 8.0])
	loja.add_theme_stylebox_override("normal", q)
	loja.add_theme_stylebox_override("hover", q.copia_com_tom(Color(1.05, 1.05, 1.05)))
	loja.add_theme_stylebox_override("pressed", Tema.peca("botao_quadrado_apertado", 0.29, [6.0, 6.0, 6.0, 8.0]))
	var ic := Tema.icone("loja", 30)
	ic.set_anchors_preset(Control.PRESET_CENTER)
	ic.offset_left = -15
	ic.offset_right = 15
	ic.offset_top = -17
	ic.offset_bottom = 13
	loja.add_child(ic)
	loja.pressed.connect(_abrir_loja)
	raiz.add_child(loja)

	# botão de som, logo abaixo da loja
	var som := Button.new()
	som.name = "som"
	som.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	som.offset_left = -56
	som.offset_right = -8
	som.offset_top = loja.offset_bottom + 4
	som.offset_bottom = som.offset_top + 36
	som.add_theme_stylebox_override("normal", q)
	som.add_theme_stylebox_override("hover", q.copia_com_tom(Color(1.05, 1.05, 1.05)))
	som.add_theme_stylebox_override("pressed", Tema.peca("botao_quadrado_apertado", 0.29, [6.0, 6.0, 6.0, 8.0]))
	som.add_theme_font_override("font", Tema.fonte_pixel)
	som.add_theme_font_size_override("font_size", 14)
	for cor in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		som.add_theme_color_override(cor, Color("#fff4cf"))
	som.add_theme_color_override("font_outline_color", Tema.MADEIRA_ESCURA)
	som.add_theme_constant_override("outline_size", 4)
	som.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	som.text = "SOM" if Jogo.som_ligado else "MUDO"
	som.pressed.connect(func():
		Som.alternar_mudo()
		som.text = "SOM" if Jogo.som_ligado else "MUDO")
	raiz.add_child(som)

	# caixa de fala embaixo: retrato, plaquinha com o nome e a dica
	_caixa_dica = Tema.imagem_ui("caixa_dialogo", 344)
	_caixa_dica.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	var alt: float = _caixa_dica.custom_minimum_size.y
	_caixa_dica.offset_left = 8
	_caixa_dica.offset_right = 352
	_caixa_dica.offset_bottom = -28
	_caixa_dica.offset_top = -28 - alt
	raiz.add_child(_caixa_dica)
	var janela := ColorRect.new()
	janela.color = Color("#a9d6cc")
	janela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_em(_caixa_dica, janela, 0.052, 0.15, 0.266, 0.87)
	_retrato_dica = Tema.retrato("seu_antonio", "dor")
	_retrato_dica.set_anchors_preset(Control.PRESET_FULL_RECT)
	janela.add_child(_retrato_dica)
	_nome_dica = Tema.contornado(Tema.titulo_pixel("", 13, Color.WHITE), Tema.MADEIRA_ESCURA, 6)
	_nome_dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_nome_dica.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_nome_dica.autowrap_mode = TextServer.AUTOWRAP_OFF
	_em(_caixa_dica, _nome_dica, 0.3, 0.145, 0.687, 0.335)
	_dica = Tema.rotulo("", 13)
	_dica.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_em(_caixa_dica, _dica, 0.3, 0.37, 0.965, 0.9)

	# botão principal encaixado no canto da caixa
	_botao = Tema.botao_primario("Atender")
	_botao.name = "botao_principal"
	_botao.visible = false
	_botao.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_botao.offset_right = -14
	_botao.offset_left = -14 - 150
	_botao.offset_bottom = -6
	_botao.offset_top = -6 - 46
	_botao.pressed.connect(_ao_botao)
	raiz.add_child(_botao)


## Atualiza a caixa de fala. `humor` vazio = sem paciente (mostra o ícone do postinho).
func _falar(humor: String, texto: String) -> void:
	_dica.text = texto
	if humor == "":
		_nome_dica.text = "Postinho"
		_retrato_dica.texture = load("res://arte/hd/icones/hospital.png")
	else:
		_nome_dica.text = caso.paciente.nome
		_retrato_dica.texture = load("res://arte/hd/retratos/%s_%s.png" % [caso.paciente.retrato, humor])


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
	for lado in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + lado, 10)
	painel.add_child(m)
	var folha := PanelContainer.new()
	folha.add_theme_stylebox_override("panel", Tema.peca("painel_resultado", 0.3, [22.0, 22.0, 22.0, 22.0]))
	m.add_child(folha)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	folha.add_child(col)
	var t := Tema.titulo_pixel("Equipar o postinho", 22)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(t)
	var saldo := HBoxContainer.new()
	saldo.alignment = BoxContainer.ALIGNMENT_CENTER
	saldo.add_child(Tema.icone("moeda", 22))
	saldo.add_child(Tema.titulo_pixel("%d moedas" % Jogo.moedas, 16, Tema.MADEIRA_ESCURA))
	col.add_child(saldo)
	col.add_child(Tema.rotulo("Cada equipamento libera exames nos atendimentos.", 13, Tema.SUAVE))
	var itens := {
		"oximetro": ["Oxímetro", "Mede a saturação de O₂.", "oximetro"],
		"glicosimetro": ["Glicosímetro", "Libera a glicemia capilar.", "glicosimetro"],
		"eletrocardiografo": ["Eletrocardiógrafo", "Libera o ECG de 12 derivações.", "monitor"],
	}
	for chave in itens:
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", Tema.peca("linha_verde", 0.26, [14.0, 10.0, 12.0, 12.0]))
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		p.add_child(h)
		h.add_child(Tema.icone(itens[chave][2], 34))
		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_theme_constant_override("separation", 0)
		v.add_child(Tema.rotulo(itens[chave][0], 15, Tema.TINTA, true))
		v.add_child(Tema.rotulo(itens[chave][1], 13, Tema.SUAVE))
		h.add_child(v)
		var b := Tema.botao_dourado("%d" % Jogo.PRECOS[chave])
		b.name = "comprar_" + chave
		b.custom_minimum_size = Vector2(78, 40)
		b.add_theme_font_size_override("font_size", 20)
		if Jogo.tem(chave):
			# já comprado: um "certo" verde no lugar do preço
			b.text = ""
			b.tooltip_text = "Comprado"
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
			b.set_meta("som", "confirm-unlock")
			b.pressed.connect(func():
				Jogo.comprar(chave)
				_abrir_loja())
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(b)
		col.add_child(p)
	var espaco := Control.new()
	espaco.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(espaco)
	var fechar := Tema.botao_laranja("Voltar")
	fechar.name = "fechar_loja"
	fechar.set_meta("som", "modal-close-fall")
	fechar.pressed.connect(_fechar)
	col.add_child(fechar)
	_abrir(painel)
