class_name Estrelas
extends HBoxContainer
## Fileira de 3 estrelas (arte/hd/ui/estrela.png), a do meio um pouco maior.

var cheias := 0


static func criar(n: int, tam := 56.0) -> Estrelas:
	var e := Estrelas.new()
	e.cheias = n
	e.alignment = BoxContainer.ALIGNMENT_CENTER
	e.add_theme_constant_override("separation", 6)
	e.accessibility_name = "%d de 3 estrelas" % n
	for i in 3:
		var t := Tema.textura("res://arte/hd/ui/%s.png" % ("estrela" if i < n else "estrela_vazia"))
		var lado := tam * (1.18 if i == 1 else 1.0)
		t.custom_minimum_size = Vector2(lado, lado)
		t.size_flags_vertical = Control.SIZE_SHRINK_END if i != 1 else Control.SIZE_SHRINK_BEGIN
		t.pivot_offset = Vector2(lado, lado) / 2.0
		e.add_child(t)
	return e


## Faz as estrelas cheias saltarem uma a uma, com som.
func animar(atraso := 0.25) -> void:
	for i in 3:
		var t: Control = get_child(i)
		if i >= cheias:
			continue
		var tw := create_tween()
		if Jogo.movimento_reduzido():
			# sem quique: a estrela só aparece (fade)
			t.modulate.a = 0.0
			tw.tween_interval(atraso + 0.28 * i)
			tw.tween_callback(Som.tocar.bind("popover-pop"))
			tw.tween_property(t, "modulate:a", 1.0, 0.2)
			continue
		t.scale = Vector2.ZERO
		tw.tween_interval(atraso + 0.28 * i)
		tw.tween_callback(Som.tocar.bind("popover-pop"))
		tw.tween_property(t, "scale", Vector2.ONE * 1.25, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(t, "scale", Vector2.ONE, 0.12)
