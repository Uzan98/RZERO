# Tarefas do RZERO v2

Cada tarefa termina com os testes passando e uma partida automática sem problemas.

## Fase 1: provar o laço
- [x] T1. Ato 1 jogável de ponta a ponta
- [ ] T2. Jogar num celular de verdade. **Pronto quando:** um plantão completo no Android ou iPhone pela web, com lista do que incomodou. *Depende de: publicar*
- [ ] T3. Teste com 5 estudantes. **Pronto quando:** anotado quantos começam o segundo plantão sem ninguém pedir e onde travaram. *Depende de: T2*
- [ ] T4. Fechar a brecha de sair no meio do paciente para refazer a aposta. **Pronto quando:** voltar ao plantão mantém a aposta feita.
- [ ] T5. Primeiro paciente da primeira noite sempre fácil. **Pronto quando:** um teste garante isso.

**Checkpoint:** metade dos testadores quer jogar de novo. Se não, ajustar o laço antes de seguir.

## Fase 2: conteúdo confiável
- [ ] T6. Revisão médica dos 10 casos (`docs/revisao-medica.md`)
- [ ] T7. Condutas com tamanho parecido, para a mais longa não entregar a resposta. **Pronto quando:** o validador cobra isso.
- [ ] T8. A versão da loja ignora casos em rascunho. *Depende de: T6*

## Fase 3: mais jogo
- [ ] T9. Paciente aliviado depois da conduta certa. *Depende de: arte (`docs/arte/pedidos-gemini.md`, item 1)*
- [ ] T10. Lote 2: 5 casos com pacientes novos. *Depende de: T3, arte item 3*
- [ ] T11. Ato 2 (Nanda, Caio e a pasta da gaveta). *Depende de: T3, arte item 2*
- [ ] T12. Imagem do plantão do dia para compartilhar no Instagram
- [ ] T13. Lotes 3 a 5, até 30 casos. *Depende de: T10*
- [ ] T14. Ato 3 e prova de residência. *Depende de: T11*

**Checkpoint:** 30 casos aprovados e história completa.

## Fase 4: lojas
- [ ] T15. Ícone, capturas e texto da loja; política de privacidade
- [ ] T16. Android: pacote assinado e teste fechado. *Depende de: T8, T15*
- [ ] T17. iOS: compilação na nuvem e TestFlight. *Depende de: T16*
- [ ] T18. Primeiro pacote pago de especialidade. *Depende de: lançamento*
