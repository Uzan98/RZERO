extends Node
## Autoload "Conteudo": carrega os JSON de res://content uma vez.
## Conteúdo com problema fica de fora e vira erro no log e nos testes.

const PASTA_CASOS := "res://content/casos/"

var casos: Array[Dictionary] = []
var melhorias: Array = []
var cenas: Array = []
var elenco: Dictionary = {}


func _init() -> void:
	for arquivo in DirAccess.get_files_at(PASTA_CASOS):
		if arquivo.ends_with(".json"):
			_carregar_caso(PASTA_CASOS + arquivo)
	melhorias = ler_json("res://content/melhorias.json")
	var historia: Dictionary = ler_json("res://content/historia/ato1.json")
	elenco = historia.elenco
	cenas = historia.cenas


func caso(id: String) -> Dictionary:
	for c in casos:
		if c.id == id:
			return c
	return {}


func melhoria(id: String) -> Dictionary:
	for m: Dictionary in melhorias:
		if m.id == id:
			return m
	return {}


## Cena da história para este plantão (1, 2, 3…) e momento ("antes" ou "depois").
func cena(plantao: int, momento: String) -> Dictionary:
	for c: Dictionary in cenas:
		if int(c.plantao) == plantao and c.momento == momento:
			return c
	return {}


static func ler_json(caminho: String) -> Variant:
	var dados: Variant = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	if dados == null:
		push_error("JSON inválido: " + caminho)
	return dados


func _carregar_caso(caminho: String) -> void:
	var c: Variant = ler_json(caminho)
	if c == null:
		return
	var problemas := Validador.caso(c)
	if problemas.is_empty():
		casos.append(c)
	else:
		push_error("%s: %s" % [caminho, "; ".join(problemas)])
