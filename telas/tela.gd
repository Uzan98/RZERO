class_name Tela
extends Control
## Base das telas. Cada tela monta a si mesma em `montar`, usa o palco que
## recebeu e avisa que acabou por `terminou`, com o que a próxima etapa precisa.

signal terminou(dados: Variant)

## Dedo que anda mais que isto está rolando a tela, não tocando.
const TOLERANCIA_DO_TOQUE := 12.0

var palco: Palco

var _ao_seguir := Callable()
var _espera: Tween
var _toque := Vector2.INF


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = Tema.tema()
	montar()


## Cada tela sobrescreve.
func montar() -> void:
	pass


## Botão ou gesto de voltar do Android (Esc no computador). Falso se a tela não tem para onde voltar.
func voltar() -> bool:
	return false


## Um toque fora dos botões também segue em frente. `espera` (s) evita pular a tela sem querer.
func tocar_para_seguir(acao: Callable, espera := 0.6) -> void:
	_ao_seguir = acao
	if _espera:
		_espera.kill()
	_espera = create_tween()
	_espera.tween_interval(maxf(espera, 0.01))


func parar_de_seguir() -> void:
	_ao_seguir = Callable()


func _input(evento: InputEvent) -> void:
	var e := evento as InputEventMouseButton
	if e == null or e.button_index != MOUSE_BUTTON_LEFT:
		return
	if e.pressed:
		_toque = e.position
	elif _ao_seguir.is_valid() and _toque.distance_to(e.position) < TOLERANCIA_DO_TOQUE \
			and not _espera.is_running() and not _tem_botao_em(e.position):
		_ao_seguir.call()


func _tem_botao_em(ponto: Vector2) -> bool:
	return find_children("*", "BaseButton", true, false).any(
		func(b: BaseButton) -> bool: return b.is_visible_in_tree() and b.get_global_rect().has_point(ponto))


func remontar() -> void:
	for filho in get_children():
		remove_child(filho)
		filho.queue_free()
	theme = Tema.tema()
	montar()


## Coluna dentro da área segura.
func area_segura() -> VBoxContainer:
	var m := AreaSegura.new()
	add_child(m)
	var c := Tema.coluna(8)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(c)
	return c


## Cabeçalho com voltar e título, para telas de consulta.
func cabecalho(coluna: VBoxContainer, titulo: String) -> void:
	var fila := Tema.linha(12)
	fila.add_child(Botao.de_icone("voltar", "Voltar", func() -> void: terminou.emit(null)))
	fila.add_child(Tema.rotulo(titulo, Tema.T_TITULO, Tema.CREME, "titulo", 1.2))
	coluna.add_child(fila)


func rolagem(coluna: VBoxContainer) -> VBoxContainer:
	var r := ScrollContainer.new()
	r.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	coluna.add_child(r)
	var c := Tema.coluna(10)
	r.add_child(c)
	return c


## Texto que sobe e some no meio da tela.
func flutuar(texto: String, cor: Color, altura := 0.36) -> void:
	var l := Tema.rotulo(texto, 34, cor, "titulo", 1.2)
	l.add_theme_color_override("font_outline_color", Tema.NOITE)
	l.add_theme_constant_override("outline_size", 10)
	l.set_anchors_preset(Control.PRESET_TOP_WIDE)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position.y = size.y * altura
	add_child(l)
	var t := l.create_tween()
	if not Progresso.movimento_reduzido():
		t.tween_property(l, "position:y", l.position.y - 46, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.parallel().tween_property(l, "modulate:a", 0.0, 0.4).set_delay(0.6)
	t.tween_callback(l.queue_free)


func confete(cor: Color, quantos := 46) -> void:
	if Progresso.movimento_reduzido():
		return
	var p := CPUParticles2D.new()
	p.position = Vector2(size.x / 2, size.y * 0.38)
	p.amount = quantos
	p.one_shot = true
	p.explosiveness = 0.95
	p.lifetime = 1.5
	p.spread = 180
	p.gravity = Vector2(0, 420)
	p.initial_velocity_min = 140
	p.initial_velocity_max = 380
	p.angular_velocity_min = -400
	p.angular_velocity_max = 400
	p.scale_amount_min = 3
	p.scale_amount_max = 7
	p.color_initial_ramp = Gradient.new()
	p.color_initial_ramp.colors = PackedColorArray([cor, Tema.CREME])
	var apaga := Gradient.new()
	apaga.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	p.color_ramp = apaga
	add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)
