# Revisão médica pendente

Os 10 casos estão em **rascunho**. Foram escritos por IA e passaram por uma segunda revisão, também de IA, que corrigiu 4 erros e 9 leituras injustas. Nenhum foi aprovado por médico. Para aprovar, confira o caso e mude `revisao` para `{"status": "aprovado", "revisor": "...", "data": "AAAA-MM-DD"}`.

## Pistas-isca (rascunho de 21/12/2026)

Achados verdadeiros que favorecem uma hipótese errada. Escritos por IA, **sem revisão médica**. Quem marcar a hipótese certa também acerta quando ela tem peso positivo. As fontes vieram do PubMed, lidas só no resumo; caso sem fonte depende do seu julgamento.

### Foi a feijoada (Infarto inferior)

| Pista | Achado | Pesa para | Explicação no jogo |
|---|---|---|---|
| O que comeu hoje? (mudou) | “Dois pratos de feijoada no almoço. Passei a tarde arrotando azedo, queimando até a garganta.” | Refluxo / gastrite +2 | Azedo que sobe depois de comer muito favorece refluxo. Mas quem tem refluxo também infarta: isso não dispensa o ECG. |
| Já sentiu isso antes? (nova) | “Azia eu tenho há anos, sempre que exagero. Tomo omeprazol quando lembro. Hoje tá mais forte.” | Refluxo / gastrite +2 | Azia antiga favorece refluxo. O perigo é parar aí: dor mais forte que a de costume pede ECG, mesmo em quem já tem azia. |
| Mais alguém passou mal? (nova) | “Minha mulher comeu igual e tá ótima.” | nada (neutra) | Isso só enfraquece comida estragada, que nem está na lista. Não separa infarto de refluxo. |

**Decidir:** Azia antiga e arroto azedo pesam 2 para refluxo e 0 para infarto. Concorda?

**Fonte:** História e exame sozinhos não confirmam nem excluem síndrome coronariana: [Fanaroff 2015](https://doi.org/10.1001/jama.2015.12735)

### O brigadeiro da madrinha (Anafilaxia)

| Pista | Achado | Pesa para | Explicação no jogo |
|---|---|---|---|
| Alergias e doenças (mudou) | “Tenho asma desde criança. Esse mês usei a bombinha quase todo dia.” | Crise de asma +2, Anafilaxia +1 | Asma descontrolada favorece crise de asma. Ela também aumenta o risco de anafilaxia grave, então não encerre a busca aqui. |
| Já teve placas assim antes? (nova) | “Já, duas vezes. Só placa e coceira. Tomei antialérgico e no outro dia tinha sumido.” | Urticária aguda +2 | Crises antigas só de pele favorecem urticária. Mas reação leve no passado não garante que a de hoje também seja. |

**Decidir:** Crises antigas só de pele favorecem urticária, ou o certo seria "não muda nada"?

### O cachorro-quente da festa (Cetoacidose diabética)

| Pista | Achado | Pesa para | Explicação no jogo |
|---|---|---|---|
| Alguém em casa esteve doente? (nova) | “Minha irmã pegou uma virose essa semana. Vomitou dois dias e melhorou.” | Gastroenterite +2 | Contato com virose favorece gastroenterite. Só que infecção também é gatilho de cetoacidose: ter uma não exclui a outra. |
| Hemograma (mudou) | Leucócitos 14.900/mm³, sem desvio importante. Hematócrito 51%. | Apendicite aguda +2, Cetoacidose diabética +1 | Leucócito alto com dor na barriga lembra apendicite. Mas a própria cetoacidose sobe os leucócitos sem infecção, e o hematócrito mostra que ele está seco. |

Texto final de "Gastroenterite": A virose da irmã enganou, mas faltaram diarreia e febre. E gastroenterite não faz ninguém perder sete quilos em um mês.

**Decidir:** O leucócito alto era neutro. Agora pesa 2 para apendicite e 1 para cetoacidose. Justo?

**Fonte:** Leucocitose é comum na cetoacidose e reflete mais a gravidade do que infecção (crianças e jovens, 247 internações): [Flood 2001](https://doi.org/10.1053/ajem.2001.24473)

### Igual ao meu irmão (Dissecção de aorta)

| Pista | Achado | Pesa para | Explicação no jogo |
|---|---|---|---|
| Doenças e hábitos (mudou) | “Pressão alta faz trinta anos, larguei o remédio. Fumo desde os quinze. Meu irmão morreu do coração aos cinquenta.” | Infarto sem supra +2, Dissecção de aorta +1 | Cigarro e morte cedo na família pesam para infarto. Mas pressão alta sem controle é o principal risco da dissecção, e ninguém disse do que o irmão morreu. |
| Troponina (mudou) | 31 ng/L (referência: até 14). | Infarto sem supra +2 | Troponina alta favorece infarto, mas mede dano no músculo, não a causa. Ela também sobe na dissecção, e aqui empurra você para a heparina. |

**Decidir:** Troponina de 31 pesa 2 para infarto e 0 para dissecção, embora também suba nela. Dou 1 para a dissecção?

**Fonte:** 27% das síndromes aórticas agudas tinham ECG que imitava coronariana: [Biagini 2007](https://doi.org/10.1016/j.amjcard.2007.04.044). Diagnóstico perdido em 16 de 98; em 7 a suspeita inicial era coronariana: [Schönbeck 2025](https://doi.org/10.1186/s12873-025-01404-8)

### É cólica, já passa (Gravidez ectópica rota)

| Pista | Achado | Pesa para | Explicação no jogo |
|---|---|---|---|
| Já fez ultrassom antes? (nova) | “Faz dois meses. Deu um cisto de quatro centímetros no ovário direito. Mandaram só acompanhar.” | Cisto ovariano roto +2 | Cisto conhecido do mesmo lado da dor favorece cisto roto. Mas ele não exclui gravidez: o beta-hCG continua obrigatório. |
| Palpar o abdome (mudou) | Dor maior embaixo e à direita, no ponto de McBurney, com dor ao soltar a mão. | Apendicite aguda +2, Gravidez ectópica rota +1, Cisto ovariano roto +1 | Esse ponto lembra apendicite. Mas sangue de trompa ou de cisto irrita o peritônio do mesmo jeito: o exame diz que é grave, não de onde veio. |

**Decidir:** A palpação era neutra. Agora a dor em McBurney favorece apendicite (2), com ectópica e cisto em 1. Combina com uma ectópica à direita?

### Cadê o Antônio? (Hipoglicemia)

| Pista | Achado | Pesa para | Explicação no jogo |
|---|---|---|---|
| Já teve derrame ou convulsão? (mudou) | A neta conta: “Convulsão, nunca. Ano passado a boca entortou e voltou em uma hora. Falaram em princípio de derrame.” | AVC isquêmico +2, Estado pós-convulsivo -1 | Um ataque isquêmico transitório antes favorece AVC agora. Mas quem tem risco de AVC também toma remédio que derruba a glicemia. Meça. |

**Decidir:** O possível ataque isquêmico de um ano atrás muda alguma conduta?

**Fonte:** Hipoglicemia deve ser lembrada em toda suspeita de AVC: [Huff 2002](https://doi.org/10.1016/s0733-8627(02)00012-3)

### Deu um estalo no supino (Hemorragia subaracnóidea)

| Pista | Achado | Pesa para | Explicação no jogo |
|---|---|---|---|
| Doenças e hábitos (mudou) | “Pressão alta, mas larguei o remédio. Fumo um maço por dia.” | Crise hipertensiva +2, Hemorragia subaracnóidea +1 | Largar o remédio favorece crise hipertensiva. Mas cigarro e pressão alta também são risco para um aneurisma romper. |
| O que veio junto com a dor? (nova) | “Vomitei duas vezes e a luz tá me matando. Nas minhas crises também é assim.” | Enxaqueca +2, Hemorragia subaracnóidea +1, Meningite bacteriana +1 | Vômito e fotofobia são a cara da enxaqueca. Mas sangue ou pus na meninge dão os dois: pergunte como a dor começou. |

**Decidir:** Fotofobia e vômito: 2 para enxaqueca e 1 para hemorragia e meningite. A proporção está boa?

**Fonte:** Relato de caso de hemorragia com vômito e fotofobia tratada como enxaqueca: [Rasyid 2022](https://doi.org/10.1016/j.radcr.2021.12.015)

### Eu vou morrer aqui (Crise de pânico)

| Pista | Achado | Pesa para | Explicação no jogo |
|---|---|---|---|
| Como começou? (mudou) | “Do nada, na fila do mercado. O coração disparou de uma vez, como se ligassem um botão. Em dez minutos tava no pior.” | Taquicardia supraventricular +2, Crise de pânico +1 | Coração que dispara de uma vez favorece taquicardia supraventricular. Pânico também surge do nada e atinge o pico em minutos: falta o ECG. |
| Como é a falta de ar? (nova) | “O ar não entra até o fundo. E dá uma pontada do lado quando eu puxo.” | Embolia pulmonar +2, Crise de pânico +1 | Pontada ao respirar obriga a pensar em embolia, mas quem hiperventila também sente. O que decide é a probabilidade clínica. |

**Decidir:** A pontada ao respirar muda a probabilidade baixa de embolia a ponto de a conduta com D-dímero ficar errada?

**Fonte:** 67% de 107 pacientes com taquicardia supraventricular preenchiam critério de pânico: [Lessmeier 1997](https://pubmed.ncbi.nlm.nih.gov/9066458/). Dor ao respirar no pronto-socorro: 5,3% tinham embolia: [Hogg 2005](https://doi.org/10.1016/j.annemergmed.2005.03.018)

### Quem soltou as vacas? (Sepse de foco urinário)

| Pista | Achado | Pesa para | Explicação no jogo |
|---|---|---|---|
| Como andava a memória dele? (nova) | A filha conta: “Faz uns dois anos que repete história e esquece panela no fogo. Mas se vira sozinho.” | Demência avançando +2 | Esquecimento de anos favorece demência. E é ela o maior risco para delirium: memória ruim antes não explica a piora de agora. |
| Auscultar os pulmões (mudou) | Estertores finos na base direita, mais fracos depois que ele tosse. | Pneumonia com sepse +2 | Estertor de um lado, com saturação de 93%, favorece pneumonia. Mas pulmão mal aberto de quem ficou deitado faz igual: procure outro foco. |
| Tosse, catarro ou engasgo? (**saiu**) | A filha conta: “Não tossiu nenhuma vez. Come sozinho e não engasga.” | | |

Texto final de "Demência avançando": Demência leva meses ou anos. Ele esquecia coisas, mas jogava truco no domingo e trocou tudo em um dia: isso é delirium, e delirium tem causa.

Texto final de "Pneumonia com sepse": A saturação de 93% e o estertor puxavam para o pulmão, mas a bexiga cheia e o flanco dolorido mostraram outro foco. A sepse sozinha já acelera a respiração.

**Decidir:** O estertor em uma base era neutro. Agora favorece pneumonia, e o antibiótico inicial precisaria cobrir pulmão?

### Todo mundo disse que era ansiedade (Embolia pulmonar)

| Pista | Achado | Pesa para | Explicação no jogo |
|---|---|---|---|
| Anda muito estressada? (mudou) | “Fim de semestre, né? Já tive duas crises de ansiedade este ano, com falta de ar e formigamento.” | Crise de ansiedade +2 | Crise anterior favorece ansiedade. Mas ela não explica 91% de saturação, e quem é ansiosa também pode ter embolia. |

**Decidir:** As duas crises de ansiedade deste ano pesam 2 para ansiedade. Bom?

## Confirmar no texto original da diretriz
Os sites das diretrizes não abriram durante a escrita; estes pontos vieram de resumos.

| Caso | Ponto |
|---|---|
| iam-inferior | Clopidogrel com trombolítico: 300 mg até 75 anos, 75 mg acima, mais enoxaparina; trombolítico se a angioplastia passar de 120 min |
| tep | Heparina de baixo peso como primeira escolha; anticoagulante oral como "aceitável" com ventrículo direito dilatado |
| sepse-urinaria | Pressão média mínima de 60 a 65 no idoso; 30 mL/kg de soro; noradrenalina em veia periférica |
| cetoacidose | Potássio abaixo de 3,5 adia a insulina; bicarbonato só com pH até 7,0; insulina subcutânea como "aceitável" |
| hsa | Limite de pressão antes do tratamento do aneurisma; tomografia normal em até 6 h só vale com exame neurológico normal |

## Condutas reescritas em 21/12/2026
Os textos dos 10 casos foram igualados em tamanho, porque a mais longa era sempre a certa. Nenhuma mudou de classificação. O que saiu do botão foi para o `porque`: confira se o botão, lido sozinho, ainda está correto.

| Caso | O que saiu do texto da conduta ideal |
|---|---|
| anafilaxia | "lateral" da coxa; repetir em 5 min |
| cetoacidose | repor o potássio; buscar o gatilho |
| disseccao | "sem AAS nem heparina" |
| ectopica | tipagem com fator Rh |
| hipoglicemia | repetir a glicemia em 15 min |
| hsa | avisar a neurocirurgia |
| iam-inferior | V3R; "sem nitrato"; limite de 120 min |
| panico | afastar arritmia; D-dímero se FC acima de 100 |
| sepse-urinaria | 30 mL/kg, reavaliando |
| tep | "de baixo peso" |

## Julgamento clínico
| Caso | Pergunta |
|---|---|
| disseccao | Betabloqueador com sopro de insuficiência aórtica: a ressalva "ação curta, titular devagar" basta? |
| hipoglicemia | Glucagon na sulfonilureia merece "aceitável"? |
| panico | D-dímero por FC acima de 100; benzodiazepínico em dose única como "aceitável" |
| ectopica | Imunoglobulina anti-D no início da gestação: qual a norma brasileira? |

## O hospital
O Santa Aurora tem laboratório básico, ECG, raio-X, ultrassom à beira-leito, cirurgia geral e sangue. **Não tem tomógrafo.** As condutas dependem disso.
