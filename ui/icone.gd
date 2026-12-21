class_name Icone
extends Control
## Ícones em vetor numa grade de 24×24. Cada traço é:
##   ["l", x, y, x, y…] linha · ["p", …] forma cheia · ["c", x, y, r] círculo
##   ["o", x, y, r] disco · ["a", x, y, r, início, fim] arco em graus

const TRACOS := {
	"coracao": [["p", 12, 20.5, 3.6, 12.2, 2.6, 8.6, 4.2, 5.2, 7.4, 4, 10.2, 4.9, 12, 7.2, 13.8, 4.9, 16.6, 4, 19.8, 5.2, 21.4, 8.6, 20.4, 12.2]],
	"cafe": [["l", 5, 9, 6.2, 20, 15.8, 20, 17, 9, 5, 9], ["a", 17, 13, 3.2, -80, 80], ["l", 8.5, 6, 9.3, 3], ["l", 13, 6, 13.8, 3]],
	"fala": [["l", 4, 5, 20, 5, 20, 16, 12, 16, 8, 20, 8, 16, 4, 16, 4, 5], ["l", 8, 9, 16, 9], ["l", 8, 12, 13, 12]],
	"estetoscopio": [["l", 5, 3, 5, 9], ["a", 9, 9, 4, 0, 180], ["l", 13, 3, 13, 9], ["l", 9, 13, 9, 16], ["a", 13.5, 16, 4.5, 0, 180], ["l", 18, 16, 18, 12], ["c", 18, 10, 2]],
	"livro": [["l", 12, 6, 9, 4.5, 3, 4.5, 3, 18.5, 9, 18.5, 12, 20, 15, 18.5, 21, 18.5, 21, 4.5, 15, 4.5, 12, 6, 12, 20]],
	"duvida": [["a", 12, 8.5, 4.5, 170, 400], ["l", 15.2, 11.4, 12, 13.8, 12, 16], ["o", 12, 19.5, 1.4]],
	"exame": [["l", 9, 3, 15, 3], ["l", 10, 3, 10, 9, 4.8, 19, 6.2, 21, 17.8, 21, 19.2, 19, 14, 9, 14, 3], ["l", 7.6, 15, 16.4, 15]],
	"escudo": [["l", 12, 3, 20, 6, 19, 14, 12, 21, 5, 14, 4, 6, 12, 3], ["l", 8.5, 11.5, 11, 14, 15.5, 9]],
	"raio": [["p", 13.5, 2, 5, 13.5, 11, 13.5, 9.5, 22, 19, 9.5, 12.8, 9.5]],
	"alvo": [["c", 12, 12, 9], ["c", 12, 12, 5], ["o", 12, 12, 1.8]],
	"alerta": [["l", 12, 3, 22, 20, 2, 20, 12, 3], ["l", 12, 9, 12, 14.5], ["o", 12, 17.2, 1.2]],
	"olho": [["l", 2, 12, 6, 7.5, 12, 5.8, 18, 7.5, 22, 12, 18, 16.5, 12, 18.2, 6, 16.5, 2, 12], ["c", 12, 12, 3.2], ["o", 12, 12, 1.3]],
	"assinatura": [["l", 3, 16, 7, 7, 8.5, 15, 12, 9, 13.5, 15, 16, 12, 21, 13], ["l", 3, 20, 21, 20]],
	"engrenagem": [["c", 12, 12, 3.2], ["c", 12, 12, 6.8], ["l", 12, 2.5, 12, 5], ["l", 12, 19, 12, 21.5], ["l", 2.5, 12, 5, 12], ["l", 19, 12, 21.5, 12], ["l", 5.3, 5.3, 7.1, 7.1], ["l", 16.9, 16.9, 18.7, 18.7], ["l", 5.3, 18.7, 7.1, 16.9], ["l", 16.9, 7.1, 18.7, 5.3]],
	"voltar": [["l", 14.5, 5, 7.5, 12, 14.5, 19]],
	"seguir": [["l", 9.5, 5, 16.5, 12, 9.5, 19]],
	"certo": [["l", 4.5, 12.5, 10, 18, 19.5, 6.5]],
	"errado": [["l", 6, 6, 18, 18], ["l", 18, 6, 6, 18]],
	"acao": [["c", 12, 12, 9], ["l", 12, 6.5, 12, 12, 16, 14.5]],
	"fogo": [["p", 12, 2, 14.5, 7, 18.5, 11, 19, 15.5, 16.5, 20, 12, 21.8, 7.5, 20, 5, 15.5, 6, 11, 8.6, 12.6, 9.5, 7.5]],
	"calendario": [["l", 4, 6, 20, 6, 20, 20, 4, 20, 4, 6], ["l", 4, 10.5, 20, 10.5], ["l", 8.5, 3.5, 8.5, 7.5], ["l", 15.5, 3.5, 15.5, 7.5]],
	"copiar": [["l", 9, 8, 20, 8, 20, 21, 9, 21, 9, 8], ["l", 6, 16, 4, 16, 4, 3, 15, 3, 15, 5]],
	"cadeado": [["l", 5.5, 11, 18.5, 11, 18.5, 20.5, 5.5, 20.5, 5.5, 11], ["a", 12, 11, 4.2, 180, 360]],
	"tracado": [["l", 2, 13, 7, 13, 9, 9, 11.5, 19, 14.5, 4, 16.5, 13, 22, 13]],
	"lua": [["p", 14, 2.5, 9, 4, 5.5, 8, 5, 13, 7.2, 17.8, 11.8, 20.8, 17, 20.6, 20.5, 18, 16, 17.5, 12.4, 14.8, 11, 10.5, 11.8, 6]],
	"sobe": [["l", 12, 19.5, 12, 5], ["l", 5.5, 11, 12, 4.5, 18.5, 11]],
	"desce": [["l", 12, 4.5, 12, 19], ["l", 5.5, 13, 12, 19.5, 18.5, 13]],
	"neutra": [["l", 5, 9, 19, 9], ["l", 5, 15, 19, 15]],
}

var nome := ""
var cor := Tema.CREME


static func criar(nome_: String, lado := 24.0, cor_ := Tema.CREME) -> Icone:
	var i := Icone.new()
	i.nome = nome_
	i.cor = cor_
	i.custom_minimum_size = Vector2(lado, lado)
	i.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return i


func mudar(nome_: String, cor_: Color) -> void:
	nome = nome_
	cor = cor_
	queue_redraw()


func _draw() -> void:
	var e := minf(size.x, size.y) / 24.0
	draw_set_transform((size - Vector2(24, 24) * e) / 2, 0, Vector2(e, e))
	for traco: Array in TRACOS.get(nome, []):
		match traco[0]:
			"l":
				var pts := _pontos(traco)
				draw_polyline(pts, cor, 2.0, true)
				for p in pts:
					draw_circle(p, 1.0, cor)
			"p":
				draw_colored_polygon(_pontos(traco), cor)
			"c":
				draw_arc(Vector2(traco[1], traco[2]), traco[3], 0, TAU, 40, cor, 2.0, true)
			"o":
				draw_circle(Vector2(traco[1], traco[2]), traco[3], cor)
			"a":
				draw_arc(Vector2(traco[1], traco[2]), traco[3], deg_to_rad(traco[4]), deg_to_rad(traco[5]), 24, cor, 2.0, true)


static func _pontos(traco: Array) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(1, traco.size(), 2):
		pts.append(Vector2(traco[i], traco[i + 1]))
	return pts
