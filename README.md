# RZERO

Jogo de raciocínio clínico para estudantes de medicina. Você faz plantões noturnos num hospital da serra: escolhe pistas, lê o que cada uma muda e aposta no diagnóstico **do tamanho da sua certeza**. Android, iOS e web, feito em **Godot 4.8**.

![Início, paciente, leitura de pista e diagnóstico](docs/capturas/v2.jpg)

- Design: [`docs/GDD.md`](docs/GDD.md)
- Plano: [`tasks/plan.md`](tasks/plan.md) e [`tasks/todo.md`](tasks/todo.md)
- Casos que precisam de olhar médico: [`docs/revisao-medica.md`](docs/revisao-medica.md)
- Versão web: https://uzan98.github.io/RZERO/ (publicada a cada push na `main`)

## Estrutura

```
nucleo/       regras do jogo, sem interface (atendimento, plantão, caderno, validador, ECG)
autoload/     Conteudo (lê os JSON), Progresso (salva no aparelho), Som
telas/        uma classe por tela; jogo.gd decide a ordem
ui/           peças reutilizáveis (palco, monitor, folha, botões, tema)
content/      casos, melhorias e história em JSON
arte/ audio/  imagens, fontes e sons
testes/       regras (sem tela) e partida automática (com tela)
ferramentas/  recorte da arte e síntese dos sons de ambiente
```

`nucleo/` não conhece `telas/` nem `ui/`. Cores, tamanhos de texto e alvos de toque ficam só em `ui/tema.gd`.

## Comandos

```bash
godot --path .                                                    # jogar
godot --headless --path . --import                                # primeira vez: importar recursos
godot --headless --path . --script res://testes/rodar_testes.gd   # regras e conteúdo
godot --headless --path . --script res://ferramentas/simular.gd   # dá para vencer sem saber medicina?
godot --headless --path . --export-release "Web" build/web/index.html
```

Partida automática: joga por toques, confere alvos de 44 pt e texto fora da tela, e salva capturas (num servidor, use `xvfb-run -a` na frente):

```bash
godot --path . --audio-driver Dummy --fixed-fps 20 --resolution 390x844 res://testes/partida.tscn -- /pasta/das/capturas iphone ate=1
```

## Adicionar um caso

1. Siga [`docs/formato-de-caso.md`](docs/formato-de-caso.md) e crie `content/casos/<id>.json`.
2. Rode os testes: o validador aponta campo faltando, texto longo e caso fácil ou difícil demais.
3. Deixe `revisao.status` em `rascunho` até a revisão médica.

Conteúdo educacional. Não substitui orientação médica.
