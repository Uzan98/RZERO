# RZERO: documento de design

> Versão 1.0 (dezembro de 2026). Substitui o protótipo do postinho, que continua no histórico do `main`.
> Motor: Godot 4.8 · celular em pé · Android, iOS e web.

## 1. A ideia em uma frase

Você é um interno no **ano zero**, tudo o que vem antes do R1. Cada noite é um plantão de 5 a 8 minutos em que você **aposta no diagnóstico** antes de ter certeza.

O nome vem daí: R1 é quem entrou na residência. R0 é você.

### Pilares

1. **Raciocinar é a diversão.** Nenhuma recompensa vem de tocar por tocar; toda emoção sai de uma decisão clínica.
2. **Medicina correta.** Toda conduta tem referência e revisão humana antes de ir para a loja.
3. **Errar com convicção é o melhor professor.** O erro dói na partida, explica no desfecho e volta dias depois para você acertar.
4. **O plantão acaba.** O jogo tem ponto de parada natural e respeita quem fecha o app.

## 2. O laço de jogo

### A cada 10 segundos: a leitura
Você escolhe uma pista (perguntar, examinar, pedir exame). O achado aparece e você diz **o que ele muda**: seta para cima (favorece) ou para baixo (afasta) em uma hipótese, ou "não muda nada".

- **Só leitura certa move a barra.** Ela soma pontos e combo e mostra o porquê.
- **Leitura errada zera o combo e não conta qual era a certa.** A explicação fica para o desfecho, em "O que passou batido". Quando o jogo explicava na hora, bastava seguir a dica: 96% de acerto sem saber medicina.
- Vale qualquer leitura que o achado sustente, não só a principal.
- As quatro barras começam iguais. Uma hipótese já riscada sai da conta.

Cada noite sorteia **6 pistas** das 8 a 10 do caso, sempre com um caminho que leva a certa a mais de 80%. São **3 a 5 ações** por paciente: não dá para abrir tudo.

### A cada 1 a 2 minutos: a aposta
Com poucas ações e o paciente piorando no monitor, você decide quando parar de procurar. Aí fecha o diagnóstico escolhendo **quanta certeza tem**:

| Certeza | Acertou | Errou |
|---|---|---|
| Palpite | 100 | não perde fôlego |
| Provável | 200 | −1 fôlego |
| Certeza | 300 | −3 fôlegos |

Os valores foram calibrados para premiar quem conhece a própria incerteza. "Provável" compensa a partir de uns 67% de chance de acerto; "Certeza", a partir de uns 80%.
Cada ação que sobra vale 40 pontos quando o diagnóstico está certo.
Depois vem a **conduta**: ideal, aceitável ou perigosa. O tamanho do texto não entrega a resposta (o validador confere).

Sair no meio não desfaz nada: pistas, leituras e aposta voltam como estavam.

**Conferido em `ferramentas/simular.gd`** (1.000 plantões por estratégia): quem não lê acerta 25%; quem lê ao acaso, 48%; quem lê bem 70% das vezes, 81%. Para esse jogador, apostar conforme a barra rende mais que cravar Certeza sempre (1.541 contra 1.405 pontos) e termina 82% dos plantões, contra 40%. A hipótese da frente troca em 19% dos atendimentos lidos certo, cerca de uma vez a cada plantão. Para quem lê 85%, os dois empatam.

### A cada paciente: a melhoria
Entre um paciente e outro, escolha 1 de 3 melhorias (comum, rara ou lendária). Elas se combinam e fazem cada plantão ser diferente.

### A cada plantão: chefe, história e caderno
Quatro pacientes e um **caso-chefe**. No fim: resumo, uma cena da história e as doenças novas no **caderno**.

### Entre plantões: a passagem de plantão
A preceptora faz até 3 perguntas rápidas sobre doenças que você já viu e que estão vencendo na repetição espaçada, nunca sobre uma que cai naquela noite. Acertar dá vantagem no plantão. É a revisão, disfarçada de história.

### A primeira noite
O jogo abre direto no seu Osvaldo e a primeira decisão vem no 3º toque. A equipe se apresenta depois dele, quando o jogador já sabe o que está em jogo.

### Menos toques
- As 6 pistas ficam numa lista só, com ícone do tipo e custo. Um toque pede, outro lê, e a resposta aparece em cima da própria lista.
- Quando só há um caminho, tocar em qualquer lugar segue em frente.
- O desfecho mostra o resultado e a pérola. "Saber mais" (ou "O que passou batido", se houve leitura errada) abre a explicação, as outras hipóteses e as referências.
- Voltar do Android desfaz a escolha aberta ou pausa. Só sai do jogo na tela inicial.

## 3. Por que prende e por que ensina

O sistema de recompensa responde menos ao prêmio e mais à **diferença entre o esperado e o que veio**. O diagnóstico já é isso: dúvida, aposta, revelação. As mesmas peças que prendem são as que fixam:

| Peça do jogo | O que faz o jogador sentir | O que faz pelo aprendizado |
|---|---|---|
| Ler cada pista antes da explicação | Microaposta a cada 10 s | Recuperação ativa em vez de releitura |
| Aposta de certeza | Tensão e revelação | Calibração; erro dito com confiança tende a ser mais bem corrigido |
| Certo ou errado na hora, porquê do erro no desfecho | Combo, som, vibração | O erro é explicado com o caso inteiro à vista |
| Paciente que volta | "Dessa vez eu pego" | Repetição espaçada |
| Melhorias aleatórias | Surpresa e construção | Convida a jogar de novo, com casos em outra ordem |
| Caso-chefe | Pico de dificuldade | Integra o que foi visto na noite |
| Caderno e domínio | Coleção que cresce | Mostra o que falta estudar |

### Limites que não cruzamos
- Nada de sorteio pago. Melhorias só se ganham jogando.
- Sequência diária com **folga**: um dia sem jogar não zera nada.
- Depois de 3 plantões no dia, o jogo sugere descansar.
- Sem notificação que culpa, sem cronômetro que obriga a voltar, sem anúncio.
- A métrica principal é **doença dominada**, não tempo de tela.

## 4. História: o ano zero

**Lugar:** Hospital Santa Aurora, 60 leitos, numa cidade de serra que existe só no jogo.

| Personagem | Quem é |
|---|---|
| **Você** | Interno. Chegou com nota boa e medo de errar. |
| **Dra. Helena Prado** | Preceptora. Exata, seca, justa. Guarda um prontuário antigo na gaveta. |
| **Josué** | Técnico de enfermagem há 22 anos. Vê antes de todo mundo. |
| **Nanda** | Sua dupla. Engraçada, brilhante, dormindo cada vez menos. |
| **Caio** | O rival. Filho de médico, certeza demais. |
| **Dona Iracema** | A paciente que sempre volta. |

**Três atos:** (1) *Aprender a ver*: os primeiros plantões e o primeiro erro com nome. (2) *Aprender a dizer "não sei"*: Nanda se esgota, Caio erra feio e o prontuário da gaveta se abre. (3) *Aprender a decidir*: a noite em que a serra fecha e você fica sem preceptora; depois, a prova de residência.

O tema é o mesmo da mecânica: **a distância entre certeza e verdade.**

## 5. Progressão

- **Fôlego (5):** a vida do plantão. Zerou, a preceptora assume e o plantão acaba com o resumo. O XP e o caderno ficam.
- **XP e título:** Interno perdido → Interno → Interno de confiança → Doutorando → Formado → R1.
- **Caderno:** cada doença tem domínio de 0 a 5. Acertar com certeza sobe mais rápido, mas só sobe em doença nova ou vencida. Intervalos: 1, 3, 7, 16 e 35 dias. Errar com Certeza traz o paciente de volta em 1, 3 e 7 dias, mesmo que você acerte no meio. Acertar a pergunta da passagem não adia o paciente.
- **Plantão do dia:** mesma sequência para todo mundo, resultado compartilhável em texto.

## 6. Arte, som e interface

- Ilustração pintada à mão, noite: azul-marinho, verde-petróleo, âmbar de luminária, coral de alerta.
- O paciente ocupa o centro. Respira, treme e muda de cor com o estado clínico.
- O monitor é desenhado por código e mostra a frequência real do caso.
- Texto em Atkinson Hyperlegible; títulos em Bricolage Grotesque.
- Nada encosta na borda: `Tema.bordas` soma entalhe, barra do sistema e folga mínima, e centraliza o jogo em tela larga. Toda tela usa `area_segura()`.
- Regras da `docs/design/hig-resumo.md`: alvos de 44 pt, texto ajustável, menos movimento, nunca só cor.

### Os momentos fortes
| Momento | O que acontece | Com Menos movimento |
|---|---|---|
| Paciente salvo | O monitor caminha até o normal, a cor volta e o quarto clareia | Números e luz mudam, sem contagem |
| Certeza errada | 0,6 s de silêncio total com a tela parada; os corações quebram um a um | Igual, sem tremor; corações trocam de estado |
| Hipótese na frente | Fita âmbar; se a liderança troca, a moldura viaja até a nova | Só a fita muda de lugar |
| Combo ×5 e combo perdido | Arpejo e confete; a chama murcha | Sem confete, chama já murcha |
| Exame de 2 ações | 1,2 s de espera com barra, que um toque pula | 0,6 s |
| Última ação | Moldura do monitor pulsa em coral e o alarme toca | Moldura fixa |
| Chefe | Até 2 s: relâmpago, luz fria e o título do caso; um toque pula | Sem relâmpago |
| Resumo | Carimbo em doença nova, domínio que subiu, doença dominada e promoção | Carimbos só aparecem |

A música tem três camadas em sincronia, e só o volume muda: a **calma** nunca some, a **tensa** abre conforme as ações acabam e a do **chefe** entra com ele. Música e sons têm botões separados.

## 7. Conteúdo

- Formato em `docs/formato-de-caso.md`, conferido por `nucleo/validador.gd`.
- Primeira leva: 10 casos de emergência, 2 deles chefes.
- Claude rascunha com referência; a revisão médica humana aprova. Caso em rascunho aparece marcado e **não entra na versão da loja**.
- Aviso fixo: conteúdo educacional, não substitui orientação médica.

## 8. Negócio

Base grátis e completa (ato 1 a 3). Pacotes pagos de especialidade depois do lançamento, sempre com conteúdo fixo e visível antes da compra.
