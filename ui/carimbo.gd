class_name Carimbo
extends Control
## Carimbo de tinta, torto, que bate na página. Marca o que o plantão trouxe de novo.

const TIPOS := {
	"nova": ["NOVA", Tema.VERDE], "subiu": ["SUBIU", Tema.AMBAR], "dominada": ["DOMINADA", Tema.ROXO],
	"titulo": ["PROMOÇÃO", Tema.AMBAR],
}
const FOLGA := Vector2(8, 3)
const INCLINACAO := -0.09

var _texto: String
var _cor: Color
var _tamanho: int


func _init(tipo: String) -> void:
	_texto = TIPOS[tipo][0]
	_cor = TIPOS[tipo][1]
	_tamanho = Tema.tam(12, Tema.TETO_FIXO)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_SHRINK_END
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	custom_minimum_size = Tema.fonte("titulo").get_string_size(_texto, HORIZONTAL_ALIGNMENT_LEFT, -1, _tamanho) + FOLGA * 2 + Vector2(4, 8)
	accessibility_name = _texto.capitalize()


## Bate depois de `espera` segundos; já precisa estar na tela. Com menos movimento, só aparece.
func bater(espera: float) -> void:
	modulate.a = 0.0
	var t := create_tween()
	t.tween_interval(espera)
	if Progresso.movimento_reduzido():
		t.tween_property(self, "modulate:a", 1.0, 0.2)
	else:
		t.tween_callback(func() -> void:
			pivot_offset = size / 2
			scale = Vector2(2.4, 2.4))
		t.tween_property(self, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.parallel().tween_property(self, "modulate:a", 1.0, 0.1)
	t.tween_callback(Som.tocar.bind("carimbo"))


func _draw() -> void:
	draw_set_transform(size / 2, INCLINACAO)
	var fonte := Tema.fonte("titulo")
	var letras := fonte.get_string_size(_texto, HORIZONTAL_ALIGNMENT_LEFT, -1, _tamanho)
	var area := Rect2(-letras / 2 - FOLGA, letras + FOLGA * 2)
	draw_style_box(Tema.caixa(Color(_cor, 0.14), 5, _cor, 2), area)
	draw_string(fonte, Vector2(-letras.x / 2, -letras.y / 2 + fonte.get_ascent(_tamanho)), _texto, HORIZONTAL_ALIGNMENT_LEFT, -1, _tamanho, _cor)
