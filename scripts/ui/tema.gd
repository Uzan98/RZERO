class_name Tema
extends RefCounted
## Cores e tema visual da interface (texto nítido sobre a pixel art).
## As molduras, botões, ícones e retratos vêm de arte/interface/ (convertidos das
## referências do Gemini por ferramentas/arte/importar_interface.py, já em 2x).

const FUNDO := Color("#f1e6cc")
const PAPEL := Color("#fbf3e2")
const TINTA := Color("#231c22")
const SUAVE := Color("#6b5a4c")
const LINHA := Color("#d8c19c")
const MADEIRA := Color("#b98350")
const MADEIRA_ESCURA := Color("#6a442c")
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


## Moldura de pixel art esticada em 9 partes. `margem` é a borda que não estica (em px da interface).
static func pixel(nome: String, margem := 8, conteudo := 10, tom := Color.WHITE) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load("res://arte/interface/ui_%s.png" % nome)
	s.set_texture_margin_all(margem)
	s.content_margin_left = conteudo
	s.content_margin_right = conteudo
	s.content_margin_top = conteudo * 0.7
	s.content_margin_bottom = conteudo * 0.7
	s.modulate_color = tom
	return s


static func icone(nome: String) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load("res://arte/interface/icone_%s.png" % nome)
	t.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## Retrato 46x46 (cada pixel da arte = 1 px da interface). `humor`: neutro, dor, preocupado, aliviado.
static func retrato(pessoa: String, humor := "neutro", lado := 46) -> TextureRect:
	var t := TextureRect.new()
	t.name = "retrato"
	t.texture = load("res://arte/interface/retrato_%s_%s.png" % [pessoa, humor])
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(lado, lado)
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## Retrato numa moldurinha verde (cabeçalhos e caixa de fala).
static func retrato_emoldurado(pessoa: String, humor := "neutro") -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", caixa(Color("#9fd1c4"), 6, MADEIRA_ESCURA, 2, 2))
	p.add_child(retrato(pessoa, humor))
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return p


## Folha de papel (tela cheia sobre o fundo de madeira do Panel).
static func folha() -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", pixel("papel", 12, 14))
	return p


## Cartão claro dentro da folha.
static func cartao(cor := Color("#fffaf0"), borda := LINHA) -> StyleBoxFlat:
	return caixa(cor, 6, borda, 1, 10)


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

	t.set_stylebox("normal", "Button", pixel("botao_creme", 8, 12))
	t.set_stylebox("hover", "Button", pixel("botao_creme", 8, 12, Color(1.03, 1.02, 0.97)))
	t.set_stylebox("pressed", "Button", pixel("botao_creme", 8, 12, Color(0.86, 0.82, 0.74)))
	t.set_stylebox("disabled", "Button", pixel("botao_creme", 8, 12, Color(0.93, 0.9, 0.84, 0.7)))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for estado in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		t.set_color(estado, "Button", TINTA)
	t.set_color("font_disabled_color", "Button", SUAVE)
	t.set_font_size("font_size", "Button", 15)

	t.set_stylebox("panel", "PanelContainer", pixel("papel", 10, 12))
	t.set_stylebox("panel", "Panel", caixa(MADEIRA, 0))

	t.set_stylebox("tab_selected", "TabBar", _aba(VERDE, Color.TRANSPARENT))
	t.set_stylebox("tab_unselected", "TabBar", _aba(Color("#e2c9a0"), MADEIRA))
	t.set_stylebox("tab_hovered", "TabBar", _aba(Color("#ecd8b6"), MADEIRA))
	t.set_stylebox("tab_focus", "TabBar", caixa(Color.TRANSPARENT, 8, AMBAR, 2, 8))
	t.set_color("font_selected_color", "TabBar", Color.WHITE)
	t.set_color("font_unselected_color", "TabBar", SUAVE)
	t.set_color("font_hovered_color", "TabBar", TINTA)
	t.set_font("font", "TabBar", fonte_negrito)
	t.set_font_size("font_size", "TabBar", 13)
	t.set_constant("h_separation", "TabBar", 0)

	t.set_stylebox("panel", "ScrollContainer", StyleBoxEmpty.new())
	_tema = t
	return t


static func _aba(cor: Color, borda: Color) -> StyleBoxFlat:
	var s := caixa(cor, 0, borda, 2, 8)
	s.corner_radius_top_left = 6
	s.corner_radius_top_right = 6
	s.border_width_bottom = 0
	s.content_margin_top = 7
	s.content_margin_bottom = 7
	return s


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
	b.add_theme_stylebox_override("normal", pixel("botao", 8, 14))
	b.add_theme_stylebox_override("hover", pixel("botao", 8, 14, Color(1.05, 1.05, 1.05)))
	b.add_theme_stylebox_override("pressed", pixel("botao_apertado", 8, 14))
	b.add_theme_stylebox_override("disabled", pixel("botao_desativado", 8, 14))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for estado in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(estado, Color.WHITE)
	b.add_theme_color_override("font_outline_color", Color("#1f3b3a"))
	b.add_theme_constant_override("outline_size", 4)
	b.add_theme_font_override("font", fonte_negrito)
	b.add_theme_font_size_override("font_size", 16)
	return b
