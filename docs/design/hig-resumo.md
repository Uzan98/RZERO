# Apple HIG: o que importa para o RZERO

Resumo próprio das Human Interface Guidelines da Apple, lidas por inteiro em
dezembro de 2026 (173 páginas, partes de iOS/iPadOS na íntegra). Não é cópia:
é o que cada página manda fazer, em português, com os números exatos. A fonte
de cada bloco está no título (`developer.apple.com/design/human-interface-guidelines/<página>`).

A HIG muda a cada versão do iOS. Antes de enviar para a App Store, conferir de
novo as páginas marcadas com ★ (as que mais mudaram com o Liquid Glass).

---

## 1. Princípios (design-principles, designing-for-ios, designing-for-games)

- Oito valores: propósito, autonomia, responsabilidade, familiaridade,
  flexibilidade, simplicidade, capricho e encanto. Na prática: cada tela tem
  um objetivo, o jogador controla o ritmo, nada engana, padrões conhecidos
  ficam onde se espera.
- **Jogos no iPhone**: deixar jogar logo após instalar (download inicial até
  ~30 min, resto em segundo plano); bons padrões sem obrigar a mexer em
  ajustes; ensinar jogando; adiar pedidos de permissão; texto sempre legível;
  botões sempre fáceis de tocar; arte que se adapta a proporções de tela
  diferentes; respeitar recortes do aparelho (cantos, câmera).
- Deixar o jogador personalizar: **tamanho do texto, intensidade de movimento,
  equilíbrio de som**, mapeamento de controles.
- Representar pessoas diversas e evitar estereótipos (ex.: não mostrar só
  médicos homens e enfermeiras mulheres).

## 2. Layout (layout, designing-for-games, game-controls)

- **Área segura** é obrigatória: nada importante sob a Dynamic Island, a barra
  de status, os cantos arredondados ou o indicador de Home. No iPhone com
  Dynamic Island a margem de cima fica perto de 59 pt e a de baixo perto de
  34 pt (ler do sistema, nunca fixar).
- Menus do jogo precisam funcionar em **16:10, 19.5:9 e 4:3** (iPad) com
  restrições relativas, e a arte de fundo deve preencher sem distorcer.
- Decidir pelo tamanho disponível (size classes), não pelo modelo do aparelho.
- Hierarquia: o mais importante no topo e à esquerda (em leitura LTR);
  agrupar com espaço, alinhamento e fundos, não com linhas por todo lado.
- Botões frequentes perto do polegar; menus e informação de status no alto.
- Toque direto no objeto do mundo é melhor do que mais um botão na tela.
- Esconder controles que não servem para o momento.

## 3. Alvos de toque e botões (buttons, game-controls, accessibility)

| Regra | Valor |
|---|---|
| Alvo mínimo para controles frequentes (iOS) | **44×44 pt** |
| Mínimo absoluto (menus, controles raros) | 28×28 pt |
| Espaço em volta de controle com borda/fundo | ~12 pt |
| Espaço em volta de controle sem borda | ~24 pt |

- No máximo **1 ou 2 botões de destaque** por tela; diferenciar por estilo
  (cor, preenchimento), não por tamanho.
- Rótulos com **verbo** ("Atender", "Comprar"), nunca "OK" genérico quando há
  uma ação; nada de "Vamos lá!" no lugar de dizer o que acontece.
- Ação destrutiva nunca é o botão principal; sempre há "Cancelar".
- Estado de toque visível: o botão precisa reagir no instante (afundar, brilho)
  e, em jogos, somar som e vibração.

## 4. Tipografia (typography ★, accessibility)

Tamanhos padrão do iOS no tamanho de texto "Grande" (o padrão do sistema):

| Estilo | pt | Peso |
|---|---|---|
| Large Title | 34 | Regular |
| Title 1 | 28 | Regular |
| Title 2 | 22 | Regular |
| Title 3 | 20 | Regular |
| Headline | 17 | Semibold |
| Body | **17** | Regular |
| Callout | 16 | Regular |
| Subheadline | 15 | Regular |
| Footnote | 13 | Regular |
| Caption 1 | 12 | Regular |
| Caption 2 | **11** (mínimo) | Regular |

- Texto de leitura em 17 pt; nada abaixo de 11 pt.
- No maior tamanho de acessibilidade (AX5) o Body chega a 53 pt: a interface
  precisa aguentar texto bem maior, quebrando linha em vez de cortar.
- Evitar pesos finos (Ultralight, Thin, Light) em tamanhos pequenos.
- Poucas famílias tipográficas; hierarquia por tamanho e peso.
- **Fonte própria** é permitida, mas precisa respeitar Negrito e tamanho de
  texto, ou o jogo oferece seu próprio ajuste de tamanho.
- Em jogos, quando o texto cresce, priorizar diálogo e instruções sobre
  números passageiros.

## 5. Cor (color ★, dark-mode, accessibility)

- Cada cor com **um significado só**, em todo o app (ex.: vermelho = erro).
- **Nunca só a cor**: estado também com ícone, forma ou texto (daltonismo).
- Contraste mínimo (WCAG AA, adotado pela HIG):

| Texto | Contraste |
|---|---|
| Até 17 pt, peso normal | **4,5:1** |
| 18 pt ou mais, ou negrito | 3:1 |
| Ícones e partes gráficas essenciais | 3:1 |
| Texto pequeno no Modo Escuro | buscar 7:1 |

- Testar ao sol forte e no escuro; preparar variantes para Modo Escuro e para
  **Aumentar Contraste**.
- **Modo Escuro**: as pessoas esperam que apps *e jogos* sigam a escolha do
  sistema; não criar uma chave de aparência própria que brigue com a do iOS.
  Fundos têm duas camadas (base e elevada).
- Cores carregam sentidos culturais diferentes; revisar ao traduzir.
- Usar perfil de cor (sRGB; P3 opcional) em todas as imagens.

## 6. Materiais e Liquid Glass (materials ★)

- **Liquid Glass** é a camada de controles e navegação que "flutua" sobre o
  conteúdo. Usar pouco, só nessa camada, nunca no conteúdo principal.
- Versão "clear" só sobre fundo rico; se o fundo for claro, uma película
  escura de ~35% por baixo garante leitura.
- Materiais padrão (ultra-fino, fino, regular, espesso) servem para separar
  camadas *dentro* do conteúdo.
- Respeitar "Reduzir Transparência": trocar vidro por fundo sólido.
- Para o RZERO isto quer dizer: a arte de madeira e papel é conteúdo e
  identidade; não imitar vidro da Apple dentro do jogo. O que vale é o
  princípio de **camadas claras** (mundo → HUD → janela).

## 7. Movimento (motion, accessibility)

- Animação tem propósito (mostrar causa e efeito, guiar o olhar), é curta,
  pode ser interrompida e é opcional.
- **Reduzir Movimento**: trocar deslocamentos, quiques e zooms por fades;
  nada de tremor de tela, paralaxe ou piscadas fortes.
- Jogos: mirar 30 a 60 fps estáveis; deixar trocar qualidade visual por bateria.
- Nada piscando mais de 3 vezes por segundo.

## 8. Feedback, som e vibração (feedback, playing-audio, playing-haptics)

- O peso do aviso acompanha a importância: coisa pequena = toque discreto;
  alerta só para o que é crítico e exige ação.
- Combinar **cor + texto + som + vibração**, cada um com sentido fixo.
- Explicar por que algo não pode ser feito, em vez de só bloquear.
- **Som**: tratar efeitos e música como não essenciais. Respeitar a chave de
  silencioso e o volume do sistema (categoria de áudio *ambient*, que mistura
  com a música de outro app, ou *solo ambient*, que a substitui). Pausar ao
  desconectar fones. Ao voltar de uma ligação, o jogo pode retomar o som
  sozinho.
- **Vibração (haptics)**: usar os padrões do sistema conforme o sentido
  documentado (notificação = resultado de tarefa; impacto = colisão ou encaixe;
  seleção = valor mudando). Coerente com animação e som, curta, sem exagero, e
  **sempre desligável**.

## 9. Janelas, alertas e folhas (modality, alerts, sheets)

- Modal só quando a tarefa precisa de foco; curta, com **título que diz a
  tarefa** e um jeito óbvio de fechar.
- **Nunca empilhar modais.** Uma folha por vez.
- Alerta só para informação crítica e acionável; nunca alerta ao abrir o app;
  título claro, botões de 1 ou 2 palavras com verbo; "Cancelar" sempre se
  chama Cancelar.
- Escolhas sobre uma ação que a pessoa iniciou vão numa folha de ações, não
  num alerta.

## 10. Abertura, carregamento e tutorial (launching, loading, onboarding, offering-help)

- Abrir instantaneamente. A tela de abertura é **quase idêntica à primeira
  tela** do jogo, sem texto, sem logo de propaganda.
- Voltar exatamente para onde a pessoa parou.
- Carregamento: mostrar algo na hora; em jogos, uma tela de espera própria,
  com dicas, e barra determinada quando der para medir.
- Tutorial: **ensinar jogando**, dicas no contexto, curto e opcional, e
  possível de rever depois. Dica = 1 ou 2 frases, ação clara, só para quem
  ainda não usou o recurso, no máximo uma por vez.
- Pedir avaliação (ratings-and-reviews) só depois de engajamento real e numa
  pausa natural (ex.: fim do plantão com 3 estrelas), nunca no primeiro uso;
  espaçar semanas; usar o pedido do sistema (máximo 3 vezes por ano, o iOS
  controla).

## 11. Ajustes (settings)

- Poucos ajustes, bons padrões; o jogo funciona sem mexer em nada.
- Seguir o que o sistema já diz (Modo Escuro, tamanho de texto, Reduzir
  Movimento) em vez de duplicar; oferecer no jogo só o que é do jogo.
- Rótulos claros que descrevem o que acontece quando ligado.

## 12. Escrita (writing, inclusion)

- Voz do app definida e constante; tom muda com a situação (erro = direto;
  conquista = leve).
- Falar com "você"; evitar "nós" em mensagens de erro ("Não foi possível
  carregar", não "Tivemos um problema").
- Sem jargão sem explicar (no RZERO, termo médico novo merece uma dica curta).
- Erro: perto do problema, sem culpar, dizendo como resolver; sem "Ops!".
- "Tocar", nunca "clicar", no celular.
- Linguagem neutra em gênero quando não precisa marcar.

## 13. Acessibilidade (accessibility, voiceover)

- **VoiceOver**: rótulo para todo controle e imagem com significado; imagens
  decorativas ficam fora; avisar quando o conteúdo muda.
- Legendas para todo áudio com informação; vibração acompanhando sinais
  sonoros.
- Ajustes de dificuldade; **evitar interface que some sozinha com tempo**.
- Suportar Controle Assistivo, Acesso Assistido e Aumentar Contraste.
- Na App Store existem os **Accessibility Nutrition Labels**: declarar o que o
  jogo suporta (VoiceOver, texto maior, contraste, menos movimento, legendas).

## 14. Ícone do app (app-icons ★)

- Arte 1024×1024 px, quadrada, sem cantos (o sistema arredonda).
- Uma ideia simples, poucas formas, fundo liso ou gradiente; sem texto
  (no máximo uma letra), sem foto, sem copiar a interface.
- Variantes: padrão, escura, clara e tingida (o sistema gera as que faltarem,
  mas fica melhor desenhá-las). Ícone em camadas pelo Icon Composer dá o
  efeito de vidro.
- Mesmos traços em todas as variantes.

## 15. Compras, privacidade e Game Center

**Compra no app** (in-app-purchase): deixar jogar antes de pedir dinheiro;
loja com o visual do jogo; nomes curtos; **preço total sempre visível**;
esconder a loja se o aparelho não puder pagar; não imitar a folha de
confirmação do sistema; ter **"Restaurar compras"**; ajuda e reembolso fáceis.
Pacotes de especialidade = compras *não consumíveis*; se um dia houver
assinatura, termos completos na tela.

**Privacidade** (privacy): pedir só o necessário e só quando o recurso for
usado; texto de permissão em frase ativa e específica; tela antes do pedido
com um único botão "Continuar"; declarar a coleta na App Store (inclui
analytics).

**Game Center** (game-center): iniciar a conta na abertura; o *access point*
fica no menu ou ajustes, nunca durante o jogo; conquistas com título e
descrição de até 2 linhas (arte 1024×1024 px, círculo); placares clássicos ou
recorrentes (ex.: semanal); desafios de 1 a 5 minutos (o plantão de ~5 min
encaixa). Termos certos: "Conquistas", "Placares", "Desafios".

## 16. Tela cheia, barra de status e gestos

- Jogo em tela cheia; ao sair do app, **pausar** e voltar onde estava.
- Pode esconder a barra de status durante o jogo, mas não para sempre.
- Indicador de Home: manter o gesto padrão; só pedir dois deslizes se houver
  saídas acidentais.
- Não criar gestos que briguem com os do sistema (bordas da tela).
- Sempre mais de um jeito de fazer algo (toque e, se possível, controle).
