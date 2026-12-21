# RZERO: pesquisa de mercado, retenção e regras (21/12/2026)

**Como ler as fontes.** A rede desta sessão barrou os dois sites que tentei abrir (support.google.com e planalto.gov.br), e parei aí. Todo link web abaixo é **[só resumo]**: li o resumo da busca, não a página. As exceções são os artigos do PubMed, marcados **[PubMed, resumo do artigo aberto]**. Li o GDD inteiro e não alterei nada no repositório.

## O que muda decisões já
1. **Conta pessoal na Google Play pode não servir.** A ajuda do Google lista "health apps, such as medical apps" entre os serviços que pedem conta de **organização**, e ela exige número D-U-N-S. Resolver antes de pagar os US$ 25.
2. **O gargalo é conteúdo, não mecânica.** Com 10 casos e 5 por plantão, o jogo se repete no 3º plantão. O modo diário deve gastar **1 caso por dia**, não 5.
3. **Não achei jogo diário de diagnóstico em português.** É o espaço mais claro, cabe na web e dispensa servidor.
4. **A casa mobiliável tem evidência fraca como motor de retorno.** Vale como progresso visível e barato, não como centro do jogo.

## 1. Concorrência
| Produto | Público e preço | Elogio / queixa |
|---|---|---|
| [Clinical Sense](https://www.androidrank.org/application/clinical_sense/com.medicaljoyworks.clinicalsense) | 1 mi+ instalações no Android, nota 4,66 (13,6 mil), grátis | "quase um jogo" / [conduta contestada e atualização lenta](https://apps.apple.com/us/app/id856082326) |
| [Prognosis](https://justuseapp.com/en/app/392489854/prognosis-your-diagnosis/reviews) | ~1,3 mi no Android (estimativa), 4,8 no iOS, grátis | explicações completas / pontuação incoerente ao refazer |
| [Full Code](https://fullcodemedical.com/reviews) | diz ter 1 mi+; [Pro ~US$ 11,99/mês ou US$ 71,99/ano](https://adapty.io/paywall-library/full-code-medical-simulation/) | divertido para revisar / preço inviável no uso casual |
| [Human Dx](https://www.iatrox.com/blog/human-dx-in-2026-clinical-case-learning-collective-intelligence-and-ai-answers) | grátis; não achei público atual | migrou de treino de casos para respostas com IA |
| [Doctordle](https://doctordle.pages.dev/) e [iatroX Rounds](https://www.iatrox.com/blog/iatrox-rounds-vs-doctordle-comparison) | grátis, web, sem conta; público não publicado | caso diário, arquivo e grade / foco EUA e Reino Unido; resumo por IA no Doctordle |
| [PrescriSIM](https://www.prescrisim.com.br/), [CicloSim](https://www.ciclosim.com/), [SimulaMax](https://simulamax.com.br/), [MedCase](https://apps.apple.com/br/app/medcase-simula%C3%A7%C3%A3o-m%C3%A9dica/id6762118692) | R$ 45 a 50/mês nos dois primeiros; MedCase R$ 199,90/ano | não achei avaliações independentes |
| [Medway](https://www.medway.com.br/conteudos/as-5-principais-funcionalidades-do-aplicativo-da-medway/), [Estratégia MED](https://apps.apple.com/app/id1527416589) | banco de questões; Estratégia até US$ 599,99/ano na loja | volume de questões, não jogo |

- **Espaço vazio** (força média; "não achei" não prova que não existe): português e realidade do SUS, com história, aposta de certeza e sessão curta. Os brasileiros achados vendem simulador ou questões por assinatura.
- **Público:** [~397 mil matriculados em medicina em 2025](https://www.medway.com.br/conteudos/quem-sao-os-estudantes-de-medicina-no-brasil-um-retrato-atualizado/), mas outra fonte dá [266 mil em 2023](https://med.estrategia.com/portal/atualidades/demografia-medica-2025-como-esta-o-cenario-da-graduacao-em-medicina-no-brasil/). "Viral" aqui é ocupar turmas e ligas acadêmicas, não milhões.
- **Implicação:** a queixa que se repete é confiança (conduta velha, nota incoerente). Mostrar referência, data de revisão e botão "contestar conduta".

## 2. O que traz de volta
- **Referência de D1/D7** (média): [mediana ~22% e ~4%](https://investgame.net/wp-content/uploads/2026/01/2026-01-20-Mobile_retention_benchmarks_2026.pdf); [25% melhores: ~30% e 6 a 7%](https://gamedevreports.substack.com/p/gameanalytics-mobile-and-pc-game). Não achei número confiável para educativos. Metas sugeridas (minhas): D1 de 30%, D7 de 8%.
- **Sequência com folga** (forte para o Duolingo, média para você): separar meta diária da sequência deu [+3,3% no D14](https://blog.duolingo.com/improving-the-streak); permitir 2 folgas deu +0,38% de ativos diários. Um "+14% no D7" circula, mas as fontes divergem sobre qual teste o gerou. Isso confirma a regra de folga do GDD.
- **Sequência quebrada desmotiva além do dia perdido** (média/forte, 7 estudos), e poder "consertar" reduz o dano: [Silverman e Barasch](https://udspace.udel.edu/items/42ce576b-8e1f-429a-8541-e29e48dbcfbb).
- **Ligas** (média): o Duolingo diz que [competição funcionou para muitos](https://blog.duolingo.com/duolingo-leagues-leaderboards/). Mas [um contador de jogadas copiado de outro jogo não mudou nada](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth): mecânica emprestada sem encaixe falha.
- **Partida curta com aposta** (média): Marvel Snap uniu [batalhas de 3 minutos e o cubo de apostas do gamão](https://www.gdcvault.com/play/1029024/Designing-MARVEL-SNAP), [após nove protótipos](https://mobilegamer.biz/second-dinners-ben-brode-reveals-marvel-snaps-recipe-for-success-literally/). Seu núcleo é parente direto: vale polir antes de somar modos.
- **Balatro** (média): o criador é [contra microtransações](https://www.rollingstone.com/culture/rs-gaming/balatro-localthunk-interview-1235214060/); cresceu com [demo grátis no Reddit e streamers](https://www.gamesradar.com/games/roguelike/balatro-was-a-pain-in-the-ass-to-market-but-it-started-getting-better-once-players-started-cracking-open-the-demo-so-they-could-play-forever). A versão web é a sua demo.
- **Slay the Spire** (média): equipe pequena [mediu partidas desde cedo](https://www.gdcvault.com/play/1025731/-Slay-the-Spire-Metrics) para equilibrar. Sem nenhuma medição você não saberá seu D1.
- **Casa e decoração** (fraca): um analista opina que [consertar retém mais que decorar](https://medium.com/gametalk/austin-vs-lily-part-1-be915c7eac1b), e Project Makeover [caiu rápido após a estreia](https://naavik.co/deep-dives/project-makeover-fall-from-grace/). O [Pocket Camp encerrou o serviço online em 2024](https://www.nintendolife.com/news/2024/11/its-over-animal-crossing-pocket-camps-online-service-has-officially-ended).
- **Finch** (fraca, estimativa de terceiros): [D1 de 54% e D7 de 37%](https://www.deconstructoroffun.com/blog/x0hd2ssr80y5n7gv0w967pg7hwd7tl), com bichinho e progresso "sem forçar". Sinal bom para cuidado sem punição; não usar como meta.

## 3. O que espalha
- **Grade sem spoiler** (forte como caso, não como experimento): o Wordle foi de [90 jogadores em 1/11 a 300 mil em 2/1 e 2 milhões uma semana depois; 1,2 milhão de resultados postados em 13 dias](https://wikipedia.com/wiki/Wordle). A grade [nasceu de uma jogadora](https://techcrunch.com/2022/01/12/josh-wardle-interview-wordle/); o criador só a embutiu.
- **Brasil:** o Termo chegou a [100 mil jogadores por dia em dez dias](https://en.wikipedia.org/wiki/Termo_(video_game)).
- **Desafio por link funciona sem servidor** (forte tecnicamente): [semente na URL](https://solodevstack.com/blog/daily-challenges-shareable-seeds-no-server), desde que todo sorteio dependa dela. Limite: dá para prever o caso de amanhã e falsificar placar. Aceitável entre amigos, não para prêmio.
- **Imagem no Stories:** o navegador compartilha arquivos, mas [o suporte varia no iOS e em navegador embutido](https://webshareapi.com/native-device-integration-patterns/sharing-files-and-media-payloads/). Ter sempre "copiar texto" e "salvar imagem"; testar dentro do Instagram e do WhatsApp.
- **Ranking por faculdade:** não achei evidência direta. Sem servidor, a versão possível é o cartão "R0 da [faculdade]" e a comparação feita no próprio grupo.
- **Formato sugerido** (proposta minha): `RZERO #12 · 🟩🟩🟨🟥 · Apostei CERTEZA e errei 💀 · link`. A humilhação bem-humorada da certeza errada é o gancho que os concorrentes não têm.

## 4. O que ensina e o que atrapalha
Fonte dos cinco primeiros itens: PubMed, **[resumo do artigo aberto]**.
- **Recuperação ativa: forte.** 21 de 23 medidas de retenção e 7 de 7 de transferência a favor ([DOI](https://doi.org/10.1080/0142159X.2018.1430354)). Manter a pergunta antes da explicação.
- **Repetição espaçada: forte/média.** Meta-análise com 21.415 alunos, efeito 0,78 ([DOI](https://doi.org/10.1111/tct.70353)); mais fraca em uso livre de Anki ([DOI](https://doi.org/10.7759/cureus.116147)). A passagem de plantão é a peça que mais ensina.
- **Hipercorreção: média/forte, com ressalva.** Funciona em sala de aula ([DOI](https://doi.org/10.1080/09658211.2018.1477164)), mas **o erro confiante é o que mais volta em 1 semana** se a resposta certa for esquecida ([DOI](https://doi.org/10.3758/s13423-011-0173-y)). Erro com "Certeza" deve reaparecer em 1, 3 **e** 7 dias, mesmo após acerto.
- **Calibração: fraca/negativa.** Em 69 residentes, dar o diagnóstico certo não melhorou a calibração em casos difíceis, e baixou a confiança até nos acertos ([DOI](https://doi.org/10.1007/s10459-021-10080-9)). Não prometer "melhora sua calibração"; premiar também a certeza correta.
- **Intercalação: mista.** Um estudo de ECG deu 46% contra 30% a favor de misturar ([DOI](https://doi.org/10.1023/a:1022687404380)); outro, em iniciantes, favoreceu blocos, 34% contra 24% ([DOI](https://doi.org/10.1007/s40037-017-0365-x)). Agrupar por queixa no começo, misturar depois.
- **Gamificação:** jogos sérios são ao menos equivalentes ao ensino comum, com evidência de baixa qualidade (PubMed, [DOI](https://doi.org/10.2196/12994)). Medalhas e ranking [reduziram motivação e nota](https://www.researchgate.net/publication/265644737_Assessing_the_effects_of_gamification_in_the_classroom_A_longitudinal_study_on_intrinsic_motivation_social_comparison_satisfaction_effort_and_academic_performance) em uma turma acompanhada por 16 semanas (média, estudo único, só resumo).

## 5. Regras no Brasil e nas lojas
- **Caixa de recompensa** (forte): vedada em jogos para menores **ou de acesso provável por eles** ([Lei 15.211, art. 20](https://www.planalto.gov.br/ccivil_03/_ato2023-2026/2025/lei/l15211.htm)), [em vigor desde 17/3/2026](https://www12.senado.leg.br/noticias/materias/2026/03/17/eca-digital-para-protecao-on-line-de-criancas-e-adolescentes-entra-em-vigor). A definição exige **pagamento**: melhorias sorteadas e só ganhas jogando parecem fora. Nunca vender moeda que compre sorteio.
- **Uso compulsivo** (média/forte): o [Decreto 12.880/2026](https://www.planalto.gov.br/ccivil_03/_ato2023-2026/2026/decreto/d12880.htm) manda evitar esconder ponto de parada, emendar conteúdo sozinho, **recompensar tempo de uso** e notificar em excesso. Seu GDD já respeita isso. A moeda da casa deve vir de acerto e domínio, não de minutos ou login. Interação entre usuários vem limitada por padrão, então sem chat.
- **LGPD** (média): não achei norma sobre apelido em ranking; por prudência, tratar como dado pessoal. Tudo no aparelho evita quase todo o problema. Agente de pequeno porte [dispensa encarregado, mas precisa de canal de contato](https://www.normasbrasil.com.br/norma/resolucao-2-2022_426801.html).
- **Google Play, conta** (média/forte): [saúde pede conta de organização](https://support.google.com/googleplay/android-developer/answer/10788890?hl=en). Não confirmei se isso alcança jogo educativo; perguntar ao suporte. Desenvolvedor de jogos [pode ser MEI](https://www.planalto.gov.br/ccivil_03/_ato2023-2026/2024/lei/l14852.htm) e o [D-U-N-S é gratuito](https://support.google.com/googleplay/android-developer/answer/13628312?hl=pt-br), mas não achei confirmação de MEI aceito como organização.
- **Google Play, teste fechado** (forte): conta pessoal nova precisa de [12 testadores inscritos por 14 dias seguidos](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en). Guias de terceiros dizem que organização é isenta.
- **Google Play, conteúdo** (forte): [declaração de saúde obrigatória](https://support.google.com/googleplay/android-developer/answer/14738291?hl=en), com categoria "Medical Reference and Education", política de privacidade e aviso de que [não é dispositivo médico](https://support.google.com/googleplay/android-developer/answer/16679511?hl=en).
- **App Store** (média): apps médicos têm [revisão mais rigorosa (1.4.1)](https://asoitis.com/app-review/guideline-1-4-1-health-medical-apps), e a 5.1.1(ix) já barrou [desenvolvedor individual em saúde](https://www.cnbc.com/2020/03/05/apple-rejects-coronavirus-apps-that-arent-from-health-organizations.html). Não achei caso de jogo educativo. Descrever como jogo educacional e nunca sugerir uso com paciente real.

## (a) 12 mecanismos, por impacto sobre esforço
1. **Caso do dia**: 1 paciente, igual para todos, 2 a 3 minutos, na web e sem conta.
2. **Resultado em grade sem spoiler**, com a aposta de certeza; botão WhatsApp e copiar.
3. **Desafio por link** com semente e placar do amigo na URL ("bati 740, sua vez").
4. **Primeiro paciente jogável em até 30 segundos**, sem menu nem tutorial em texto.
5. **Paciente que volta**: erro com certeza reaparece em 1, 3 e 7 dias, com fala do personagem.
6. **Sequência com 2 folgas e conserto**, contando "dias de plantão", nunca zerando.
7. **Referência, data de revisão e "contestar conduta"** em cada caso.
8. **Medição mínima**: voltou no dia 1 e 7, onde parou, caso terminado; sem dado pessoal.
9. **Cartão de imagem para Stories** com o paciente do dia e o título do jogador, mais arte para vídeo curto.
10. **Quarto do interno que vira casa**: 12 a 20 itens fixos, preço visível, moeda por acerto e domínio, cada item com uma cena da história. "Consertar o quarto" em vez de decorar livremente.
11. **Modos feitos dos mesmos casos**: treino por queixa, plantão misturado, plantão difícil com restrições. Sem conteúdo novo.
12. **Capítulos semanais da história** (Nanda, Caio, prontuário da gaveta) com gancho no fim do plantão.

## (b) 5 coisas populares que NÃO devem entrar
1. **Caixa paga ou moeda comprada que vira sorteio**: vedação legal e quebra de confiança.
2. **Sequência que zera, prêmio por login ou por tempo e notificação que culpa**: desmotiva ao quebrar e esbarra no decreto.
3. **Ranking nacional ao vivo, ligas ou duelo em tempo real**: exige servidor, moderação e LGPD, e pode reduzir motivação. Reavaliar com uns 2 mil jogadores por semana (corte meu).
4. **Energia, espera forçada e anúncios**: impedem quem quer estudar e contradizem o GDD.
5. **Paciente por IA em texto livre ou caso gerado sem revisão**: custo por uso, servidor e risco de conduta errada, justamente a queixa dos concorrentes.

## (c) O que ficou incerto
- Se jogo educativo de medicina cai na regra de conta de organização (Google) e na 5.1.1(ix) (Apple), e se MEI resolve. É a pergunta mais cara; fazer aos dois suportes.
- Se o RZERO é de "acesso provável" por menores. A [ANPD publicou um guia com teste](https://www.gov.br/anpd/pt-br/centrais-de-conteudo/materiais-educativos-e-publicacoes/guia-fornecedores-de-produtos-ou-servicos-de-tecnologia-da-informacao.pdf/@@display-file/file) que não pude abrir. Desenhar como se fosse.
- Público real do Doctordle e dos simuladores brasileiros; nenhum número confiável.
- Retenção de jogos educativos e efeito isolado de decorar casa: não achei dado.
- Se estudantes brasileiros postam o erro com humor: testar com 2 ou 3 grupos antes de construir os itens 9 a 12.
