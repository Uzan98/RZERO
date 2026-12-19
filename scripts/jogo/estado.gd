extends Node
## Estado global do jogo (autoload "Jogo"): carreira, economia e salvamento.

signal mudou

const ARQUIVO := "user://save.json"
const VERSAO := 1

var dia := 1
var xp := 0
var moedas := 30
var reputacao := 10
var unidade := "postinho"
## Começa só com o esfigmomanômetro; os outros se compram com moedas.
var equipamentos: Array = ["esfigmomanometro"]
## id do caso -> melhor nota
var melhores: Dictionary = {}
var som_ligado := true

const PRECOS := {"oximetro": 40, "glicosimetro": 35, "eletrocardiografo": 120}


func _ready() -> void:
	carregar()


func tem(equipamento: String) -> bool:
	return equipamentos.has(equipamento)


func registrar_resultado(caso_id: String, r: Dictionary) -> void:
	xp += int(r.xp)
	moedas += int(r.moedas)
	reputacao = clampi(reputacao + int(r.reputacao), 0, 100)
	melhores[caso_id] = maxi(int(melhores.get(caso_id, 0)), int(r.nota))
	salvar()
	mudou.emit()


func comprar(equipamento: String) -> bool:
	var preco: int = PRECOS.get(equipamento, -1)
	if preco < 0 or tem(equipamento) or moedas < preco:
		return false
	moedas -= preco
	equipamentos.append(equipamento)
	salvar()
	mudou.emit()
	return true


func salvar() -> void:
	var dados := {
		"versao": VERSAO, "dia": dia, "xp": xp, "moedas": moedas, "reputacao": reputacao,
		"unidade": unidade, "equipamentos": equipamentos, "melhores": melhores, "som_ligado": som_ligado,
	}
	var f := FileAccess.open(ARQUIVO, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(dados))


func carregar() -> void:
	if not FileAccess.file_exists(ARQUIVO):
		return
	var dados = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
	if typeof(dados) != TYPE_DICTIONARY:
		return
	dia = int(dados.get("dia", dia))
	xp = int(dados.get("xp", xp))
	moedas = int(dados.get("moedas", moedas))
	reputacao = int(dados.get("reputacao", reputacao))
	unidade = dados.get("unidade", unidade)
	equipamentos = dados.get("equipamentos", equipamentos)
	melhores = dados.get("melhores", melhores)
	som_ligado = bool(dados.get("som_ligado", som_ligado))


func reiniciar() -> void:
	dia = 1
	xp = 0
	moedas = 30
	reputacao = 10
	equipamentos = ["esfigmomanometro"]
	melhores = {}
	salvar()
	mudou.emit()
