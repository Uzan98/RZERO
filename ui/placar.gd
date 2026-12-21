class_name Placar
extends HBoxContainer
## Topo do plantão: sair, fôlego, pacientes da noite e pontos.

signal pediu_sair

var _folego: Label
var _pontos: Label
var _valor := 0


func _init(plantao: Plantao) -> void:
	add_theme_constant_override("separation", 10)
	add_child(Botao.de_icone("voltar", "Pausar plantão", func() -> void: pediu_sair.emit()))
	var vida := PanelContainer.new()
	vida.add_theme_stylebox_override("panel", Tema.caixa(Color(Tema.NOITE, 0.62), 18, Color.TRANSPARENT, 0, Vector2(11, 5)))
	vida.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var fila := Tema.linha(6)
	fila.add_child(Icone.criar("coracao", 18, Tema.CORAL))
	_folego = Tema.rotulo("", 18, Tema.CREME, "titulo", Tema.TETO_FIXO)
	fila.add_child(_folego)
	vida.add_child(fila)
	add_child(vida)
	add_child(Tema.espaco_elastico())
	add_child(_Pinos.new(plantao))
	add_child(Tema.espaco_elastico())
	_pontos = Tema.rotulo("0", 22, Tema.AMBAR, "titulo", Tema.TETO_FIXO)
	_pontos.custom_minimum_size.x = 54
	_pontos.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_pontos)
	folego(plantao.folegos)
	_escrever(plantao.pontos)


func folego(n: int) -> void:
	_folego.text = str(maxi(n, 0))
	_folego.get_parent().accessibility_name = "%d fôlegos" % n


func pontos(n: int) -> void:
	create_tween().tween_method(_escrever, _valor, n, 0.5)
	Tema.saltar(_pontos, Progresso.movimento_reduzido())


func piscar_folego() -> void:
	Tema.saltar(_folego, Progresso.movimento_reduzido())


func _escrever(n: int) -> void:
	_valor = n
	_pontos.text = str(n)
	_pontos.accessibility_name = "%d pontos" % n


## Um pino por paciente: feito (certo ou errado), atual e por vir; o chefe é maior.
class _Pinos extends Control:
	var _plantao: Plantao

	func _init(plantao: Plantao) -> void:
		_plantao = plantao
		custom_minimum_size = Vector2(plantao.casos.size() * 16 + 6, 20)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		accessibility_name = "Paciente %d de %d" % [mini(plantao.indice + 1, plantao.casos.size()), plantao.casos.size()]

	func _draw() -> void:
		for i in _plantao.casos.size():
			var raio := 6.5 if i == _plantao.casos.size() - 1 else 4.5
			var centro := Vector2(8 + i * 16, size.y / 2)
			if i < _plantao.resultados.size():
				draw_circle(centro, raio, Tema.VERDE if _plantao.resultados[i].acertou else Tema.CORAL)
				if not _plantao.resultados[i].acertou:
					draw_line(centro - Vector2(2.5, 2.5), centro + Vector2(2.5, 2.5), Tema.NOITE, 1.5)
					draw_line(centro - Vector2(2.5, -2.5), centro + Vector2(2.5, -2.5), Tema.NOITE, 1.5)
			elif i == _plantao.indice:
				draw_circle(centro, raio, Tema.CREME)
			else:
				draw_arc(centro, raio, 0, TAU, 24, Tema.SUAVE, 1.5, true)
