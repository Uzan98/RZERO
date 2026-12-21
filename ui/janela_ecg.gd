class_name JanelaECG
extends Control
## Traçado de 12 derivações em tela cheia, com rolagem lateral.


func _init(padrao: String) -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var fundo := ColorRect.new()
	fundo.color = Color(Tema.NOITE, 0.94)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var c := Tema.coluna(12)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	c.offset_left = 14
	c.offset_right = -14
	add_child(c)
	c.add_child(Tema.rotulo("ECG de 12 derivações", Tema.T_SUBTITULO, Tema.CREME, "titulo"))
	var r := ScrollContainer.new()
	r.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var g := ECGGrafico.criar(padrao)
	r.custom_minimum_size.y = g.custom_minimum_size.y + 10
	r.add_child(g)
	c.add_child(r)
	c.add_child(Tema.paragrafo("Arraste para o lado. 25 mm/s, 10 mm/mV.", Tema.T_NOTA, Tema.SUAVE))
	c.add_child(Botao.criar("Fechar o traçado", queue_free, "primario"))
