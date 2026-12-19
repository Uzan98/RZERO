# RZERO

Jogo educativo de carreira médica em pixel art, para estudantes de medicina. Android e iOS, feito em **Godot 4**.
O design completo está em [`docs/GDD.md`](docs/GDD.md).

**Jogar no navegador:** https://uzan98.github.io/RZERO/ (funciona no celular; publicado automaticamente a cada atualização da `main`).

![Postinho, atendimento com ECG e resultado](docs/capturas/v0-postinho.png)

## O que já funciona (versão 0)

- **Postinho em pixel art 16×16**: parede com barrado, janelas com luz do sol e poeira no ar, móveis, vinheta suave.
- **Personagens** com caminhada em 4 direções. O jogador anda tocando no chão (ou com as setas/WASD).
- **Seu Antônio chega com dor no peito**. Tocar nele leva o jogador até ele e libera **Atender**.
- **Atendimento**: anamnese, exame físico, exames e conduta, cada ação gasta minutos; prontuário com ECG de 12 derivações desenhado por código.
- **Resultado**: nota, estrelas, XP, moedas, reputação, desfecho do paciente, o que faltou, erros, atrasos e referências.
- **Loja**: oxímetro, glicosímetro e eletrocardiógrafo liberam exames. O eletrocardiógrafo aparece no cenário quando comprado.
- **Salvamento** no aparelho (`user://save.json`).

## Estrutura

```
content/casos/        casos clínicos em JSON (o conteúdo médico)
content/mapas/        disposição das salas (móveis, área andável, caminhos)
scripts/motor/        motor de atendimento, validação de casos, gerador de ECG
scripts/jogo/         estado global (autoload Jogo), personagem, cena do postinho
scripts/ui/           tema, telas de atendimento e resultado, ECG, estrelas
ferramentas/arte/     recorte das imagens do Gemini (referencias/) e prévia do mapa
arte/hd/              arte do jogo em resolução original (gerada: rode o importador)
arte/fontes/          fontes OFL
testes/               testes do motor, teste de cliques reais e roteiro de capturas
docs/                 design, créditos e capturas
```

## Comandos

Precisa do Godot 4.8 (`godot` no PATH) e de Python 3 com Pillow, NumPy e SciPy para a arte.

```bash
godot --path .                                                   # jogar
godot --headless --path . --script res://testes/rodar_testes.gd  # testes do motor
python3 ferramentas/arte/importar_hd.py                          # recortar a arte do Gemini para arte/hd
python3 ferramentas/arte/previa_mapa.py previa.png --pes         # conferir a sala e os obstáculos
```

Testes que abrem o jogo (em servidor sem tela, use `xvfb-run -a` na frente):

```bash
godot --path . --audio-driver Dummy --resolution 360x640 res://testes/entrada.tscn
godot --path . --audio-driver Dummy --resolution 720x1280 res://testes/capturas.tscn -- /pasta/das/capturas
```

Exportar a versão web (precisa dos modelos de exportação web do Godot 4.8):

```bash
godot --headless --path . --export-release "Web" build/web/index.html
```

## Adicionar um caso

1. Copie `content/casos/postinho-dor-toracica.json` com outro nome e `id`.
2. Preencha ações (`essencial`, `util`, `irrelevante` ou `contraindicada`), destinos e referências.
3. Rode os testes: a validação aponta o que estiver faltando.
4. Deixe `revisao.status` como `rascunho` até a revisão médica.

Conteúdo educacional. Não substitui orientação médica.
