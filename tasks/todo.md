# Tarefas do RZERO

Ordem de execução de cima para baixo. Visão geral, riscos e perguntas em `tasks/plan.md`.
"Verificação padrão" = os 5 passos da seção de mesmo nome em `tasks/plan.md`.
Tamanho: XS (1 arquivo), S (1–2), M (3–5), L (5–8). Nada maior que M sem antes fatiar.
Dono: **Claude** escreve o código e o rascunho; **você** revisa, aprova, paga contas e gera arte.

---

## Fase A: fundação e risco cedo

### T01 Build Android de teste no GitHub Actions
**Descrição:** criar o preset de exportação Android (retrato, permissão de vibrar, ícone provisório) e um workflow que gera um APK de depuração a cada push no branch de trabalho. Serve para jogar no celular de verdade desde já e achar cedo problemas de desempenho, área segura e vibração.
**Aceite:**
- [ ] O workflow gera um APK como artefato baixável.
- [ ] O APK instala e abre num Android real; o postinho roda inteiro.
- [ ] O preset pede só a permissão `VIBRATE`.
**Verificação:** workflow verde; você instala o APK e manda print ou vídeo; `mobile-release-check:mobile-check` sem problema grave.
**Depende de:** nada.
**Arquivos:** `export_presets.cfg`, `.github/workflows/android.yml`, `docs/SKILLS.md`.
**Tamanho:** M. **Dono:** Claude (código), você (teste no aparelho).

### T02 Plantão com fila de casos e resumo do dia
**Descrição:** o postinho deixa de usar um caso fixo. No começo do dia sorteia de 3 a 5 casos da unidade (sem repetir no mesmo dia), atende um por vez e, no fim, mostra o resumo do dia (XP, moedas, reputação, o que aprendeu) e avança o dia no save. Cada caso diz no JSON qual paciente usa.
**Aceite:**
- [ ] Com 1 caso no disco, o plantão funciona (repete o caso, com aviso no log).
- [ ] Adicionar um JSON novo em `content/casos/` coloca o caso no sorteio sem mexer em código.
- [ ] O resumo do dia aparece depois do último paciente e o dia avança no save.
**Verificação:** verificação padrão + teste de unidade do sorteio + teste de entrada que joga um plantão inteiro.
**Depende de:** nada.
**Arquivos:** `scripts/jogo/postinho.gd`, `scripts/jogo/estado.gd`, `scripts/motor/casos.gd`, `scripts/ui/resumo_dia_ui.gd` (novo), `testes/`.
**Tamanho:** M.

### T03 Energia que limita os atendimentos
**Descrição:** cada atendimento gasta energia; a energia enche no começo do dia. Quando acaba, o plantão fecha e vai para o resumo. HUD mostra a energia com ícone e número (nunca só cor).
**Aceite:**
- [ ] Energia aparece no HUD e cai a cada atendimento.
- [ ] Sem energia, o próximo paciente não entra e o dia termina.
- [ ] O valor é salvo e recarrega no dia seguinte.
**Verificação:** verificação padrão + teste de unidade da energia.
**Depende de:** T02.
**Arquivos:** `scripts/jogo/estado.gd`, `scripts/jogo/postinho.gd`, `testes/rodar_testes.gd`.
**Tamanho:** S.

### Checkpoint A
- [ ] Todos os testes passam; pacote web e APK rodam.
- [ ] Um plantão de 3 pacientes vai do começo ao resumo do dia.
- [ ] Você jogou no Android e aprovou antes de seguir.

---

## Fase B: conteúdo do postinho

### T04 Revisão médica do caso de dor torácica
**Descrição:** você revisa o caso `postinho-dor-toracica` (condutas, pontuação, ensinamento, referências). Claude prepara um checklist de revisão de uma página e aplica as correções. O caso passa de rascunho para aprovado, com seu nome e data no campo `revisao`.
**Aceite:**
- [ ] Checklist de revisão em `docs/` usado para todos os casos daqui em diante.
- [ ] Caso marcado como aprovado; validador rejeita caso sem revisão em build de loja.
**Verificação:** testes de unidade; você assina o checklist.
**Depende de:** nada.
**Arquivos:** `content/casos/postinho-dor-toracica.json`, `scripts/motor/casos.gd`, `docs/revisao-medica.md` (novo).
**Tamanho:** S. **Dono:** você revisa, Claude ajusta.

### T05 Caso de hipertensão
**Descrição:** caso original de hipertensão arterial conduzida no próprio postinho (diagnóstico, metas, tratamento inicial), com referências da diretriz brasileira conferidas no PubMed. Paciente novo com arte do Gemini.
**Aceite:**
- [ ] JSON passa no validador e entra no sorteio do plantão.
- [ ] Toda conduta tem referência com ano; ensinamento em 2 ou 3 frases.
- [ ] Você aprovou pelo checklist de T04.
**Verificação:** verificação padrão + teste de unidade que joga a conduta ideal e tira 3 estrelas.
**Depende de:** T02, T04 (checklist). Arte do paciente (trilha paralela).
**Arquivos:** `content/casos/postinho-hipertensao.json`, `assets/` (sprite), `testes/rodar_testes.gd`.
**Tamanho:** M.

### T06 Caso de palpitação que pede ECG
**Descrição:** caso de palpitação em que o diagnóstico precisa de ECG. Sem o eletrocardiógrafo comprado, a opção aparece bloqueada com o motivo; com ele, o traçado é desenhado por código. Primeira vez que a loja muda o caso.
**Aceite:**
- [ ] Sem eletrocardiógrafo: opção de ECG bloqueada com texto explicando; o caso ainda tem conduta razoável (encaminhar).
- [ ] Com eletrocardiógrafo: traçado do ritmo do caso aparece e pontua.
- [ ] Você aprovou pelo checklist.
**Verificação:** verificação padrão + captura do traçado + teste de unidade dos dois caminhos.
**Depende de:** T02, T04. Arte do paciente.
**Arquivos:** `content/casos/postinho-palpitacao.json`, `scripts/motor/ecg.gd`, `testes/rodar_testes.gd`.
**Tamanho:** M.

### Checkpoint B
- [ ] Os 3 casos do GDD aprovados e sorteados no plantão.
- [ ] Comprar o eletrocardiógrafo muda o caso de palpitação.

---

## Fase C: quiz e progressão

### T07 Motor de quiz e banco de questões
**Descrição:** formato JSON de questão (enunciado, alternativas, gabarito, comentário, referência, revisão) com validador, e uma tela de quiz reutilizável: com ou sem tempo, N questões, comentário depois de cada resposta, resultado no fim. Serve para a prova da faculdade, o quiz relâmpago e a prova de passagem.
**Aceite:**
- [ ] Validador recusa questão sem gabarito, sem referência ou com alternativa repetida.
- [ ] Tela de quiz passa nos alvos de 44 pt e no texto Enorme.
- [ ] Resposta certa e errada têm ícone e texto, não só cor.
**Verificação:** verificação padrão + testes do validador.
**Depende de:** nada (pode andar junto com a Fase B).
**Arquivos:** `scripts/motor/quiz.gd`, `scripts/ui/quiz_ui.gd`, `content/questoes/`, `testes/`.
**Tamanho:** M.

### T08 20 questões de cardio revisadas
**Descrição:** 20 questões originais de cardiologia e emergência no nível do internato, com comentário e referência. Nada copiado de prova ou cursinho.
**Aceite:**
- [ ] 20 questões passam no validador.
- [ ] Você aprovou todas pelo checklist.
**Verificação:** testes de unidade; revisão sua.
**Depende de:** T07, T04.
**Arquivos:** `content/questoes/cardio-*.json`.
**Tamanho:** M. **Dono:** Claude rascunha, você revisa.

### T09 XP com barra até a prova
**Descrição:** o XP ganho em atendimentos e quizzes enche uma barra no HUD até o valor que libera a prova de passagem. O resumo do dia mostra quanto falta.
**Aceite:**
- [ ] Barra visível no HUD com número ("120 / 300 XP").
- [ ] Ao chegar no limite, aparece o aviso da prova.
**Verificação:** verificação padrão.
**Depende de:** T02.
**Arquivos:** `scripts/jogo/estado.gd`, `scripts/jogo/postinho.gd`.
**Tamanho:** S.

### T10 Prova de passagem para a UPA
**Descrição:** com XP suficiente, a prova fica disponível (formato decidido na pergunta 3 do plano). Passando, a UPA aparece no mapa como "em breve"; não passando, mostra o que estudar e deixa tentar no dia seguinte.
**Aceite:**
- [ ] Aprovação salva e não some ao reabrir o jogo.
- [ ] Reprovação explica o que revisar e nunca trava o jogador.
**Verificação:** verificação padrão + teste de entrada que faz a prova.
**Depende de:** T07, T08, T09.
**Arquivos:** `scripts/jogo/estado.gd`, `scripts/jogo/postinho.gd`, `content/provas/upa.json`.
**Tamanho:** S.

### Checkpoint C
- [ ] Do primeiro plantão à UPA liberada sem erro.
- [ ] Revisão com você antes da faculdade.

---

## Fase D: faculdade (tutorial)

### T11 Prova da faculdade
**Descrição:** quiz de 10 questões com tempo, usando o motor de T07. Nota mínima para formar; quem não passa refaz na hora com outras questões.
**Aceite:** [ ] 10 questões com tempo; [ ] resultado leva à formatura ou à nova tentativa.
**Verificação:** verificação padrão.
**Depende de:** T07, T08.
**Arquivos:** `content/provas/faculdade.json`, `scripts/jogo/faculdade.gd` (novo).
**Tamanho:** S.

### T12 Quiz relâmpago no plantão
**Descrição:** às vezes, no meio do dia, chega um quiz relâmpago de 3 questões que dá XP e moedas extras. Pode recusar sem perder nada.
**Aceite:** [ ] aparece no máximo 1 vez por dia; [ ] recusar não pune.
**Verificação:** verificação padrão + teste de unidade da chance de aparecer.
**Depende de:** T02, T07, T08.
**Arquivos:** `scripts/jogo/postinho.gd`, `scripts/jogo/estado.gd`.
**Tamanho:** S.

### T13 Aula de ECG normal
**Descrição:** jogo visual curto: o traçado é desenhado por código e o jogador toca na onda pedida (P, QRS, T, intervalo PR). Ensina a ler o ECG normal antes da prova.
**Aceite:**
- [ ] 5 a 8 desafios, cada um com dica depois de errar.
- [ ] Alvos de toque de pelo menos 44 pt; funciona com menos movimento.
**Verificação:** verificação padrão + capturas.
**Depende de:** nada (usa `scripts/motor/ecg.gd`).
**Arquivos:** `scripts/ui/aula_ecg_ui.gd`, `scripts/motor/ecg.gd`, `testes/`.
**Tamanho:** M.

### T14 Formatura, primeira abertura e dicas no contexto
**Descrição:** jogo novo começa na faculdade (aula → prova → formatura) e a formatura leva ao postinho. A recepcionista dá dicas curtas só até o jogador usar cada recurso pela primeira vez; dá para pular. Save antigo pula a faculdade.
**Aceite:**
- [ ] Jogo novo: faculdade → postinho sem tela de texto longa.
- [ ] Cada dica some depois do primeiro uso do recurso e volta por "Rever tutorial" (T19).
- [ ] Save de antes desta versão abre direto no postinho.
**Verificação:** verificação padrão + teste de entrada do jogo novo inteiro.
**Depende de:** T11, T13.
**Arquivos:** `scripts/jogo/faculdade.gd`, `scripts/jogo/estado.gd`, `scripts/jogo/postinho.gd`, `project.godot`.
**Tamanho:** M.

### Checkpoint D
- [ ] Um colega novo vai da faculdade ao fim do primeiro plantão sem ajuda (você observa).
- [ ] Revisão com você antes do polimento.

---

## Fase E: polimento para a loja

### T15 Reportar erro
**Descrição:** botão "Reportar erro" no resultado do caso e no comentário de cada questão. Abre o canal escolhido (pergunta 1 do plano) já com o id do caso ou da questão preenchido.
**Aceite:** [ ] o relato chega com o id certo; [ ] nenhum dado pessoal enviado sem o jogador digitar.
**Verificação:** verificação padrão + um relato de teste recebido por você.
**Depende de:** T07; decisão da pergunta 1.
**Arquivos:** `scripts/ui/resultado_ui.gd`, `scripts/ui/quiz_ui.gd`.
**Tamanho:** S.

### T16 Analytics sem cookies
**Descrição:** 4 eventos: terminou o tutorial, terminou o primeiro plantão, voltou no dia seguinte, voltou em 7 dias. Sem identificador pessoal. Desligável em Ajustes.
**Aceite:** [ ] eventos aparecem no painel do serviço; [ ] desligado, nada é enviado.
**Verificação:** verificação padrão + conferência no painel.
**Depende de:** T14; decisão da pergunta 2.
**Arquivos:** `scripts/jogo/analytics.gd` (novo), `scripts/jogo/estado.gd`.
**Tamanho:** S.

### T17 Aviso educacional e política de privacidade
**Descrição:** aviso fixo "conteúdo educacional, não substitui orientação médica" na primeira abertura e nos Ajustes; página de privacidade no GitHub Pages dizendo exatamente o que o jogo guarda e envia.
**Aceite:** [ ] página pública com endereço fixo; [ ] texto bate com o que T16 envia.
**Verificação:** página abre no celular; você aprova o texto.
**Depende de:** T16.
**Arquivos:** `web/privacidade.html` (novo), `.github/workflows/web.yml`.
**Tamanho:** S.

### T18 Escrita
**Descrição:** glossário dos termos do jogo (plantão, reputação, prontuário…), verbos em todos os botões, mensagens de erro que dizem o que fazer. Passar `unslop` nas falas e `design:ux-copy` nos botões.
**Aceite:** [ ] nenhum botão "OK" que confirme ação; [ ] mesmos termos em todas as telas.
**Verificação:** capturas de todas as telas revisadas por você.
**Depende de:** T14 (textos do tutorial já existem).
**Arquivos:** `docs/design/glossario.md` (novo), textos em `scripts/ui/`.
**Tamanho:** S.

### T19 Ajustes completos
**Descrição:** completar a tela de Ajustes da HIG 3.1: rever tutorial, reportar erro geral, analytics liga/desliga, privacidade, créditos e aviso educacional.
**Aceite:** [ ] cada linha diz o que acontece; [ ] tudo salvo; [ ] cabe em 360×640 com texto Enorme (rola).
**Verificação:** verificação padrão.
**Depende de:** T14, T15, T16, T17.
**Arquivos:** `scripts/jogo/postinho.gd` (ou `scripts/ui/ajustes_ui.gd` se crescer), `testes/entrada.gd`.
**Tamanho:** S.

### T20 Aumentar contraste e proporções
**Descrição:** com "Aumentar contraste" do sistema ligado, texto suave vira tinta e botões ganham contorno mais grosso (HIG 4.3). Capturas automáticas em 9:16, 19,5:9 e 4:3 sem nada cortado (HIG 4.4).
**Aceite:** [ ] contraste ≥ 4,5:1 em todo texto pequeno; [ ] nenhuma tela cortada nas 3 proporções.
**Verificação:** verificação padrão + folha de capturas.
**Depende de:** nada.
**Arquivos:** `scripts/ui/tema.gd`, `testes/capturas.gd`.
**Tamanho:** S.

### T21 Ícone e tela de abertura
**Descrição:** Claude escreve o prompt do ícone (1024×1024, uma ideia só, variantes escura e tingida); você gera no Gemini; Claude exporta os tamanhos de Android e iOS e põe a cor `#221b22` na abertura.
**Aceite:** [ ] ícone legível em 48 px; [ ] abertura sem texto, mesma cor do jogo.
**Verificação:** APK de T01 com o ícone novo na tela inicial do celular.
**Depende de:** T01.
**Arquivos:** `icon.png`, `assets/icone/`, `export_presets.cfg`.
**Tamanho:** S.

### Checkpoint E
- [ ] Todos os testes passam; nenhum caso ou questão em rascunho.
- [ ] Rodada com 3 colegas pela versão web, problemas corrigidos.
- [ ] Você aprova começar a Fase F.

---

## Fase F: Google Play

### T22 Conta de desenvolvedor Google Play
**Descrição:** você cria a conta (US$25, uma vez) e verifica a identidade. Pode começar durante a Fase E, porque a verificação demora alguns dias.
**Aceite:** [ ] conta ativa e app "RZERO" criado no Play Console.
**Depende de:** nada. **Dono:** você.

### T23 AAB assinado no GitHub Actions
**Descrição:** gerar a chave de envio, guardar nos segredos do repositório e fazer o workflow gerar o AAB de lançamento com versão automática. `targetSdk` exigido pela Play no momento.
**Aceite:** [ ] AAB aceito pelo Play Console; [ ] chave fora do repositório.
**Verificação:** `mobile-release-check:mobile-release` sem pendência; upload na trilha de teste interno.
**Depende de:** T01, T22.
**Arquivos:** `.github/workflows/android.yml`, `export_presets.cfg`.
**Tamanho:** M.

### T24 Ficha da loja e formulários
**Descrição:** título, descrição curta e longa, capturas e vídeo curto (skill `aso`); classificação indicativa, segurança dos dados (bate com T17), público-alvo adulto.
**Aceite:** [ ] Play Console sem pendência na ficha.
**Depende de:** T17, T21. **Tamanho:** S.

### T25 Teste fechado
**Descrição:** pelo menos 12 testadores ativos por 14 dias seguidos (exigência da Play para contas pessoais novas). Claude lê os relatos de erro e corrige; você recruta e lembra os colegas.
**Aceite:** [ ] 14 dias com 12+ testadores; [ ] erros graves corrigidos.
**Depende de:** T23, T24. **Dono:** você e Claude.

### T26 Publicação
**Descrição:** pedir acesso à produção, responder o questionário da Play e publicar.
**Aceite:** [ ] RZERO público na Google Play.
**Depende de:** T25.

---

## Fase G: iOS

### T27 Conta Apple Developer
**Descrição:** você paga (US$99/ano) só quando a Fase F estiver no teste fechado, para não pagar ano parado.
**Depende de:** T25 em andamento. **Dono:** você.

### T28 Build iOS no macOS da nuvem
**Descrição:** preset iOS e workflow em macOS que gera o projeto Xcode pelo Godot e compila sem assinatura. Confere `mix_with_others`, área segura e ícones.
**Aceite:** [ ] workflow verde até o `.xcarchive` sem assinatura.
**Depende de:** T21. **Arquivos:** `export_presets.cfg`, `.github/workflows/ios.yml`. **Tamanho:** M.

### T29 Assinatura e TestFlight
**Descrição:** chave da API do App Store Connect nos segredos; o workflow assina e envia ao TestFlight.
**Aceite:** [ ] build aparece no TestFlight do seu iPhone.
**Depende de:** T27, T28. **Tamanho:** M.

### T30 Teste no iPhone real
**Descrição:** conferir o que só o aparelho mostra (HIG fase 2): Reduzir movimento, VoiceOver lendo os rótulos, força da vibração, Dynamic Island, som com música de outro app. Declarar só os rótulos de acessibilidade verificados.
**Aceite:** [ ] lista "Conferir no aparelho real" do `plano-hig.md` toda marcada.
**Depende de:** T29. **Tamanho:** S.

### T31 Revisão da Apple e publicação
**Descrição:** ficha da App Store (reaproveita T24), privacidade, envio para revisão, correções pedidas, publicação.
**Aceite:** [ ] RZERO público na App Store.
**Depende de:** T30.

---

## Fase H: depois do lançamento

### T32 Compras no app no Android
**Descrição:** plugin de Google Play Billing para pacotes não consumíveis, "Restaurar compras" na loja e nos Ajustes, preço vindo do sistema.
**Aceite:** [ ] compra de teste libera o pacote; [ ] reinstalar e restaurar devolve o pacote.
**Depende de:** T26, T35 (precisa haver pacote para vender). **Tamanho:** M.

### T33 Compras no app no iOS
**Descrição:** o mesmo de T32 com StoreKit 2; loja escondida se o aparelho não puder comprar.
**Depende de:** T31, T32. **Tamanho:** M.

### T34 Pedido de avaliação
**Descrição:** `requestReview` do sistema depois do 3º plantão com 3 estrelas, com o resultado já fechado, no máximo 1 vez a cada 3 semanas.
**Depende de:** T26. **Tamanho:** S.

### T35 UPA e primeiro pacote de especialidade
**Descrição:** grande demais para uma tarefa. Quando chegar a vez, rodar este plano de novo só para a UPA (cenário, casos, equipamentos) e para o primeiro pacote.
**Depende de:** T10, T26.

### T36 Plantão noturno
**Descrição:** com o modo escuro do sistema, a sala ganha luz de luminária e janela à noite, painéis escuros com texto claro e contraste conferido (HIG 4.2).
**Depende de:** T20. **Tamanho:** S.

### T37 Conquistas
**Descrição:** conquistas no Game Center e no Play Games (primeiro IAM tratado, 10 plantões sem erro…), acesso só na tela inicial e nos Ajustes (HIG fase 6).
**Depende de:** T26, T31. **Tamanho:** M.
