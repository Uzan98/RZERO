class_name Folha
extends PanelContainer
## Painel que sobe da base da tela. Acompanha a altura do conteúdo com animação
## e passa a rolar quando o conteúdo é maior que `limite` da tela. A ação principal
## fica fora da rolagem, sempre à mão.

const VELOCIDADE := 14.0

var limite := 0.68
var conteudo: VBoxContainer
var altura := 0.0

var _rolagem: ScrollContainer
var _rodape: VBoxContainer


func _init(limite_ := 0.68) -> void:
	limite = limite_
	set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	_rolagem = ScrollContainer.new()
	_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var fora := Tema.coluna(10)
	add_child(fora)
	fora.add_child(_rolagem)
	_rodape = Tema.coluna(8)
	_rodape.visible = false
	fora.add_child(_rodape)
	conteudo = Tema.coluna(10)
	_rolagem.add_child(conteudo)


func _ready() -> void:
	var s := Tema.seguras(self)
	var caixa := Tema.caixa(Tema.PAINEL, 22, Color(Tema.LINHA, 0.7), 1)
	caixa.corner_radius_bottom_left = 0
	caixa.corner_radius_bottom_right = 0
	caixa.border_width_bottom = 0
	caixa.content_margin_left = 14 + s.x
	caixa.content_margin_right = 14 + s.z
	caixa.content_margin_top = 14
	caixa.content_margin_bottom = 14 + s.w
	add_theme_stylebox_override("panel", caixa)


## Esvazia e volta ao topo; quem chama monta o novo conteúdo em seguida.
func limpar(manter: Array[Control] = []) -> VBoxContainer:
	for filho in conteudo.get_children():
		conteudo.remove_child(filho)
		if not filho in manter:
			filho.queue_free()
	for filho in _rodape.get_children():
		_rodape.remove_child(filho)
		filho.queue_free()
	_rodape.visible = false
	_rolagem.scroll_vertical = 0
	return conteudo


func acao(botao: Botao) -> void:
	_rodape.add_child(botao)
	_rodape.visible = true


func _process(delta: float) -> void:
	var margens := get_theme_stylebox("panel").get_minimum_size().y
	if _rodape.visible:
		margens += _rodape.get_combined_minimum_size().y + 10
	var alvo := minf(conteudo.get_combined_minimum_size().y + margens, get_parent_area_size().y * limite)
	altura = alvo if altura == 0.0 or Progresso.movimento_reduzido() else lerpf(altura, alvo, 1.0 - exp(-VELOCIDADE * delta))
	if absf(altura - alvo) < 0.5:
		altura = alvo
	offset_top = -altura
	offset_bottom = 0
