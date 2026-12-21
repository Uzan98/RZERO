extends Node
## Autoload "Progresso": o que fica salvo no aparelho e as preferências.

signal preferencias_mudaram

const COPIA := ".anterior"
const VERSAO := 1
const XP_POR_PONTO := 0.1
## Quantas apostas ficam guardadas para o boletim de calibração.
const APOSTAS_GUARDADAS := 40
## Data salva mais à frente que isto só pode ser relógio que estava errado.
const DIAS_DE_TOLERANCIA := 2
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
## Plantão cuja cena "depois" ainda não foi vista; 0 se nenhuma.
var cena_pendente := 0
## Últimas apostas: [certeza, acertou].
var apostas: Array = []

var som := true
var musica := true
var vibracao := true
var menos_movimento := false
var tamanho_texto := 1

## Testes desligam para não tocar no arquivo do jogador.
var gravar := true
var arquivo := "user://rzero.json"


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


## Guarda o atendimento no caderno e nas apostas. Devolve o carimbo que ele ganha no resumo
## ("nova", "subiu", "dominada") ou "".
func registrar_atendimento(r: Dictionary) -> String:
	var antes: int = caderno.ficha(r.caso).dominio
	var depois := caderno.registrar(r.caso, r.acertou, r.certeza, Calendario.hoje())
	apostas.append([int(r.certeza), bool(r.acertou)])
	apostas = apostas.slice(-APOSTAS_GUARDADAS)
	return Caderno.carimbo(antes, depois)


## Salva o plantão no ponto exato em que está, inclusive no meio de um paciente.
func guardar(p: Plantao) -> void:
	em_andamento = p.para_dicionario()
	salvar()


## Fecha o plantão e devolve o que mudou, para a tela de resumo.
func concluir(p: Plantao) -> Dictionary:
	var hoje := Calendario.hoje()
	var antes := {"titulo": titulo(), "recorde": recorde}
	var ganho := roundi(p.pontos * XP_POR_PONTO)
	xp += ganho
	plantoes += 1
	plantoes_hoje = plantoes_hoje + 1 if ultimo_dia >= hoje else 1
	sequencia = Calendario.nova_sequencia(sequencia, ultimo_dia, hoje)
	ultimo_dia = maxi(ultimo_dia, hoje)
	recorde = maxi(recorde, p.pontos)
	if p.do_dia:
		dia_do_plantao_do_dia = p.dia
		resultado_do_dia = Compartilhar.texto(p, p.dia)
	else:
		capitulo += 1
		cena_pendente = capitulo
	em_andamento = {}
	salvar()
	return {
		"xp": ganho, "subiu": titulo() != antes.titulo, "titulo": titulo(),
		"novo_recorde": p.pontos > antes.recorde and antes.recorde > 0,
		"descansar": plantoes_hoje >= PLANTOES_ANTES_DO_DESCANSO,
	}


func ja_jogou_o_do_dia() -> bool:
	return dia_do_plantao_do_dia >= Calendario.hoje()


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
		"cena_pendente": cena_pendente, "apostas": apostas,
		"som": som, "musica": musica, "vibracao": vibracao, "menos_movimento": menos_movimento, "tamanho_texto": tamanho_texto,
	}
	# Grava ao lado e troca no fim, guardando a versão anterior: queda no meio não perde o jogo.
	var temporario := arquivo + ".novo"
	var f := FileAccess.open(temporario, FileAccess.WRITE)
	if f == null:
		push_error("Não foi possível salvar: %s" % error_string(FileAccess.get_open_error()))
		return
	f.store_string(JSON.stringify(dados))
	f.close()
	if _ler(arquivo) is Dictionary:
		DirAccess.rename_absolute(arquivo, arquivo + COPIA)
	DirAccess.rename_absolute(temporario, arquivo)


static func _ler(caminho: String) -> Variant:
	if not FileAccess.file_exists(caminho):
		return null
	var json := JSON.new()
	return json.data if json.parse(FileAccess.get_file_as_string(caminho)) == OK else null


func carregar() -> void:
	if not gravar:
		return
	var d: Variant = null
	for caminho: String in [arquivo, arquivo + COPIA]:
		d = _ler(caminho)
		if d is Dictionary:
			break
	if not d is Dictionary:
		return
	for campo: String in ["xp", "plantoes", "capitulo", "recorde", "sequencia", "ultimo_dia", "plantoes_hoje", "dia_do_plantao_do_dia", "tamanho_texto", "cena_pendente"]:
		set(campo, int(d.get(campo, get(campo))))
	for campo: String in ["resultado_do_dia", "escolhas", "dicas", "em_andamento", "som", "vibracao", "menos_movimento", "apostas"]:
		set(campo, d.get(campo, get(campo)))
	# Quem já jogava em silêncio antes de existir música continua em silêncio.
	musica = d.get("musica", som)
	caderno = Caderno.new()
	var fichas: Dictionary = d.get("caderno", {})
	for id: String in fichas:
		var ficha := {}
		for chave: String in fichas[id]:
			var v: Variant = fichas[id][chave]
			ficha[chave] = v.map(func(dia: Variant) -> int: return int(dia)) if v is Array else int(v)
		caderno.fichas[id] = ficha
	if not Plantao.valido(em_andamento):
		em_andamento = {}
	_acertar_relogio(Calendario.hoje())


## Se o relógio do aparelho estava adiantado e foi corrigido, as datas salvas voltam para hoje.
## Senão a sequência e o plantão do dia ficariam presos até a data errada chegar.
func _acertar_relogio(hoje: int) -> void:
	if ultimo_dia - hoje <= DIAS_DE_TOLERANCIA:
		return
	ultimo_dia = hoje
	dia_do_plantao_do_dia = mini(dia_do_plantao_do_dia, hoje)
	for f: Dictionary in caderno.fichas.values():
		f.proxima = mini(f.proxima, hoje + Caderno.INTERVALOS[f.dominio])
		f.retornos = []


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
	cena_pendente = 0
	apostas = []
	salvar()
