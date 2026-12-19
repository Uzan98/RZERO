class_name Tema
extends RefCounted
## Cores, fontes e peças da interface. As molduras, botões, ícones e retratos
## vêm de arte/hd/ (recortados das imagens do Gemini em resolução original por
## ferramentas/arte/importar_hd.py) e são desenhados reduzidos com EstiloHD.

const FUNDO := Color("#f1e6cc")
const PAPEL := Color("#fbf3e2")
const TINTA := Color("#2b211c")
const SUAVE := Color("#6b5a4c")
const LINHA := Color("#d8c19c")
const MADEIRA := Color("#a8744a")
const MADEIRA_ESCURA := Color("#5a3522")
const VERDE := Color("#36786f")
const VERDE_ESCURO := Color("#1f3b3a")
const VERDE_CLARO := Color("#dcefe9")
const AMBAR := Color("#bf8f34")
const AMBAR_CLARO := Color("#fbefd6")
const VERMELHO := Color("#b0413a")
const VERMELHO_CLARO := Color("#f8e2de")
const OURO := Color("#f5bf3b")

## Cor de cada aba do atendimento (combina com as peças aba_* e linha_*).
const CORES_ABA := {"anamnese": "azul", "exame_fisico": "verde", "exames": "laranja", "medidas": "vermelha"}
const TINTAS_ABA := {"azul": Color("#2f5d8a"), "verde": Color("#2e6e66"), "laranja": Color("#a8551d"), "vermelha": Color("#9c3a34")}

## Bordas (px da textura) de cada peça que estica: esquerda, cima, direita, baixo.
const BORDAS := {
	"botao_verde": [30, 26, 30, 32], "botao_verde_apertado": [30, 24, 30, 28],
	"botao_dourado": [30, 26, 30, 32], "botao_dourado_apertado": [30, 24, 30, 28],
	"botao_cinza": [30, 26, 30, 32],
	"botao_laranja": [32, 28, 32, 34], "botao_laranja_apertado": [32, 26, 32, 30],
	"botao_quadrado": [44, 44, 44, 48], "botao_quadrado_apertado": [44, 44, 44, 48],
	"linha_azul": [38, 34, 38, 38], "linha_verde": [38, 34, 38, 38],
	"linha_laranja": [38, 34, 38, 38], "linha_vermelha": [38, 34, 38, 38],
	"aba_azul": [34, 22, 34, 14], "aba_verde": [34, 22, 34, 14],
	"aba_laranja": [34, 22, 34, 14], "aba_vermelha": [34, 22, 34, 14],
	"aba_azul_off": [34, 20, 34, 14], "aba_verde_off": [34, 20, 34, 14],
	"aba_laranja_off": [34, 20, 34, 14], "aba_vermelha_off": [34, 20, 34, 14],
	"balao": [52, 28, 28, 28],
	"fita": [44, 34, 44, 34],
	"pilula": [48, 38, 48, 42],
	"caixa_dialogo": [44, 44, 44, 44],
	"caixa_dupla": [40, 90, 40, 40],
	"painel_resultado": [70, 70, 70, 70],
	"faixa_verde": [30, 30, 30, 30], "faixa_vermelha": [30, 30, 30, 30], "faixa_amarela": [30, 30, 30, 30],
	"papel_ecg": [20, 20, 20, 20],
}

static var fonte_texto: FontFile = load("res://arte/fontes/AtkinsonHyperlegible-Regular.ttf")
static var fonte_negrito: FontFile = load("res://arte/fontes/AtkinsonHyperlegible-Bold.ttf")
static var fonte_pixel: FontFile = load("res://arte/fontes/Jersey15-Regular.ttf")

static var _tema: Theme


## Peça de interface que estica em 9 partes.
static func peca(nome: String, escala := 0.3, conteudo := [12.0, 8.0, 12.0, 8.0], tom := Color.WHITE) -> EstiloHD:
	return EstiloHD.criar(nome, BORDAS.get(nome, [30, 30, 30, 30]), escala, conteudo, tom)


static func textura(caminho: String) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load(caminho)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


static func icone(nome: String, lado := 24.0) -> TextureRect:
	var t := textura("res://arte/hd/icones/%s.png" % nome)
	t.custom_minimum_size = Vector2(lado, lado)
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return t


static func imagem_ui(nome: String, largura: float) -> TextureRect:
	var t := textura("res://arte/hd/ui/%s.png" % nome)
	var tam: Vector2 = t.texture.get_size()
	t.custom_minimum_size = Vector2(largura, largura * tam.y / tam.x)
	return t


## Retrato do paciente. `humor`: neutro, dor, preocupado, aliviado.
static func retrato(pessoa: String, humor := "neutro", lado := 56.0) -> TextureRect:
	var t := textura("res://arte/hd/retratos/%s_%s.png" % [pessoa, humor])
	t.name = "retrato"
	t.custom_minimum_size = Vector2(lado, lado)
	return t


## Retrato numa foto polaroid (cabeçalho do atendimento).
static func polaroid(pessoa: String, humor := "neutro", largura := 70.0) -> Control:
	var foto := imagem_ui("polaroid", largura)
	foto.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var fundo := ColorRect.new()
	fundo.color = Color("#a9d6cc")
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# a janela da foto ocupa ~ (12%..88%, 8%..78%) da polaroid
	fundo.anchor_left = 0.13
	fundo.anchor_right = 0.87
	fundo.anchor_top = 0.09
	fundo.anchor_bottom = 0.76
	foto.add_child(fundo)
	var r := retrato(pessoa, humor)
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo.add_child(r)
	return foto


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


static func cartao(cor := Color("#fffaf0"), borda := LINHA) -> StyleBoxFlat:
	return caixa(cor, 6, borda, 1, 10)


## Fundo das telas cheias: tampo de mesa de madeira.
static func fundo_madeira() -> StyleBoxFlat:
	var s := caixa(Color("#a06a43"), 0)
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
	t.set_font_size("normal_font_size", "RichTextLabel", 14)
	t.set_font_size("bold_font_size", "RichTextLabel", 14)

	var base := peca("linha_verde", 0.26, [14.0, 9.0, 14.0, 10.0])
	t.set_stylebox("normal", "Button", base)
	t.set_stylebox("hover", "Button", base.copia_com_tom(Color(1.04, 1.04, 1.0)))
	t.set_stylebox("pressed", "Button", base.copia_com_tom(Color(0.85, 0.85, 0.82)))
	t.set_stylebox("disabled", "Button", base.copia_com_tom(Color(1, 1, 1, 0.55)))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for estado in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(estado, "Button", TINTA)
	t.set_color("font_disabled_color", "Button", SUAVE)
	t.set_font("font", "Button", fonte_negrito)
	t.set_font_size("font_size", "Button", 14)

	t.set_stylebox("panel", "PanelContainer", peca("pilula", 0.3, [16.0, 12.0, 16.0, 12.0]))
	t.set_stylebox("panel", "Panel", fundo_madeira())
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
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func titulo_pixel(texto: String, tamanho := 22, cor := TINTA) -> Label:
	# A Jersey 15 é estreita: compensamos o tamanho para equivaler ao texto comum.
	var l := rotulo(texto, roundi(tamanho * 1.35), cor)
	l.add_theme_font_override("font", fonte_pixel)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	return l


## Texto claro com contorno escuro (sobre madeira, fitas e botões coloridos).
static func contornado(l: Label, contorno := MADEIRA_ESCURA, espessura := 6) -> Label:
	l.add_theme_color_override("font_outline_color", contorno)
	l.add_theme_constant_override("outline_size", espessura)
	return l


static func _botao_colorido(texto: String, cor: String, contorno: Color) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size.y = 46
	var normal := peca("botao_" + cor, 0.3, [18.0, 8.0, 18.0, 11.0])
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", normal.copia_com_tom(Color(1.05, 1.05, 1.05)))
	b.add_theme_stylebox_override("pressed", peca("botao_%s_apertado" % cor, 0.3, [18.0, 10.0, 18.0, 9.0]))
	b.add_theme_stylebox_override("disabled", peca("botao_cinza", 0.3, [18.0, 8.0, 18.0, 11.0]))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for estado in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color", "font_disabled_color"]:
		b.add_theme_color_override(estado, Color.WHITE)
	b.add_theme_color_override("font_outline_color", contorno)
	b.add_theme_constant_override("outline_size", 7)
	b.add_theme_font_override("font", fonte_pixel)
	b.add_theme_font_size_override("font_size", 24)
	return b


static func botao_primario(texto: String) -> Button:
	return _botao_colorido(texto.to_upper(), "verde", Color("#1d4a22"))


static func botao_dourado(texto: String) -> Button:
	return _botao_colorido(texto.to_upper(), "dourado", Color("#6b4708"))


static func botao_laranja(texto: String) -> Button:
	return _botao_colorido(texto.to_upper(), "laranja", Color("#5c2410"))
