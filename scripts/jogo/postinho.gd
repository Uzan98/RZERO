extends Node2D
## Cena do postinho: mapa, móveis, luz, jogador, paciente e o fluxo do plantão.

const T := 16
const LARGURA := 11
const ALTURA := 15
const CASO := "res://content/casos/postinho-dor-toracica.json"

# coordenadas dos blocos no atlas (ver ferramentas/arte/gerar.py)
const PISO := Vector2i(0, 0)
const PISO_B := Vector2i(1, 0)
const PISO_SOMBRA := Vector2i(2, 0)
const PAREDE_ALTA := Vector2i(3, 0)
const PAREDE_BAIXA := Vector2i(4, 0)
const JANELA_ALTA := Vector2i(5, 0)
const JANELA_BAIXA := Vector2i(6, 0)
const MURO := Vector2i(7, 0)
const CAPACHO := Vector2i(8, 0)

const PORTA := Vector2(88, 236)
const LUGAR_PACIENTE := Vector2(44, 100)
const INICIO_JOGADOR := Vector2(88, 150)
const DISTANCIA_ATENDER := 30.0

## Área andável (dentro das paredes) e obstáculos no chão.
const AREA := Rect2(20, 36, 136, 186)
const OBSTACULOS := [
	Rect2(19, 34, 18, 12),  # armário
	Rect2(121, 40, 34, 16),  # maca
	Rect2(55, 80, 34, 18),  # mesa
	Rect2(91, 94, 10, 6),  # lixeira
	Rect2(20, 192, 32, 14),  # banco
	Rect2(20, 160, 32, 14),  # outro banco
	Rect2(122, 206, 12, 8),  # filtro de barro
	Rect2(142, 98, 16, 10),  # geladeira de vacinas
	Rect2(144, 142, 12, 8),  # bebedouro
	Rect2(142, 204, 16, 8),  # planta de baixo
	Rect2(16, 116, 16, 8),  # planta de cima
]

var mapa: TileMapLayer
var objetos: Node2D
var jogador: Personagem
var paciente: Personagem
var balao: Sprite2D
var camera: Camera2D
var ecg_carrinho: Sprite2D

var hud: CanvasLayer
var _rotulo_dia: Label
var _rotulo_moedas: Label
var _rotulo_rep: Label
var _dica: Label
var _retrato_dica: PanelContainer
var _desfecho_bom := true
var _botao: Button
var _tela: Control

var caso: Dictionary
## "chegando", "esperando", "atendendo", "saindo", "fim"
var fase := "chegando"


func _ready() -> void:
	caso = Casos.carregar(CASO)
	_montar_mapa()
	_montar_objetos()
	_montar_luz()
	_montar_personagens()
	_montar_camera()
	_montar_hud()
	Jogo.mudou.connect(_atualizar_hud)
	_atualizar_hud()
	_novo_paciente()


# ------------------------------------------------------------------ mundo

func _montar_mapa() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(T, T)
	var fonte := TileSetAtlasSource.new()
	fonte.texture = load("res://arte/gerado/tileset_postinho.png")
	fonte.texture_region_size = Vector2i(T, T)
	for i in 9:
		fonte.create_tile(Vector2i(i, 0))
	ts.add_source(fonte, 0)
	mapa = TileMapLayer.new()
	mapa.tile_set = ts
	add_child(mapa)

	for y in ALTURA:
		for x in LARGURA:
			var bloco := PISO_B if (x * 7 + y * 3) % 11 == 0 else PISO
			if x == 0 or x == LARGURA - 1 or y == ALTURA - 1:
				bloco = MURO
			elif y == 0:
				bloco = JANELA_ALTA if x in [2, 8] else PAREDE_ALTA
			elif y == 1:
				bloco = JANELA_BAIXA if x in [2, 8] else PAREDE_BAIXA
			elif y == 2:
				bloco = PISO_SOMBRA
			mapa.set_cell(Vector2i(x, y), 0, bloco)
	# porta no meio da parede de baixo
	mapa.set_cell(Vector2i(5, ALTURA - 1), 0, PISO)
	mapa.set_cell(Vector2i(5, ALTURA - 2), 0, CAPACHO)


func _sprite(nome: String, base: Vector2, pai: Node = null) -> Sprite2D:
	## Sprite com a origem na base (para ordenar pela profundidade).
	var s := Sprite2D.new()
	s.texture = load("res://arte/gerado/obj_%s.png" % nome)
	s.centered = false
	s.offset = Vector2(-s.texture.get_width() / 2.0, -s.texture.get_height())
	s.position = base
	s.name = nome
	(pai if pai else objetos).add_child(s)
	return s


func _montar_objetos() -> void:
	# coisas presas na parede ficam fora da ordenação
	var parede := Node2D.new()
	add_child(parede)
	_sprite("pia", Vector2(54, 30), parede)
	_sprite("relogio", Vector2(88, 16), parede)
	_sprite("quadro_avisos", Vector2(110, 29), parede)

	objetos = Node2D.new()
	objetos.y_sort_enabled = true
	add_child(objetos)
	_sprite("armario", Vector2(28, 44))
	_sprite("maca", Vector2(138, 56))
	ecg_carrinho = _sprite("eletrocardiografo", Vector2(110, 56))
	_sprite("cadeira", Vector2(72, 80))
	_sprite("mesa", Vector2(72, 98))
	_sprite("lixeira", Vector2(96, 100))
	_sprite("cadeira_azul", Vector2(44, 100)).name = "cadeira_paciente"
	_sprite("banco", Vector2(36, 206))
	_sprite("banco", Vector2(36, 174))
	_sprite("filtro", Vector2(128, 214))
	_sprite("geladeira", Vector2(150, 108))
	_sprite("bebedouro", Vector2(150, 150))
	_sprite("planta", Vector2(150, 212))
	_sprite("planta", Vector2(24, 124))


func _montar_luz() -> void:
	# tom de fim de tarde
	var tom := CanvasModulate.new()
	tom.color = Color(1.0, 0.96, 0.9)
	add_child(tom)

	# sol entrando pelas janelas
	var aditivo := CanvasItemMaterial.new()
	aditivo.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	for x in [34, 130]:
		var sol := Sprite2D.new()
		sol.texture = load("res://arte/gerado/obj_brilho_sol.png")
		sol.centered = false
		sol.position = Vector2(x, 33)
		sol.material = aditivo
		sol.z_index = 1
		add_child(sol)

		var poeira := CPUParticles2D.new()
		poeira.position = Vector2(x + 12, 46)
		poeira.amount = 6
		poeira.lifetime = 4.0
		poeira.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		poeira.emission_rect_extents = Vector2(8, 10)
		poeira.gravity = Vector2(0, 0)
		poeira.direction = Vector2(0.4, 1)
		poeira.initial_velocity_min = 1.0
		poeira.initial_velocity_max = 3.0
		poeira.color = Color(1, 0.95, 0.75, 0.55)
		poeira.z_index = 2
		add_child(poeira)

	# vinheta suave nas bordas da tela
	var camada := CanvasLayer.new()
	camada.layer = 1
	add_child(camada)
	var vinheta := TextureRect.new()
	var grad := Gradient.new()
	grad.set_color(0, Color(0, 0, 0, 0))
	grad.set_color(1, Color(0.05, 0.04, 0.06, 0.45))
	grad.add_point(0.55, Color(0, 0, 0, 0))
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
	jogador = Personagem.criar("res://arte/gerado/personagem_jogador.png")
	jogador.name = "jogador"
	jogador.position = INICIO_JOGADOR
	jogador.livre = livre
	objetos.add_child(jogador)
	jogador.olhar("cima")

	paciente = Personagem.criar("res://arte/gerado/personagem_seu_antonio.png")
	paciente.name = "paciente"
	paciente.velocidade = 30.0
	paciente.visible = false
	objetos.add_child(paciente)

	balao = Sprite2D.new()
	balao.texture = load("res://arte/gerado/obj_balao_alerta.png")
	balao.position = Vector2(4, -43)
	balao.visible = false
	paciente.add_child(balao)


func _montar_camera() -> void:
	camera = Camera2D.new()
	camera.zoom = Vector2(2, 2)
	camera.position = Vector2(LARGURA * T / 2.0, ALTURA * T / 2.0 + 2)
	add_child(camera)


func livre(p: Vector2) -> bool:
	if not AREA.has_point(p):
		return false
	for r in OBSTACULOS:
		if r.has_point(p):
			return false
	return true


# ------------------------------------------------------------------ fluxo

func _novo_paciente() -> void:
	fase = "chegando"
	ecg_carrinho.visible = Jogo.tem("eletrocardiografo")
	paciente.visible = true
	paciente.position = PORTA
	paciente.livre = func(_p): return true
	balao.visible = false
	_dica.text = "Alguém está chegando..."
	_mostrar_retrato("")
	_botao.visible = false
	var caminho: Array[Vector2] = [Vector2(88, 170), Vector2(60, 120), LUGAR_PACIENTE]
	paciente.seguir(caminho)
	await paciente.chegou
	paciente.olhar("lado")
	balao.visible = true
	fase = "esperando"
	_dica.text = "Seu Antônio parece mal. Vá até ele."
	_mostrar_retrato("dor")
	_tremer_balao()


func _tremer_balao() -> void:
	var tw := create_tween().set_loops()
	tw.tween_property(balao, "position:y", -45.0, 0.4).set_trans(Tween.TRANS_SINE)
	tw.tween_property(balao, "position:y", -42.0, 0.4).set_trans(Tween.TRANS_SINE)


func _process(delta: float) -> void:
	if _tela:
		return
	var v := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if v != Vector2.ZERO:
		jogador.mover(v, delta)
	if fase == "esperando":
		var perto := jogador.position.distance_to(paciente.position) < DISTANCIA_ATENDER
		_botao.visible = perto
		_botao.text = "Atender Seu Antônio"
		_dica.text = "Toque em Atender." if perto else "Seu Antônio parece mal. Vá até ele."


func _unhandled_input(evento: InputEvent) -> void:
	if _tela:
		return
	var toque: bool = evento is InputEventScreenTouch and evento.pressed
	var clique: bool = evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT
	if toque or clique:
		var alvo: Vector2 = get_canvas_transform().affine_inverse() * evento.position
		if fase == "esperando" and alvo.distance_to(paciente.position + Vector2(0, -12)) < 14:
			alvo = paciente.position + Vector2(18, 0)
		jogador.andar_para(_mais_proximo_livre(alvo))


func _mais_proximo_livre(p: Vector2) -> Vector2:
	if livre(p):
		return p
	for raio in range(4, 40, 4):
		for k in 12:
			var q := p + Vector2.RIGHT.rotated(k * TAU / 12.0) * raio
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
	_dica.text = "Plantão quase no fim."
	_mostrar_retrato("aliviado" if _desfecho_bom else "preocupado")
	var caminho: Array[Vector2] = [Vector2(60, 120), Vector2(88, 170), PORTA]
	paciente.seguir(caminho)
	await paciente.chegou
	paciente.visible = false
	fase = "fim"
	_dica.text = "Fim do plantão do dia %d." % Jogo.dia
	_mostrar_retrato("")
	_botao.text = "Começar o dia %d" % (Jogo.dia + 1)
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


func _montar_hud() -> void:
	hud = CanvasLayer.new()
	hud.layer = 10
	add_child(hud)
	var raiz := Control.new()
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.theme = Tema.tema()
	hud.add_child(raiz)

	# barra de cima (placa de madeira)
	var topo := PanelContainer.new()
	topo.set_anchors_preset(Control.PRESET_TOP_WIDE)
	topo.offset_left = 8
	topo.offset_right = -8
	topo.offset_top = 8
	topo.add_theme_stylebox_override("panel", Tema.pixel("madeira", 10, 10))
	raiz.add_child(topo)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 4)
	topo.add_child(linha)
	_rotulo_dia = _rotulo_hud(Color.WHITE)
	_rotulo_dia.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	linha.add_child(_rotulo_dia)
	linha.add_child(Tema.icone("moeda"))
	_rotulo_moedas = _rotulo_hud(Color("#ffe08a"))
	linha.add_child(_rotulo_moedas)
	linha.add_child(Tema.icone("coracao"))
	_rotulo_rep = _rotulo_hud(Color("#ffd2c8"))
	linha.add_child(_rotulo_rep)
	var loja := Button.new()
	loja.name = "loja"
	loja.icon = load("res://arte/interface/icone_loja.png")
	loja.tooltip_text = "Loja"
	loja.custom_minimum_size = Vector2(44, 36)
	loja.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	loja.pressed.connect(_abrir_loja)
	linha.add_child(loja)

	# barra de baixo: caixa de fala (com retrato) e botão principal
	var baixo := VBoxContainer.new()
	baixo.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	baixo.offset_left = 10
	baixo.offset_right = -10
	baixo.offset_bottom = -10
	baixo.grow_vertical = Control.GROW_DIRECTION_BEGIN
	baixo.add_theme_constant_override("separation", 6)
	raiz.add_child(baixo)
	var caixa_dica := PanelContainer.new()
	caixa_dica.add_theme_stylebox_override("panel", Tema.pixel("papel", 10, 10))
	var linha_dica := HBoxContainer.new()
	linha_dica.add_theme_constant_override("separation", 10)
	caixa_dica.add_child(linha_dica)
	_retrato_dica = Tema.retrato_emoldurado("seu_antonio", "dor")
	linha_dica.add_child(_retrato_dica)
	_dica = Tema.rotulo("", 14)
	_dica.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dica.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	linha_dica.add_child(_dica)
	baixo.add_child(caixa_dica)
	_botao = Tema.botao_primario("Atender")
	_botao.name = "botao_principal"
	_botao.visible = false
	_botao.pressed.connect(_ao_botao)
	baixo.add_child(_botao)


func _rotulo_hud(cor: Color) -> Label:
	var l := Tema.titulo_pixel("", 14, cor)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_outline_color", Tema.MADEIRA_ESCURA)
	l.add_theme_constant_override("outline_size", 6)
	return l


## Mostra o paciente na caixa de fala com a expressão do momento (ou esconde).
func _mostrar_retrato(humor: String) -> void:
	_retrato_dica.visible = humor != ""
	if humor != "":
		var r: TextureRect = _retrato_dica.get_node("retrato")
		r.texture = load("res://arte/interface/retrato_seu_antonio_%s.png" % humor)


func _atualizar_hud() -> void:
	_rotulo_dia.text = "Dia %d · Postinho" % Jogo.dia
	_rotulo_moedas.text = str(Jogo.moedas)
	_rotulo_rep.text = str(Jogo.reputacao)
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
		m.add_theme_constant_override("margin_" + lado, 16)
	painel.add_child(m)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	m.add_child(col)
	col.add_child(Tema.titulo_pixel("Equipar o postinho", 22))
	col.add_child(Tema.rotulo("Cada equipamento libera exames nos atendimentos. Você tem %d moedas." % Jogo.moedas, 14, Tema.SUAVE))
	var itens := {
		"oximetro": ["Oxímetro", "Mede a saturação de O₂."],
		"glicosimetro": ["Glicosímetro", "Libera a glicemia capilar."],
		"eletrocardiografo": ["Eletrocardiógrafo", "Libera o ECG de 12 derivações."],
	}
	for chave in itens:
		var p := PanelContainer.new()
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		p.add_child(h)
		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_child(Tema.rotulo(itens[chave][0], 15, Tema.TINTA, true))
		v.add_child(Tema.rotulo(itens[chave][1], 13, Tema.SUAVE))
		h.add_child(v)
		var b := Button.new()
		b.name = "comprar_" + chave
		b.custom_minimum_size = Vector2(96, 44)
		if Jogo.tem(chave):
			b.text = "Instalado"
			b.disabled = true
		else:
			b.text = "%d moedas" % Jogo.PRECOS[chave]
			b.disabled = Jogo.moedas < Jogo.PRECOS[chave]
			b.pressed.connect(func():
				Jogo.comprar(chave)
				_abrir_loja())
		h.add_child(b)
		col.add_child(p)
	var espaco := Control.new()
	espaco.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(espaco)
	var fechar := Tema.botao_primario("Voltar")
	fechar.name = "fechar_loja"
	fechar.pressed.connect(_fechar)
	col.add_child(fechar)
	_abrir(painel)
