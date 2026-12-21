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
## Índice em Tema.FATORES_TEXTO (1 = padrão).
var tamanho_texto := 1
var vibracao_ligada := true
## O jogador pode reduzir o movimento mesmo com o "Reduzir Movimento" do sistema desligado.
var movimento_reduzido_forcado := false

const PRECOS := {"oximetro": 40, "glicosimetro": 35, "eletrocardiografo": 120}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	carregar()
	_aplicar_texto()


## Ao sair do app (Home, ligação, troca de app) o jogo salva e pausa; ao voltar,
## continua exatamente onde estava. Na versão de navegador, perder o foco só salva.
func _notification(o: int) -> void:
	match o:
		NOTIFICATION_APPLICATION_PAUSED:
			salvar()
			get_tree().paused = true
		NOTIFICATION_APPLICATION_RESUMED:
			get_tree().paused = false
		NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_WM_CLOSE_REQUEST:
			salvar()


## Verdadeiro se o jogador pediu menos movimento aqui ou no sistema
## (Acessibilidade > Movimento > Reduzir Movimento). O sistema responde -1
## quando não sabe informar; nesse caso vale só a escolha do jogo.
func movimento_reduzido() -> bool:
	return movimento_reduzido_forcado or DisplayServer.accessibility_should_reduce_animation() == 1


func movimento_reduzido_pelo_sistema() -> bool:
	return DisplayServer.accessibility_should_reduce_animation() == 1


func mudar_tamanho_texto(indice: int) -> void:
	tamanho_texto = clampi(indice, 0, Tema.FATORES_TEXTO.size() - 1)
	_aplicar_texto()
	salvar()


func _aplicar_texto() -> void:
	tamanho_texto = clampi(tamanho_texto, 0, Tema.FATORES_TEXTO.size() - 1)
	Tema.mudar_fator_texto(Tema.FATORES_TEXTO[tamanho_texto])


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
		"tamanho_texto": tamanho_texto, "vibracao_ligada": vibracao_ligada,
		"movimento_reduzido": movimento_reduzido_forcado,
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
	tamanho_texto = int(dados.get("tamanho_texto", tamanho_texto))
	vibracao_ligada = bool(dados.get("vibracao_ligada", vibracao_ligada))
	movimento_reduzido_forcado = bool(dados.get("movimento_reduzido", movimento_reduzido_forcado))


func reiniciar() -> void:
	dia = 1
	xp = 0
	moedas = 30
	reputacao = 10
	equipamentos = ["esfigmomanometro"]
	melhores = {}
	salvar()
	mudou.emit()
