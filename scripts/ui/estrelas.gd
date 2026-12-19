class_name Estrelas
extends HBoxContainer
## Fileira de 3 estrelas (arte/hd/ui/estrela.png), a do meio um pouco maior.

var cheias := 0


static func criar(n: int, tam := 56.0) -> Estrelas:
	var e := Estrelas.new()
	e.cheias = n
	e.alignment = BoxContainer.ALIGNMENT_CENTER
	e.add_theme_constant_override("separation", 6)
	for i in 3:
		var t := Tema.textura("res://arte/hd/ui/%s.png" % ("estrela" if i < n else "estrela_vazia"))
		var lado := tam * (1.18 if i == 1 else 1.0)
		t.custom_minimum_size = Vector2(lado, lado)
		t.size_flags_vertical = Control.SIZE_SHRINK_END if i != 1 else Control.SIZE_SHRINK_BEGIN
		e.add_child(t)
	return e
