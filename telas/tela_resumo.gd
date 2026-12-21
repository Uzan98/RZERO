class_name TelaResumo
extends Tela
## Fim do plantão: pontos, o que foi visto, XP e o que volta para revisar.

const PRIMEIRO_CARIMBO := 0.7
const ENTRE_CARIMBOS := 0.28

var _plantao: Plantao
var _mudancas: Dictionary


func _init(plantao: Plantao, mudancas: Dictionary) -> void:
	_plantao = plantao
	_mudancas = mudancas


func montar() -> void:
	palco.mostrar("")
	palco.perigo = 0.0
	palco.escurecer(0.45)
	var fora := area_segura()
	var c := rolagem(fora)
	var completou := _plantao.completou()
	c.add_child(Tema.paragrafo("O sol nasceu na serra" if completou else "A Dra. Helena assumiu o plantão", Tema.T_APOIO, Tema.AMBAR, "negrito"))
	c.add_child(Tema.paragrafo("Plantão cumprido" if completou else "Fôlego zerado. Acontece com todo mundo", 30 if completou else 24, Tema.CREME, "titulo"))
	c.add_child(_numeros())
	c.add_child(_xp())
	for r in _plantao.resultados:
		c.add_child(_linha_do_caso(r))
	_bater_carimbos(c)
	if _mudancas.descansar:
		var cartao := Tema.cartao(Color("#33280f"), Color(Tema.AMBAR, 0.6))
		cartao.add_child(Tema.paragrafo("Três plantões hoje. A memória fixa enquanto você dorme: o melhor próximo passo é parar por aqui.", Tema.T_APOIO))
		c.add_child(cartao)
	if _plantao.do_dia:
		fora.add_child(_botao_copiar())
	fora.add_child(Botao.criar("Terminar", terminou.emit.bind(null), "primario", "seguir"))
	Som.tocar("success-celebrate" if completou else "notification-gentle-bell")
	if completou:
		confete(Tema.AMBAR, 70)


func voltar() -> bool:
	terminou.emit(null)
	return true


func _exit_tree() -> void:
	palco.escurecer(0.0)


func _numeros() -> Control:
	var fila := Tema.linha(8)
	var recorde := "Novo recorde" if _mudancas.novo_recorde else "pontos"
	for dado: Array in [
		[str(_plantao.pontos), recorde, Tema.AMBAR],
		["%d/%d" % [_plantao.diagnosticos_certos(), _plantao.casos.size()], "diagnósticos", Tema.VERDE],
		["×%d" % _maior_combo(), "maior combo", Tema.CREME],
	]:
		var cartao := PanelContainer.new()
		cartao.add_theme_stylebox_override("panel", Tema.caixa(Tema.CARTAO, 14, Color.TRANSPARENT, 0, Vector2(6, 8)))
		cartao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var c := Tema.coluna(-2)
		for texto: Array in [[dado[0], 26, dado[2], "titulo"], [dado[1], Tema.T_NOTA, Tema.SUAVE, "texto"]]:
			var l := Tema.rotulo(texto[0], texto[1], texto[2], texto[3], Tema.TETO_FIXO)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			c.add_child(l)
		cartao.add_child(c)
		fila.add_child(cartao)
	return fila


func _maior_combo() -> int:
	var maior := 0
	for r in _plantao.resultados:
		maior = maxi(maior, int(r.melhor_combo))
	return maior


func _xp() -> Control:
	var cartao := Tema.cartao()
	var c := Tema.coluna(6)
	var a := Progresso.avanco()
	if _mudancas.subiu:
		var promocao := Tema.linha(8)
		promocao.add_child(Tema.paragrafo("Agora você é %s" % _mudancas.titulo, Tema.T_SUBTITULO, Tema.AMBAR, "titulo"))
		promocao.add_child(Carimbo.new("titulo"))
		c.add_child(promocao)
	var fila := HFlowContainer.new()
	var ganho := Tema.rotulo("+%d XP" % _mudancas.xp, Tema.T_CORPO, Tema.CREME, "negrito")
	ganho.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila.add_child(ganho)
	if a.proximo != "":
		fila.add_child(Tema.rotulo("Próximo: %s" % a.proximo, Tema.T_NOTA, Tema.SUAVE))
	c.add_child(fila)
	var barra := BarraXP.new(0.0)
	c.add_child(barra)
	barra.ready.connect(func() -> void:
		barra.encher(maxf(0.0, float(a.atual - _mudancas.xp) / a.alvo), float(a.atual) / a.alvo)
		Som.tocar("xp-up"))
	cartao.add_child(c)
	return cartao


func _linha_do_caso(r: Dictionary) -> Control:
	var caso := Conteudo.caso(r.caso)
	var ficha := Progresso.caderno.ficha(r.caso)
	var dias: int = ficha.proxima - Calendario.hoje()
	var cartao := Tema.cartao(Tema.CARTAO, Color.TRANSPARENT, Vector2(12, 9))
	var fila := Tema.linha(10)
	fila.add_child(Icone.criar("certo" if r.acertou else "errado", 22, Tema.VERDE if r.acertou else Tema.CORAL))
	var textos := Tema.coluna(0)
	textos.add_child(Tema.paragrafo(Atendimento._por_id(caso.hipoteses, caso.diagnostico).nome, Tema.T_CORPO, Tema.CREME, "negrito"))
	textos.add_child(Tema.paragrafo("Volta %s" % ("amanhã" if dias <= 1 else "em %d dias" % dias), Tema.T_NOTA, Tema.SUAVE))
	fila.add_child(textos)
	var lado := Tema.coluna(3)
	lado.size_flags_horizontal = Control.SIZE_SHRINK_END
	lado.alignment = BoxContainer.ALIGNMENT_CENTER
	lado.add_child(FichaDoenca.Dominio.new(ficha.dominio))
	if r.get("carimbo", "") != "":
		lado.add_child(Carimbo.new(r.carimbo))
	fila.add_child(lado)
	cartao.add_child(fila)
	return cartao


## Um depois do outro, de cima para baixo.
func _bater_carimbos(c: Control) -> void:
	var espera := PRIMEIRO_CARIMBO
	for carimbo: Carimbo in c.find_children("*", "Carimbo", true, false):
		carimbo.bater(espera)
		espera += ENTRE_CARIMBOS


func _botao_copiar() -> Botao:
	var b := Botao.criar("Copiar resultado", func() -> void:
		DisplayServer.clipboard_set(Progresso.resultado_do_dia)
		flutuar("Copiado", Tema.VERDE, 0.7), "secundario", "copiar", "Para mandar no grupo, sem spoiler")
	return b
