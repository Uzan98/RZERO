class_name EstiloHD
extends StyleBox
## Moldura em 9 partes feita de uma peça em alta resolução (arte/hd/ui).
## As bordas são medidas em pixels da textura e desenhadas reduzidas por `escala`:
## o StyleBoxTexture do Godot desenharia essas bordas 1:1, grandes demais para a tela.

var textura: Texture2D
## Bordas que não esticam: esquerda, cima, direita, baixo (px da textura).
var margem := PackedFloat32Array([0, 0, 0, 0])
## px da textura -> unidades da interface.
var escala := 0.3
## A escala acompanha a largura do controle: a peça só estica na vertical
## (prancheta, caixas com aba no meio).
var ajustar_largura := false
var tom := Color.WHITE


static func criar(nome: String, bordas: Array, escala_ := 0.3, conteudo := [12.0, 8.0, 12.0, 8.0], tom_ := Color.WHITE) -> EstiloHD:
	var e := EstiloHD.new()
	e.textura = load("res://arte/hd/ui/%s.png" % nome)
	e.margem = PackedFloat32Array(bordas)
	e.escala = escala_
	e.tom = tom_
	e.content_margin_left = conteudo[0]
	e.content_margin_top = conteudo[1]
	e.content_margin_right = conteudo[2]
	e.content_margin_bottom = conteudo[3]
	return e


## Versão que só estica na vertical: bordas laterais = meia largura da peça.
static func vertical(nome: String, topo: float, base: float, conteudo := [16.0, 12.0, 16.0, 12.0]) -> EstiloHD:
	var e := criar(nome, [0, topo, 0, base], 1.0, conteudo)
	var meia := e.textura.get_width() / 2.0
	e.margem[0] = meia
	e.margem[2] = meia
	e.ajustar_largura = true
	return e


func copia_com_tom(novo_tom: Color) -> EstiloHD:
	var e: EstiloHD = duplicate()
	e.textura = textura
	e.margem = margem
	e.escala = escala
	e.ajustar_largura = ajustar_largura
	e.tom = novo_tom
	return e


func _draw(item: RID, rect: Rect2) -> void:
	if textura == null or rect.size.x <= 0 or rect.size.y <= 0:
		return
	var s := escala
	if ajustar_largura:
		s = rect.size.x / textura.get_width()
	var rs := RenderingServer
	rs.canvas_item_add_set_transform(item, Transform2D(0.0, Vector2(s, s), 0.0, rect.position))
	rs.canvas_item_add_nine_patch(item, Rect2(Vector2.ZERO, rect.size / s), Rect2(Vector2.ZERO, textura.get_size()),
		textura.get_rid(), Vector2(margem[0], margem[1]), Vector2(margem[2], margem[3]),
		rs.NINE_PATCH_STRETCH, rs.NINE_PATCH_STRETCH, true, tom)
	rs.canvas_item_add_set_transform(item, Transform2D.IDENTITY)
