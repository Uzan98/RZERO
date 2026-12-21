class_name FichaDoenca
extends RefCounted
## Pedaços de conteúdo clínico usados no desfecho e no caderno.


static func referencias(caso: Dictionary) -> Control:
	var c := Tema.coluna(3)
	c.add_child(Tema.rotulo("Referências", Tema.T_NOTA, Tema.SUAVE, "negrito"))
	for r: Dictionary in caso.referencias:
		var b := LinkButton.new()
		b.text = "%s (%d)" % [r.texto, r.ano]
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.custom_minimum_size.y = Tema.ALVO
		b.add_theme_font_size_override("font_size", Tema.tam(Tema.T_NOTA))
		b.add_theme_color_override("font_color", Tema.VERDE)
		b.pressed.connect(func() -> void: OS.shell_open(r.url))
		c.add_child(b)
	if caso.revisao.status != "aprovado":
		c.add_child(Tema.paragrafo("Caso em rascunho: aguarda revisão médica.", Tema.T_NOTA, Tema.AMBAR, "negrito"))
	return c


## Bolinhas de domínio, de 0 a 5.
class Dominio extends Control:
	var _nivel: int

	func _init(nivel: int) -> void:
		_nivel = nivel
		custom_minimum_size = Vector2(Caderno.DOMINIO_MAXIMO * 13, 14)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		accessibility_name = "Domínio %d de %d" % [nivel, Caderno.DOMINIO_MAXIMO]

	func _draw() -> void:
		for i in Caderno.DOMINIO_MAXIMO:
			var p := Vector2(6.5 + i * 13, size.y / 2)
			if i < _nivel:
				draw_circle(p, 4.5, Tema.AMBAR)
			else:
				draw_arc(p, 4.0, 0, TAU, 18, Tema.LINHA, 1.5, true)
