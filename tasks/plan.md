# Plano do RZERO: do protótipo às lojas

Fontes: `docs/GDD.md` (v0.3), `docs/design/plano-hig.md` (fases 3 a 6), `docs/SKILLS.md` e o código em 21/12/2026.
Tarefas detalhadas em `tasks/todo.md`.

## Visão geral

Já existe um postinho jogável na web: um caso (dor torácica, ainda em rascunho), loja com 3 equipamentos, sons e as fases 1 e 2 da HIG.
O plano leva o jogo até a **primeira versão na Google Play**, depois ao **iOS** e, por último, às **compras no app e à UPA**.
A ordem segue três regras:

1. **O que bloqueia a loja vem primeiro.** Google Play antes do iOS: custa US$25 uma vez, não precisa de Mac e o teste fechado de 14 dias é o caminho mais longo do calendário.
2. **Risco cedo.** O build Android no celular de verdade vem logo no começo, para descobrir cedo problemas de desempenho, área segura e vibração.
3. **Fatias verticais.** Cada tarefa entrega algo jogável e testável, nunca "toda a lógica" ou "toda a interface" separadas.

## O que já está pronto

- Motor de casos em JSON com validador e 9 testes de unidade.
- Postinho isométrico com arte HD do Gemini, recepcionista, paciente que entra e senta.
- Atendimento em 4 abas, resultado com estrelas, nota e recompensas.
- Loja com oxímetro, glicosímetro e eletrocardiógrafo. Salvamento local.
- Sons, versão web no GitHub Pages com deploy automático.
- HIG fase 1 (área segura, texto 17 pt ajustável, alvos de 44 pt) e fase 2 (cor nunca sozinha, menos movimento, vibração, leitor de tela).

## Decisões de arquitetura

- **Plantão lê os casos do disco.** Hoje `postinho.gd` aponta para um único caso fixo. Ele passa a sortear de `Casos.todos()` filtrando pela unidade, e cada caso diz qual paciente (sprite) usa. Adicionar caso continua sem mexer em código.
- **Um motor de quiz só.** A prova da faculdade, o quiz relâmpago e a prova de passagem para a UPA usam o mesmo motor e o mesmo banco de questões em JSON (`content/questoes/`), com o mesmo validador e o mesmo botão de reportar erro.
- **Builds no GitHub Actions.** Android (APK de teste e AAB da loja) em Linux. iOS em macOS na nuvem, com chave da API do App Store Connect guardada nos segredos do repositório. Nenhum segredo no código.
- **Sem servidor próprio.** Reportar erro e analytics usam serviços gratuitos externos (ver perguntas em aberto). Save continua só no aparelho.
- **Compras no app por último.** O jogo base fica completo e grátis antes de qualquer pacote pago (GDD seção 8, HIG 5.3).

## Grafo de dependências

```
T01 build Android de teste ─────────────────────────────┐
                                                        │
T02 plantão com fila de casos ──┬─ T03 energia           │
                                ├─ T05 caso hipertensão ─┤
                                └─ T06 caso palpitação ──┤
T04 revisão médica (você) ── vale para T05, T06, T08 ────┤
                                                        │
T07 motor de quiz + banco ──┬─ T08 questões cardio       │
                            ├─ T11 prova da faculdade    │
                            ├─ T12 quiz relâmpago        │
                            └─ T10 prova de passagem ← T09 XP
T13 aula de ECG ── T11 ── T14 formatura e tutorial       │
                                                        │
T15 reportar erro ─┐                                    │
T16 analytics      ├─ T19 Ajustes completos             │
T17 privacidade ───┘                                    │
T18 escrita · T20 contraste e proporções · T21 ícone    │
                                                        ▼
                         T22 conta Play ── T23 AAB assinado ── T24 ficha da loja
                                                        └── T25 teste fechado 14 dias ── T26 publicação
                         T27 conta Apple ── T28 build iOS ── T29 TestFlight ── T30 iPhone real ── T31 publicação
                         T32 compras Android ─┐
                         T33 compras iOS ─────┴─ T35 UPA e primeiro pacote
```

## Lista de tarefas

### Fase A: fundação e risco cedo
- [ ] T01 Build Android de teste no GitHub Actions (M)
- [ ] T02 Plantão com fila de casos e resumo do dia (M)
- [ ] T03 Energia que limita os atendimentos (S)

**Checkpoint A:** APK instalado num Android real; um plantão de 3 pacientes roda do começo ao resumo do dia.

### Fase B: conteúdo do postinho
- [ ] T04 Revisão médica do caso de dor torácica (você)
- [ ] T05 Caso de hipertensão (M)
- [ ] T06 Caso de palpitação que pede ECG (M)

**Checkpoint B:** os 3 casos do GDD aprovados por você e sorteados no plantão.

### Fase C: quiz e progressão
- [ ] T07 Motor de quiz e banco de questões em JSON (M)
- [ ] T08 20 questões de cardio revisadas (M)
- [ ] T09 XP com barra de progresso até a prova (S)
- [ ] T10 Prova de passagem para a UPA, UPA "em breve" (S)

**Checkpoint C:** um jogador sai do primeiro plantão, junta XP, faz a prova e vê a UPA liberada.

### Fase D: faculdade (tutorial)
- [ ] T11 Prova da faculdade: 10 questões com tempo (S)
- [ ] T12 Quiz relâmpago como evento do plantão (S)
- [ ] T13 Aula de ECG normal, jogo visual (M)
- [ ] T14 Formatura, primeira abertura e dicas no contexto (M)

**Checkpoint D:** um colega que nunca viu o jogo vai da faculdade ao fim do primeiro plantão sem ajuda.

### Fase E: polimento para a loja
- [ ] T15 Botão de reportar erro em casos e questões (S)
- [ ] T16 Analytics sem cookies com 4 eventos (S)
- [ ] T17 Aviso educacional e política de privacidade (S)
- [ ] T18 Escrita: glossário, verbos nos botões, unslop (S)
- [ ] T19 Ajustes completos (S)
- [ ] T20 Aumentar contraste e capturas em 4 proporções (S)
- [ ] T21 Ícone e tela de abertura (S)

**Checkpoint E:** a versão web passa por todos os testes e por uma rodada com 3 colegas.

### Fase F: Google Play
- [ ] T22 Conta de desenvolvedor Google Play (você, US$25)
- [ ] T23 AAB assinado no GitHub Actions (M)
- [ ] T24 Ficha da loja e formulários (S)
- [ ] T25 Teste fechado: 12 testadores por 14 dias (você e Claude)
- [ ] T26 Publicação na Google Play

**Checkpoint F:** RZERO público na Google Play.

### Fase G: iOS
- [ ] T27 Conta Apple Developer (você, US$99/ano)
- [ ] T28 Build iOS no macOS da nuvem (M)
- [ ] T29 Assinatura e envio ao TestFlight (M)
- [ ] T30 Teste no iPhone real e rótulos de acessibilidade (S)
- [ ] T31 Revisão da Apple e publicação

**Checkpoint G:** RZERO público na App Store.

### Fase H: depois do lançamento
- [ ] T32 Compras no app no Android + restaurar compras (M)
- [ ] T33 Compras no app no iOS (StoreKit 2) (M)
- [ ] T34 Pedido de avaliação (S)
- [ ] T35 UPA jogável e primeiro pacote de especialidade (fatiar quando chegar a vez)
- [ ] T36 Plantão noturno (modo escuro) (S)
- [ ] T37 Conquistas no Game Center e no Play Games (M)

### Trilha paralela (pode andar a qualquer momento)
- Arte do Gemini: pacientes novos (T05, T06), reformas, ícone (T21). Você gera, Claude recorta e encaixa.
- Divulgação: plano de Reels (`marketing:campaign-plan`) assim que os 3 casos existirem; checar @ do Instagram.
- Reforma da sala com moedas (GDD seção 4): entra quando houver arte de uma reforma.

## Verificação padrão (vale para toda tarefa de código)

1. Testes de unidade: `godot --headless --path . --script res://testes/rodar_testes.gd`
2. Teste de entrada: `xvfb-run -a godot --path . --audio-driver Dummy --resolution 360x640 res://testes/entrada.tscn`
3. Capturas em comum, iPhone e iPad, texto normal e Enorme (`testes/capturas.tscn`), olhadas uma a uma.
4. Pacote exportado roda sem erro (`--export-pack "Web"` + `--main-pack`).
5. Revisão de código antes do commit. Nada vai para o site sem você aprovar.

Além disso vale a definição de pronto da skill: critérios de aceite cumpridos, sem regressão, sem código morto, docs atualizados.

## Riscos e como reduzir

| Risco | Impacto | Como reduzir |
|---|---|---|
| Revisão médica vira gargalo (só você revisa) | Alto | Casos curtos, uma referência por conduta, revisão em lote por checklist; Claude confere referências no PubMed antes de mandar |
| Arte do Gemini não fica igual entre pacientes | Médio | Prompts com a mesma folha de referência; recorte por `importar_hd.py`; reaproveitar corpo e trocar rosto/roupa |
| Jogo pesado no Android modesto (pacote web já tem 12 MB) | Médio | T01 cedo; se travar, usar a skill `godot-optimization` antes da Fase F |
| Teste fechado sem 12 testadores ativos por 14 dias | Alto | Juntar a lista durante a Fase D; os 14 dias começam assim que T23 sai |
| Assinatura iOS sem Mac dá trabalho | Médio | Usar a chave da API do App Store Connect no CI; só pagar a conta Apple quando a Fase F estiver no fim |
| Plugins de compra no app incompatíveis com o Godot 4.8 | Médio | Fica para depois do lançamento; checar o plugin oficial antes de começar T32 |
| Analytics exige declaração de privacidade nas lojas | Baixo | Serviço sem cookies e sem dado pessoal; declarar exatamente o que for enviado |

## Perguntas em aberto (precisam de você)

1. **Reportar erro vai para onde?** Opções: formulário do Google (grátis, sem login), issue no GitHub (exige conta) ou e-mail.
2. **Analytics:** GoatCounter, Cloudflare Web Analytics ou nenhum na versão 1? No app nativo o GoatCounter funciona por chamada direta; o Cloudflare só na web.
3. **Prova de passagem:** quiz de questões (mais simples) ou um caso clínico difícil como chefão?
4. **Personagem:** escolher gênero e aparência desde a faculdade ou depois?
5. **Música:** pacote CC0 ou sem música na versão 1?
6. **Testadores:** quem são os 12 colegas do teste fechado?
