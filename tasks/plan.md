# Plano do RZERO

Tarefas em `tasks/todo.md`. Fontes: `docs/GDD.md`, `docs/pesquisa.md` (mercado e regras), `docs/historia.md` (24 episódios), `docs/economia.md` (casa, moeda e progressão) e uma crítica que simulou 3.000 plantões por estratégia com as regras do jogo.

## Onde estamos
O ato 1 é jogável na web: 10 casos, 13 melhorias, 6 cenas, caderno e plantão do dia. Três problemas vêm antes de qualquer novidade:

1. **Dá para vencer sem medicina.** Abrir todas as pistas e apostar sempre Certeza acerta 95 a 96%. A barra anda sozinha, o jogo entrega o sentido da pista e a conduta certa é a mais longa nos 10 casos.
2. **O começo é lento.** São 10 toques e umas 110 palavras antes da primeira decisão.
3. **O conteúdo acaba.** Tudo já apareceu no segundo plantão, e caso repetido volta idêntico.

## A aposta
O que faz alguém mandar o jogo para a turma é a vergonha engraçada de ter apostado CERTEZA e errado. Não achamos jogo diário de diagnóstico em português. Por isso a ordem é: **laço que exige medicina → primeiro minuto → momentos com peso → paciente do dia compartilhável → casa e história para ficar → casos → lojas.**

Ninguém garante um viral. O que dá para garantir é tornar fácil compartilhar, medir cedo e só gastar esforço grande depois que os números aparecerem.

## Dependências
```
1 Laço ── 2 Primeiro minuto ── [5 estudantes] ── 3 Peso ── 4 Espalhar ── [números de 14 dias]
  │                                                             │
  ├── 5 Moeda e casa ── 6 História até o episódio 6 ────────────┴── 9 Atos 2 e 3 ── 11 Pacotes
  ├── 7 Modos e melhorias
  └── 8 Casos e revisão médica (em paralelo desde já) ── 10 Lojas
```
Podem andar ao mesmo tempo: casos (8), arte do Gemini e a pergunta às lojas (10.1).

## Decisões
- **Laço antes da casa.** A moeda vem do acerto; com o laço furado, ela se ganha sem saber nada.
- **Paciente do dia usa 1 caso, não 5.** Economiza conteúdo e cabe em 3 minutos.
- **Nada de servidor até ter gente.** Desafio, grade e paciente do dia vão no link. Dá para falsificar placar; entre amigos tudo bem.
- **A casa é progresso visível, não o motor.** A evidência de que decorar segura jogador é fraca. Ela é barata e está presa à história: cada móvel chama uma visita.
- **A versão web é a demonstração grátis** e o destino dos vídeos.
- **A bolsa vem só de acerto e domínio.** No simulador, todos compram algo no 1º plantão e quem acerta uns 75% mobilia tudo em cerca de 7 semanas. Os preços são provisórios até a Fase 1 mudar o laço.
- **Um episódio novo por dia, plantões livres.** Senão a história de 24 episódios acaba em uns 16 dias.
- **Modos reaproveitam casos.** Modo que exige conteúdo próprio espera.

## O que fica de fora de propósito
| Ideia comum em jogo "top 1" | Por que não |
|---|---|
| Caixa surpresa paga ou moeda comprada que vira sorteio | Vedada em jogo de acesso provável por menores (Lei 15.211/2025) |
| Sequência que zera, prêmio por login ou por tempo, notificação que culpa | Desmotiva quando quebra; o Decreto 12.880/2026 mira recompensa por tempo de uso |
| Energia, espera forçada, anúncio | Trava quem quer estudar |
| Ranking nacional ao vivo, liga, duelo em tempo real | Pede servidor, moderação e LGPD; ranking pode baixar motivação |
| Plantão infinito e contrarrelógio | Premiam cansaço e pressa, o contrário do que o jogo ensina |
| Paciente por IA em texto livre | Custo por uso e risco de conduta errada |

As leis foram lidas em resumo de busca, não na íntegra. Conferir o texto oficial antes das lojas.

## Riscos
| Risco | Impacto | Resposta |
|---|---|---|
| Erro médico chegar ao aluno | Alto | Rascunho marcado, revisão por caso, loja só com aprovados, botão de contestar |
| Laço corrigido ficar difícil e perder a graça | Alto | Simulador a cada mudança e 5 estudantes logo depois da Fase 2 |
| Conteúdo não acompanhar | Alto | Sorteio de pistas (1.8), variação (8.3) e lotes de 3 a 5 casos |
| Loja exigir conta de empresa | Alto | Perguntar antes de pagar (10.1); a web não depende disso |
| Arte do Gemini sair do estilo | Médio | Lotes pequenos; toda cena funciona com a arte padrão |
| Pesado em celular simples | Médio | Medir na Fase 2 e no Checkpoint D |
| Compartilhar falhar dentro do Instagram | Médio | Sempre ter copiar texto e salvar imagem |

## Só você pode fazer
1. Revisão médica dos casos (8.1). É o que mais segura o resto.
2. Jogar no celular e levar o jogo a 5 colegas (2.7 e Checkpoint C).
3. Perguntar às lojas (10.1).
4. Gerar a arte no Gemini (3.1, 6.3, 8.4, 9.1).
5. Aprovar a história e os preços da casa.

## Perguntas em aberto
1. Lídia está viva, o pai do Caio é o responsável pelo laudo e a prova nunca reprova: aprova? (trava a Fase 9)
2. Você tem MEI ou alguém com CNPJ que possa assinar a conta da loja?
3. Quem revisa os casos além de você? Um médico formado daria mais segurança.
4. Qual canal recebe "contestar conduta": formulário ou perfil do Instagram? (trava a 4.8)
5. Que ferramenta de medição usar? Sugestão: uma sem cookies e com plano grátis, a conferir na hora. (trava a 4.7)
