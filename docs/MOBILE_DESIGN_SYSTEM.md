# PELADEIROS — Design System Mobile em Flutter (`MOBILE_DESIGN_SYSTEM.md`)

> **Fonte Oficial da Verdade:** Google Stitch — `Peladeiros Mobile App UI/UX` (`3510712233809550064`) / `Peladeiros — Design System`  
> **Linguagem Visual:** *Modern, Clean, Tactile-Light* (Mobile-only `390 × 844 px` de referência)  
> **Regra de Fidelidade:** Preservar integralmente cores, tipografia, espaçamentos, raios, cartões, botões, abas e restrições de conteúdo. Não redesenhar telas de forma independente.

---

## 1. Regras de Produto e Restrições Visuais (*Do's & Don'ts*)

- **Fazer (*Do*):**
  - Projetar exclusivamente para smartphones (Android e iOS) com `SafeArea`, fluxos de coluna única e alvos táteis mínimos de **44–48 px**.
  - Usar **Português de Angola (`pt-AO`)** consistente em toda a interface (`Equipa`, `Registo`, `Golos`, `Confrontos`, `Marcar Partida`, `Enviar Convite`).
  - Acompanhar sempre cores de estado com rótulo textual explícito (`Proposto`, `Confirmado`, `Realizado`, `Concluído`, `Cancelado`, `Vitória`, `Empate`, `Derrota`).
  - Usar dígitos tabulares (`FontFeature.tabularFigures()`) em placares (`3 – 1`), datas (`10 Dez 2026 • 20h00`), telefones, contadores OTP e estatísticas.
- **Não Fazer (*Don't*):**
  - **Nunca** construir navegação desktop, sidebars, dashboards densos ou gradientes decorativos excessivos.
  - **Perfil Público do Jogador:** **não** incluir selos de verificação, avaliações/ratings, níveis, botão *Seguir* nem botão *Desafiar*.
  - **Perfil Público da Equipa:** **não** incluir galeria de imagens, data de fundação, objetivos da equipa, categoria/nível nem vitórias/golos nas estatísticas do cabeçalho principal.

---

## 2. Tokens de Cores (`PeladeirosColors` + `ThemeExtension`)

### 2.1 Marca e Estados Semânticos (Partidas, Resultados e Adesão)
| Token Stitch | Dart Constant | Cor Base | Texto (`on-*`) | Container | Texto Container (`on-*-container`) | Aplicação |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| `brand-green` | `brandGreen` | `0xFF087F14` | `0xFFFFFFFF` | — | — | CTAs primários, aba ativa na Bottom Nav, acentos |
| `status-proposed` | `statusProposed` | `0xFF1D63DC` | `0xFFFFFFFF` | `0xFFEDF3FC` | `0xFF134296` | `Proposto`, `Pendente`, card `Próximo Confronto` |
| `status-confirmed` | `statusConfirmed` | `0xFF087F14` | `0xFFFFFFFF` | `0xFFEBF7ED` | `0xFF054F0D` | `Confirmado`, `Concluído`, `Vitória`, `Aceite`, posição ativa |
| `status-completed` | `statusCompleted` | `0xFF5A6056` | `0xFFFFFFFF` | `0xFFF2F4F3` | `0xFF2C3229` | `Realizado` |
| `status-draw` | `statusDraw` | `0xFFA16207` | `0xFFFFFFFF` | `0xFFFDF6E9` | `0xFF713F12` | `Empate`, card quente de Equipas no Perfil |
| `status-cancelled` | `statusCancelled` | `0xFFBA1A1A` | `0xFFFFFFFF` | `0xFFFDECEC` | `0xFF93000A` | `Cancelado`, `Derrota`, `Recusado`, erro e ação destrutiva |

### 2.2 Superfícies Light (Padrão MVP) e Dark (Preparado em `ThemeExtension`)
| Papel | Light (`ColorScheme.light`) | Dark (`ColorScheme.dark`) |
| :--- | :---: | :---: |
| `primary` / `onPrimary` | `0xFF00630B` / `0xFFFFFFFF` | `0xFF75DD69` / `0xFF003A03` |
| `primaryContainer` / `onPrimaryContainer` | `0xFF087F14` / `0xFFFFFFFF` | `0xFF087F14` / `0xFFFFFFFF` |
| `secondary` / `secondaryContainer` | `0xFF3F6838` / `0xFFEBF7ED` | `0xFFA5D398` / `0xFF285023` |
| `tertiary` / `tertiaryContainer` | `0xFF9D205F` / `0xFFFFECF0` | `0xFFFFB0CC` / `0xFF8A0B50` |
| `error` / `errorContainer` | `0xFFBA1A1A` / `0xFFFDECEC` | `0xFFFFB4AB` / `0xFF93000A` |
| `scaffoldBackground` (`background`) | `0xFFF7F8F7` | `0xFF0F150D` |
| `surface` / `surfaceContainerLowest` | `0xFFFFFFFF` | `0xFF151B13` / `0xFF0A1008` |
| `surfaceContainerLow` | `0xFFF7F8F7` | `0xFF171D15` |
| `surfaceContainer` | `0xFFF2F4F3` | `0xFF1B2119` |
| `surfaceContainerHigh` | `0xFFEAEDEB` | `0xFF252C23` |
| `surfaceContainerHighest` | `0xFFE0E4E1` | `0xFF30372D` |
| `onSurface` / `onSurfaceVariant` | `0xFF111814` / `0xFF4A524C` | `0xFFDEE5D7` / `0xFFBECAB7` |
| `outline` / `outlineVariant` | `0xFF737C75` / `0xFFD5DBD7` | `0xFF889483` / `0xFF3F4A3B` |

---

## 3. Escala Tipográfica (`AppTypography`)

Todas as fontes devem ser empacotadas em `assets/fonts/` para garantir renderização instantânea mesmo sem internet:
- **Headlines / Titles / Labels:** `Plus Jakarta Sans` (Weights `500`, `600`, `700`, `800`)
- **Body / Copy / Inputs:** `Instrument Sans` (Weights `400`, `500`, `600`, `700`)
- **Mono (códigos / timestamps):** `Red Hat Mono` (Weight `500`)

| Token Stitch | Família | Size | Height (`lineHeight / size`) | Weight | LetterSpacing | Uso típico |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| `display-lg` | Plus Jakarta Sans | `36` | `42 / 36` (`1.17`) | `w800` | `-0.5` | Destaque excecional |
| `display-lg-mobile` | Plus Jakarta Sans | `28` | `34 / 28` (`1.21`) | `w800` | `-0.4` | Títulos de boas-vindas, auth, nome do jogador |
| `headline-lg` | Plus Jakarta Sans | `24` | `30 / 24` (`1.25`) | `w700` | `-0.3` | Nome da equipa, números de estatística (`87`, `42`) |
| `headline-md` | Plus Jakarta Sans | `20` | `26 / 20` (`1.30`) | `w700` | `-0.2` | Títulos de AppBar, placares em destaque, caixas OTP |
| `headline-sm` | Plus Jakarta Sans | `17` | `22 / 17` (`1.29`) | `w700` | `-0.1` | Cabeçalhos de secção, títulos de diálogos/sheets |
| `title-md` | Plus Jakarta Sans | `15` | `20 / 15` (`1.33`) | `w700` | `0.0` | Títulos de cartões, nomes em listas |
| `body-lg` | Instrument Sans | `16` | `24 / 16` (`1.50`) | `w400` | `0.0` | Input de telefone |
| `body-md` | Instrument Sans | `14` | `20 / 14` (`1.43`) | `w400` | `0.0` | Corpo de texto, descrições, bios, inputs padrão |
| `body-sm` | Instrument Sans | `12` | `16 / 12` (`1.33`) | `w500` | `+0.1` | Datas, localizações secundárias, hints de formulário |
| `label-lg` | Plus Jakarta Sans | `15` | `20 / 15` (`1.33`) | `w700` | `0.0` | Texto de botões primários/secundários, badge `VS` |
| `label-md` | Plus Jakarta Sans | `13` | `18 / 13` (`1.38`) | `w600` | `+0.1` | Labels de formulário, abas segmentadas, nomes de equipa em cards |
| `label-sm` | Plus Jakarta Sans | `11` | `14 / 11` (`1.27`) | `w700` | `+0.2` | Badges de status, rótulos da Bottom Nav, badges pequenos |
| `mono-md` | Red Hat Mono | `13` | `18 / 13` (`1.38`) | `w500` | `0.0` | Códigos de referência e metadados monoespaçados |

---

## 4. Layout, Espaçamento, Formas, Elevação e Motion

### 4.1 Espaçamento (`AppSpacing` — ritmo 8px / micro 4px)
- `xs`: `4.0` · `sm`: `8.0` · `md`: `12.0` · `lg`: `16.0` · `xl`: `24.0` · `section`: `32.0` · `pageMargin`: `16.0`

### 4.2 Raios de Borda (`AppRadius`)
- `sm`: `8.0` (badge de camisola, placar, seletores de dia)
- `defaultRadius`: `12.0`
- `md`: `14.0` (inputs, botões de ação dentro de cards, avatares médios)
- `lg`: `16.0` (botões primários/secundários, cartões principais)
- `xl`: `20.0` (avatar grande `96×96`, cartões de seleção de conta, modais/bottom sheets `top`)
- `full`: `9999.0` (pills de status, filtros, abas segmentadas, botões de ícone circulares)

### 4.3 Elevação e Profundidade
- Hierarquia baseada em **camadas tonais de superfície** (`surface` vs `surfaceContainerLow` vs `surfaceContainer`) e borda `1px` de `outlineVariant` (`#D5DBD7`).
- Sombra subtil (`BoxShadow(color: Color(0x0F000000), blurRadius: 8, offset: Offset(0, 2))`) restrita a: pílula da aba ativa, botões flutuantes sobre capa de equipa, cartões de ação (`Convites`) e Bottom Navigation Bar.

### 4.4 Motion (`AppDurations` & `AppCurves`)
- `stateChange`: `120ms` · `Curves.easeOut`
- `surfaceEnter`: `240ms` · `Cubic(0.2, 0.0, 0.0, 1.0)`
- `surfaceExit`: `160ms` · `Cubic(0.3, 0.0, 1.0, 1.0)`

---

## 5. Biblioteca de Widgets Flutter (`lib/shared/`)

| Widget Flutter | Referência Stitch | Especificação Chave |
| :--- | :--- | :--- |
| `PeladeirosButton` | `button-primary`, `secondary`, `destructive`, `with-icon`, `disabled` | `minHeight: 48`, `radius: 16`, suporte a `isLoading` com `CircularProgressIndicator` compacto |
| `PeladeirosIconButton` | `button-icon`, `button-icon-ghost`, `button-icon-add` | `44×44` circular, `Material Symbols Outlined` (`20–24px`), `Semantics(label: ...)` obrigatório |
| `StatusBadge` | `badge-status-*`, `badge-outcome-*` | Pill `radius: 9999`, `px: 12`, `py: 4`, mapeado automaticamente por enum (`MatchStatus`, `MatchOutcome`, `RequestStatus`) |
| `JerseyNumberBadge` | `badge-numeric` | `minSize: 32×32`, `radius: 8`, fundo `statusConfirmedContainer`, texto `tabularFigures` |
| `PeladeirosTextField` | `input-field-text`, `input-field-icon` | `minHeight: 48`, `radius: 14`, foco com borda `brandGreen`, hint/erro integrados |
| `SegmentedPillTabs` | `tabs-horizontal`, `tabs-with-icon` | Container `surfaceContainer` `radius: 9999`, `padding: 4`, item ativo `surface` com sombra subtil e `minHeight: 44` |
| `PeladeirosBottomSheet` | Seletores País, Província, Município, Campo | `RoundedRectangleBorder(top: 20)`, cabeçalho com título + `close` (`44×44`), pesquisa opcional quando lista > 8 itens |
| `PeladeirosDialog` | Cancelar, Recusar, Solicitar Entrada, Sucesso | Largura máx. `340`, `radius: 20`, `padding: 24`, botões lado a lado `minHeight: 44` |
| `FixedBottomActionDock` | Rodapé fixo de formulários e Detalhes | Container `surface`, borda superior `outlineVariant`, `SafeArea(top: false)`, 1 ou 2 botões (`flex 1:2`) |
| `PeladeirosBottomNav` | Bottom Nav de `Confrontos` (aplicada nas 5 tabs raiz) | 5 itens fixos (`Início`, `Descobrir`, `Equipas`, `Confrontos`, `Perfil`), `minHeight: 56 + safeArea`, ícone `FILL: 1` no ativo |
| `MatchCard` | `Confrontos`, `Perfil Jogador`, `Perfil Equipa` | Variantes: `overview` (status + data + VS/score), `upcoming` (azul), `playerHistory` (tinted), `teamHistory` (compacto) |
| `MatchLifecycleStepper` | `Detalhes do Confronto` | 4 barras horizontais (`Proposto`, `Confirmado`, `Realizado`, `Concluído`) com cores semânticas por estado |
| `TeamShieldAvatar` | Escudos em todas as telas | Exibe imagem remota com cache ou fallback em escudo vetorial personalizado com iniciais/cor |
| `PositionPitchCard` | `Perfil do Jogador` | Cartão verde com `CustomPainter` / SVG do campo destacando o ponto exato da posição (`GR`, `DEF`, `MED`, `AV`) |
| `WeekdayMultiSelector` | `Marcar Partida` e `Editar Equipa` | Grelha de 7 botões (`Seg`–`Dom`), `minHeight: 44`, `radius: 8`, selecionado em `brandGreen` + ícone `check` |
| `OtpInputGroup` | `Verificação SMS` | 6 campos `56px` de altura, auto-avanço, backspace inteligente e suporte a colar/auto-fill de SMS |

---

## 6. Ajustes Pontuais de Acessibilidade Detetados na Auditoria

Ao traduzir o Stitch para Flutter (sem alterar o visual), aplicar estas correções de ergonomia:
- Elevar para `minHeight: 44` dois pequenos botões que estavam em `36px` no HTML (`Carregar foto/emblema` nos formulários de registo; o seletor manual `Conta existente / Nova conta` em `Entrar` é substituído pela deteção automática pós-OTP).
- Garantir `Semantics` em todos os botões de ícone e escudos, bem como escalabilidade segura de fonte (`textScaler`) sem quebra de layout nos cards de confronto.
