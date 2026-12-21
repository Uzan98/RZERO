class_name TelaPassagem
extends Tela
## Passagem de plantão: a Dra. Helena cobra doenças já vistas (repetição espaçada).
## Emite quantas o jogador acertou.

const MAXIMO := 3

var _perguntas: Array[Dictionary] = []
var _i := 0
var _certas := 0
var _folha: Folha


## Perguntas de doenças já vistas que não caem hoje; vazio se não há o que revisar.
static func sortear(rng: RandomNumberGenerator, casos_de_hoje: Array[String]) -> Array[Dictionary]:
	var saida: Array[Dictionary] = []
	for id in Progresso.caderno.para_perguntar(Calendario.hoje(), casos_de_hoje).slice(0, MAXIMO):
		var caso := Conteudo.caso(id)
		if not caso.is_empty():
			var q: Dictionary = caso.relampago[rng.randi() % caso.relampago.size()].duplicate()
			q.caso = id
			saida.append(q)
	return saida


func _init(perguntas: Array[Dictionary]) -> void:
	_perguntas = perguntas


func montar() -> void:
	palco.mostrar("res://arte/elenco/helena.webp")
	palco.perigo = 0.0
	_folha = Folha.new(0.72)
	add_child(_folha)
	_perguntar()


func _process(_delta: float) -> void:
	palco.topo = Tema.bordas(self).y + 14
	palco.piso = size.y - _folha.altura


func _perguntar() -> void:
	if _i >= _perguntas.size():
		terminou.emit(_certas)
		return
	var q := _perguntas[_i]
	var c := _folha.limpar()
	c.add_child(Tema.rotulo("Passagem de plantão  %d de %d" % [_i + 1, _perguntas.size()], Tema.T_NOTA, Tema.AMBAR, "negrito"))
	c.add_child(Tema.paragrafo(q.pergunta, Tema.T_SUBTITULO, Tema.CREME, "titulo"))
	for j in q.opcoes.size():
		c.add_child(Botao.criar(q.opcoes[j], _responder.bind(j), "secundario", "", "", false).som(""))


func _responder(j: int) -> void:
	var q := _perguntas[_i]
	var acertou: bool = j == int(q.certa)
	_certas += int(acertou)
	Progresso.caderno.revisar(q.caso, acertou, Calendario.hoje())
	Som.tocar("coin-collect" if acertou else "error-soft-thud")
	if not acertou:
		palco.tremer(0.4)
	var c := _folha.limpar()
	var fila := Tema.linha(7)
	var cor := Tema.VERDE if acertou else Tema.CORAL
	fila.add_child(Icone.criar("certo" if acertou else "errado", 20, cor))
	fila.add_child(Tema.paragrafo("Isso." if acertou else "Não. Era: %s" % q.opcoes[int(q.certa)], Tema.T_SUBTITULO, cor, "titulo"))
	c.add_child(fila)
	c.add_child(Tema.paragrafo(q.porque))
	_folha.acao(Botao.criar("Continuar", _seguir, "primario"))
	tocar_para_seguir(_seguir)


func _seguir() -> void:
	parar_de_seguir()
	_i += 1
	_perguntar()
