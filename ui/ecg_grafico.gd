class_name ECGGrafico
extends Control
## ECG de 12 derivações em papel milimetrado, 4 colunas por 3 linhas.

const DURACAO := 2.5  ## segundos por derivação
const ALTURA_MM := 28.0

var padrao := "normal"
var mm := 3.2


static func criar(padrao_: String) -> ECGGrafico:
	var g := ECGGrafico.new()
	g.padrao = padrao_
	g.custom_minimum_size = Vector2(DURACAO * 25 * g.mm * 4, ALTURA_MM * g.mm * 3)
	g.mouse_filter = Control.MOUSE_FILTER_PASS
	return g


func _draw() -> void:
	var tam := custom_minimum_size
	draw_rect(Rect2(Vector2.ZERO, tam), Color("#fff4f1"))
	_grade(tam)
	var coluna := DURACAO * 25.0 * mm
	var linha := ALTURA_MM * mm
	var tinta := Color("#231c22")
	for i in ECG.DERIVACOES.size():
		var derivacao: String = ECG.DERIVACOES[i]
		var origem := Vector2(i / 3 * coluna, (i % 3) * linha + linha * 0.62)
		var ondas := ECG.ondas(padrao, derivacao)
		var pontos := PackedVector2Array()
		var fase := 0.15 * (i / 3)
		var batida := i / 3 * 3
		var t := 0.0
		while t <= DURACAO:
			pontos.append(origem + Vector2(t * 25.0, -ECG.voltagem(fase, ondas) * 10.0) * mm)
			t += 0.004
			fase += 0.004
			var rr := ECG.intervalo_rr(padrao, batida)
			if fase >= rr:
				fase -= rr
				batida += 1
		draw_polyline(pontos, tinta, 1.4, true)
		draw_string(Tema.fonte("negrito"), origem + Vector2(5, -linha * 0.62 + 16), derivacao, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, tinta)


func _grade(tam: Vector2) -> void:
	for eixo in 2:
		var passos := int(tam[eixo] / mm)
		for i in passos + 1:
			var grossa := i % 5 == 0
			var a := Vector2.ZERO
			a[eixo] = i * mm
			var b := tam
			b[eixo] = i * mm
			draw_line(a, b, Color("#e59a94") if grossa else Color("#f7d2cc"), 1.0 if grossa else 0.5)
