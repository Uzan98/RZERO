# RZERO: economia, casa, progressão e modos

> Complementa as seções 4 e 5 do `docs/GDD.md`, segue `docs/historia.md` (E = episódio, V = visita) e o item 10 de `docs/pesquisa.md`.
> **Preços provisórios.** Foram calculados para o laço novo (2 ações a menos, acerto perto de 70 a 82%, ação que sobra valendo 40), que ainda não está no código. Quando ele entrar, rodar a simulação de novo e mexer só em `ESCALA` (seção 5).

**Regra que decide tudo:** bolsa vem de acerto e de domínio. Nunca de tempo de tela, de abrir o app ou de comparecer. Nada nela se compra com dinheiro real, e nenhum recurso de estudo fica atrás de compra.

## 1. A bolsa
**Nome:** bolsa, a mesma palavra da história ("a bolsa vai para um envelope"). O ícone é um **envelope** e o valor aparece só em número ("+64", "Custa 80"). Sem "R$" e sem centavos, para ninguém confundir com os pacotes pagos. O aluguel de Dona Iracema já vem descontado: não há conta a pagar nem saldo que diminui sozinho.
### Quanto entra
O resumo do plantão ganha um envelope com até 5 linhas. As linhas zeradas somem.

| Linha | Valor | Por quê |
|---|---|---|
| **Diagnóstico certo** | 4 por paciente | Acertar paga; aparecer, não |
| **Calibração** | certo: Palpite 6, Provável 12, Certeza 15 · errado: 0, −12, −24 | Mesmos pontos de corte do jogo: Provável compensa acima de 67%, Certeza acima de 80%. A soma da linha nunca fica abaixo de zero |
| **Conduta** | ideal 3, aceitável 1, perigosa 0 | Tratar também conta |
| **Caderno** | 8, 10, 12, 16 e 34 ao chegar pela primeira vez aos domínios 1, 2, 3, 4 e 5; 20 se já era 5, venceu e você manteve | Paga avanço, não repetição: 80 por doença, uma vez só |
| **Chefe** | 10 se o diagnóstico do caso-chefe estiver certo | Pico da noite |

- **Envelope de boas-vindas:** 40, uma única vez, ao fechar o primeiro plantão. Garante a primeira compra mesmo para quem errou tudo.
- **Fator do caso** (multiplica as linhas daquele paciente): inédito ou vencido no caderno vale 100%. Ainda não vencido, 50%: a pessoa não escolheu recebê-lo, mas já sabia. A linha Caderno só existe com fator 100%.
- **O que já foi ganho não sai.** O desconto por errar com certeza só atua dentro da linha Calibração daquele plantão. Se o envelope vier vazio, a frase é "Hoje rendeu estudo. O caderno marcou o que volta."
### Brechas e travas
| Brecha | Trava |
|---|---|
| Repetir o mesmo caso no dia | Um caso paga uma vez por dia |
| Escolher caso fácil (treino, código de amigo) | Em modo de lista escolhida, só paga caso inédito ou vencido |
| Errar de propósito para o caso voltar "vencido" | Cada nível de domínio paga uma vez por doença (`pago` na ficha) |
| **Já existe no código:** três acertos com certeza no mesmo dia levam a doença ao domínio 5 | `Caderno.registrar` só sobe domínio de caso inédito ou vencido; errar continua derrubando |
| Abandonar no meio | Só paga ao fechar, como o XP hoje; o plantão fica em `em_andamento` e a única saída é continuar |
| Fechar o app depois de ver a resposta e refazer a aposta | Salvar a aposta no instante em que é feita (tarefa 1.11 de `tasks/todo.md`) |
| Mais de 3 plantões | Pagam os primeiros **15 pacientes do dia**, somando todos os modos. Depois a casa apaga a luz e Iracema manda dormir. Jogar continua permitido, sem bolsa e sem XP |
| Render títulos com casos repetidos | O XP segue as mesmas três travas (caso repetido, lista escolhida, 15 pacientes) |
| Voltar o relógio do aparelho | Se hoje for mais de 1 dia antes do último dia jogado, não paga |
| Adiantar o relógio | Aceito: sem servidor, ranking nem dinheiro real, só engana a si mesmo |

**A passagem de plantão atrapalha o domínio.** Hoje, acertar a pergunta relâmpago joga a doença para o próximo intervalo sem subir o domínio. Com a trava acima, quem revisa muito nunca subiria. Correção: acertar a relâmpago grava `revista = hoje` (a pergunta não volta no mesmo dia) e **mantém a doença vencida** até ela aparecer num paciente.

## 2. A casa
É o andar de cima da casa de Dona Iracema, Ladeira do Sabão, 14. Não há troca de imóvel: a história depende daquela casa. Ela cresce **por cômodo**, o que também poupa arte.

| Etapa | Quando | Custo | O que muda |
|---|---|---|---|
| **0. Vestiário** | plantões 1 a 3 | – | Você dorme no vestiário (segredo contado no E4). Um armário aberto com 3 encaixes. É aqui que o primeiro plantão já rende uma compra |
| **1. Quarto da frente** | E4 | grátis (história) | Colchão, lâmpada, guarda-roupa preso, parede dos riscos. As coisas do armário vêm junto |
| **2. Cozinha** | a partir do E6 | 250 | "Limpar a cozinha." Fogão, armário, janela |
| **3. Sala** | a partir do E7 | 500 | "Abrir a sala fechada." Sofá, estante, mesa grande |
| **4. Quarto dos fundos** | E14 | grátis (história) | Ganha morador (Nanda ou Caio). Fora do catálogo inicial |

Comprar nunca trava a história: o móvel só chama a visita. Depois do E24, a casa continua.
### Como se coloca um móvel
| Opção | Fica bonito? | Custo | Veredito |
|---|---|---|---|
| Grade livre isométrica | Só com arte feita para isso, vários ângulos e regra de sobreposição | G | Não |
| Arrastar livre sobre o cenário | Móvel flutua, erra a perspectiva, exige dedo preciso | M | Não |
| **Encaixes fixos com variantes** | Sempre: posição, escala e ordem são escolhidas por nós | P/M | **Sim** |

- Cada cômodo é uma pintura 1080×1920 **vazia**, vista de frente. Cada encaixe tem `id`, `tipo`, posição do pé (0 a 1 na pintura), escala e ordem de desenho.
- **O item tem um tipo, não um lugar.** Uma planta serve em qualquer encaixe `planta`, em qualquer cômodo. Com 30 itens, isso rende muitas casas diferentes sem arte extra. Cada item ocupa um encaixe por vez.
- **Arrumar:** botão no canto; encaixes vazios mostram um "+" de 44 pt. Tocar abre a `Folha` já existente com o que serve ali: "Colocar", "Comprar por 80" ou "Faltam 22". Tocar num item não comprado o mostra translúcido no lugar **antes** de pagar. Não há revenda.
- **O que faz parecer pintado:** sombra de contato (elipse), tinta azul da noite sobre todos os móveis e brilho âmbar no encaixe `luz` aceso, tudo por código. Por isso os móveis são pintados com **luz neutra**, não com a luz âmbar da direita usada nas pessoas: a mesma peça aparece em cômodos diferentes.
- No máximo 8 encaixes por cômodo. Em tela estreita, a lista da `Folha` alcança todos.
### Arte
| Lote | Imagens geradas |
|---|---|
| Prova: 1 cenário e 1 folha de 4 móveis | 2 |
| Cenários vazios: vestiário, quarto da frente, cozinha, sala (o do quarto já está na lista A de `historia.md`) | 4 |
| 30 itens + colchão, lâmpada e guarda-roupa: 4 folhas de 4 peças grandes e 4 de até 6 pequenas | 8 |
| Presentes dos 10 pacientes, 5 por folha | 2 |

**Total: 14**, se a prova for aproveitada. Só o vestiário e o quarto pedem perto de 6. `ferramentas/recortar_arte.py` espera fundo transparente e os pedidos usam magenta: falta o passo que remove o magenta.
### Quem visita e o que os móveis fazem
As visitas V1 a V10 são as de `historia.md`: a coluna "Para que serve" diz qual móvel chama cada uma. A visita usa a arte do elenco sobre o cômodo, então não pede imagem nova. A gata Dipirona chega no E9 e muda de lugar.

**Móvel é expressão pessoal.** Nenhum dá fôlego, pontos ou bolsa. Alguns são **atalhos de estudo**, e tudo o que abrem também existe no menu desde o primeiro dia.
### Catálogo inicial (30 itens, 5.125; com os dois cômodos, 5.875)
"Libera" é o número do plantão; o cômodo também precisa estar aberto.

| Cômodo | id | Nome | Encaixe | Preço | Libera | Para que serve |
|---|---|---|---|---|---|---|
| Vestiário | `espada-de-sao-jorge` | Espada-de-são-jorge | planta | 35 | 1 | Primeira compra |
| Vestiário | `luminaria-pilha` | Luminária de pilha | luz | 45 | 1 | Acende o âmbar |
| Vestiário | `cartaz-serra` | Cartaz da serra | parede | 55 | 1 | Expressão |
| Quarto da frente | `cadeira-palha` | Cadeira de palha | cadeira | 40 | 4 | "Compra uma cadeira primeiro" |
| Quarto da frente | `tapete-croche` | Tapete de crochê | tapete | 65 | 4 | Expressão |
| Quarto da frente | `caixa-ferramentas` | Caixa de ferramentas | canto | 70 | 4 | V3 (E8): Josué e o degrau |
| Quarto da frente | `mesa-estudo` | Mesa de estudo | mesa | 80 | 5 | **Abre o ambulatório**; V1: Iracema, três pratos |
| Quarto da frente | `prateleira` | Prateleira de pinho | móvel | 95 | 4 | **Abre o caderno** |
| Quarto da frente | `cama-solteiro` | Cama de solteiro | cama | 130 | 4 | Aposenta o colchão |
| Quarto da frente | `violao` | Violão usado | canto | 150 | 5 | Tocar dá um acorde |
| Cozinha | `cortina` | Cortina de algodão | janela | 90 | 6 | Expressão |
| Cozinha | `fogareiro` | Fogareiro elétrico | fogão | 110 | 6 | Chaleira apita ao tocar |
| Cozinha | `samambaia` | Samambaia | planta | 110 | 6 | Expressão |
| Cozinha | `cadeira-vime` | Cadeira de vime | cadeira | 120 | 6 | V6 (E10): Helena traz o abajur |
| Cozinha | `quadro-branco` | Quadro branco | parede | 130 | 6 | **Mostra o que vence amanhã** |
| Cozinha | `tapete-listrado` | Tapete listrado | tapete | 150 | 6 | Expressão |
| Cozinha | `armario-cozinha` | Armário de cozinha | móvel | 160 | 6 | V5 (E10): caixa de remédios |
| Cozinha | `cama-palete` | Cama de palete | cama | 190 | 6 | Expressão |
| Sala | `persiana` | Persiana de madeira | janela | 170 | 7 | Luz listrada no chão |
| Sala | `cafeteira` | Cafeteira italiana | canto | 180 | 7 | Som de café passando |
| Sala | `gravura` | Gravura de anatomia | parede | 190 | 7 | Expressão |
| Sala | `poltrona` | Poltrona de veludo | cadeira | 220 | 7 | Lugar preferido da gata |
| Sala | `luminaria-pe` | Luminária de pé | luz | 230 | 7 | Brilho maior |
| Sala | `fogao` | Fogão de quatro bocas | fogão | 260 | 7 | V9 (E21): dois pratos |
| Sala | `estante-livros` | Estante de livros | móvel | 280 | 7 | **Abre as referências das doenças vistas**; V4 (E10): Caio |
| Sala | `sofa` | Sofá de dois lugares | sofá | 300 | 7 | V2: Nanda dorme |
| Sala | `cama-casal` | Cama de casal | cama | 330 | 7 | Expressão |
| Sala | `vitrola` | Vitrola | canto | 360 | 7 | Troca o som ambiente da casa |
| Sala | `mesa-grande` | Mesa grande | mesa | 380 | 7 | V10 (E24): todos à mesa |
| Sala | `escrivaninha` | Escrivaninha | mesa | 400 | 7 | **Abre o ambulatório**; V7 (E18): Téo |

Para lançar com menos arte, o corte natural é vestiário e quarto (10 itens). `pesquisa.md` achou evidência fraca de que casa traz gente de volta, então o resto só vale depois de ver os testadores gostarem do primeiro cômodo.
### Presentes e troféus (nunca à venda)
- **Domínio 3: presente do paciente.** Os 10 de `historia.md`: a panela de Osvaldo, o rádio de Geraldo, o terceiro prato de Iracema e os outros. Tocar abre a pérola daquela doença.
- **Domínio 5: foto no mural.** O mural fica na parede do quarto. A foto é a arte que já existe do paciente numa moldura feita por código, com o nome da doença. Custo de arte: zero.
- **História:** jiboia (E9), abajur de Helena (V6), cadeira de seu Alcides (E15), quadro final (E24).
- Se o domínio cair depois, **nada sai da parede**. A foto ganha um clipe com "vale rever".

## 3. Progressão
| Trilha | Recompensa | Decisão |
|---|---|---|
| **Domínio por doença** (0 a 5) | Bolsa, presente e foto | **Trilha principal.** Já existe |
| **Casa** | Expressão, visitas, atalhos | **Entra.** Único destino da bolsa |
| **Título** (XP) | Como o hospital chama você | **Fica, com tabela nova** |
| **Calibração** | Boletim: "Quando você disse Certeza, acertou 74%" | **Entra já.** É o número mais útil do jogo e define o final da história |
| **Personagens** | Cenas e visitas, pelas 6 escolhas da história | Fica **sem medidor**: barra de amizade viraria tarefa |
| **Especialidade** | Placa no mural ao dominar todas as doenças da área | Depois: hoje são 10 casos em 8 áreas. Só exibir com 4 ou mais |
| **Conquistas** | Selo no caderno, sem bolsa | Depois, e só 8, sobre raciocínio: 10 certezas certas seguidas, recuperar uma doença que caiu, plantão sem conduta perigosa |
| Recorde e sequência | Um número no resumo; "noites", com folga | Ficam como estão; nunca pagam bolsa |
| Segunda moeda, loja do dia, passe de temporada, nível da casa | – | **Cortados** |

**Títulos.** Com a pontuação do código, o jogador médio simulado passa dos 3.200 XP de "R1" no 15º plantão, no 10º dia: cedo demais, e contra a história, em que R1 vem depois do E24. Tabela nova (dia do jogador médio, laço novo, 10 casos): Interno perdido 0 · Interno 250 (dia 2) · Interno de confiança 2.000 (dia 9) · Doutorando 7.000 (dia 27) · Formado 15.000 (dia 55). **R1 só pela história.**

## 4. Modos
Esforço: P até 2 dias, M até 1 semana, G mais que isso.

| Modo | O que acrescenta | O que ensina | Esforço | Precisa antes | Veredito |
|---|---|---|---|---|---|
| **Plantão** | Laço principal e história | Raciocínio e calibração | – | Existe | Manter |
| **Plantão do dia** | Assunto em comum, resultado para o grupo | O mesmo caso para todos discutirem | P | Existe. Reduzir de 5 para 1 paciente (`pesquisa.md`) | **Fazer já** |
| **Ambulatório de revisão** | 2 a 3 min, sem fôlego, só relâmpagos | Recuperação ativa do que venceu | P | `TelaPassagem` já faz quase tudo; corrigir `revisar` | **Fazer já**, sem bolsa |
| **Desafio de amigo** (código ou link) | O melhor convite sem servidor | Comparar raciocínio, não só nota | M | Número fixo por caso; o código leva a **lista de casos**, não só a semente, senão um caso novo muda o desafio | **Fazer já**, depois do plantão do dia |
| **Treino por tema** | Estudar para a prova de sexta | Comparar doenças parecidas | P | 4 casos por tema, uns 30 no total | Depois |
| **Prova de residência / simulado** | Fecha a história (E24), 10 itens do caderno sem correção no meio | Desempenho sem ajuda, com curva de calibração no fim | M | 25 casos aprovados, boletim | Depois |
| **Caso-chefe periódico** | Motivo leve para voltar | Integração | P por edição | Conteúdo constante: vira a "noite de serra" **mensal** da história e fica no arquivo | Depois. Semanal, nunca |
| **Dificuldade maior** ("Rigor da Helena", 1 a 5) | Dá uso aos mesmos casos | Decidir com menos: menos ações, barras ocultas, justificar a hipótese | M | Laço novo calibrado, 20 casos | Depois. É o fim de jogo certo |
| **Plantão infinito** | Recorde | Pouco: repete caso e premia cansaço | P | 40 casos | **Nunca.** Contraria "o plantão acaba"; o Rigor cobre a vontade de ir além |
| **Contrarrelógio** | Adrenalina | Fechar cedo, o vício que o jogo combate | P | – | **Nunca** |

Todos pagam pela mesma regra por paciente (seção 1): criar modo não exige rebalancear.

## 5. Curva
Script: `ferramentas/economia.py` (uns 40 segundos). Lê do código os pontos, fôlegos, combo, intervalos e XP; imita a montagem do plantão; compra sempre o item mais barato liberado. São 300 jogadores por perfil, 60 dias, alternando 1 e 2 plantões.

**Laço novo, 30 casos** (meta antes da loja; 1º plantão sem contar os 40 de boas-vindas):

| Perfil | Acerto | Bolsa por plantão: 1º / semana 1 / semanas 2 a 4 | Compras na semana 1 | Cozinha / sala (dia) | Catálogo acaba |
|---|---|---|---|---|---|
| Fraco | 63% | 29 / 62 / 75 | 9 | 10 / 24 | dia 59 (8,4 sem.) |
| Médio | 75% | 48 / 88 / 94 | 11 | 8 / 18 | **dia 48 (6,9 sem.)** |
| Bom | 83% | 70 / 115 / 105 | 13 | 6 / 14 | **dia 41 (5,9 sem.)** |
| Chuta certeza | 73% | 39 / 78 / 78 | 10 | 9 / 21 | dia 57 |
| Só palpite | 75% | 47 / 75 / 79 | 10 | 9 / 22 | dia 55 |
| Repete lista fácil | 80% | 49 / 35 / 21 | 7 | 26 / – | não acaba |
| Erra de propósito | 43% | 69 / 59 / 50 | 9 | 11 / 33 | não acaba |

**Só os 10 casos de hoje:** semana 1 parecida (médio 71 por plantão, 10 compras), depois a renda cai para perto de 45 e o catálogo passa de 10 semanas (médio, dia 82). Com 10 casos, lançar só os 10 primeiros itens e a cozinha.

- **Primeira compra no primeiro plantão:** 100% dos jogadores, em todos os perfis. O pior caso são os 40 do envelope contra os 35 da planta.
- **Primeira semana:** 1 compra por plantão no perfil médio; 9 em cada 10 jogadores médios não passam de 2 plantões seguidos sem comprar. Semana 2: a cada 1,4 plantão. Semanas 3 e 4: a cada 2,7. No fim do catálogo: a cada 5.
- **As travas funcionam:** sem elas, repetir a lista fácil rende 6.188 em 60 dias contra 6.861 do jogador médio honesto. Com elas, 1.915.
- **Calibrar compensa, mas pouco:** com o mesmo conhecimento, quem dimensiona a certeza ganha 86 por plantão na semana 1 e quem crava sempre, 78. A distância some conforme se aprende, porque aí a certeza passa a ser justa. O fôlego continua sendo o freio principal.
- **Ritmos (médio):** com 1 plantão por dia, a sala abre no dia 25 e o catálogo passa do dia 60; com 3 por dia, acaba no dia 29.

**Recalibrar:** ajustar `LACOS["novo"]` com o acerto medido, rodar e mudar `ESCALA` até o médio acabar entre os dias 40 e 50. No jogo, `ESCALA` é uma constante de `nucleo/envelope.gd`; os preços do JSON ficam parados.

**O que o modelo não prova:**
- Que a casa diverte ou traz alguém de volta. Ele só mede se há dinheiro na hora certa.
- Quanto estudantes de verdade acertam, aprendem e esquecem. Os perfis são invenção; variar base e memória mudou o fim do catálogo em até 2 dias, mas variar **quantos plantões por dia** muda semanas.
- O efeito das melhorias e do bônus de fôlego da passagem, que ficaram de fora: pontos e XP reais serão maiores.
- O laço novo: a queda de acerto foi descontada por estimativa.
- Desistência: todos os simulados jogam os 60 dias.

## 6. Dados salvos e arquivos
### Campos novos em `rzero.json`, versão 2
| Campo | Formato | Uso |
|---|---|---|
| `bolsa` | inteiro | Saldo |
| `casa` | `{"tem": [ids], "postos": {"quarto.cama": "cama-solteiro"}, "comodos": [ids]}` | Compras e arrumação |
| `hoje` | `{"dia": n, "pacientes": n, "casos": [ids]}` | Teto de 15 e caso pago uma vez por dia |
| `apostas` | últimas 40: `[[certeza, acertou], …]` | Boletim e final da história |
| `cenas_vistas` | `[ids]` | Visitas da casa |
| `caderno[id].pago`, `.revista` | inteiros | Maior domínio já pago; dia da última relâmpago |
| `em_andamento.escolhido`, `.aposta` | booleano; dicionário | Modo de lista escolhida; tarefa 1.11 |

Presente e foto **não são salvos**: vêm de `pago >= 3` e `pago >= 5`. Por isso nunca somem.
### Migração 1 → 2
Hoje `versao` é gravada e nunca lida. `Progresso.carregar` passa a chamar `migrar(d)`, uma função pura e testável:
1. Copiar o arquivo para `rzero.v1.json` antes de gravar por cima.
2. `pago = dominio` e `revista = 0` em cada ficha: as fotos aparecem na hora e nada é pago duas vezes.
3. `bolsa = 0` se `plantoes == 0`; senão `40 + 50 × min(plantoes, 10)`, no máximo 540.
4. `comodos` conforme `capitulo`: vestiário sempre; quarto a partir de 4.
5. XP intacto. Títulos recalculados: quem já era "R1" desce. Aceitável antes do lançamento; se houver público, guardar o título antigo.
6. Plantão em andamento da versão 1 continua válido: campo ausente vale como caso vencido.
7. `versao` maior que a conhecida: não gravar, avisar.
### Arquivos
| Arquivo | Mudança |
|---|---|
| `nucleo/envelope.gd` (novo) | Regra de pagamento: recebe os resultados, devolve linhas e total. Sem interface |
| `nucleo/casa.gd` (novo) | Comprar, colocar, abrir cômodo, o que está liberado |
| `content/casa.json` (novo) + `nucleo/validador.gd` | Cômodos, encaixes, itens, preços |
| `nucleo/caderno.gd` | Domínio só sobe se inédito ou vencido; `pago`; `revisar` mantém vencida |
| `nucleo/plantao.gd`, `nucleo/atendimento.gd` | `escolhido`; guardar e retomar a aposta |
| `autoload/progresso.gd` | Campos, `migrar`, pagamento em `concluir`, `recomecar`, `TITULOS` |
| `autoload/conteudo.gd` | Carregar `casa.json` |
| `telas/tela_casa.gd`, `ui/comodo.gd` (novos) | Tela e desenho do cômodo |
| `ui/palco.gd` | Aceitar outro cenário (hoje `CENARIO` é fixo) |
| `telas/jogo.gd`, `tela_inicio.gd`, `tela_resumo.gd`, `tela_caderno.gd` | Rota da casa, saldo, envelope, boletim |
| `testes/rodar_testes.gd` | Envelope, travas, migração, catálogo. `teste_repeticao_espacada` muda: hoje cobra que a relâmpago certa adie |
