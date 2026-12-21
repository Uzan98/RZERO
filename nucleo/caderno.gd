class_name Caderno
extends RefCounted
## O que o jogador sabe de cada doença, com repetição espaçada.
## Dias são inteiros contados desde 1970 (ver Calendario.hoje).

const DOMINIO_MAXIMO := 5
## Dias até a próxima revisão, por nível de domínio.
const INTERVALOS := [0, 1, 3, 7, 16, 35]

## Errar com Certeza faz a doença voltar nestes dias, mesmo que o jogador acerte no meio:
## é o erro que mais reaparece depois de uma semana (docs/pesquisa.md, seção 4).
const RETORNOS := [1, 3, 7]

var fichas: Dictionary = {}


func ficha(id: String) -> Dictionary:
	return fichas.get(id, {"dominio": 0, "proxima": 0, "vistas": 0, "acertos": 0, "retornos": [], "revista": 0})


func conhece(id: String) -> bool:
	return fichas.has(id)


## Registra um atendimento. Acerto só sobe o domínio de doença nova ou vencida: repetir
## no mesmo dia não ensina mais. Certeza certa sobe dois níveis; erro derruba e volta amanhã.
func registrar(id: String, acertou: bool, certeza: int, hoje: int) -> Dictionary:
	var f := ficha(id).duplicate()
	var com_certeza := certeza == Atendimento.Certeza.CERTEZA
	f.vistas += 1
	f.retornos = f.get("retornos", []).filter(func(dia: int) -> bool: return dia > hoje)
	if acertou:
		f.acertos += 1
		if f.proxima <= hoje:
			f.dominio = mini(f.dominio + (2 if com_certeza else 1), DOMINIO_MAXIMO)
			f.proxima = hoje + INTERVALOS[f.dominio]
		if not f.retornos.is_empty():
			f.proxima = mini(f.proxima, f.retornos[0])
	else:
		f.dominio = maxi(f.dominio - 2, 0)
		f.proxima = hoje + 1
		if com_certeza:
			f.retornos = RETORNOS.map(func(dias: int) -> int: return hoje + dias)
	fichas[id] = f
	return f


## O que mudou de `antes` (domínio) para `f` (ficha já registrada) e merece um carimbo.
static func carimbo(antes: int, f: Dictionary) -> String:
	if f.dominio >= DOMINIO_MAXIMO and antes < DOMINIO_MAXIMO:
		return "dominada"
	if f.vistas == 1:
		return "nova"
	return "subiu" if f.dominio > antes else ""


## Pergunta relâmpago: não mexe no domínio nem adia o paciente; errar o antecipa.
func revisar(id: String, acertou: bool, hoje: int) -> void:
	if not conhece(id):
		return
	var f: Dictionary = fichas[id]
	f.revista = hoje
	if not acertou:
		f.proxima = mini(f.proxima, hoje)


## Doenças para a passagem de plantão, da mais atrasada à mais em dia. Ficam de fora as já
## perguntadas hoje e as que caem no plantão, para a pergunta não entregar o paciente.
func para_perguntar(hoje: int, fora: Array[String]) -> Array[String]:
	var ids: Array[String] = []
	for id: String in fichas:
		if not fora.has(id) and int(fichas[id].get("revista", 0)) != hoje:
			ids.append(id)
	_por_data(ids)
	return ids


func vencidas(hoje: int) -> Array[String]:
	var ids: Array[String] = []
	for id: String in fichas:
		if fichas[id].proxima <= hoje:
			ids.append(id)
	_por_data(ids)
	return ids


func dominadas() -> int:
	return fichas.values().filter(func(f: Dictionary) -> bool: return f.dominio >= DOMINIO_MAXIMO).size()


func _por_data(ids: Array[String]) -> void:
	ids.sort_custom(func(a: String, b: String) -> bool: return fichas[a].proxima < fichas[b].proxima)
