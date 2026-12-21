class_name Folegos
extends HFlowContainer
## Os fôlegos do jogador em corações. Os perdidos quebram um a um, na frente dele.

## Avisa quantos restam a cada coração que quebra.
signal quebrou(restam: int)

const ENTRE_QUEBRAS := 0.38


## `tinha` é quanto havia antes da perda. Sem `animar`, já nascem quebrados.
func _init(tinha: int, perdidos: int, animar: bool) -> void:
	add_theme_constant_override("h_separation", 6)
	add_theme_constant_override("v_separation", 4)
	perdidos = mini(perdidos, tinha)
	accessibility_name = "Restam %d de %d fôlegos" % [tinha - perdidos, tinha]
	for i in tinha:
		var c := _Coracao.new()
		add_child(c)
		if i < tinha - perdidos:
			continue
		if animar:
			# Do último para o primeiro, no ritmo de um coração.
			var t := c.create_tween()
			t.tween_interval(0.15 + ENTRE_QUEBRAS * (tinha - 1 - i))
			t.tween_callback(func() -> void:
				c.quebrar(not Progresso.movimento_reduzido())
				quebrou.emit(i))
		else:
			c.quebrar(false)


class _Coracao extends Control:
	const LADO := 28.0

	## 0 inteiro, 1 quebrado e apagado.
	var _fenda := 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(LADO, LADO)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func quebrar(animar: bool) -> void:
		if animar:
			create_tween().tween_method(_abrir, 0.0, 1.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		else:
			_abrir(1.0)

	func _abrir(x: float) -> void:
		_fenda = x
		queue_redraw()

	func _draw() -> void:
		var e := LADO / 24.0
		var cor := Tema.CORAL.lerp(Tema.LINHA, clampf(_fenda, 0.0, 1.0))
		if _fenda == 0.0:
			draw_set_transform(Vector2.ZERO, 0, Vector2(e, e))
			draw_colored_polygon(Icone._pontos(Icone.TRACOS.coracao[0]), cor)
			return
		# As duas metades se afastam e tombam em volta da ponta.
		for lado: int in [-1, 1]:
			draw_set_transform(Vector2(12 + lado * 1.4 * _fenda, 20) * e, lado * 0.16 * _fenda, Vector2(e * lado, e))
			draw_colored_polygon(METADE, cor)

	## Metade direita do coração, com a borda em zigue-zague, a partir da ponta de baixo.
	const METADE: PackedVector2Array = [
		Vector2(0, 0.5), Vector2(8.4, -7.8), Vector2(9.4, -11.4), Vector2(7.8, -14.8), Vector2(4.6, -16),
		Vector2(1.8, -15.1), Vector2(0, -12.8), Vector2(1.8, -9.6), Vector2(-0.6, -6.8), Vector2(1.4, -3.6),
	]
