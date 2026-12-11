# PELADEIROS — Estrutura e Arquitetura Flutter (`FLUTTER_STRUCTURE.md`)

> **Repositório independente:** `peladeiros-mobile`  
> **Stack:** Flutter 3.x · Dart 3.x · Android & iOS (mobile-only)  
> **Fonte visual oficial:** Google Stitch — `Peladeiros Mobile App UI/UX` (`3510712233809550064`)

---

## 1. Arquitetura Escolhida (Feature-First + Camadas Limpas)

Para garantir escalabilidade, testabilidade e separação estrita entre interface e lógica de dados (sem duplicar regras de negócio que pertencem ao Laravel), o `peladeiros-mobile` segue uma arquitetura **Feature-First** com 3 camadas internas por módulo:

- **`presentation/`**: ecrãs (`screens/`), widgets específicos da feature (`widgets/`) e controladores de estado (`providers/` ou `controllers/`). Nunca faz chamadas HTTP diretas.
- **`data/`**: modelos imutáveis (`models/`), DTOs JSON e repositórios (`repositories/`) que consomem o cliente REST centralizado (`Dio`).
- **`domain/` (leve)**: enums, contratos de estado e helpers de exibição (nunca regras críticas de autorização).

### Pacotes Recomendados (Dependências Essenciais e Enxutas)
| Responsabilidade | Pacote Recomendado | Justificação |
| :--- | :--- | :--- |
| Gestão de Estado | `flutter_riverpod` | Tipagem forte, modular, zero boilerplate excessivo e excelente testabilidade (alternativa aceitável: `flutter_bloc`) |
| Navegação & Deep Links | `go_router` | Suporte nativo a `StatefulShellRoute` (Bottom Nav persistente de 5 abas), guards de autenticação/onboarding e deep-links FCM |
| HTTP / REST | `dio` | Interceptors centralizados para Bearer Token, timeout, retry de leitura e mapeamento de erros Laravel (`401/403/422`) |
| Armazenamento Seguro | `flutter_secure_storage` | Guarda o token Sanctum no Keychain (iOS) e EncryptedSharedPreferences/Keystore (Android) |
| Firebase | `firebase_core`, `firebase_auth`, `firebase_messaging` | Phone Auth (SMS OTP) e Push Notifications (FCM) |
| Notificações Locais | `flutter_local_notifications` | Apresentação de alertas push quando a app está em foreground |
| Imagens & Recorte | `cached_network_image`, `image_picker`, `image_cropper` | Cache eficiente em redes móveis e fluxo de upload/recorte de foto de jogador/emblema |
| Tipografia & Localização | `google_fonts` (ou fontes locais em `assets/fonts/`), `intl` | `Plus Jakarta Sans`, `Instrument Sans`, `Red Hat Mono` + formatação de datas `pt_AO` |
| Serialização | `freezed`, `json_serializable` | Modelos imutáveis e seguros com igualdade por valor |

---

## 2. Estrutura de Pastas (`peladeiros-mobile`)

```text
peladeiros-mobile/
├── android/
├── ios/
├── assets/
│   ├── images/                # Ilustração Boas-Vindas otimizada (WebP), placeholders
│   ├── icons/                 # Escudo Peladeiros SVG e vetores de campo/posição
│   └── fonts/                 # PlusJakartaSans, InstrumentSans, RedHatMono (offline-safe)
├── lib/
│   ├── app/
│   │   ├── app.dart           # MaterialApp.router, tema, locale pt_AO
│   │   └── router/
│   │       ├── app_router.dart        # GoRouter + Auth/Onboarding Redirect Guards
│   │       └── route_names.dart       # Constantes tipadas de rotas
│   ├── core/
│   │   ├── config/            # EnvConfig (API_BASE_URL, sabores dev/staging/prod)
│   │   ├── constants/         # Constantes de domínio (posições, dias da semana)
│   │   ├── theme/             # AppTheme, PeladeirosColors, AppTypography, AppSpacing
│   │   ├── network/
│   │   │   ├── api_client.dart        # Instância Dio + base options
│   │   │   ├── auth_interceptor.dart  # Injeta Bearer Token e trata 401 global
│   │   │   └── api_exception.dart     # Mapeia erros Laravel (422, 403, 409, offline)
│   │   ├── storage/
│   │   │   └── secure_token_storage.dart
│   │   ├── services/
│   │   │   ├── firebase_auth_service.dart
│   │   │   └── fcm_notification_service.dart
│   │   └── utils/             # Formatadores de data (10 Dez 2026 • 20h00), E.164
│   ├── features/
│   │   ├── authentication/    # Boas-Vindas, Entrar, Verificação SMS
│   │   ├── onboarding/        # Tipo de Conta, Registo Jogador, Registo Equipa, Registo Concluído
│   │   ├── home/              # Aba Início (próximo confronto, pendências, atalhos)
│   │   ├── discovery/         # Aba Descobrir (equipas, jogadores, oportunidades + filtros)
│   │   ├── players/           # Perfil Público do Jogador + histórico/equipas
│   │   ├── teams/             # Aba Minhas Equipas, Perfil da Equipa, Editar Equipa, Gerir Plantel
│   │   ├── memberships/       # Solicitar Entrada, Convidar Jogador, Gestão de Pedidos do Gestor
│   │   ├── invitations/       # Convites e Solicitações (visão Jogador + visão Gestor)
│   │   ├── matches/           # Aba Confrontos, Marcar Partida, Detalhes, Registar/Confirmar Resultado
│   │   ├── notifications/     # Centro de Notificações + roteamento deep-link
│   │   └── profile/           # Aba Meu Perfil, Editar Perfil, Definições & Conta
│   ├── shared/
│   │   ├── models/            # Location, PaginationMeta, ApiError, MatchStatusEnum
│   │   ├── widgets/           # Botões, Badges, Cards, Inputs, Tabs, BottomSheets, Dialogs, States
│   │   └── components/        # BottomNavigationShell, MatchCard, TeamShield, PlayerListItem
│   └── main.dart
├── test/
│   ├── core/
│   ├── features/
│   └── shared/
├── pubspec.yaml
└── README.md
```

---

## 3. Arquitetura de Navegação (`GoRouter`) e Mapeamento das Telas

### 3.1 Regras de Redirecionamento (Auth & Onboarding Guard)
1. **Não autenticado (sem token Sanctum válido):** redireciona para `/welcome`.
2. **Autenticado com `onboarding_completed == false`:** redireciona para `/onboarding/account-type`.
3. **Autenticado com `onboarding_completed == true`:** entra diretamente na shell principal `/home`.
4. **Erro `401 Unauthorized` em qualquer chamada:** limpa o token local, desregista sessão e redireciona para `/welcome` com aviso amigável.

### 3.2 Mapa Completo de Rotas (13 Telas do Stitch + Lacunas Preenchidas)

| Grupo | Rota | Ecrã | Origem |
| :--- | :--- | :--- | :--- |
| **Auth** | `/welcome` | Boas-Vindas | Stitch (`boas_vindas`) |
| **Auth** | `/login` | Entrar (Telefone + Indicativo) | Stitch (`entrar`) |
| **Auth** | `/verify-sms` | Verificação SMS (OTP 6 dígitos) | Stitch (`verifica_o_sms`) |
| **Onboarding** | `/onboarding/account-type` | Tipo de Conta | Stitch (`tipo_de_conta`) |
| **Onboarding** | `/onboarding/player` | Registo de Jogador | Stitch (`registo_de_jogador`) |
| **Onboarding** | `/onboarding/team` | Registo de Equipa | Stitch (`registo_de_equipa`) |
| **Onboarding** | `/onboarding/success` | Registo Concluído | Stitch (`registo_conclu_do`) |
| **Tab 1** | `/home` | **Início** | *Nova (falta no Stitch)* |
| **Tab 2** | `/discover` | **Descobrir** (Equipas / Jogadores / Oportunidades) | *Nova (falta no Stitch)* |
| **Tab 3** | `/teams` | **Minhas Equipas** (Hub de equipas geridas e membro) | *Nova (corrige aba `Equipas`)* |
| **Tab 4** | `/matches` | **Confrontos** (`Todos`, `Recebidos`, `Enviados`) | Stitch (`confrontos`) |
| **Tab 5** | `/profile` | **Meu Perfil** (com atalhos para Editar, Convites e Definições) | Evolução de `perfil_do_jogador` |
| **Stack** | `/players/:userId` | Perfil Público do Jogador | Stitch (`perfil_do_jogador`) |
| **Stack** | `/teams/create` | Criar Nova Equipa (pós-onboarding) | Reutiliza `registo_de_equipa` |
| **Stack** | `/teams/:teamId` | Perfil da Equipa (visitante / membro / gestor) | Stitch (`perfil_da_equipa`) |
| **Stack** | `/teams/:teamId/edit` | **Editar Equipa** (capa, emblema, campo, dias) | *Nova (falta no Stitch)* |
| **Stack** | `/teams/:teamId/roster` | **Gerir Plantel e Pedidos da Equipa** (gestor) | *Nova (falta no Stitch)* |
| **Stack** | `/matches/new` | Marcar Partida (`?invitingTeamId=&invitedTeamId=`) | Stitch (`marcar_partida`) |
| **Stack** | `/matches/:matchId` | Detalhes do Confronto (+ Modal Registar Resultado) | Stitch (`detalhes_do_confronto`) |
| **Stack** | `/invitations` | Convites e Solicitações (abas Jogador + Gestor) | Stitch (`convites_e_solicita_es`) |
| **Stack** | `/notifications` | **Notificações** | *Nova (falta no Stitch)* |
| **Stack** | `/profile/edit` | **Editar Perfil do Jogador** | *Nova (falta no Stitch)* |
| **Stack** | `/settings` | **Definições da Conta & Logout** | *Nova (falta no Stitch)* |

---

## 4. Camada de Rede, Erros e Estados de UI

### 4.1 Cliente HTTP Centralizado (`Dio`)
- `BaseOptions`: `connectTimeout: 15s`, `receiveTimeout: 20s`, headers `Accept: application/json`, `Accept-Language: pt-AO`.
- **`AuthInterceptor`:** lê o token do `SecureTokenStorage`, anexa `Authorization: Bearer ...` e emite evento de sessão expirada em `401`.
- **`ErrorMapper`:** converte exceções `DioException` em `AppFailure` tipado (`NetworkFailure`, `ValidationFailure(fieldErrors)`, `UnauthorizedFailure`, `ForbiddenFailure`, `ConflictFailure`, `ServerFailure`), exibindo mensagens claras em português de Angola.

### 4.2 Padronização Obrigatória de Estados em Todas as Telas
Cada tela e lista deve tratar os 4 estados do Design System:
1. **Loading:** *skeleton shimmer* ou indicador limpo com mensagem contextual (`A carregar confrontos...`).
2. **Empty:** componente `PeladeirosEmptyState` com ícone Material Symbols, título, descrição em sentence case e CTA opcional (`Ainda sem confrontos registados`).
3. **Error:** componente `PeladeirosErrorState` com descrição amigável e botão `Tentar novamente`.
4. **Success / Offline-Resilient:** pull-to-refresh (`RefreshIndicator`) e preservação de dados em cache durante falhas temporárias de rede.

---

## 5. Estratégia de Testes em Flutter

- **Unit Tests (`test/core/`, `test/features/*/data/`):** serialização JSON, normalização de telefones `+244`, mapeamento de estados de partida e `AuthInterceptor`.
- **Widget Tests (`test/shared/`):** verificação de contrastes, alvos táteis mínimos (`>= 44px`), renderização de `MatchCard` nos 4 estados, `StatusBadge`, `SegmentedPillTabs` e `OtpInputGroup`.
- **Integration Tests (`integration_test/`):** fluxos ponta a ponta contra ambiente de staging/mocks (Login SMS → Onboarding → Pedir entrada em equipa → Marcar partida → Submeter e confirmar resultado).
