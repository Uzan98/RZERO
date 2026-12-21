extends Node
## Roteiro automático: joga o postinho e salva capturas de cada tela.
##   xvfb-run -a godot --path . --audio-driver Dummy res://testes/capturas.tscn -- <pasta> [aparelho] [texto]
## aparelho: "comum" (sem recortes), "iphone" (Dynamic Island: 59 em cima, 34 embaixo)
## ou "ipad" (24 em cima, 20 embaixo). Use --resolution com a proporção do aparelho.
## texto: índice em Tema.FATORES_TEXTO (0 a 3; 1 = padrão).

var pasta := "user://capturas"
var cena: Node


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		pasta = args[0]
	DirAccess.make_dir_recursive_absolute(pasta)
	var aparelho: String = args[1] if args.size() > 1 else "comum"
	Tema.seguras_simuladas = {"iphone": Vector4(0, 59, 0, 34), "ipad": Vector4(0, 24, 0, 20)}.get(aparelho, Vector4.ZERO)
	Jogo.mudar_tamanho_texto(int(args[2]) if args.size() > 2 else 1)
	Jogo.reiniciar()
	Jogo.moedas = 200
	Jogo.comprar("eletrocardiografo")
	Jogo.comprar("oximetro")
	cena = load("res://cenas/postinho.tscn").instantiate()
	add_child(cena)
	await _rodar()
	get_tree().quit()


func _esperar(seg: float) -> void:
	await get_tree().create_timer(seg).timeout


func _foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [pasta, nome])
	print("captura: ", nome)


func _rodar() -> void:
	await _esperar(0.6)
	await _foto("1-chegando")
	while cena.fase != "esperando":
		await _esperar(0.2)
	cena.jogador.andar_para(cena.ponto("perto_paciente"))
	await _esperar(1.6)
	await _foto("2-perto-do-paciente")

	cena.atender()
	await _esperar(0.3)
	var ui: AtendimentoUI = cena._tela
	for id in ["caracterizar-dor", "inicio-dor"]:
		ui._executar(id)
	await _esperar(0.2)
	await _foto("3-anamnese")
	ui.aba = "exame_fisico"
	ui._executar("sinais-vitais")
	ui.aba = "exames"
	ui._executar("ecg")
	ui._desenhar_acoes()
	await _esperar(0.3)
	await _foto("4-ecg")
	ui.aba = "medidas"
	ui._executar("aas")
	ui._executar("nitrato")
	ui._desenhar_acoes()
	await _esperar(0.2)
	ui._destino("samu")
	await _esperar(0.2)
	await _foto("5-conduta")
	ui._destino("samu")
	await _esperar(2.2)
	await _foto("6-resultado")
	var res: ResultadoUI = cena._tela
	var rol_res: ScrollContainer = res.get_child(0)
	rol_res.scroll_vertical = 520
	await _esperar(0.2)
	await _foto("6b-resultado-meio")
	rol_res.scroll_vertical = 100000
	await _esperar(0.2)
	await _foto("6c-resultado-fim")
	print("nota: ", res.r.nota, " estrelas: ", res.r.estrelas)
	res.fechou.emit()
	await _esperar(0.3)
	cena._abrir_loja()
	await _esperar(0.3)
	await _foto("7-loja")
	cena._abrir_ajustes()
	await _esperar(0.3)
	await _foto("7b-ajustes")
	cena._fechar()
	while cena.fase != "fim":
		await _esperar(0.2)
	await _foto("8-fim-do-dia")
	print("moedas: ", Jogo.moedas, " xp: ", Jogo.xp, " dia: ", Jogo.dia)
