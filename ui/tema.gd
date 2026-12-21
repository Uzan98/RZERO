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
## Folga mínima entre o conteúdo e a borda da tela, mesmo sem entalhe.
const FOLGA_LADO := 20.0
const FOLGA_TOPO := 16.0
const FOLGA_BASE := 20.0
const LARGURA_MAXIMA := 480.0
const FATORES_TEXTO := [0.88, 1.0, 1.18, 1.4]
const NOMES_TEXTO := ["Pequeno", "Normal", "Grande", "Enorme"]
## Teto do ajuste para o que tem largura fixa (placar, monitor).
const TETO_FIXO := 1.15

static var fator_texto := 1.0
## Área segura forçada nos testes: esquerda, topo, direita, baixo.
static var seguras_simuladas := Vector4(-1, -1, -1, -1)
static var _seguras := Vector4.ZERO
static var _seguras_ate := 0
static var _fontes: Dictionary = {}

## Na web só o CSS sabe o tamanho do entalhe; lê de um elemento invisível, em pixels reais.
const LER_BORDAS_DA_PAGINA := """(() => {
	let e = document.getElementById("bordas");
	if (!e) {
		e = document.createElement("div");
		e.id = "bordas";
		e.style.cssText = "position:fixed;visibility:hidden;pointer-events:none;padding:env(safe-area-inset-top) env(safe-area-inset-right) env(safe-area-inset-bottom) env(safe-area-inset-left)";
		document.body.appendChild(e);
	}
	const c = getComputedStyle(e);
	return [c.paddingLeft, c.paddingTop, c.paddingRight, c.paddingBottom].map(v => (parseFloat(v) || 0) * devicePixelRatio).join(",");
})()"""


static func fonte(papel: String) -> Font:
	if _fontes.is_empty():
		_fontes = {
			"texto": load("res://arte/fontes/AtkinsonHyperlegible-Regular.ttf"),
			"negrito": load("res://arte/fontes/AtkinsonHyperlegible-Bold.ttf"),
			"titulo": load("res://arte/fontes/BricolageGrotesque.ttf"),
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


## Entalhe, cantos e barras do sistema em unidades da tela: esquerda, topo, direita, baixo.
static func seguras(no: Node) -> Vector4:
	if seguras_simuladas.x >= 0:
		return seguras_simuladas
	var agora := Time.get_ticks_msec()
	if agora >= _seguras_ate:
		_seguras_ate = agora + 500
		var escala := no.get_tree().root.get_final_transform().get_scale().x
		_seguras = _medir_seguras() / escala if escala > 0 else Vector4.ZERO
	return _seguras


static func _medir_seguras() -> Vector4:
	if OS.has_feature("web"):
		var lados := String(JavaScriptBridge.eval(LER_BORDAS_DA_PAGINA, true)).split_floats(",")
		return Vector4(lados[0], lados[1], lados[2], lados[3]) if lados.size() == 4 else Vector4.ZERO
	if not OS.has_feature("mobile"):
		return Vector4.ZERO
	var area := DisplayServer.get_display_safe_area()
	var janela := DisplayServer.window_get_size()
	if area.size.x <= 0:
		return Vector4.ZERO
	return Vector4(area.position.x, area.position.y, janela.x - area.end.x, janela.y - area.end.y).max(Vector4.ZERO)


## Quanto sobra de cada lado quando a tela é mais larga que a coluna do jogo.
static func sobra_lateral(no: Node) -> float:
	return maxf(0.0, (no.get_viewport().get_visible_rect().size.x - LARGURA_MAXIMA) / 2.0)


## Distância da borda da tela até onde o conteúdo pode começar.
static func bordas(no: Node) -> Vector4:
	var s := seguras(no)
	var sobra := sobra_lateral(no)
	return Vector4(
		maxf(sobra, s.x) + FOLGA_LADO, maxf(FOLGA_TOPO, s.y + 8.0),
		maxf(sobra, s.z) + FOLGA_LADO, maxf(FOLGA_BASE, s.w + 8.0))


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


static func paragrafo(texto: String, tamanho: float = T_CORPO, cor := CREME, papel := "texto", teto := 9.0) -> Label:
	var l := rotulo(texto, tamanho, cor, papel, teto)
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


## O leitor de tela fala `texto` assim que o bloco aparece.
static func anunciar(no: Control, texto: String) -> void:
	no.accessibility_name = texto
	no.accessibility_live = AccessibilityServer.LIVE_POLITE


## Aviso curto que sobe e some (pontos ganhos, combo).
static func saltar(no: Control, reduzido: bool) -> void:
	if reduzido:
		return
	no.pivot_offset = no.size / 2
	no.scale = Vector2(0.7, 0.7)
	var t := no.create_tween()
	t.tween_property(no, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
