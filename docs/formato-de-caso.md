# Formato de um caso

Um arquivo JSON por caso em `content/casos/`. `nucleo/validador.gd` recusa o que fugir destas regras.

| Campo | Regra |
|---|---|
| `id` | igual ao nome do arquivo |
| `titulo` | gancho curto, sem entregar o diagnóstico |
| `area`, `dificuldade` | texto; 1 a 3 |
| `chefe` | `true` para caso-chefe |
| `paciente` | `nome`, `idade`, `sexo` (M/F), `arte`, `chegada` (fala do Josué, 1 frase), `queixa` (fala do paciente, até 140 caracteres) |
| `sinais` | `fc`, `pas`, `pad`, `sat`, `fr`, `tax` na chegada |
| `piora` | quanto cada sinal muda por ação gasta (pode ser 0) |
| `acoes` | ações disponíveis, 3 a 5 |
| `hipoteses` | 4 itens: `id`, `nome` (até 28 caracteres), `previa` (0 a 3: quão provável parece na chegada; não mexe na barra, só decide qual a melhoria "Olho clínico" risca), `porque_nao` (por que não era; na correta, por que era) |
| `diagnostico` | `id` da hipótese correta |
| `pistas` | 8 a 10 itens, pelo menos 2 de cada tipo |
| `condutas` | 4 itens: `id`, `texto` (até 110 caracteres), `qualidade` (1 `ideal`, 1 `aceitavel`, 2 `perigosa`), `porque`. A ideal nunca é a mais longa e fica a até 20% do tamanho médio das outras; detalhe de dose vai no `porque` |
| `desfecho` | `acerto` e `erro`: 1 ou 2 frases sobre o que houve com o paciente |
| `ensinamento` | 2 ou 3 frases |
| `perola` | 1 frase para levar para a vida |
| `relampago` | 2 perguntas de revisão: `pergunta`, `opcoes` (3), `certa` (índice), `porque` |
| `referencias` | 2 ou mais: `texto`, `ano`, `url` |
| `revisao` | `status` (`rascunho` ou `aprovado`), `revisor`, `data` |

## Pista

- `tipo`: `perguntar`, `examinar` ou `exame`. `custo`: 1 (padrão) ou 2 (exame demorado).
- `rotulo`: até 34 caracteres, sem dar a resposta. `achado`: o resultado cru, sem interpretar, até 170 caracteres.
- Todo alvo defensável entra em `alvos`: quem raciocina certo nunca é punido.
- `leitura`: `sentido` (`favorece`, `afasta` ou `neutra`) e `alvos` (ids aceitos como resposta; vazio se neutra).
- `efeitos`: quanto cada hipótese sobe ou desce, de -3 a 3. Coerente com a leitura: alvo de `favorece` tem o maior valor; alvo de `afasta` tem valor negativo; `neutra` tem `efeitos` vazio (se mexe em alguma barra, não é neutra).
- `porque`: 1 frase que ensina a leitura, até 190 caracteres.
- `ecg` (opcional): laudo de `nucleo/ecg.gd`.

## Bom caso

- A hipótese mais óbvia na chegada **não** é sempre a certa, mas a pista que vira o jogo está ao alcance.
- Pelo menos 1 **pista-isca**: achado verdadeiro que pesa mais para uma hipótese errada. O `porque` diz por que ela engana. Se o achado também cabe na correta, dê a ela um peso positivo menor. O validador exige; `ferramentas/simular.gd` mostra com que frequência a liderança troca.
- Até 2 pistas neutras tentadoras. Nenhuma pista sozinha fecha o caso, exceto exame caro (`custo` 2).
- Cada noite mostra 6 das pistas. Precisa haver sorteio com um tipo de cada em que a correta passa de 80% dentro das `acoes` (os testes conferem 200 sorteios por caso).
- As condutas perigosas são erros que gente boa comete, não absurdos.
