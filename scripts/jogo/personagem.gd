class_name Personagem
extends Node2D
## Personagem com caminhada em 4 direções, a partir de uma folha de
## arte/hd/personagens/ (5 colunas x 4 linhas: frente, costas, esquerda, direita;
## coluna 0 = parado). A origem do nó fica nos pés. Também mostra poses paradas
## (sentado, com dor...) no lugar da caminhada.

signal chegou

const LINHAS := {"baixo": 0, "cima": 1, "esquerda": 2, "direita": 3}

@export var velocidade := 330.0

var sprite: AnimatedSprite2D
var pose: Sprite2D
var sombra: Sprite2D
var escala := 1.6
var direcao := "baixo"
var alvo := Vector2.INF
var _caminho: Array[Vector2] = []
var _travado := 0.0
## Função que diz se um ponto é livre (fornecida pela cena).
var livre: Callable = func(_p: Vector2) -> bool: return true


static func criar(nome: String, escala_ := 1.6) -> Personagem:
	var p := Personagem.new()
	var info = JSON.parse_string(FileAccess.get_file_as_string("res://arte/hd/personagens/%s.json" % nome))
	p.escala = escala_
	p._montar(load("res://arte/hd/personagens/%s.png" % nome), info)
	return p


static func textura_sombra() -> Texture2D:
	var g := Gradient.new()
	g.set_color(0, Color(0.16, 0.1, 0.08, 0.38))
	g.set_color(1, Color(0.16, 0.1, 0.08, 0.0))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 128
	t.height = 44
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	return t


func _montar(textura: Texture2D, info: Dictionary) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sombra = Sprite2D.new()
	sombra.texture = textura_sombra()
	sombra.scale = Vector2(escala, escala) * 0.75
	add_child(sombra)

	var qw: float = info.quadro[0]
	var qh: float = info.quadro[1]
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for nome in LINHAS:
		for modo in ["parado", "andando"]:
			var anim: String = "%s_%s" % [modo, nome]
			frames.add_animation(anim)
			frames.set_animation_speed(anim, 7.0)
			frames.set_animation_loop(anim, true)
			var quadros := [0] if modo == "parado" else [1, 2, 3, 4]
			for q in quadros:
				var at := AtlasTexture.new()
				at.atlas = textura
				at.region = Rect2(q * qw, LINHAS[nome] * qh, qw, qh)
				frames.add_frame(anim, at)
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = frames
	sprite.centered = false
	sprite.offset = -Vector2(info.pes[0], info.pes[1])
	sprite.scale = Vector2(escala, escala)
	add_child(sprite)
	sprite.play("parado_baixo")

	pose = Sprite2D.new()
	pose.centered = false
	pose.scale = Vector2(escala, escala)
	pose.visible = false
	add_child(pose)


## Altura do personagem na tela (para pôr balões em cima da cabeça).
func altura() -> float:
	if pose.visible:
		return pose.texture.get_height() * escala
	return 250.0 * escala


## Troca a caminhada por uma pose parada, com os pés em `desloc` (relativo ao nó).
func mostrar_pose(tex: Texture2D, desloc := Vector2.ZERO) -> void:
	pose.texture = tex
	pose.offset = Vector2(-tex.get_width() / 2.0, -tex.get_height())
	pose.position = desloc
	pose.visible = true
	sprite.visible = false
	sombra.position = desloc


func voltar_a_andar() -> void:
	pose.visible = false
	sprite.visible = true
	sombra.position = Vector2.ZERO


func andar_para(destino: Vector2) -> void:
	_caminho = [destino]
	alvo = destino


func seguir(caminho: Array[Vector2]) -> void:
	_caminho = caminho.duplicate()
	alvo = _caminho[0] if not _caminho.is_empty() else Vector2.INF


func parar() -> void:
	_caminho.clear()
	alvo = Vector2.INF
	sprite.play("parado_" + direcao)


func olhar(dir: String) -> void:
	direcao = dir
	sprite.play("parado_" + direcao)


func andando() -> bool:
	return alvo != Vector2.INF


## Move manualmente (teclado). Devolve true se andou.
func mover(vetor: Vector2, delta: float) -> bool:
	if vetor == Vector2.ZERO:
		return false
	_caminho.clear()
	alvo = Vector2.INF
	var passo := vetor.normalized() * velocidade * delta
	var andou := false
	for eixo in [Vector2(passo.x, 0), Vector2(0, passo.y)]:
		if eixo != Vector2.ZERO and livre.call(position + eixo):
			position += eixo
			andou = true
	_animar(vetor, andou)
	return andou


func _process(delta: float) -> void:
	if alvo == Vector2.INF:
		return
	var falta := alvo - position
	if falta.length() <= velocidade * delta:
		position = alvo
		_caminho.pop_front()
		if _caminho.is_empty():
			parar()
			chegou.emit()
		else:
			alvo = _caminho[0]
		return
	var passo := falta.normalized() * velocidade * delta
	# tenta o passo direto; se bater, desliza pela borda do obstáculo
	for tentativa in [passo, Vector2(passo.x, 0), Vector2(0, passo.y)]:
		if tentativa.length() > 0.01 and livre.call(position + tentativa):
			position += tentativa
			_animar(falta, true)
			_travado = 0.0
			return
	_travado += delta
	if _travado > 0.25:
		_travado = 0.0
		parar()
		chegou.emit()


func _animar(vetor: Vector2, andou: bool) -> void:
	# na visão isométrica o passo na vertical da tela é pequeno: favorece os lados
	if absf(vetor.x) > absf(vetor.y) * 0.8:
		direcao = "esquerda" if vetor.x < 0 else "direita"
	else:
		direcao = "baixo" if vetor.y > 0 else "cima"
	var anim := ("andando_" if andou else "parado_") + direcao
	if sprite.animation != anim:
		sprite.play(anim)
