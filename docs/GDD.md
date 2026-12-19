# Plantão — Documento de Design (GDD)

> Nome provisório. Jogo educativo de carreira médica em pixel art, para estudantes de medicina.
> Versão do documento: 0.3 (dezembro de 2026) · motor: Godot 4

## 1. Visão

Um jogo aconchegante em pixel art em que o jogador vive a carreira médica: da faculdade até virar especialista.
Cada paciente é um caso clínico de verdade. Acertar dá progresso; errar ensina.

- **Público:** estudantes de medicina (revisão para provas, internato e residência).
- **Plataforma:** app para Android e iOS (lojas), com o mesmo código rodando no navegador durante o desenvolvimento e os testes.
- **Custo:** Google Play US$25 (uma vez), Apple US$99/ano (só a partir da etapa de iOS), 15% de comissão das lojas sobre as vendas. O resto é R$0.
- **Língua:** português do Brasil.

### Pilares
1. **Medicina correta antes de tudo.** Todo conteúdo tem referência e passa por revisão humana antes de publicar.
2. **Cabe no intervalo.** Uma sessão completa dura ~5 minutos.
3. **Errar ensina, não pune.** O jogador nunca fica travado.
4. **Ver a carreira crescer.** Progresso visível: unidade reformada, equipamentos novos, fases liberadas.

## 2. Carreira (estrutura macro)

| Fase | Cenário | Prova de passagem | Na versão 1? |
|---|---|---|---|
| Faculdade | Campus, sala de aula, biblioteca | Formatura | Sim (curta, tutorial) |
| Postinho | UBS de bairro | Prova para a UPA | Sim |
| UPA | Pronto atendimento | Prova para o hospital | Trancada |
| Hospital | Enfermaria e PS | Prova de residência | Trancada |
| Residência | Hospital-escola da especialidade | Prova de título | Trancada |
| Especialista | Consultório próprio | — | Trancada |

- O avanço precisa de **XP suficiente** e de passar na **prova de passagem** (chefão da fase).
- Na prova de residência o jogador **escolhe a especialidade**. Cada especialidade é um pacote com casos, equipamentos e cenário próprios.

## 3. Ciclo de jogo

### Sessão: 1 plantão = 1 dia no jogo
1. Começa o dia na unidade. Energia cheia.
2. Chegam de 3 a 5 pacientes (cada atendimento gasta energia).
3. Pode haver um **evento** no dia: aula de ECG, quiz relâmpago, plantão noturno.
4. Fim do plantão: resumo do dia (XP, moedas, reputação, o que aprendeu). O progresso é salvo.

### Atendimento (caso clínico)
1. **História:** o paciente conta a queixa; o jogador escolhe as perguntas.
2. **Exame físico:** escolhe o que examinar.
3. **Exames complementares:** só os que a unidade tem (depende dos equipamentos).
4. **Hipótese e conduta:** tratar, observar, encaminhar ou chamar o SAMU.
5. **Desfecho e feedback:** o que aconteceu com o paciente, a conduta ideal e a referência.

Cada escolha pode valer pontos, custar tempo ou mudar o estado do paciente.

### Erro
- O paciente piora ou volta, e a **reputação** da unidade cai um pouco.
- O feedback mostra a conduta certa com a referência.
- Não há morte permanente nem perda de progresso.

## 4. Economia e progressão

| Recurso | Como ganha | Para que serve |
|---|---|---|
| XP | Atendimentos e eventos | Libera a prova de passagem |
| Moedas | Atendimentos bem feitos | Reformas, equipamentos, visual |
| Reputação | Acertos (cai com erros) | Multiplica moedas; casos mais raros aparecem com reputação alta |
| Energia | Recarrega a cada dia | Limita os atendimentos por plantão |

### Onde gastar moedas
- **Reformas:** consultório, sala de espera, decoração. Mudam o visual da unidade.
- **Equipamentos:** liberam opções de exame nos casos. Ensinam o que cada nível de atenção tem disponível.
  - Exemplos do postinho: esfigmomanômetro (já vem), oxímetro, glicosímetro, eletrocardiógrafo.
- **Visual do personagem:** jaleco, estetoscópio, cabelo. Puramente estético.

## 5. Conteúdo da versão 1 (cardiologia e emergência)

### Faculdade (tutorial, 10 a 15 min)
- Aula: como ler um ECG normal (jogo visual).
- Prova: quiz com tempo, 10 questões.
- Formatura: libera o postinho.

### Postinho (3 casos)
1. **Hipertensão arterial:** conduzir no próprio postinho (diagnóstico, metas, tratamento inicial).
2. **Palpitação:** precisa de ECG; o jogador só consegue o exame se já comprou o eletrocardiógrafo.
3. **Dor torácica típica:** reconhecer o risco, fazer as medidas iniciais e chamar o SAMU. Tentar resolver no postinho custa reputação.

### Eventos
- Quiz relâmpago (20 questões de cardio no banco).
- Desafio de ECG (traçados gerados por código).

### Regras de conteúdo
- Casos e questões **originais**. Não copiar provas nem comentários de cursinho.
- Toda conduta cita a referência (diretriz brasileira ou protocolo do Ministério da Saúde) e o ano.
- Claude escreve o rascunho; a revisão médica humana aprova antes de publicar.
- Cada questão tem um botão "reportar erro/sugestão".
- Aviso fixo: conteúdo educacional, não substitui orientação médica.

## 6. Arte e som

- **Estilo:** pixel art com iluminação, sombras suaves, partículas e animações fluidas.
- **Interface:** moderna e limpa, com **texto nítido** (fonte normal, não pixelada) para os casos serem fáceis de ler.
- **Fontes da arte:** pixel art desenhada por código (scripts em `ferramentas/arte/`, paleta fixa, reproduzível). Para definir o clima de cada cenário, artes conceituais geradas no Gemini servem só de referência; o que entra no jogo é redesenhado em pixel art.
- **Escala:** blocos de 16×16; personagens com cerca de 16×32.
- **ECG e esquemas:** desenhados por código dentro do Godot. Sem problema de licença e variações ilimitadas.
- Jogo original: inspirado no gênero de simulação aconchegante, sem copiar arte, nomes ou elementos de outros jogos.

## 7. Tecnologia

- **Motor:** Godot 4 (gratuito, código aberto, sem royalties), linguagem GDScript, renderizador Compatibility (OpenGL ES 3, roda em celulares modestos).
- **Tela:** retrato, base de 360×640 com escala `canvas_items`. Mundo em pixel art 16×16 com câmera em zoom inteiro; interface com texto nítido em alta resolução.
- **Conteúdo em dados:** casos em JSON (`content/casos/`), validados por `scripts/motor/validador.gd`. Adicionar um caso não exige mexer no código.
- **Salvamento:** no próprio aparelho (`user://`). Sem conta na versão 1.
- **Build Android:** exportação do Godot em Linux (GitHub Actions ou local).
- **Build iOS sem Mac:** o Godot gera o projeto Xcode; a compilação e a assinatura rodam em macOS na nuvem (GitHub Actions ou Codemagic, plano gratuito) com chave da API do App Store Connect, e o app vai direto ao TestFlight. Testes em iPhone real via TestFlight.
- **Versão web:** exportação web do Godot para testes rápidos com colegas (GitHub Pages, grátis). A mesma página hospeda a política de privacidade exigida pelas lojas.
- **Analytics:** Cloudflare Web Analytics ou GoatCounter (grátis, sem cookies).
- **Futuro:** login e nuvem (Supabase, plano gratuito), compras dentro do app para os pacotes, exportar para computador (Steam) com o mesmo projeto.

### Métricas da versão 1
- Quantos terminam o tutorial.
- Quantos terminam o primeiro plantão no postinho.
- Quantos voltam no dia seguinte (D1) e em 7 dias (D7).
- Erros reportados por questão.

## 8. Monetização (futuro, nada na versão 1)

- **Grátis para sempre:** faculdade até a prova de residência.
- **Pacotes pagos:** cada especialidade da residência; visuais extras.
- **Como cobrar:** compra dentro do app (Google Play Billing e Apple In-App Purchase). As lojas exigem isso para conteúdo digital e ficam com 15% (programas para quem fatura menos de US$1 milhão/ano).
- A estrutura de conteúdo já separa casos por pacote para isso funcionar depois.

## 9. Divulgação

- Reels curtos: "você acerta esse ECG?" e "o que você faria com esse paciente?", com link para jogar.
- Os traçados e casos do jogo viram o próprio material dos vídeos.

## 10. Roteiro

1. **Protótipo cinza:** um caso clínico jogável do início ao fim, sem arte. Valida o motor de casos.
2. **Postinho jogável:** cenário em pixel art, plantão com energia, 3 casos, moedas e uma reforma.
3. **Faculdade (tutorial):** aula de ECG, prova e formatura.
4. **Polimento:** salvamento, analytics, botão de reportar erro, aviso educacional, política de privacidade.
5. **Google Play:** conta (US$25), teste fechado com pelo menos 12 testadores por 14 dias (os colegas), depois publicação.
6. **iOS:** conta Apple (US$99/ano), build na nuvem, TestFlight, revisão da Apple, publicação.

## 11. Decisões em aberto

- Nome definitivo (checar @ do Instagram e domínio).
- Personagem: gênero e aparência personalizáveis desde o início?
- Música: pacote CC0 ou sem música na versão 1.
