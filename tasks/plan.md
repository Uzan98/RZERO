# Plano do RZERO v2

Fonte: `docs/GDD.md`. Tarefas em `tasks/todo.md`. Substitui o plano antigo do postinho em pixel art, que fica no histórico (commit dc6a8c3).

## Onde estamos
O ato 1 é jogável do começo ao fim: 10 casos, 2 chefes, 13 melhorias, 6 cenas, passagem de plantão, caderno e plantão do dia. Falta gente jogando, médico revisando e celular de verdade.

## Ordem e motivo
1. **Provar que prende e ensina** antes de produzir volume. Mais casos num laço ruim é trabalho jogado fora.
2. **Aprovar o conteúdo.** Caso em rascunho não vai para a loja.
3. **Encher:** arte de alívio, casos, atos 2 e 3.
4. **Lojas.** Android primeiro (25 dólares, uma vez); iOS depois (99 dólares por ano, compilado na nuvem porque não há Mac).

## Decisões
- `nucleo/` sem interface, para testar regras sem abrir tela.
- Conteúdo em JSON com validador: um caso novo não exige código.
- A certeza é a mecânica central. Um teste garante que apostar alto só compensa para quem é calibrado.
- Nada de sorteio pago, notificação culpada ou sequência que pune um dia de folga.

## Riscos
| Risco | Impacto | Resposta |
|---|---|---|
| Erro médico chegar ao aluno | Alto | Status por caso, `docs/revisao-medica.md`, loja só com aprovados |
| 10 casos se repetem rápido | Alto | Lotes de 5; meta de 30 antes da loja |
| Pesado em celular simples | Médio | Medir em aparelho de entrada antes de criar mais efeitos |
| Peso do primeiro acesso na web | Médio | Medir em rede móvel |
