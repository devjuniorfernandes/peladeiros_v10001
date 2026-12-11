# PELADEIROS — Roteiro de Desenvolvimento (`DEVELOPMENT_ROADMAP.md`)

> **Alinhamento:** Segue integralmente as **10 Fases Controladas** definidas na Secção 14 das *Master Project Instructions*, com portões explícitos de revisão e aprovação antes e depois de cada fase.

---

## 1. Estado Atual do Projeto (Checkpoint Fase 1)

| Dimensão | Estado Atual | Ação Necessária |
| :--- | :--- | :--- |
| **Design Google Stitch (`3510712233809550064`)** | 13 telas desenhadas + Design System completo | Cobrir telas em falta (Home, Descobrir, Minhas Equipas, Editar Perfis, Gestão de Adesões do Gestor, Modal de Resultado, Notificações/Definições) mantendo fidelidade 100% ao Design System |
| **Repositório `peladeiros-api`** | Não encontrado no workspace atual | Confirmar localização ou criar repositório independente na Fase 2 |
| **Repositório `peladeiros-mobile`** | Não encontrado no workspace atual | Confirmar localização ou criar repositório independente na Fase 4 |
| **Ambiente Local (macOS)** | `git 2.52`, `php 8.5`, `composer 2.9`, `node 24`, `Xcode 26.5`, `CocoaPods 1.16` prontos | Instalar/configurar no PATH: **Flutter SDK**, **MySQL 8.0+**, **JDK + Android SDK/adb**; validar compatibilidade PHP 8.5 vs PHP 8.3/8.4 para Laravel + `kreait/laravel-firebase` |
| **Documentação Técnica (Secção 12)** | Concluída nesta Fase 1 (7 documentos em `docs/`) | Revisão e aprovação do utilizador antes de iniciar a Fase 2 |

---

## 2. Mapa de Fases Controladas

```mermaid
flowchart LR
    P1["Fase 1\nDescoberta & Arquitetura"] --> P2["Fase 2\nLaravel Backend Foundation"]
    P2 --> P3["Fase 3\nFirebase Auth (SMS + Sanctum)"]
    P3 --> P4["Fase 4\nFlutter Foundation & DS"]
    P4 --> P5["Fase 5\nJogadores, Equipas & Adesão"]
    P5 --> P6["Fase 6\nDescoberta (Discovery)"]
    P6 --> P7["Fase 7\nGestão de Partidas"]
    P7 --> P8["Fase 8\nResultados & Estatísticas"]
    P8 --> P9["Fase 9\nNotificações (FCM)"]
    P9 --> P10["Fase 10\nQA, Segurança & Release"]
```

---

## 3. Detalhamento por Fase

### Fase 1 — Descoberta e Arquitetura *(Em conclusão)*
- **Objetivo:** Inspecionar workspace, repositórios, ambiente local e projeto Google Stitch; identificar lacunas e produzir os 7 documentos técnicos obrigatórios.
- **Entregáveis:** `SYSTEM_ARCHITECTURE.md`, `DEVELOPMENT_ROADMAP.md`, `DATABASE_SCHEMA.md`, `API_SPECIFICATION.md`, `FLUTTER_STRUCTURE.md`, `MOBILE_DESIGN_SYSTEM.md`, `FIREBASE_INTEGRATION.md`.
- **Critério de saída:** Aprovação formal da arquitetura, schema MySQL, contratos da API e decisões em aberto.

---

### Fase 2 — Fundação do Backend Laravel (`peladeiros-api`)
- **Objetivo:** Inicializar o repositório independente `peladeiros-api`, configurar MySQL, estrutura de camadas, migrations base, seeders geográficos de Angola e testes automatizados.
- **Principais entregas:**
  - Setup Laravel + Sanctum + MySQL 8.0 + `.env.example`.
  - Migrations completas de todas as tabelas (com FKs, constraints e índices).
  - Seeders: catálogo completo das províncias e municípios de Angola, campos populares iniciais e dados de teste (factories).
  - Estrutura padronizada (`Controllers/Api/V1`, `FormRequests`, `Resources`, `Services`, `Policies`, handler global de exceções JSON).
  - Endpoint `/api/v1/health` e `/api/v1/locations/*` + suite base de testes.
- **Critério de saída:** `php artisan migrate:fresh --seed` e `php artisan test` verdes a 100%.

---

### Fase 3 — Autenticação Firebase (SMS OTP + Sanctum)
- **Objetivo:** Implementar a troca segura de identidade Firebase → sessão Laravel Sanctum de ponta a ponta.
- **Principais entregas:**
  - **Laravel:** integração `kreait/laravel-firebase`, `FirebaseAuthService`, `POST /api/v1/auth/firebase`, `GET /api/v1/auth/me`, `POST /api/v1/auth/logout`, `DELETE /api/v1/auth/account`, normalização E.164 e rate limiting.
  - **Flutter (ou integração conjunta com início da Fase 4):** telas `Boas-Vindas`, `Entrar`, `Verificação SMS` com Firebase Phone Auth, armazenamento seguro do token Sanctum (`flutter_secure_storage`) e deteção automática de utilizador existente vs novo.
- **Critério de saída:** Testes automatizados de token válido/expirado/inválido/utilizador recorrente + validação manual com número de teste Firebase.

---

### Fase 4 — Fundação Flutter (`peladeiros-mobile`) e Design System
- **Objetivo:** Inicializar o repositório independente `peladeiros-mobile`, configurar Firebase (Android/iOS) e implementar o **Peladeiros Mobile Design System** fiel ao Google Stitch.
- **Principais entregas:**
  - Estrutura modular feature-first (`core/`, `features/`, `shared/`).
  - `AppTheme` + `ThemeExtension` (cores Light/Dark, semânticas de estado, tipografia `Plus Jakarta Sans` / `Instrument Sans` / `Red Hat Mono`, espaçamentos e raios do Stitch).
  - Biblioteca de widgets reutilizáveis (`PeladeirosButton`, `StatusBadge`, `SegmentedPillTabs`, `BottomSheetPicker`, `TeamShield`, `MatchCard`, estados loading/empty/error).
  - Navegação completa com `GoRouter` (Auth stack, Onboarding stack, Shell de 5 abas com Bottom Navigation Bar e rotas contextuais).
  - Cliente HTTP `Dio` centralizado com interceptors de Bearer token, refresh/401 handling e tratamento unificado de erros.
- **Critério de saída:** `flutter analyze` sem avisos, widget tests do Design System verdes e navegação base validada em simulador iOS/Android.

---

### Fase 5 — Onboarding, Perfis (Jogador e Equipa) e Adesão
- **Objetivo:** Implementar criação e gestão de perfis de jogador e equipas, bem como os dois fluxos de adesão (solicitação do jogador e convite da equipa).
- **Principais entregas:**
  - **Backend:** endpoints de onboarding, `PlayerProfile`, `Team` (CRUD + upload de avatar/emblema/capa), `TeamMembership` (plantel, camisolas, saída/remoção) e `TeamMembershipRequest` (enviar, aceitar, recusar, cancelar) com `Policies` rigorosas.
  - **Mobile:** telas `Tipo de Conta`, `Registo de Jogador` (com crop de foto), `Registo de Equipa`, `Registo Concluído`, `Perfil do Jogador` (público e próprio), `Editar Perfil`, `Minhas Equipas` (hub da aba Equipas), `Perfil da Equipa` (visitante e gestor), `Editar Equipa`, `Convites e Solicitações` (visão jogador + visão gestor) e `Definições`.
- **Critério de saída:** Fluxos completos testados (jogador entra em múltiplas equipas; gestor aprova pedido e convida jogador; prevenção de duplicados verificada por testes).

---

### Fase 6 — Módulo de Descoberta (`Discovery`) e Ecrã `Início` (`Home`)
- **Objetivo:** Entregar as duas telas principais ausentes no Stitch (`Início` e `Descobrir`), respeitando integralmente o Design System.
- **Principais entregas:**
  - **Backend:** `GET /api/v1/home` (agregador leve: próximo confronto, contadores de convites/solicitações pendentes e destaques locais) e `GET /api/v1/discovery/*` (pesquisa de equipas, jogadores e oportunidades com filtros de província, município, posição e nome, priorizando a localização do utilizador).
  - **Mobile:** aba `Início` e aba `Descobrir` com pesquisa com debounce, Bottom Sheets de filtros geográficos/posição, paginação infinita e estados vazios.
- **Critério de saída:** Consultas paginadas rápidas (< 200ms com índices MySQL) e filtros validados em testes de Feature e Flutter.

---

### Fase 7 — Gestão de Partidas (`Matches`)
- **Objetivo:** Implementar o ciclo de agendamento de partidas de ponta a ponta (`Proposto` → `Confirmado` / `Cancelado`).
- **Principais entregas:**
  - **Backend:** `MatchService`, `MatchPolicy`, endpoints de criação (`Marcar Partida`), listagem filtrada (`all`, `received`, `sent` + estado), detalhe, aceitar, recusar e cancelar, histórico de ciclo de vida (`match_status_logs`) e pesquisa/criação de campos (`fields`).
  - **Mobile:** tela `Marcar Partida` (com equipa convidada pré-selecionada via perfil OU seletor de adversário/própria equipa via `+`), tela `Confrontos` (3 filtros + filtros de estado) e tela `Detalhes do Confronto` (stepper, detalhes completos e ações condicionais por papel).
- **Critério de saída:** Todas as transições inválidas bloqueadas (HTTP 422/403) e cobertas por testes automatizados.

---

### Fase 8 — Resultados e Estatísticas
- **Objetivo:** Implementar submissão, confirmação e contestação de placares com recálculo seguro de estatísticas.
- **Principais entregas:**
  - **Backend:** `MatchResultService`, endpoints `submit`, `confirm`, `contest`, registo opcional de marcadores de golos (`match_goals`), `RecalculateStatisticsJob` idempotente e garantia de que jogos pendentes/cancelados/contestados não afetam KPIs.
  - **Mobile:** modal/ecrã `Registar Resultado` (placar + marcadores de golos se ativado), banner e ações de `Confirmar Resultado` / `Contestar Resultado` em `Detalhes do Confronto`, atualização imediata dos KPIs nos perfis.
- **Critério de saída:** Testes garantindo consistência exata dos contadores (`Partidas`, `Golos`, `Vitórias/Empates/Derrotas`) e bloqueio de finalização em caso de contestação.

---

### Fase 9 — Notificações Push (FCM) e Histórico
- **Objetivo:** Implementar o ciclo completo de notificações orientadas a eventos entre Laravel e Flutter.
- **Principais entregas:**
  - **Backend:** tabela `device_tokens` e `notifications`, listeners para os **11 eventos oficiais**, `SendFcmNotificationJob`, limpeza automática de tokens expirados, endpoints de histórico (`GET /notifications`, `PATCH /notifications/{id}/read`) e comando agendado de lembrete de partida (`match_reminder`).
  - **Mobile:** registo/refresh FCM, handlers foreground/background/terminated, centro de notificações in-app e navegação deep-link direta para a tela certa (ex.: detalhe do confronto, convites/solicitações).
- **Critério de saída:** Entrega push validada em dispositivos/emuladores Android e iOS com deep-link funcional nos 3 estados da app.

---

### Fase 10 — Garantia de Qualidade, Segurança e Lançamento
- **Objetivo:** Endurecer segurança, performance, acessibilidade e conformidade para publicação na Google Play e App Store.
- **Principais entregas:**
  - Cobertura de testes backend (Feature + Unit + Policies) e mobile (Unit + Widget + Integration).
  - Auditoria de segurança (OWASP API Top 10, verificação de tokens, permissões, upload hardening, sem segredos no código).
  - Validação visual lado a lado com todas as 13 telas do Google Stitch (`390×844` e múltiplos tamanhos de ecrã Android/iOS).
  - Otimização de imagens, cache offline/tolerância a redes móveis instáveis em Angola, builds de release assinados (AAB Android + IPA iOS).

---

## 4. Protocolo Obrigatório por Fase

Antes de cada fase:
1. Apresentar objetivo da fase.
2. Listar ficheiros a criar ou modificar.
3. Apresentar plano de implementação detalhado.
4. Aguardar aprovação explícita do utilizador antes de alterações arquiteturais relevantes.

Após cada fase:
1. Executar testes relevantes (`php artisan test`, `flutter test`, `flutter analyze`).
2. Reportar trabalho concluído.
3. Reportar pendências ou riscos remanescentes.
4. Atualizar a documentação técnica em `docs/`.
5. Propor o arranque da fase seguinte.
