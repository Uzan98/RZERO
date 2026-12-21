class_name Palco
extends Control
## O mundo atrás da interface: a sala, quem está nela e como reage.
## As telas só dizem quem aparece, onde e quanto perigo há.

const CENARIO := "res://arte/cenarios/sala_noite.jpg"
const PROPORCAO := 9.0 / 16.0

var perigo := 0.0:
	set(v):
		perigo = clampf(v, 0.0, 1.0)

## Faixa vertical que a pessoa ocupa (topo da cabeça e onde a interface começa).
var topo := 96.0
var piso := 420.0
var respiracao := 18.0  ## por minuto
## Tudo para: chuva, respiração e luz. Usado no silêncio da Certeza errada.
var congelado := false

var _fundo: TextureRect
var _pessoa: TextureRect
var _material: ShaderMaterial
var _nome := ""
var _tempo := 0.0
var _tremor := 0.0
var _entrada: Tween
var _luzes: Dictionary = {}


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	clip_contents = true
	_fundo = _imagem()
	_material = ShaderMaterial.new()
	_material.shader = load("res://ui/palco.gdshader")
	# Sem valor inicial o parâmetro não existe para as animações.
	for parametro: String in ["escuro", "perigo", "alivio", "chefe", "relampago", "tempo"]:
		_material.set_shader_parameter(parametro, 0.0)
	_fundo.material = _material
	_fundo.texture = load(CENARIO)
	_pessoa = _imagem()
	_pessoa.modulate.a = 0.0


func _imagem() -> TextureRect:
	var t := TextureRect.new()
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(t)
	return t


## Troca quem está na sala. `caminho` vazio esvazia o palco.
func mostrar(caminho: String) -> void:
	if caminho == _nome:
		return
	_nome = caminho
	if _entrada:
		_entrada.kill()
	_entrada = create_tween()
	if _pessoa.modulate.a > 0.0:
		_entrada.tween_property(_pessoa, "modulate:a", 0.0, 0.15)
	if caminho == "":
		return
	_entrada.tween_callback(func() -> void: _pessoa.texture = load(caminho))
	_entrada.tween_property(_pessoa, "modulate:a", 1.0, 0.25)


## Sobressalto curto (erro, piora, revelação).
func tremer(forca := 1.0) -> void:
	_tremor = 0.0 if Progresso.movimento_reduzido() else forca


func escurecer(quanto: float, tempo := 0.4) -> void:
	_luz("escuro", quanto, tempo)


## O paciente melhora na frente do jogador: a cor volta, o quarto clareia e, se houver
## a arte `<paciente>_alivio.webp`, o rosto relaxa.
func aliviar(tempo := 1.6) -> void:
	perigo = 0.0
	_luz("alivio", 1.0, tempo)
	_luz("chefe", 0.0, tempo)
	var aliviado := _nome.get_basename() + "_alivio.webp"
	if ResourceLoader.exists(aliviado):
		mostrar(aliviado)


## Noite de chefe: luz fria, com um relâmpago na entrada.
func luz_de_chefe(relampago: bool) -> void:
	_luz("chefe", 1.0, 0.9 if relampago else 0.3)
	if relampago and not Progresso.movimento_reduzido():
		_material.set_shader_parameter("relampago", 1.0)
		_luz("relampago", 0.0, 0.8)


## Volta ao quarto de sempre, entre uma tela e outra.
func calmar() -> void:
	perigo = 0.0
	congelado = false
	for nome: String in ["alivio", "chefe", "escuro"]:
		_luz(nome, 0.0, 0.4)


func _luz(nome: String, quanto: float, tempo: float) -> void:
	if _luzes.has(nome):
		_luzes[nome].kill()
	_luzes[nome] = create_tween()
	_luzes[nome].tween_property(_material, "shader_parameter/" + nome, quanto, tempo)


func _process(delta: float) -> void:
	if congelado:
		return
	var parado := Progresso.movimento_reduzido()
	_tempo += delta
	_tremor = move_toward(_tremor, 0.0, delta * 2.4)
	if not parado:
		_material.set_shader_parameter("tempo", _tempo)
	var atual: float = _material.get_shader_parameter("perigo")
	_material.set_shader_parameter("perigo", move_toward(atual, perigo, delta * 0.8))

	var abalo := Vector2(sin(_tempo * 61.0), cos(_tempo * 47.0)) * 9.0 * _tremor * _tremor
	var deriva := Vector2.ZERO if parado else Vector2(sin(_tempo * 0.23) * 4.0, sin(_tempo * 0.31) * 2.0)
	var largura := maxf(size.x, size.y * PROPORCAO) + 16.0
	_fundo.size = Vector2(largura, largura / PROPORCAO)
	_fundo.position = Vector2((size.x - largura) / 2.0, -8.0) + deriva + abalo * 0.5

	if _pessoa.texture:
		var arte := _pessoa.texture.get_size()
		var altura := clampf(piso - topo + 24.0, 250.0, size.x * 1.25)
		var folego := 0.0 if parado else sin(_tempo * TAU * respiracao / 60.0) * 0.007
		var alivio: float = _material.get_shader_parameter("alivio")
		var chefe: float = _material.get_shader_parameter("chefe") * 0.3
		var frio := 1.0 - perigo * 0.22
		_pessoa.size = Vector2(altura * arte.x / arte.y, altura * (1.0 + folego))
		# A base fica sempre atrás da interface; a cabeça nunca passa do topo.
		var base := maxf(piso + 24.0, topo + altura)
		_pessoa.position = Vector2((size.x - _pessoa.size.x) / 2.0, base - _pessoa.size.y) - deriva * 0.6 + abalo
		var cor := Color(frio, 1.0 - perigo * 0.1, 1.0) * Color(1.0 - chefe, 1.0 - chefe * 0.7, 1.0)
		_pessoa.self_modulate = cor * (1.0 + alivio * 0.14)
