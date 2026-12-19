class_name Estrelas
extends Control
## Fileira de 3 estrelas desenhadas (não depende de fonte).

var cheias := 0
var tamanho := 36.0


static func criar(n: int, tam := 36.0) -> Estrelas:
	var e := Estrelas.new()
	e.cheias = n
	e.tamanho = tam
	e.custom_minimum_size = Vector2(tam * 3 + 16, tam)
	return e


func _draw() -> void:
	var largura := tamanho * 3 + 16
	var x0 := (size.x - largura) / 2.0
	for i in 3:
		var centro := Vector2(x0 + tamanho / 2.0 + i * (tamanho + 8), tamanho / 2.0)
		var pts := PackedVector2Array()
		for k in 10:
			var raio := tamanho / 2.0 if k % 2 == 0 else tamanho / 4.6
			var ang := -PI / 2.0 + k * PI / 5.0
			pts.append(centro + Vector2(cos(ang), sin(ang)) * raio)
		draw_colored_polygon(pts, Tema.AMBAR if i < cheias else Tema.LINHA)
