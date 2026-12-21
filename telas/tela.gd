class_name Tela
extends Control
## Base das telas. Cada tela monta a si mesma em `montar`, usa o palco que
## recebeu e avisa que acabou por `terminou`, com o que a próxima etapa precisa.

signal terminou(dados: Variant)

var palco: Palco


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = Tema.tema()
	montar()


## Cada tela sobrescreve.
func montar() -> void:
	pass


func remontar() -> void:
	for filho in get_children():
		remove_child(filho)
		filho.queue_free()
	theme = Tema.tema()
	montar()


## Coluna que respeita a área segura; `folga` é a margem extra nos lados.
func area_segura(folga := 14.0) -> VBoxContainer:
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := Tema.seguras(self)
	m.add_theme_constant_override("margin_left", int(s.x + folga))
	m.add_theme_constant_override("margin_top", int(s.y + 8))
	m.add_theme_constant_override("margin_right", int(s.z + folga))
	m.add_theme_constant_override("margin_bottom", int(s.w + 12))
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
