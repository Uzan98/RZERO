# Checklist do RZERO

Plano, motivos e riscos em `tasks/plan.md`. A ordem é a de execução.

**Como ler**
- **Pronto** é o critério de aceite. **Conferir** é o que se faz além do padrão.
- **Conferir padrão, em toda tarefa:** `rodar_testes.gd` sem falha e uma `partida.tscn` completa sem problema.
- Tamanho: **P** 1 a 2 arquivos, **M** 3 a 5. Nada maior que isso: se crescer, dividir.
- **[Você]** só você pode fazer. **[Arte]** depende de imagem do Gemini.
- Texto com conteúdo clínico só conta como pronto depois da revisão médica (8.1).

- [x] 0.1 Ato 1 jogável de ponta a ponta, publicado na web

---

## Fase 1: vencer precisa exigir medicina
Antes dava para acertar 95% abrindo tudo e apostando Certeza, sem saber nada. Todo o resto se apoia nisto.

- [x] **1.1 Simulador de estratégias no repositório** (P)
  - **Pronto:** `ferramentas/simular.gd` joga 3.000 plantões por estratégia e imprime acerto, pontos e fôlegos; tem pelo menos "sem ler", "sempre Certeza", "calibrado" e "caso decorado".
  - **Conferir:** reproduz os 95 a 96% de hoje. **Depende de:** nada. **Arquivos:** `ferramentas/simular.gd`
- [x] **1.2 Ações mais escassas, sobra mais valiosa** (P)
  - **Pronto:** no simulador, quem só abre tudo acerta 82% ou menos; o calibrado pontua mais que o "sempre Certeza"; ação que sobra vale cerca de 40 pontos.
  - **Conferir:** simulador com −2 e −3 ações. **Depende de:** 1.1. **Arquivos:** `nucleo/atendimento.gd`, testes
- [x] **1.3 Ler errado não move a barra, e o sentido é escolha do jogador** (M)
  - **Pronto:** o jogador escolhe a hipótese e se a pista favorece ou afasta; o jogo não entrega o sentido antes; leitura errada deixa a barra onde estava.
  - **Mudou:** o porquê do erro só aparece no desfecho. Explicado na hora, bastava seguir a dica e acertar 96%.
  - **Conferir:** simulador "sem ler" cai abaixo de 60%. **Depende de:** 1.2. **Arquivos:** `nucleo/atendimento.gd`, `telas/tela_atendimento.gd`, `ui/linha_hipotese.gd`, testes
- [x] **1.4 A barra do começo para de dar dica** (P)
  - **Pronto:** hoje a maior barra inicial nunca é a certa; depois, não dá para ganhar apostando a favor nem contra ela.
  - **Conferir:** duas estratégias novas no simulador. **Depende de:** 1.1. **Arquivos:** `nucleo/atendimento.gd`, testes
- [x] **1.5 Condutas do mesmo tamanho: regra e casos 1 a 4** (M)
  - **Pronto:** o validador reprova caso em que a conduta ideal é a mais longa ou passa de 20% da média; os 4 primeiros casos passam; a regra só avisa nos outros. **Depende de:** nada. **Arquivos:** `nucleo/validador.gd`, 4 casos
- [x] **1.6 Condutas do mesmo tamanho: casos 5 a 7** (M)
  - **Pronto:** 3 casos reescritos sem mudar a conduta. **Depende de:** 1.5
- [x] **1.7 Condutas do mesmo tamanho: casos 8 a 10** (M)
  - **Pronto:** 3 casos reescritos e o validador passa a reprovar em vez de avisar. **Depende de:** 1.6

**Checkpoint A**
- [x] Simulador: sem ler 25%, lendo ao acaso 50%; calibrado na frente para quem lê 70% (1.757 contra 1.658) e empatado para quem lê 85%
- [ ] [Você] Jogar 2 plantões e dizer se a aposta dá frio na barriga

- [x] **1.8 Cada plantão sorteia 6 pistas do caso** (M)
  - **Pronto:** o mesmo caso aparece com pistas diferentes; todo sorteio deixa um caminho que passa de 80% na hipótese certa; a mesma semente dá o mesmo sorteio.
  - **Conferir:** teste com 200 sementes por caso. **Depende de:** 1.3. **Arquivos:** `nucleo/atendimento.gd`, `nucleo/plantao.gd`, `nucleo/validador.gd`, testes
- [x] **1.9 A passagem não entrega a noite** (P)
  - **Pronto:** nenhuma pergunta é sobre doença que cai no plantão daquele dia. **Depende de:** nada. **Arquivos:** `telas/tela_passagem.gd`, `telas/jogo.gd`, testes
- [x] **1.10 O paciente que volta** (P)
  - **Pronto:** erro com Certeza reaparece em 1, 3 e 7 dias mesmo que o jogador acerte no meio; domínio só sobe em doença nova ou vencida (hoje dá para ir a 5 em um dia); acertar a pergunta da passagem não adia mais o paciente.
  - **Conferir:** teste com calendário simulado de 10 dias. **Depende de:** nada. **Arquivos:** `nucleo/caderno.gd`, `autoload/progresso.gd`, testes
- [x] **1.11 Aposta feita é aposta feita** (M)
  - **Pronto:** sair e voltar mantém pistas lidas e aposta, no plantão comum e no do dia; plantão salvo incompleto é descartado sem travar o "Continuar". **Depende de:** 1.3. **Arquivos:** `nucleo/atendimento.gd`, `nucleo/plantao.gd`, `telas/jogo.gd`, `telas/tela_atendimento.gd`, testes
- [x] **1.12 Jogo salvo à prova de queda** (P)
  - **Pronto:** arquivo cortado no meio recupera a cópia anterior; a cena "depois" não se perde se o app fechar no resumo. **Conferir:** teste que corta o arquivo em 5 pontos. **Depende de:** nada. **Arquivos:** `autoload/progresso.gd`, `telas/jogo.gd`, testes
- [x] **1.13 Mexer no relógio não rende** (P)
  - **Pronto:** voltar a data não aumenta a sequência, não libera outro paciente do dia nem paga bolsa. Adiantar é aceito: sem servidor nem prêmio, só engana quem faz. **Depende de:** nada. **Arquivos:** `nucleo/calendario.gd`, `autoload/progresso.gd`, testes

**Checkpoint B:** ✔ testes (34) e simulador passam; regras novas escritas no `docs/GDD.md`.

---

## Fase 2: os primeiros 60 segundos
Eram 10 toques e umas 110 palavras antes da primeira decisão. Agora ela acontece no 3º toque.

- [x] **2.1 O jogo abre no paciente** (M)
  - **Pronto:** na primeira vez, tocar em Jogar leva direto ao Osvaldo, com caso sempre fácil; a cena da Helena vem depois dele; primeira decisão em até 30 s e 3 toques.
  - **Conferir:** contar toques na partida automática. **Depende de:** 1.11. **Arquivos:** `telas/jogo.gd`, `nucleo/plantao.gd`, `telas/tela_inicio.gd`, testes
- [x] **2.2 Uma lista só de pistas** (M)
  - **Pronto:** perguntar, examinar e exame ficam na mesma lista com ícone e custo; pista e leitura custam 2 toques em vez de 4. **Depende de:** 1.3. **Arquivos:** `telas/tela_atendimento.gd`, `ui/folha.gd`
- [x] **2.3 Toque em qualquer lugar continua** (P)
  - **Pronto:** vale na história, no desfecho e na leitura; dica de primeira vez cabe em uma linha. **Depende de:** 2.2. **Arquivos:** `telas/tela.gd`, `telas/tela_historia.gd`
- [x] **2.4 Desfecho curto com "Saber mais"** (P)
  - **Pronto:** aparece resultado, pérola e próximo; explicação e referências ficam a um toque. **Depende de:** nada. **Arquivos:** `telas/tela_atendimento.gd`, `ui/ficha_doenca.gd`
- [x] **2.5 Acertos de celular** (M)
  - **Pronto:** voltar do Android fecha a folha ou pausa, sem sair do jogo; no texto Enorme cabem 4 hipóteses e 4 condutas; links de referência com 44 pt; leitor de tela anuncia pista, aposta e resultado.
  - **Conferir:** capturas no texto Enorme. **Depende de:** 2.2. **Arquivos:** `telas/tela.gd`, `ui/folha.gd`, `ui/ficha_doenca.gd`, `telas/tela_atendimento.gd`
- [x] **2.6 Primeiro acesso mais leve** (P)
  - **Pronto:** download de até 12 MB (hoje uns 18); imagens sem diferença visível a olho nu. **Conferir:** medir em rede 4G simulada, do link ao primeiro toque. **Depende de:** nada. **Arquivos:** importação das imagens, `export_presets.cfg`
  - **Medido:** de 18,1 para 11,5 MB; uns 10 s em 4G simulada de 12 Mb/s.
- [x] **2.8 Bordas seguras em toda tela** (P)
  - **Pronto:** a web lê o entalhe do aparelho (antes devolvia zero); no mínimo 20 pt dos lados e da base e 16 do topo; em tela larga o jogo vira coluna central; a partida automática reprova o que encostar na borda. **Arquivos:** `ui/area_segura.gd`, `ui/tema.gd`, `ui/folha.gd`, `testes/partida.gd`
- [ ] **2.7 [Você] Jogar no celular de verdade**
  - **Pronto:** um plantão no Android e um no iPhone, com anotação de travadas, calor, texto pequeno e vibração. **Depende de:** publicar 2.1 a 2.6

**Checkpoint C: teste com 5 estudantes** [Você]
- [ ] Anotado, sem ajudar ninguém: onde travou, tempo até a primeira aposta, quem começou o segundo plantão sozinho, se alguém mostrou para outra pessoa
- [ ] **Regra de decisão:** 3 de 5 começam o segundo plantão sozinhos. Se não, voltar à Fase 1 antes de fazer casa e história

---

## Fase 3: o corpo sente
Oito momentos hoje passam sem peso. Cada um precisa ter versão com menos movimento.

- [x] **3.1 Paciente salvo** (P) [Arte]
  - **Pronto:** o rosto alivia, o monitor volta ao normal na frente do jogador e o quarto clareia; sem a arte nova, funciona só com cor e monitor. **Depende de:** arte item 1. **Arquivos:** `ui/palco.gd`, `ui/monitor.gd`
- [x] **3.2 Certeza errada** (P)
  - **Pronto:** o som some por meio segundo, a tela congela, os corações quebram um a um. **Depende de:** nada. **Arquivos:** `telas/tela_atendimento.gd`, `ui/placar.gd`
- [x] **3.3 Pista que vira o jogo e combo** (P)
  - **Pronto:** quando a hipótese líder muda, a troca é animada; combo 5 e combo perdido têm som e gesto próprios. **Depende de:** 1.3. **Arquivos:** `ui/lista_hipoteses.gd`, `ui/placar.gd`
- [x] **3.4 Espera do exame e última ação** (P)
  - **Pronto:** exame de 2 ações tem espera e revelação; na última ação o monitor e o som avisam. **Depende de:** 1.2. **Arquivos:** `telas/tela_atendimento.gd`, `autoload/som.gd`
- [x] **3.5 Entrada do chefe** (P)
  - **Pronto:** apresentação de até 2 s com nome do caso e luz diferente, que se pula com um toque. **Depende de:** nada. **Arquivos:** `telas/tela_atendimento.gd`, `ui/palco.gd`
- [x] **3.6 Carimbo no caderno** (P)
  - **Pronto:** doença nova, domínio novo e título novo ganham carimbo no resumo. **Depende de:** 1.10. **Arquivos:** `telas/tela_resumo.gd`, `telas/tela_caderno.gd`
- [x] **3.7 Música que acompanha o risco** (M)
  - **Pronto:** 3 camadas (calma, tensa, chefe) que mudam com a estabilidade; botão separado de música e efeitos; licença anotada em `docs/CREDITOS.md`. **Depende de:** nada. **Arquivos:** `autoload/som.gd`, `telas/tela_ajustes.gd`

- [ ] **3.8 [Você] Pistas-isca** (M)
  - **Por quê:** medido com leitura toda certa, a hipótese líder só troca em 5% dos atendimentos de hipoglicemia e em 0% dos outros nove casos. Quase nenhuma pista favorece uma hipótese errada, então a primeira leitura já entrega a certa.
  - **Pronto:** cada caso tem 1 ou 2 achados verdadeiros que favorecem outra hipótese (ex.: a queimação do seu Osvaldo a favor de refluxo); a virada aparece em 30 a 50% dos atendimentos; `ferramentas/simular.gd` ainda premia quem lê bem. **Depende de:** revisão médica (junto da 8.1). **Arquivos:** `content/casos/*.json`, `nucleo/validador.gd`

**Checkpoint D:** 15 s de tela gravada, sem explicação, fazem alguém querer jogar. Medir quadros por segundo num Android simples.

---

## Fase 4: feito para espalhar
Tudo aqui funciona na web, sem servidor e sem conta.

- [ ] **4.1 Paciente do dia** (M)
  - **Pronto:** 1 caso por dia, igual para todos, em 2 a 3 min; não repete caso até usar todos; o plantão do dia antigo sai. **Depende de:** 1.8, 1.13. **Arquivos:** `nucleo/plantao.gd`, `telas/jogo.gd`, `telas/tela_inicio.gd`, `autoload/progresso.gd`, testes
- [ ] **4.2 Grade sem spoiler** (P)
  - **Pronto:** texto como `RZERO #12 · 🟩🟩🟨🟥 · Apostei CERTEZA e errei 💀 · link`; não revela diagnóstico; copia e abre o WhatsApp. **Depende de:** 4.1. **Arquivos:** `nucleo/compartilhar.gd`, `telas/tela_resumo.gd`, testes
- [ ] **4.3 Desafio por link** (M)
  - **Pronto:** o link leva os casos, não só a semente, e abre o mesmo paciente com as mesmas pistas mesmo depois de uma atualização; no fim compara as duas grades ("bati 740, sua vez"); link estragado cai no início sem erro. **Depende de:** 1.8, 4.2. **Arquivos:** `nucleo/desafio.gd`, `telas/jogo.gd`, `telas/tela_resumo.gd`, testes
- [ ] **4.4 Cartão para Stories** (M)
  - **Pronto:** imagem 1080×1920 com paciente, grade e título do jogador, e faculdade se ele quiser escrever (fica só no aparelho); onde o navegador não compartilha imagem, oferece salvar. **Conferir:** abrir dentro do Instagram e do WhatsApp. **Depende de:** 4.2. **Arquivos:** `ui/cartao.gd`, `telas/tela_resumo.gd`, casca da web
- [ ] **4.5 Prévia bonita do link** (P)
  - **Pronto:** link colado no WhatsApp mostra título, frase e imagem. **Depende de:** nada. **Arquivos:** casca HTML da web
- [ ] **4.6 Sequência com 2 folgas e conserto** (P)
  - **Pronto:** conta "dias de plantão"; 2 folgas por semana; perdeu, conserta acertando um caso vencido; nunca zera nem culpa. **Depende de:** 1.13. **Arquivos:** `nucleo/calendario.gd`, `autoload/progresso.gd`, `telas/tela_inicio.gd`, testes
- [ ] **4.7 Medir sem dado pessoal** (M)
  - **Pronto:** contagens anônimas de abriu, terminou o 1º paciente, voltou no dia 1 e no 7, compartilhou; dá para desligar em Ajustes; política de privacidade publicada. **Depende de:** decisão da ferramenta (plano, pergunta 5). **Arquivos:** `autoload/medidas.gd`, `telas/tela_ajustes.gd`, página de privacidade
- [ ] **4.8 Contestar conduta** (P)
  - **Pronto:** cada caso mostra referência e data de revisão; o botão abre uma mensagem pronta com o código do caso para o seu canal. **Depende de:** você escolher o canal. **Arquivos:** `ui/ficha_doenca.gd`, `nucleo/validador.gd`
- [ ] **4.9 Kit de vídeos curtos** (P)
  - **Pronto:** a partida automática grava 9:16 com jogo limpo; 5 roteiros de 15 a 20 s em `docs/reels.md` (gancho: "você apostaria CERTEZA?"). **Depende de:** Fase 3. **Arquivos:** `testes/partida.gd`, `docs/reels.md`
- [ ] **4.10 [Você] Lançamento pequeno na web:** 2 ou 3 grupos de turma ou liga, com o paciente do dia

**Checkpoint E: decidir com número, depois de 14 dias**
- [ ] Meta: 30% voltam no dia 1 e 8% no dia 7 (os melhores do mercado ficam em 30% e 6 a 7%)
- [ ] De cada 10 que terminam o paciente do dia, 1 compartilha. Abaixo disso, mexer na grade e no gancho antes de seguir

---

## Fase 5: a bolsa e a casa
Fonte: `docs/economia.md` (preços, travas, catálogo). Lançar com vestiário e quarto; cozinha e sala só se gostarem do quarto.
As tarefas 6.2 a 6.4 entram antes da 5.8: o quarto abre na cena do episódio 4.

- [ ] **5.1 Boletim de calibração** (P)
  - **Pronto:** o caderno mostra "Quando você disse Certeza, acertou 74%"; guarda as últimas 40 apostas. **Depende de:** 1.10. **Arquivos:** `autoload/progresso.gd`, `telas/tela_caderno.gd`, testes
- [ ] **5.2 Jogo salvo versão 2, sem perder ninguém** (P)
  - **Pronto:** jogo salvo de hoje abre com tudo no lugar e uma bolsa inicial justa; guarda cópia do antigo; versão mais nova que a conhecida não é sobrescrita. **Conferir:** testes com 3 jogos salvos reais. **Depende de:** 1.12. **Arquivos:** `autoload/progresso.gd`, testes
- [ ] **5.3 A regra do envelope** (P)
  - **Pronto:** paga por diagnóstico, calibração, conduta, domínio novo e chefe; caso repetido no dia não paga; para nos 15 primeiros pacientes do dia; nunca fica negativo. **Conferir:** `ferramentas/economia.py` e um teste por trava. **Depende de:** 1.10, 5.2. **Arquivos:** `nucleo/envelope.gd`, testes
- [ ] **5.4 Envelope no resumo e títulos novos** (M)
  - **Pronto:** o resumo abre o envelope linha a linha; títulos mais espaçados; R1 só vem pela história. **Depende de:** 5.3. **Arquivos:** `telas/tela_resumo.gd`, `telas/tela_inicio.gd`, `autoload/progresso.gd`, testes
- [ ] **5.5 [Você] [Arte] Prova de estilo:** 1 cômodo vazio e 1 folha de 4 móveis
  - **Pronto:** pedidos escritos em `docs/arte/pedidos-gemini.md`; o recorte tira o fundo magenta; os móveis parecem pintados no quarto. **Se não parecerem, parar e rever antes de gerar o resto**
- [ ] **5.6 Regras da casa e catálogo** (M)
  - **Pronto:** comprar, colocar e trocar funcionam em teste, com 10 itens; validador confere preço, encaixe e arte. **Depende de:** 5.2. **Arquivos:** `content/casa.json`, `nucleo/casa.gd`, `nucleo/validador.gd`, `autoload/conteudo.gd`, testes
- [ ] **5.7 Tela da casa: o armário do vestiário** (M)
  - **Pronto:** 3 encaixes; tocar no "+" mostra o móvel translúcido antes de pagar; a primeira compra cabe já no primeiro plantão. **Depende de:** 5.4, 5.5, 5.6. **Arquivos:** `telas/tela_casa.gd`, `ui/comodo.gd`, `ui/palco.gd`, `telas/jogo.gd`
- [ ] **5.8 O quarto da frente** (P)
  - **Pronto:** abre no episódio 4 com 7 itens; o que estava no armário vem junto; prateleira e mesa são atalhos para o caderno e o ambulatório, que também seguem no menu. **Depende de:** 5.7, 6.4. **Arquivos:** `content/casa.json`, `telas/tela_casa.gd`, testes
- [ ] **5.9 Mural de pacientes** (P)
  - **Pronto:** doença com domínio 5 vira foto na parede e não sai mais; se o domínio cair, ganha um clipe "vale rever". **Depende de:** 5.8. **Arquivos:** `ui/comodo.gd`, `telas/tela_casa.gd`
- [ ] **5.10 Acertar os preços com gente de verdade** (P)
  - **Pronto:** simulação refeita com o acerto medido; quem acerta na média mobilia tudo entre o 40º e o 50º dia. **Depende de:** Checkpoint E, 5.4. **Arquivos:** `nucleo/envelope.gd`, `docs/economia.md`

**Checkpoint casa:** 3 de 5 testadores voltam à casa sem ninguém pedir. Só então:
- [ ] **5.11 Cozinha** (P, 8 itens) **e 5.12 Sala** (P, 12 itens). **Dependem de:** arte e 5.8

---

## Fase 6: história e personagens até o fim do ato 1
Fonte: `docs/historia.md`. As 6 cenas dos episódios 4 a 6 já estão escritas.

- [ ] **6.1 [Você] Aprovar a história** antes do ato 2: Lídia está viva; o pai do Caio engavetou o laudo; a prova final nunca reprova
- [ ] **6.2 Motor de cenas mais capaz** (M)
  - **Pronto:** lê vários arquivos de história; expressão por fala e cenário por cena; validador confere personagem, escolha e `se`; arte que falta usa a padrão. **Depende de:** nada. **Arquivos:** `autoload/conteudo.gd`, `telas/tela_historia.gd`, `ui/palco.gd`, `nucleo/validador.gd`, testes
- [ ] **6.3 [Você] [Arte] Lote A:** 6 imagens da seção 7 de `docs/historia.md`
- [ ] **6.4 Episódios 4 a 6 no jogo** (P)
  - **Pronto:** 6 cenas tocam na ordem; todas funcionam para quem pulou as escolhas; no máximo 1 episódio novo por dia, com plantões livres depois dele. **Depende de:** 6.2. **Arquivos:** `content/historia/ato1.json`, `telas/jogo.gd`, testes
- [ ] **6.5 Primeira visita: três pratos** (M)
  - **Pronto:** comprar a mesa chama Dona Iracema para jantar; quem não compra segue a história normalmente; o sistema serve para as 10 visitas. **Depende de:** 5.8. **Arquivos:** `content/historia/visitas.json`, `telas/tela_casa.gd`, `autoload/progresso.gd`, testes
- [ ] **6.6 Presentes dos pacientes** (P)
  - **Pronto:** doença com domínio 3 faz o paciente deixar um objeto na casa, que não se compra; 10 presentes, um por caso. **Depende de:** 1.10, 5.8. **Arquivos:** `content/casa.json`, `autoload/progresso.gd`, testes
- [ ] **6.7 Álbum de pessoas** (P)
  - **Pronto:** o caderno ganha aba com quem você conheceu, a frase marcante e quem ainda falta. **Depende de:** 6.4. **Arquivos:** `telas/tela_caderno.gd`

- [ ] **6.8 Árvore do progresso** (M) (pedido seu, 21/12)
  - **Pronto:** uma tela com o caminho do interno à residência: noites cumpridas, onde você está, o próximo marco e o que ele abre (cena, serviço, chefe); ramos por área clínica crescem com o domínio do caderno; aparece no início e ao fechar um plantão que avança. **Depende de:** 6.4, 6.9. **Arquivos:** `telas/tela_caminho.gd`, `telas/tela_inicio.gd`, `telas/tela_resumo.gd`
- [ ] **6.9 [Você] Decidir os serviços do caminho** (pedido seu, 21/12)
  - Hoje os 24 episódios de `docs/historia.md` se passam só no Santa Aurora. A ideia é percorrer serviços até a residência. Sugestão: manter o hospital como casa e fazer estágios fora em alguns episódios: postinho (ato 1), ambulância e UPA (ato 2), hospital grande da capital (ato 3).
  - **Cada serviço muda a regra, não só o cenário.** Exemplos: no postinho não há exame na hora; na ambulância há poucas ações; na UPA chegam dois pacientes juntos.
- [ ] **6.10 Estágios fora do hospital** (M por serviço) [Arte]
  - **Pronto:** cenário próprio, uma regra própria testada no simulador e 2 casos do lugar. **Depende de:** 6.9, 8.3. **Arquivos:** `nucleo/plantao.gd`, `ui/palco.gd`, `content/historia/`, testes

**Checkpoint F:** [Você] jogar do episódio 1 ao 6 e dizer se quer saber quem é L.

---

## Fase 7: modos e variedade
Modos novos usam os mesmos casos; não criam conteúdo para revisar.

- [ ] **7.1 Melhorias que combinam: tirar as mortas** (M)
  - **Pronto:** Passo firme, Olho clínico, Humildade, Cinco minutos na escada, Tosse e Assinatura saem ou mudam; entram Tudo ou nada, Segunda opinião, Sangue frio, Embalo e Lista riscada; no simulador nenhuma rende mais que o dobro da mediana. **Depende de:** 1.3. **Arquivos:** `content/melhorias.json`, `nucleo/modificadores.gd`, `nucleo/atendimento.gd`, testes
- [ ] **7.2 Duplas de melhorias** (P)
  - **Pronto:** 6 pares com efeito extra, avisados na hora da escolha. **Depende de:** 7.1. **Arquivos:** `content/melhorias.json`, `telas/tela_melhoria.gd`
- [ ] **7.3 Tela de modos** (P)
  - **Pronto:** História, Paciente do dia, Ambulatório e os que vierem; modo fechado diz como abrir; no começo só aparecem os 2 primeiros. **Depende de:** 4.1. **Arquivos:** `telas/tela_modos.gd`, `telas/jogo.gd`
- [ ] **7.4 Ambulatório de revisão** (P)
  - **Pronto:** 2 a 3 min só com perguntas rápidas do que está vencendo; sem fôlego e sem bolsa. **Depende de:** 1.10, 7.3. **Arquivos:** `telas/tela_passagem.gd`, `telas/tela_modos.gd`, testes
- [ ] **7.5 Rigor da Helena, níveis 1 a 3** (M)
  - **Pronto:** cada nível tira uma ajuda (uma ação a menos; barras escondidas; sem Palpite), com recorde próprio. É o que dá vida longa aos mesmos casos. **Depende de:** 7.3 e 20 casos. **Arquivos:** `nucleo/plantao.gd`, `nucleo/atendimento.gd`, `telas/tela_modos.gd`, testes
- [ ] **7.6 Duelo no mesmo celular** (M)
  - **Pronto:** duas pessoas no mesmo celular apostam em segredo no mesmo paciente e veem quem acertou com mais certeza; feito para gravar vídeo. **Depende de:** 2.2. **Arquivos:** `telas/tela_dupla.gd`, `telas/jogo.gd`, testes
- [ ] **7.7 Oito conquistas de raciocínio** (P)
  - **Pronto:** exemplos: 10 certezas certas seguidas, recuperar doença que caiu; nenhuma por tempo ou login. **Depende de:** 5.1. **Arquivos:** `content/conquistas.json`, `autoload/progresso.gd`, `telas/tela_caderno.gd`, testes
- [ ] **7.8 Treino por queixa** (P)
  - **Pronto:** escolher "dor no peito" ou "falta de ar"; só paga caso novo ou vencido. **Depende de:** 7.3, 8.3 e 30 casos. **Arquivos:** `nucleo/plantao.gd`, `telas/tela_modos.gd`, testes

**Checkpoint G:** simulador com melhorias novas; 3 plantões seguidos parecem diferentes entre si.

---

## Fase 8: casos
É o que mais limita o jogo: com 10 casos, tudo já apareceu no segundo plantão. Corre em paralelo desde a Fase 1.

- [ ] **8.1 [Você] Revisão médica dos 10 casos atuais** (`docs/revisao-medica.md`)
- [ ] **8.2 A versão da loja ignora rascunho** (P)
  - **Pronto:** com a opção de loja ligada, só entram casos aprovados; faltando caso, a exportação falha com aviso claro. **Depende de:** nada. **Arquivos:** `autoload/conteudo.gd`, `nucleo/validador.gd`, testes
- [ ] **8.3 Queixa, sósia e variação no formato** (M)
  - **Pronto:** o caso diz a queixa, com quais doenças se confunde, 2 ou 3 rostos e falas de chegada, e faixas dos sinais; os 10 atuais seguem válidos. **Depende de:** 1.8. **Arquivos:** `docs/formato-de-caso.md`, `nucleo/validador.gd`, `nucleo/atendimento.gd`, testes
- [ ] **8.4 [Você] [Arte] Lista A de pacientes novos** (`docs/arte/pedidos-gemini.md`, item 3)
- [ ] **8.5 Lote 2a: pneumonia, pneumotórax, hemorragia digestiva** (M). Usados no ato 2
- [ ] **8.6 Lote 2b: colecistite, trombose na perna** (M). Usados no ato 2
- [ ] **8.7 Monóxido de carbono, chefe do episódio 23** (P)
  - **Pronto:** resolvido sem exame, pela pergunta certa; o texto do oxímetro tem fonte. **Depende de:** 8.3
- [ ] **8.8 Lote 3, sósias dos que já existem** (M, 5 casos). Exemplo: pericardite contra infarto
- [ ] **8.9 a 8.11 Lotes 4 a 6** (M cada, 5 casos), até passar de 30
  - **Pronto, em todo lote:** 2 referências atuais por caso, validador e simulador passam, revisão médica anotada, **sem publicar na loja antes de aprovado**. **Dependem de:** 8.3 e da arte

**Checkpoint H:** 20 casos aprovados para abrir o ato 2; 30 para as lojas.

---

## Fase 9: atos 2 e 3
Só começa se o Checkpoint E passar.

- [ ] **9.1 [Você] [Arte] Lotes B e C:** Lídia, Téo, Dr. Otávio, a gata Dipirona e expressões (seção 7 de `docs/historia.md`)
- [ ] **9.2 Episódios 7 a 11** (M, 10 cenas e visitas 2 a 6). **Depende de:** 6.1, 6.5, 8.5
- [ ] **9.3 Episódios 12 a 16: a pasta se abre** (M, 10 cenas). **Depende de:** 9.2, 8.6
- [ ] **9.4 Dividir a casa: Nanda ou Caio** (P)
  - **Pronto:** a escolha do episódio 14 muda o quarto dos fundos e as falas até o fim. **Depende de:** 9.3, 5.8
- [ ] **9.5 Episódios 17 a 22** (M, 12 cenas e visitas 7 a 9). **Depende de:** 9.3
- [ ] **9.6 A última noite** (M)
  - **Pronto:** episódio 23 com chefe fixo e sem preceptora; todos sobrevivem; o que muda é a hora em que você falou. **Depende de:** 8.7, 9.5
- [ ] **9.7 Prova e 3 finais por calibração** (M)
  - **Pronto:** 10 perguntas do caderno com aposta; ninguém é reprovado; os 3 finais aparecem em teste. **Depende de:** 1.10, 9.6
- [ ] **9.8 Depois do final** (P)
  - **Pronto:** título R1, Téo como dupla, refazer a última noite, "noite de serra" mensal. **Depende de:** 9.7

**Pronto, em todo lote de cenas:** falas dentro do limite do validador; cada cena funciona sem escolha marcada; temas pesados seguem a seção 5 de `docs/historia.md`; você leu antes de publicar.

**Checkpoint I:** alguém de fora termina a história e sabe contar o que houve com Lídia.

---

## Fase 10: lojas
- [ ] **10.1 [Você] Perguntar antes de pagar** (fazer já, a resposta demora)
  - **Pronto:** resposta por escrito do Google sobre exigir conta de organização para jogo educativo de medicina e se MEI serve; o mesmo com a Apple (regra 5.1.1).
- [ ] **10.2 Privacidade, aviso médico e declaração de saúde** (P). **Depende de:** 4.7
- [ ] **10.3 Ícone, capturas e texto da loja** (M). **Depende de:** Fase 3
- [ ] **10.4 Pacote Android assinado** (M). **Pronto:** instala e joga um plantão em aparelho real. **Depende de:** 8.2, 10.1
- [ ] **10.5 [Você] Teste fechado:** 12 pessoas por 14 dias seguidos, se a conta for pessoal. **Depende de:** 10.4
- [ ] **10.6 iPhone pela nuvem e TestFlight** (M). **Depende de:** 10.4, 10.1
- [ ] **10.7 Notificação opcional** (P)
  - **Pronto:** desligada por padrão, no máximo 1 por dia, só avisa paciente vencido, sem culpa. **Depende de:** 10.4
- [ ] **10.8 Levar o progresso da web para o app** (P)
  - **Pronto:** código para copiar e colar, sem conta. **Depende de:** 1.12

**Checkpoint J:** app aprovado nas duas lojas, só com casos revisados.

## Fase 11: depois do lançamento
- [ ] **11.1 Primeiro pacote pago de especialidade:** 10 casos e um arco de 4 cenas, conteúdo visível antes da compra, sem moeda paga
- [ ] **11.2 Capítulo novo e caso-chefe por mês**
- [ ] **11.3 Placar por turma com servidor:** só reavaliar com uns 2 mil jogadores por semana
