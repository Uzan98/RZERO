# Prompts para o Gemini: direção de arte do RZERO

Para cada prompt, o Gemini gera imagens de **referência**. Eu converto essas referências em pixel art de verdade e monto tudo no jogo.
Imagens geradas por IA quase nunca saem com a grade de pixels exata, as mesmas cores e a mesma escala em todas as peças, então essa conversão é necessária.

## Como usar

1. **Siga a ordem.** O prompt 1 define o visual do jogo inteiro.
2. **Escolha uma versão.** Peça 2 ou 3 variações de cada prompt e fique com a melhor.
3. **Use a arte aprovada como referência.** Do prompt 2 em diante, **anexe a imagem do prompt 1** e comece a mensagem com:
   `Use a imagem anexada como referência de estilo, paleta e escala.`
4. **Cole o Bloco de estilo** no começo de **todos** os prompts. Ele mantém a coerência entre as imagens.
5. **Me mande as imagens aqui no chat** dizendo o número do prompt (ex.: "prompt 4, versão escolhida").
6. **Texto dentro das imagens sai embaralhado.** Tudo bem: os textos de verdade eu coloco no jogo.

> Os prompts não citam nenhum jogo pelo nome. Eles descrevem as características do gênero "simulação aconchegante em pixel art" (vista de cima, blocos de 16 px, cores quentes, clima de cidadezinha). Assim o RZERO fica com cara própria, e evitamos que a arte saia copiando outro jogo, o que também poderia dar problema na revisão das lojas.

---

## Bloco de estilo (colar no início de todos os prompts)

```
ESTILO DO JOGO "RZERO": pixel art de jogo de simulação aconchegante (cozy sim) para celular.
Vista de cima levemente inclinada (top-down 3/4). Grade de blocos de 16×16 pixels; personagens
de 16×32 pixels, com cabeça grande e proporções fofas. Contorno escuro e quente (#231c22, nunca
preto puro), sombreamento em 2 a 3 tons por cor, sem degradê suave, sem anti-aliasing, sem
desfoque, sem brilho de render 3D. Luz quente de fim de tarde entrando pelas janelas.
Clima acolhedor de cidade pequena do interior do Brasil.
Paleta limitada (cerca de 32 cores) baseada em: verde-água #4f9e93, verde-água escuro #36786f,
creme #f1e6cc, branco quente #f6f2e9, madeira #9a6842, madeira clara #c99463, terracota #c46a44,
amarelo #efc35a, azul #4f78b0, vermelho #d4564a, verde-planta #71b25e.
Desenhe como pixel art ampliada em escala inteira: cada pixel do jogo vira um quadrado sólido de
8×8 pixels na imagem, com bordas duras. Arte 100% original: não copie personagens, cenários,
interfaces ou logotipos de jogos existentes.
```

---

## 1. Arte-chave: interior do postinho (define o visual do jogo)

```
[Bloco de estilo]
Cena: interior de um posto de saúde (UBS) de bairro, visto de cima em 3/4, num fim de tarde.
Sala única de cerca de 11 blocos de largura por 15 de altura. Parede creme com barrado de
azulejos verde-água; duas janelas com luz do sol desenhando manchas no chão; piso de lajota clara.
Canto do consultório no alto: mesa de madeira com computador antigo, cadeira, maca com lençol de
papel, armário branco de remédios com portas de vidro, pia na parede, cartaz de campanha de
vacinação, relógio de parede, ventilador de teto.
Embaixo, sala de espera: longarina de 3 cadeiras azuis de plástico, bebedouro com galão, vaso de
planta, capacho na porta de entrada.
Uma médica de jaleco branco no centro e um senhor grisalho de bigode e camisa amarela sentado,
com a mão no peito. Clima acolhedor, cores quentes, muitos detalhes pequenos de vida real.
Formato retrato (9:16), como uma tela de celular, sem interface, sem texto.
```

## 2. Fachada do postinho e rua

```
[Bloco de estilo]
Cena externa vista de cima em 3/4: fachada de um posto de saúde de bairro pequeno do interior do
Brasil. Prédio térreo pintado de branco com faixa verde-água, telhado de telha cerâmica, placa
genérica de "Unidade de Saúde" (sem logotipos reais), rampa de acessibilidade, banco de praça,
ipê-amarelo florido, calçada de pedra portuguesa, poste de luz, bicicleta encostada, cachorro
caramelo deitado na sombra, casinhas coloridas ao fundo. Fim de tarde, céu alaranjado.
Formato retrato (9:16), sem interface.
```

## 3. Folha de blocos do postinho (tileset)

```
[Bloco de estilo]
Folha de blocos (tileset) para montar o interior do posto de saúde, organizada em grade regular,
todos os blocos com exatamente o mesmo tamanho (16×16 pixels do jogo), com 1 bloco de espaço
entre eles, sobre fundo liso magenta (#ff00ff) para recorte. Incluir:
- piso de lajota clara (3 variações) e piso com sombra de parede;
- parede creme com barrado verde-água: parte de cima, parte de baixo, cantos internos e externos;
- topo de parede visto de cima (para paredes laterais);
- janela (2 blocos de altura), porta de madeira fechada e aberta, vão de porta;
- rodapé, tomada, interruptor, rachadura sutil na parede;
- capacho, tapete pequeno.
Sem texto, sem sombras no fundo, cada bloco inteiro e encaixável com os vizinhos.
```

## 4. Folha de móveis e objetos médicos

```
[Bloco de estilo]
Folha de objetos (sprites) de um posto de saúde, todos na mesma escala (1 bloco = 16 px), em
grade com espaço entre eles, sobre fundo liso magenta (#ff00ff), sem sombra no fundo, sem texto:
mesa de consultório com computador; cadeira de escritório; cadeira de paciente; maca com lençol
de papel; biombo de tecido; armário de remédios com portas de vidro; pia de parede com saboneteira;
lixeira comum e lixeira de material infectante (amarela); caixa de perfurocortante;
esfigmomanômetro de parede; balança antropométrica; oxímetro de dedo; glicosímetro com fitas;
eletrocardiógrafo num carrinho com papel saindo; estetoscópio; termômetro; cilindro de oxigênio;
suporte de soro; geladeira de vacinas com termômetro; ventilador de teto; relógio de parede;
quadro de avisos com cartazes; bebedouro com galão; longarina de 3 cadeiras azuis; vaso de planta;
filtro de barro; caixa de prontuários de papel.
```

## 5. Personagem jogador(a): visão em 3 ângulos e variações

```
[Bloco de estilo]
Folha de personagem: jovem profissional de saúde (personagem do jogador), 16×32 pixels do jogo,
desenhado(a) de frente, de costas e de lado (perfil direito), parado(a), sobre fundo liso magenta.
Jaleco branco aberto sobre pijama cirúrgico verde-água, estetoscópio no pescoço, crachá, tênis.
Embaixo, uma linha de variações de aparência com o mesmo corpo: 4 tons de pele (do claro ao
retinto), 6 penteados (curto, cacheado, black power, rabo de cavalo, coque, raspado) e 3 cores de
pijama (verde-água, azul, vinho). Proporções fofas, cabeça grande, expressão simpática. Sem texto.
```

## 6. Caminhada em 4 direções (spritesheet)

```
[Bloco de estilo]
Spritesheet de caminhada do(a) personagem da imagem de referência: 4 linhas (andando para baixo,
para cima, para a esquerda, para a direita) × 4 quadros por linha (ciclo de passo), mais 1 quadro
parado no início de cada linha. Todos os quadros exatamente do mesmo tamanho (16×32 pixels do
jogo), alinhados numa grade, com os pés na mesma altura, sobre fundo liso magenta. Movimento
simples e legível, balanço leve do corpo. Sem texto.
```

## 7. Pacientes e equipe (personagens secundários)

```
[Bloco de estilo]
Folha de personagens secundários de uma cidadezinha do interior do Brasil, cada um com 16×32
pixels do jogo, de frente e de lado, sobre fundo liso magenta, em fila, sem texto:
1. Seu Antônio, 58 anos, grisalho, bigode, camisa polo amarela, calça social, sapato marrom;
2. Dona Cida, 67 anos, cabelo curto branco, vestido florido, bolsa a tiracolo, chinelo;
3. Júlia, 24 anos, estudante, cabelo cacheado preso, moletom, mochila, fone de ouvido;
4. Enfermeira Rose, 45 anos, uniforme branco, touca, prancheta;
5. Agente comunitário de saúde Zé, 35 anos, colete azul, boné, mochila e tablet;
6. Recepcionista Bia, 30 anos, camisa social, óculos, crachá;
7. Criança de 6 anos com a mãe (dois sprites);
8. Trabalhador rural de 50 anos, chapéu de palha, camisa xadrez, bota.
Rostos simples e expressivos, cada um com silhueta e cores bem diferentes dos outros.
```

## 8. Retratos para diálogo

```
[Bloco de estilo]
Retratos de busto em pixel art para caixas de diálogo, cada um em quadrado de 64×64 pixels do
jogo, sobre fundo liso magenta, em grade. Personagens: Seu Antônio, Dona Cida, Júlia, Enfermeira
Rose, ACS Zé e o(a) personagem do jogador. Para cada um, 4 expressões na mesma linha: neutro,
com dor, preocupado, aliviado/sorrindo. Mais detalhe no rosto que nos sprites do mapa, mesma
paleta e contorno. Sem texto.
```

## 9. Layout da tela principal (HUD) no celular

```
[Bloco de estilo]
Maquete de tela de celular em pé (9:16) do jogo: o interior do posto de saúde ocupa o meio da
tela. Interface em pixel art limpa e moderna por cima:
- barra superior em painel de madeira com cantos arredondados: dia, relógio do plantão, moedas,
  reputação (coração), barra de energia;
- canto superior direito: botões redondos de mochila/loja e menu;
- parte de baixo: caixa de diálogo com retrato do paciente à esquerda e uma frase curta, e um
  botão grande de ação.
Painéis com moldura de madeira clara e fundo creme, ícones pequenos e legíveis. Textos curtos
em português (podem sair aproximados).
```

## 10. Layout da tela de atendimento (caso clínico)

```
[Bloco de estilo]
Maquete de tela de celular em pé (9:16) para atender um paciente, ao estilo de uma prancheta ou
prontuário de papel sobre a mesa:
- topo: retrato do paciente, nome e idade, e um relógio de minutos;
- balão com a fala do paciente;
- 4 abas em formato de marcador de página: Anamnese, Exame, Exames, Conduta;
- lista de ações como botões grandes (cada um com ícone, texto e "2 min");
- embaixo, área de "Prontuário" com anotações em papel pautado e um traçado de ECG em papel
  milimetrado rosa.
Visual de papelaria aconchegante: papel creme, clipes, carimbo, prancheta de madeira, molduras
em pixel art. Muito legível no celular.
```

## 11. Layout da tela de resultado

```
[Bloco de estilo]
Maquete de tela de celular em pé (9:16) com o resultado de um atendimento: 3 estrelas grandes
em pixel art no topo, nota "100/100" em números pixelados grandes, quatro selos de ganhos
(XP, moedas, reputação, tempo) com ícones, um cartão "O que aconteceu" com ilustração pequena do
paciente indo embora feliz numa ambulância, cartões coloridos "Você acertou" (verde),
"Faltou" (vermelho claro), "Fora do prazo" (âmbar), e um botão grande "Voltar ao postinho".
Clima de recompensa, confete discreto em pixel.
```

## 12. Ícones da interface

```
[Bloco de estilo]
Folha de ícones de interface em pixel art, cada um em 16×16 pixels do jogo, mais uma versão
de 32×32, em grade, sobre fundo liso magenta, sem texto:
moeda, coração de reputação, estrela de XP, raio de energia, relógio, calendário, mochila, loja,
engrenagem, livro de referências, prancheta, estetoscópio, termômetro, seringa, comprimido, frasco
de soro, eletrocardiógrafo, oxímetro, glicosímetro, esfigmomanômetro, ambulância, telefone do SAMU,
casa, hospital, cadeado, check verde, X vermelho, ponto de exclamação, ponto de interrogação,
setas, lupa.
```

## 13. Molduras, botões e caixas de diálogo (peças de interface)

```
[Bloco de estilo]
Kit de peças de interface em pixel art para recorte em 9 partes (9-slice), sobre fundo liso
magenta, em grade: painel de madeira clara com cantos arredondados; painel de papel creme com
borda; caixa de diálogo com espaço para retrato à esquerda; botão principal verde-água nos estados
normal, pressionado e desativado; botão secundário creme; aba de marcador de página selecionada e
não selecionada; barra de progresso vazia e cheia (energia e XP); selo redondo; balão de fala.
Bordas de 2 a 3 pixels, cantos bem definidos, sem texto.
```

## 14. Mapa da carreira

```
[Bloco de estilo]
Mapa ilustrado em pixel art, visto de cima, de uma cidadezinha com um caminho de terra que liga 6
lugares na ordem: faculdade de medicina, posto de saúde, UPA, hospital, hospital-escola da
residência e um consultório de especialista. Cada lugar é um prédio pequeno e característico,
com uma placa (sem texto legível). Os lugares ainda não liberados aparecem desbotados com um
cadeado. Rio, pontes, árvores, campos. Formato retrato (9:16), parece um mapa de tabuleiro.
```

## 15. Arte-chave: faculdade (tutorial)

```
[Bloco de estilo]
Cena interna de faculdade de medicina, vista de cima em 3/4: sala de aula com carteiras, quadro
verde, projetor mostrando um traçado de ECG, esqueleto de anatomia num suporte, estante de livros,
estudantes de jaleco. Ao lado, um canto de biblioteca com mesas e luminárias verdes. Fim de tarde.
Formato retrato (9:16), sem interface.
```

## 16. Arte-chave: UPA

```
[Bloco de estilo]
Cena interna de uma UPA (pronto atendimento), vista de cima em 3/4, à noite: recepção com
guichê, sala de classificação de risco com pulseiras coloridas, sala vermelha com maca, monitor
cardíaco, carrinho de parada vermelho e desfibrilador, corredor com macas, luz fria de lâmpada
fluorescente com pontos de luz quente. Movimentada, mas ainda acolhedora.
Formato retrato (9:16), sem interface.
```

## 17. Tela de título com logo RZERO

```
[Bloco de estilo]
Tela de título do jogo em pixel art, formato retrato (9:16): a fachada do posto de saúde ao
entardecer, a personagem de jaleco na frente acenando, pássaros e folhas caindo. No alto, o
logotipo "RZERO" em letras pixeladas grossas, com contorno escuro, uma pequena cruz médica ou
batimento cardíaco integrado às letras, e brilho quente. Botão "Jogar" embaixo.
```

## 18. Ícone do aplicativo

```
[Bloco de estilo]
Ícone de aplicativo quadrado (1024×1024), em pixel art ampliada: a cabeça sorridente da
personagem de jaleco com estetoscópio, sobre fundo verde-água com um traço de batimento cardíaco
amarelo atrás. Bem legível em tamanho pequeno, sem texto, sem bordas arredondadas (a loja
arredonda sozinha).
```
