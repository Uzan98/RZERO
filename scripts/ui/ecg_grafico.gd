class_name ECGGrafico
extends Control
## Desenha um ECG de 12 derivações (grade 3 x 4) em papel milimetrado.

var padrao := "normal"
var mm := 3.0  ## pixels por milímetro
var duracao := 2.5  ## segundos por derivação


static func criar(padrao_: String, mm_ := 3.0) -> ECGGrafico:
	var g := ECGGrafico.new()
	g.padrao = padrao_
	g.mm = mm_
	g.custom_minimum_size = Vector2(duracao_px(g) * 4, 30 * mm_ * 3)
	return g


static func duracao_px(g: ECGGrafico) -> float:
	return g.duracao * 25.0 * g.mm


func _draw() -> void:
	var larg_col := duracao * 25.0 * mm
	var alt_lin := 30.0 * mm
	var w := larg_col * 4
	var h := alt_lin * 3
	draw_rect(Rect2(0, 0, w, h), Color("#fff5f4"))

	var fina := Color("#f6caca")
	var grossa := Color("#e89b9b")
	var i := 0
	var x := 0.0
	while x <= w:
		draw_line(Vector2(x, 0), Vector2(x, h), grossa if i % 5 == 0 else fina, 1.0 if i % 5 == 0 else 0.5)
		x += mm
		i += 1
	i = 0
	var y := 0.0
	while y <= h:
		draw_line(Vector2(0, y), Vector2(w, y), grossa if i % 5 == 0 else fina, 1.0 if i % 5 == 0 else 0.5)
		y += mm
		i += 1

	var rr := 60.0 / float(ECG.LAUDOS[padrao].fc)
	var tinta := Color("#231c22")
	var fonte := Tema.fonte_negrito
	for idx in ECG.DERIVACOES.size():
		var d: String = ECG.DERIVACOES[idx]
		var col := idx / 3
		var lin := idx % 3
		var x0 := col * larg_col
		var base := lin * alt_lin + alt_lin * 0.6
		var o := ECG.ondas(padrao, d)
		var pontos := PackedVector2Array()
		var t := 0.0
		while t <= duracao:
			var fase := fmod(t + col * 0.17, rr)
			pontos.append(Vector2(x0 + t * 25.0 * mm, base - ECG.voltagem(fase, o) * 10.0 * mm))
			t += 0.004
		draw_polyline(pontos, tinta, 1.3, true)
		draw_string(fonte, Vector2(x0 + 4, lin * alt_lin + 13), d, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, tinta)
		if col > 0:
			draw_line(Vector2(x0, base - 4 * mm), Vector2(x0, base + 4 * mm), tinta, 1.3)
