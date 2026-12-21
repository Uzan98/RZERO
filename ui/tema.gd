class_name Tema
extends RefCounted
## Cores, letras e peças básicas da interface. Nada de tamanho ou cor solta nas telas.

const NOITE := Color("#08111f")
const PAINEL := Color("#0d1a2ce8")
const CARTAO := Color("#16273d")
const CARTAO_ALTO := Color("#1e3450")
const LINHA := Color("#35506e")
const CREME := Color("#f6eddf")
const SUAVE := Color("#a9bccd")
const AMBAR := Color("#f2a541")
const AMBAR_ESCURO := Color("#b06d16")
const VERDE := Color("#48c9a4")
const VERDE_FUNDO := Color("#1d6b62")
const CORAL := Color("#ff7d6b")
const CORAL_FUNDO := Color("#7c2d2a")
const ROXO := Color("#b79bff")
const TINTA := Color("#1a1208")

const RARIDADES := {"comum": SUAVE, "rara": VERDE, "lendaria": AMBAR}
const NOMES_RARIDADE := {"comum": "Comum", "rara": "Rara", "lendaria": "Lendária"}

## Tamanhos de texto (pt no ajuste normal) e o alvo mínimo de toque.
const T_MARCA := 58
const T_TITULO := 26
const T_SUBTITULO := 20
const T_CORPO := 17
const T_APOIO := 15
const T_NOTA := 13
const ALVO := 46.0
const FATORES_TEXTO := [0.88, 1.0, 1.18, 1.4]
const NOMES_TEXTO := ["Pequeno", "Normal", "Grande", "Enorme"]
## Teto do ajuste para o que tem largura fixa (placar, monitor).
const TETO_FIXO := 1.15

static var fator_texto := 1.0
## Área segura forçada nos testes: esquerda, topo, direita, baixo.
static var seguras_simuladas := Vector4(-1, -1, -1, -1)
static var _fontes: Dictionary = {}


static func fonte(papel: String) -> Font:
	if _fontes.is_empty():
		var display := FontVariation.new()
		display.base_font = load("res://arte/fontes/BricolageGrotesque.ttf")
		display.variation_opentype = {"wght": 800, "wdth": 88}
		_fontes = {
			"texto": load("res://arte/fontes/AtkinsonHyperlegible-Regular.ttf"),
			"negrito": load("res://arte/fontes/AtkinsonHyperlegible-Bold.ttf"),
			"titulo": display,
		}
	return _fontes[papel]


static func tam(pontos: float, teto := 9.0) -> int:
	return roundi(pontos * minf(fator_texto, teto))


static func tema() -> Theme:
	var t := Theme.new()
	t.default_font = fonte("texto")
	t.default_font_size = tam(T_CORPO)
	t.set_color("font_color", "Label", CREME)
	var trilho := caixa(Color(1, 1, 1, 0.06), 3)
	trilho.content_margin_left = 4
	t.set_stylebox("scroll", "VScrollBar", trilho)
	for estado: String in ["grabber", "grabber_highlight", "grabber_pressed"]:
		t.set_stylebox(estado, "VScrollBar", caixa(LINHA, 3))
	return t


static func seguras(no: Node) -> Vector4:
	if seguras_simuladas.x >= 0:
		return seguras_simuladas
	if not OS.has_feature("mobile"):
		return Vector4.ZERO
	var area := DisplayServer.get_display_safe_area()
	var janela := DisplayServer.window_get_size()
	var escala := no.get_tree().root.get_final_transform().get_scale().x
	if escala <= 0 or area.size.x <= 0:
		return Vector4.ZERO
	return Vector4(area.position.x, area.position.y, janela.x - area.end.x, janela.y - area.end.y) / escala


# -------------------------------------------------------------------- peças

static func caixa(cor: Color, raio := 14, borda := Color.TRANSPARENT, espessura := 0, folga := Vector2.ZERO) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = cor
	s.set_corner_radius_all(raio)
	s.corner_detail = 8
	s.set_border_width_all(espessura)
	s.border_color = borda
	s.content_margin_left = folga.x
	s.content_margin_right = folga.x
	s.content_margin_top = folga.y
	s.content_margin_bottom = folga.y
	return s


static func rotulo(texto: String, tamanho: float = T_CORPO, cor := CREME, papel := "texto", teto := 9.0) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_override("font", fonte(papel))
	l.add_theme_font_size_override("font_size", tam(tamanho, teto))
	l.add_theme_color_override("font_color", cor)
	return l


static func paragrafo(texto: String, tamanho: float = T_CORPO, cor := CREME, papel := "texto") -> Label:
	var l := rotulo(texto, tamanho, cor, papel)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


static func cartao(cor := CARTAO, borda := Color.TRANSPARENT, folga := Vector2(14, 12)) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", caixa(cor, 14, borda, 0 if borda.a == 0 else 2, folga))
	return p


static func coluna(espaco := 8) -> VBoxContainer:
	var c := VBoxContainer.new()
	c.add_theme_constant_override("separation", espaco)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c


static func linha(espaco := 8) -> HBoxContainer:
	var c := HBoxContainer.new()
	c.add_theme_constant_override("separation", espaco)
	return c


static func espaco_elastico() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


## Aviso curto que sobe e some (pontos ganhos, combo).
static func saltar(no: Control, reduzido: bool) -> void:
	if reduzido:
		return
	no.pivot_offset = no.size / 2
	no.scale = Vector2(0.7, 0.7)
	var t := no.create_tween()
	t.tween_property(no, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
