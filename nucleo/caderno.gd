class_name Caderno
extends RefCounted
## O que o jogador sabe de cada doença, com repetição espaçada.
## Dias são inteiros contados desde 1970 (ver Calendario.hoje).

const DOMINIO_MAXIMO := 5
## Dias até a próxima revisão, por nível de domínio.
const INTERVALOS := [0, 1, 3, 7, 16, 35]

var fichas: Dictionary = {}


func ficha(id: String) -> Dictionary:
	return fichas.get(id, {"dominio": 0, "proxima": 0, "vistas": 0, "acertos": 0})


func conhece(id: String) -> bool:
	return fichas.has(id)


## Registra um atendimento. Certeza alta e certa sobe dois níveis;
## qualquer erro derruba o domínio e traz a doença de volta amanhã.
func registrar(id: String, acertou: bool, certeza: int, hoje: int) -> Dictionary:
	var f := ficha(id).duplicate()
	f.vistas += 1
	if acertou:
		f.acertos += 1
		var salto := 2 if certeza == Atendimento.Certeza.CERTEZA else 1
		f.dominio = mini(f.dominio + salto, DOMINIO_MAXIMO)
		f.proxima = hoje + INTERVALOS[f.dominio]
	else:
		f.dominio = maxi(f.dominio - 2, 0)
		f.proxima = hoje + 1
	fichas[id] = f
	return f


## Pergunta relâmpago: não mexe no domínio, só adia ou antecipa a revisão.
func revisar(id: String, acertou: bool, hoje: int) -> void:
	if not conhece(id):
		return
	var f: Dictionary = fichas[id]
	f.proxima = hoje + (maxi(1, INTERVALOS[f.dominio]) if acertou else 0)


func vencidas(hoje: int) -> Array[String]:
	var ids: Array[String] = []
	for id: String in fichas:
		if fichas[id].proxima <= hoje:
			ids.append(id)
	ids.sort_custom(func(a: String, b: String) -> bool: return fichas[a].proxima < fichas[b].proxima)
	return ids


func dominadas() -> int:
	return fichas.values().filter(func(f: Dictionary) -> bool: return f.dominio >= DOMINIO_MAXIMO).size()
