extends Node
## Autoload "Progresso": o que fica salvo no aparelho e as preferências.

signal preferencias_mudaram

const ARQUIVO := "user://rzero.json"
const VERSAO := 1
const XP_POR_PONTO := 0.1
const PLANTOES_ANTES_DO_DESCANSO := 3
const TITULOS := [
	[0, "Interno perdido"], [150, "Interno"], [500, "Interno de confiança"],
	[1100, "Doutorando"], [2000, "Formado"], [3200, "R1"],
]

var xp := 0
var plantoes := 0
## Plantões da história já cumpridos; o plantão do dia não conta.
var capitulo := 0
var recorde := 0
var sequencia := 0
var ultimo_dia := 0
var plantoes_hoje := 0
var dia_do_plantao_do_dia := 0
var resultado_do_dia := ""
var caderno := Caderno.new()
var escolhas: Dictionary = {}
## Explicações de primeira vez que já apareceram.
var dicas: Dictionary = {}
## Plantão interrompido, para continuar depois; vazio se não houver.
var em_andamento: Dictionary = {}

var som := true
var vibracao := true
var menos_movimento := false
var tamanho_texto := 1

## Testes desligam para não tocar no arquivo do jogador.
var gravar := true


func _ready() -> void:
	carregar()


func _notification(o_que: int) -> void:
	if o_que in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST]:
		salvar()


func movimento_reduzido() -> bool:
	return menos_movimento or DisplayServer.accessibility_should_reduce_animation() == 1


func mudar_preferencia(nome: String, valor: Variant) -> void:
	set(nome, valor)
	salvar()
	preferencias_mudaram.emit()


# ------------------------------------------------------------------ carreira

func titulo() -> String:
	return TITULOS[_nivel()][1]


## {"atual", "alvo", "proximo"}: quanto falta para o próximo título.
func avanco() -> Dictionary:
	var n := _nivel()
	if n == TITULOS.size() - 1:
		return {"atual": 1, "alvo": 1, "proximo": ""}
	return {"atual": xp - TITULOS[n][0], "alvo": TITULOS[n + 1][0] - TITULOS[n][0], "proximo": TITULOS[n + 1][1]}


func registrar_atendimento(r: Dictionary) -> void:
	caderno.registrar(r.caso, r.acertou, r.certeza, Calendario.hoje())


## Fecha o plantão e devolve o que mudou, para a tela de resumo.
func concluir(p: Plantao) -> Dictionary:
	var hoje := Calendario.hoje()
	var antes := {"titulo": titulo(), "recorde": recorde}
	var ganho := roundi(p.pontos * XP_POR_PONTO)
	xp += ganho
	plantoes += 1
	plantoes_hoje = plantoes_hoje + 1 if ultimo_dia == hoje else 1
	sequencia = Calendario.nova_sequencia(sequencia, ultimo_dia, hoje)
	ultimo_dia = hoje
	recorde = maxi(recorde, p.pontos)
	if p.do_dia:
		dia_do_plantao_do_dia = p.dia
		resultado_do_dia = Compartilhar.texto(p, p.dia)
	else:
		capitulo += 1
	em_andamento = {}
	salvar()
	return {
		"xp": ganho, "subiu": titulo() != antes.titulo, "titulo": titulo(),
		"novo_recorde": p.pontos > antes.recorde and antes.recorde > 0,
		"descansar": plantoes_hoje >= PLANTOES_ANTES_DO_DESCANSO,
	}


func ja_jogou_o_do_dia() -> bool:
	return dia_do_plantao_do_dia == Calendario.hoje()


func _nivel() -> int:
	var n := 0
	for i in TITULOS.size():
		if xp >= TITULOS[i][0]:
			n = i
	return n


# ------------------------------------------------------------------- arquivo

func salvar() -> void:
	if not gravar:
		return
	var dados := {
		"versao": VERSAO, "xp": xp, "plantoes": plantoes, "capitulo": capitulo, "recorde": recorde, "sequencia": sequencia,
		"ultimo_dia": ultimo_dia, "plantoes_hoje": plantoes_hoje,
		"dia_do_plantao_do_dia": dia_do_plantao_do_dia, "resultado_do_dia": resultado_do_dia,
		"caderno": caderno.fichas, "escolhas": escolhas, "dicas": dicas, "em_andamento": em_andamento,
		"som": som, "vibracao": vibracao, "menos_movimento": menos_movimento, "tamanho_texto": tamanho_texto,
	}
	# Grava ao lado e troca no fim: queda no meio da escrita não perde o jogo salvo.
	var temporario := ARQUIVO + ".novo"
	var f := FileAccess.open(temporario, FileAccess.WRITE)
	if f == null:
		push_error("Não foi possível salvar: %s" % error_string(FileAccess.get_open_error()))
		return
	f.store_string(JSON.stringify(dados))
	f.close()
	DirAccess.rename_absolute(temporario, ARQUIVO)


func carregar() -> void:
	if not gravar or not FileAccess.file_exists(ARQUIVO):
		return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
	if not d is Dictionary:
		push_warning("Jogo salvo ilegível; começando do zero.")
		return
	for campo: String in ["xp", "plantoes", "capitulo", "recorde", "sequencia", "ultimo_dia", "plantoes_hoje", "dia_do_plantao_do_dia", "tamanho_texto"]:
		set(campo, int(d.get(campo, get(campo))))
	for campo: String in ["resultado_do_dia", "escolhas", "dicas", "em_andamento", "som", "vibracao", "menos_movimento"]:
		set(campo, d.get(campo, get(campo)))
	caderno = Caderno.new()
	var fichas: Dictionary = d.get("caderno", {})
	for id: String in fichas:
		var ficha := {}
		for chave: String in fichas[id]:
			ficha[chave] = int(fichas[id][chave])
		caderno.fichas[id] = ficha


## Apaga o progresso e mantém as preferências.
func recomecar() -> void:
	xp = 0
	plantoes = 0
	capitulo = 0
	recorde = 0
	sequencia = 0
	ultimo_dia = 0
	plantoes_hoje = 0
	dia_do_plantao_do_dia = 0
	resultado_do_dia = ""
	caderno = Caderno.new()
	escolhas = {}
	dicas = {}
	em_andamento = {}
	salvar()
