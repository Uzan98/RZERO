class_name Personagem
extends Node2D
## Personagem com caminhada em 4 direções, a partir de uma folha gerada por
## ferramentas/arte/importar_postinho.py: quadros de 20x34, linhas baixo, cima,
## esquerda, direita; coluna 0 = parado, colunas 1-4 = passos.

signal chegou

const LINHAS := {"baixo": 0, "cima": 1, "esquerda": 2, "direita": 3}
const QW := 20
const QH := 34
const PES := 1  ## a origem do nó fica nos pés

@export var velocidade := 48.0

var sprite: AnimatedSprite2D
var direcao := "baixo"
var alvo := Vector2.INF
var _caminho: Array[Vector2] = []
var _travado := 0.0
## Função que diz se um ponto é livre (fornecida pela cena).
var livre: Callable = func(_p: Vector2) -> bool: return true


static func criar(folha: String) -> Personagem:
	var p := Personagem.new()
	p._montar(load(folha))
	return p


func _montar(textura: Texture2D) -> void:
	var sombra := Sprite2D.new()
	sombra.texture = load("res://arte/gerado/obj_sombra.png")
	sombra.position = Vector2(0, -1)
	add_child(sombra)

	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for nome in LINHAS:
		for modo in ["parado", "andando"]:
			var anim: String = "%s_%s" % [modo, nome]
			frames.add_animation(anim)
			frames.set_animation_speed(anim, 8.0)
			frames.set_animation_loop(anim, true)
			var quadros := [0] if modo == "parado" else [1, 2, 3, 4]
			for q in quadros:
				var at := AtlasTexture.new()
				at.atlas = textura
				at.region = Rect2(q * QW, LINHAS[nome] * QH, QW, QH)
				frames.add_frame(anim, at)
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = frames
	sprite.centered = false
	sprite.offset = Vector2(-QW / 2.0, -QH + PES)
	add_child(sprite)
	sprite.play("parado_baixo")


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
	direcao = "direita" if dir == "lado" else dir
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
	if absf(vetor.x) > absf(vetor.y):
		direcao = "esquerda" if vetor.x < 0 else "direita"
	else:
		direcao = "baixo" if vetor.y > 0 else "cima"
	var anim := ("andando_" if andou else "parado_") + direcao
	if sprite.animation != anim:
		sprite.play(anim)
