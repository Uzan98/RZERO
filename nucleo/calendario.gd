class_name Calendario
extends RefCounted
## Dias corridos no fuso do aparelho e a sequência com folga.

const DIA := 86400
## Um dia sem jogar não quebra a sequência.
const FOLGA := 2


static func hoje() -> int:
	var fuso: int = Time.get_time_zone_from_system().bias * 60
	return floori((Time.get_unix_time_from_system() + fuso) / DIA)


## Data igual ou anterior à última jogada não soma: voltar o relógio não rende.
static func nova_sequencia(sequencia: int, ultimo_dia: int, dia: int) -> int:
	if sequencia == 0 or dia - ultimo_dia > FOLGA:
		return 1
	return sequencia if dia <= ultimo_dia else sequencia + 1
