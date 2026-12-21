class_name AreaSegura
extends MarginContainer
## Tela inteira menos as bordas: entalhe, barra do sistema, folga e coluna central em
## tela larga. Acompanha giro do aparelho e barras do navegador que somem.

var _bordas := Vector4(-1, -1, -1, -1)


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	_process(0.0)


func _process(_delta: float) -> void:
	var b := Tema.bordas(self)
	if b == _bordas:
		return
	_bordas = b
	add_theme_constant_override("margin_left", ceili(b.x))
	add_theme_constant_override("margin_top", ceili(b.y))
	add_theme_constant_override("margin_right", ceili(b.z))
	add_theme_constant_override("margin_bottom", ceili(b.w))
