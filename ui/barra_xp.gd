class_name BarraXP
extends Control
## Barra fina de experiência, com preenchimento animado.

var _valor := 0.0


func _init(valor: float) -> void:
	_valor = clampf(valor, 0.0, 1.0)
	custom_minimum_size.y = 10
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func encher(de: float, ate: float, tempo := 0.9) -> void:
	_mudar(de)
	create_tween().tween_method(_mudar, de, ate, tempo).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _mudar(v: float) -> void:
	_valor = clampf(v, 0.0, 1.0)
	queue_redraw()


func _draw() -> void:
	draw_style_box(Tema.caixa(Tema.CARTAO_ALTO, 5), Rect2(Vector2.ZERO, size))
	if _valor > 0.0:
		draw_style_box(Tema.caixa(Tema.AMBAR, 5), Rect2(0, 0, maxf(10.0, size.x * _valor), size.y))
