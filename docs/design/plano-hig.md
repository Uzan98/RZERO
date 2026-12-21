# Plano: RZERO seguindo a Apple HIG

Base: [hig-resumo.md](hig-resumo.md). Auditoria feita no código de 21/12/2026
(branch `claude/prompts-gemini`). Cada item diz o problema, a regra da HIG, o
que mudar e como verificar.

## Unidade de medida

O jogo usa tela lógica de 360×640 com `canvas_items` + `expand`. Nos iPhones
atuais 1 unidade do Godot vale entre 1,04 pt (iPhone SE, 375 pt de largura) e
1,22 pt (Pro Max, 440 pt). **Regra do projeto: 1 unidade = 1 pt.** Se cumprir
44 unidades, cumpre 44 pt em qualquer iPhone. No iPad a tela lógica fica
~445×640 e tudo cresce.

## Auditoria: o que está fora hoje

| # | Problema encontrado | Regra HIG | Gravidade |
|---|---|---|---|
| 1 | HUD começa em y=8 (`postinho.gd`, barra e loja): fica **sob a Dynamic Island** e a barra de status | Área segura | Alta |
| 2 | Botão principal a 6 do fundo e caixa de dica a 28: ficam **sob o indicador de Home** | Área segura | Alta |
| 3 | Texto padrão 15, RichText 14, botões 14, resultado 12 (`tema.gd`, `resultado_ui.gd`) | Body 17 pt, mínimo 11 | Média |
| 4 | Nenhum ajuste de tamanho de texto | Fonte própria precisa escalar ou o jogo oferece ajuste | Média |
| 5 | Abas com 40 de altura, botão SOM com 36, itens da loja com 40 | Alvo de 44×44 pt | Média |
| 6 | Faixas verde/amarela/vermelha do resultado e abas coloridas dependem da cor | Nunca só a cor | Média |
| 7 | Balão do paciente flutua em loop; estrelas e prêmios quicam; sem opção de reduzir | Reduzir Movimento | Média |
| 8 | Nenhuma vibração | Feedback tátil combinado ao som, desligável | Baixa |
| 9 | Jogo não pausa nem salva ao ir para segundo plano (sem `NOTIFICATION_APPLICATION_PAUSED`) | Pausar e voltar onde parou | Alta |
| 10 | Só um botão de som; não existe tela de Ajustes | Ajustes mínimos, rótulos claros | Média |
| 11 | Sem rótulos para VoiceOver | Rótulo em todo controle | Média |
| 12 | Não segue Modo Escuro | Jogos devem respeitar a aparência do sistema | Baixa |
| 13 | Áudio: categoria iOS já é *Ambient* (respeita o silencioso) mas `mix_with_others` está desligado | Não cortar a música do jogador sem motivo | Baixa |
| 14 | Sem ícone final, sem tela de abertura de iOS configurada | Ícone 1024 px; abertura igual à 1ª tela | Alta (para loja) |
| 15 | Loja sem preço real, sem "Restaurar compras" | IAP: preço total, restaurar | Alta (para loja) |

O que **já está certo**: categoria de áudio Ambient; cor da abertura igual ao
fundo; botões principais com 44 a 46; botão "Atender" é verbo; toque direto
no paciente; fontes Atkinson Hyperlegible (feita para leitura) e contraste do
texto suave sobre papel em ~6,3:1.

---

## Fase 1: base de layout e leitura ✅ feita em 21/12/2026

**1.1 Área segura** (`scripts/ui/tema.gd` + `postinho.gd`)
- Criar `Tema.margens_seguras() -> Vector4` que lê
  `DisplayServer.get_display_safe_area()` e converte de pixels da tela para
  unidades da tela lógica (dividir pela escala do `get_viewport().get_final_transform()`).
- Todo o HUD fica num `MarginContainer` raiz com essas margens + 8 de folga;
  atualizar no sinal `size_changed` da janela.
- O cenário (sala) continua ocupando a tela inteira: só a interface entra.
- Teste: novo modo em `testes/capturas.gd` que simula margens de 59/34 (iPhone
  com Dynamic Island) e 20/0 (iPhone SE) e salva capturas.

**1.2 Escala de texto** (`tema.gd`)
- Tabela de estilos no lugar de números soltos:
  `TITULO 22 · SUBTITULO 20 · DESTAQUE 17 negrito · CORPO 17 · APOIO 15 · NOTA 13 · LEGENDA 12`.
- `Tema.rotulo(texto, estilo)` aplica tamanho × fator de texto do jogador.
- Fator nas opções: Pequeno 0,88 · Padrão 1,0 · Grande 1,18 · Enorme 1,41.
- Diálogo e queixa do paciente crescem; números do HUD (moedas, dia) crescem
  menos (até 1,18) para não quebrar a barra.
- Revisar todas as telas no fator 1,41: nada cortado, rolagem onde precisar.

**1.3 Alvos de toque** (`atendimento_ui.gd`, `postinho.gd`)
- Abas 40 → 44; botão SOM some do HUD (vai para Ajustes) e entra um botão de
  engrenagem 44×44; itens da loja 78×40 → 78×44.
- Espaço de pelo menos 8 entre botões vizinhos (12 quando tiver borda).
- Teste automático: percorrer a árvore de cada tela e falhar se algum
  `BaseButton` visível tiver menos de 44 em largura ou altura.

**1.4 Pausar ao sair** (`scripts/jogo/estado.gd`)
- Em `_notification`: `NOTIFICATION_APPLICATION_PAUSED` e
  `NOTIFICATION_WM_WINDOW_FOCUS_OUT` → `salvar()` e pausar o relógio do
  plantão; ao voltar, retomar no mesmo atendimento.

## Fase 2: acessibilidade e conforto ✅ feita em 21/12/2026

Feito: faixas do resultado já tinham ícone + título (ok); aba aberta agora é
mais alta e as outras ficam mais claras; relógio vira alerta quando passa do
tempo ideal; "Menos movimento" (segue o sistema ou o ajuste do jogo) para
balão, estrelas e prêmios; vibração com sentido fixo por som, desligável e
independente do som; rótulos para leitor de tela nos botões só com ícone,
retratos, nota, estrelas e prêmios; fala da recepção anunciada ao mudar;
`mix_with_others` ligado. Telas de loja e ajustes rolam quando o texto não cabe.

**Conferir no aparelho real:** se o iOS informa o Reduzir Movimento ao Godot,
se o VoiceOver lê os rótulos, e a força da vibração. No Android, a exportação
precisa da permissão VIBRATE (anotar ao criar o preset).

**2.1 Nunca só a cor**
- Faixas do resultado: ícone (certo / atenção / erro) + palavra ("Acertou",
  "Parcial", "Errou") além da cor.
- Abas: ícone próprio em cada uma (já há cor; somar símbolo).
- Testar as capturas com filtro de daltonismo (deuteranopia e protanopia).

**2.2 Reduzir Movimento**
- `Jogo.movimento_reduzido`: segue `DisplayServer.accessibility_should_reduce_animation()`
  (existe no Godot 4.8; confirmar no aparelho se o iOS informa) e pode ser
  forçado nos Ajustes.
- Quando ligado: balão parado, estrelas e prêmios só com fade (sem escala),
  sem tremor.

**2.3 Vibração**
- `Som.tocar()` ganha par tátil opcional por id, com sentido fixo:
  seleção (abas, itens) = toque leve; acerto/conquista = padrão de sucesso;
  erro = padrão de erro; moeda = toque leve curto.
- Primeira versão com `Input.vibrate_handheld(duração, amplitude)`; se ficar
  pobre no iPhone, plugin iOS pequeno com `UIImpactFeedbackGenerator` /
  `UINotificationFeedbackGenerator`.
- Liga/desliga nos Ajustes; padrão ligado.

**2.4 VoiceOver**
- Preencher `accessibility_name` (Godot 4.8) em todo botão, ícone com
  significado e retrato; imagens decorativas fora.
- Avisar mudança de conteúdo (novo paciente, resultado).
- Confirmar no iPhone real se o suporte de leitor de tela do Godot já fala no
  iOS; se não, registrar como limitação e declarar com honestidade no rótulo de
  acessibilidade da loja.

**2.5 Legendas**
- Todo som com informação já tem texto na tela (balão, faixa). Manter a regra:
  nenhum aviso só sonoro.

**2.6 Áudio**
- `project.godot`: manter `session_category = Ambient` e ligar
  `mix_with_others = true` (o jogador pode ouvir a própria música).

## Fase 3: Ajustes, tutorial e escrita

**3.1 Tela de Ajustes** (nova, aberta pela engrenagem; um modal só)
- Efeitos sonoros (liga/desliga)
- Vibração (liga/desliga)
- Tamanho do texto (4 opções, com prévia)
- Movimento: "Seguir o sistema" / "Reduzido"
- Rever tutorial
- Reportar erro no caso (já planejado)
- Restaurar compras (Fase 5)
- Privacidade e créditos
- Cada linha diz o que acontece quando ligada; tudo salvo no save local.

**3.2 Tutorial no contexto**
- A recepcionista já dá dicas (`_caixa_dica`). Regras: 1 ou 2 frases, uma por
  vez, só até o jogador usar o recurso pela primeira vez; pode pular; rever em
  Ajustes.
- Primeiro plantão = tutorial jogável, sem tela de texto antes.

**3.3 Escrita**
- Glossário de termos do jogo (plantão, reputação, prontuário…), usado igual
  em todas as telas.
- Botões com verbo; trocar qualquer "OK" que confirme ação.
- Mensagens de erro sem "Ops" e sem "nós", dizendo o que fazer.
- Termo médico novo ganha dica curta na primeira aparição.
- Rodar a skill `unslop` nos textos e a `design:ux-copy` nos botões.

## Fase 4: aparência e camadas

**4.1 Camadas visuais claras**: mundo (sala) → HUD → janelas. Janela abre com
película escura sobre o mundo (já existe a vinheta; padronizar ~35%).

**4.2 Modo Escuro como "plantão noturno"**
- Se `DisplayServer.is_dark_mode()`: sala com luz de luminária e janela à
  noite (tinta na arte + `CanvasModulate`), painéis em papel mais escuro com
  texto claro. Sem chave própria de aparência.
- Conferir contraste: texto pequeno ≥ 4,5:1 (meta 7:1 no escuro).

**4.3 Aumentar Contraste**: se
`DisplayServer.accessibility_should_increase_contrast()`, trocar a cor SUAVE
por TINTA e engrossar contornos dos botões.

**4.4 Proporções**: capturas automáticas em 9:16, 19.5:9 (iPhone atual),
4:3 (iPad) e iPad em paisagem se um dia suportar. Nada cortado, nada esticado.

## Fase 5: loja da Apple (antes do TestFlight público)

**5.1 Ícone**: pedir ao Gemini um ícone 1024×1024, uma ideia só (estetoscópio
ou o "R0" sobre fundo verde-petróleo), sem texto além de uma marca curta,
mais variantes escura e tingida. Prompt a escrever.

**5.2 Tela de abertura**: no export iOS, storyboard com a cor `#221b22`
(a mesma do boot splash) e sem texto; a primeira cena aparece com fade.

**5.3 Compras no app** (pacotes de especialidade = não consumíveis)
- Plugin StoreKit 2 para iOS e Google Play Billing para Android.
- Loja com visual do jogo; preço real do sistema; "Restaurar compras" na loja
  e nos Ajustes; loja escondida se `canMakePayments` for falso.
- Jogo base completo de graça antes de oferecer pacote.

**5.4 Avaliação**: pedir pelo `requestReview` do sistema só depois do 3º
plantão com 3 estrelas, na tela de resultado já fechada, no máximo uma vez a
cada 3 semanas.

**5.5 Privacidade**: o jogo não pede permissão nenhuma (bom). Declarar na App
Store o analytics escolhido; texto de privacidade nos Ajustes.

**5.6 Rótulos de acessibilidade da loja**: declarar só o que estiver
verificado no aparelho (texto maior, menos movimento, contraste, legendas;
VoiceOver só se funcionar de verdade).

## Fase 6: Game Center (depois do lançamento)

- Conquistas (primeiro IAM tratado, 10 plantões sem erro…), arte circular
  1024 px.
- Placar semanal de reputação; desafio do "plantão do dia" (5 min).
- Access point só na tela inicial/Ajustes, nunca durante o atendimento.

---

## Ordem sugerida

| Fase | Esforço | Por quê nessa ordem |
|---|---|---|
| 1 | 1 a 2 sessões | Sem ela o jogo fica quebrado no iPhone (Dynamic Island, Home) |
| 2 | 1 a 2 sessões | Acessibilidade barata agora, cara depois |
| 3 | 1 sessão | Ajustes concentram as opções das fases 1 e 2 |
| 4 | 1 sessão | Visual; depende da escala de texto pronta |
| 5 | 2 a 3 sessões | Só quando houver conta Apple de US$ 99 e build no TestFlight |
| 6 | depois | Crescimento, não bloqueia lançamento |

Cada fase termina com: testes unitários, teste de entrada, capturas nas
proporções da 4.4, smoke test do pacote exportado e checagem de alvos de
toque.
