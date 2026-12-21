class_name Compartilhar
extends RefCounted
## Texto do plantão do dia para colar numa conversa, sem entregar os diagnósticos.

const ESTREIA := 20808  ## 21/12/2026, o plantão nº 1
const SIMBOLOS := {3: "🟩", 2: "🟨", 1: "⬜"}


static func numero(dia: int) -> int:
	return maxi(1, dia - ESTREIA + 1)


static func texto(p: Plantao, dia: int) -> String:
	var linha := ""
	for i in p.casos.size():
		if i >= p.resultados.size():
			linha += "⬛"
		elif p.resultados[i].acertou:
			linha += SIMBOLOS[int(p.resultados[i].certeza)]
		else:
			linha += "🟥"
	return "RZERO · plantão do dia nº %d\n%s  %d pontos\n🟩 certeza  🟨 provável  ⬜ palpite  🟥 errei" % [numero(dia), linha, p.pontos]
