class_name Tema
extends RefCounted
## Cores e tema visual da interface (texto nítido sobre a pixel art).

const FUNDO := Color("#f6f2e9")
const PAPEL := Color("#fffdf7")
const TINTA := Color("#231c22")
const SUAVE := Color("#625d58")
const LINHA := Color("#d3cdc0")
const VERDE := Color("#36786f")
const VERDE_ESCURO := Color("#1f3b3a")
const VERDE_CLARO := Color("#dcefe9")
const AMBAR := Color("#bf8f34")
const AMBAR_CLARO := Color("#fbefd6")
const VERMELHO := Color("#9c3a34")
const VERMELHO_CLARO := Color("#f8e2de")

static var fonte_texto: FontFile = load("res://arte/fontes/AtkinsonHyperlegible-Regular.ttf")
static var fonte_negrito: FontFile = load("res://arte/fontes/AtkinsonHyperlegible-Bold.ttf")
static var fonte_pixel: FontFile = load("res://arte/fontes/Jersey15-Regular.ttf")

static var _tema: Theme


static func caixa(cor: Color, raio := 10, borda := Color.TRANSPARENT, espessura := 0, margem := 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = cor
	s.set_corner_radius_all(raio)
	s.border_color = borda
	s.set_border_width_all(espessura)
	s.content_margin_left = margem
	s.content_margin_right = margem
	s.content_margin_top = margem * 0.8
	s.content_margin_bottom = margem * 0.8
	return s


static func tema() -> Theme:
	if _tema:
		return _tema
	var t := Theme.new()
	t.default_font = fonte_texto
	t.default_font_size = 15

	t.set_color("font_color", "Label", TINTA)
	t.set_color("default_color", "RichTextLabel", TINTA)
	t.set_font("bold_font", "RichTextLabel", fonte_negrito)
	t.set_font_size("normal_font_size", "RichTextLabel", 15)
	t.set_font_size("bold_font_size", "RichTextLabel", 15)

	t.set_stylebox("normal", "Button", caixa(PAPEL, 10, LINHA, 1))
	t.set_stylebox("hover", "Button", caixa(PAPEL, 10, VERDE, 1))
	t.set_stylebox("pressed", "Button", caixa(VERDE_CLARO, 10, VERDE, 1))
	t.set_stylebox("disabled", "Button", caixa(Color("#efebe2"), 10, LINHA, 1))
	t.set_stylebox("focus", "Button", caixa(Color.TRANSPARENT, 10, AMBAR, 2))
	for estado in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		t.set_color(estado, "Button", TINTA)
	t.set_color("font_disabled_color", "Button", SUAVE)
	t.set_font_size("font_size", "Button", 15)

	t.set_stylebox("panel", "PanelContainer", caixa(PAPEL, 12, LINHA, 1, 12))
	t.set_stylebox("panel", "Panel", caixa(FUNDO, 0))

	t.set_stylebox("tab_selected", "TabBar", caixa(PAPEL, 8, Color.TRANSPARENT, 0, 8))
	t.set_stylebox("tab_unselected", "TabBar", caixa(Color("#e7e2d6"), 8, Color.TRANSPARENT, 0, 8))
	t.set_stylebox("tab_hovered", "TabBar", caixa(Color("#efeadf"), 8, Color.TRANSPARENT, 0, 8))
	t.set_stylebox("tab_focus", "TabBar", caixa(Color.TRANSPARENT, 8, AMBAR, 2, 8))
	t.set_color("font_selected_color", "TabBar", TINTA)
	t.set_color("font_unselected_color", "TabBar", SUAVE)
	t.set_color("font_hovered_color", "TabBar", TINTA)
	t.set_font("font", "TabBar", fonte_negrito)
	t.set_font_size("font_size", "TabBar", 13)
	t.set_constant("h_separation", "TabBar", 0)

	t.set_stylebox("panel", "ScrollContainer", StyleBoxEmpty.new())
	_tema = t
	return t


static func rotulo(texto: String, tamanho := 15, cor := TINTA, negrito := false) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	if negrito:
		l.add_theme_font_override("font", fonte_negrito)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


static func titulo_pixel(texto: String, tamanho := 22, cor := TINTA) -> Label:
	# A Jersey 15 é estreita: compensamos o tamanho para equivaler ao texto comum.
	var l := rotulo(texto, roundi(tamanho * 1.35), cor)
	l.add_theme_font_override("font", fonte_pixel)
	return l


static func botao_primario(texto: String) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size.y = 48
	b.add_theme_stylebox_override("normal", caixa(VERDE_ESCURO, 12))
	b.add_theme_stylebox_override("hover", caixa(VERDE, 12))
	b.add_theme_stylebox_override("pressed", caixa(VERDE, 12))
	for estado in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(estado, Color.WHITE)
	b.add_theme_font_override("font", fonte_negrito)
	b.add_theme_font_size_override("font_size", 16)
	return b
