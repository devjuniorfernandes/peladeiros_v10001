# PELADEIROS — Arquitetura do Sistema (`SYSTEM_ARCHITECTURE.md`)

> **Versão:** 1.0 (Fase 1 — Descoberta e Arquitetura)  
> **Mercado inicial:** Angola (`pt-AO`)  
> **Plataforma:** Mobile-only (Android & iOS)  
> **Fonte visual oficial:** Google Stitch — `Peladeiros Mobile App UI/UX` (ID `3510712233809550064`)

---

## 1. Visão Geral da Arquitetura

O **PELADEIROS** é uma plataforma comunitária mobile para futebol amador em Angola, estruturada numa arquitetura **cliente-servidor desacoplada** com **dois repositórios completamente independentes** e fronteiras estritas de responsabilidade:

- **`peladeiros-mobile` (Flutter / Dart):** aplicação nativa Android e iOS responsável exclusivamente pela interface (fiel ao Stitch), navegação, validação client-side, estado local, Firebase Phone Auth (OTP), registo FCM e consumo da API REST.
- **`peladeiros-api` (Laravel / PHP / MySQL):** backend monolítico modular responsável por toda a lógica de negócio, persistência relacional em **MySQL**, validação de identidade via **Firebase Admin SDK**, gestão de sessões com **Laravel Sanctum**, autorização baseada em Policies, cálculo de estatísticas e disparo assíncrono de notificações push via **FCM**.
- **MySQL 8.0+:** única fonte primária da verdade para todos os dados da aplicação.
- **Firebase (Auth + FCM):** utilizado exclusivamente para verificação de identidade por telefone (SMS OTP) e entrega de notificações push. **Nunca** utilizado como base de dados principal.

```mermaid
flowchart LR
    subgraph Mobile["peladeiros-mobile (Flutter — Android & iOS)"]
        UI["UI / Design System Stitch"]
        State["Estado Local + Cache"]
        AuthClient["Firebase Phone Auth SDK"]
        FCMClient["Firebase Messaging SDK"]
        HTTP["Dio REST Client + Secure Storage"]
    end

    subgraph Firebase["Firebase Cloud"]
        FBAuth["Firebase Authentication (SMS OTP)"]
        FBFCM["Firebase Cloud Messaging (FCM)"]
    end

    subgraph Backend["peladeiros-api (Laravel REST API)"]
        Sanctum["Laravel Sanctum (Bearer Tokens)"]
        FBAdmin["Firebase Admin SDK (Token Verify & Push)"]
        Domain["Services + Policies + FormRequests + Resources"]
        Queue["Queues / Jobs / Events / Scheduler"]
        Storage["Media Storage (S3 / Local Public Disk)"]
    end

    subgraph Data["Persistência"]
        MySQL[("MySQL 8.0+ (Fonte Única da Verdade)")]
        Redis[("Redis (Filas / Cache / Rate Limit)")]
    end

    UI --> State
    State --> HTTP
    AuthClient <-->|"1. SMS OTP + ID Token"| FBAuth
    HTTP -->|"2. POST /auth/firebase (ID Token)"| Sanctum
    Sanctum --> FBAdmin
    FBAdmin -->|"3. Verifica assinatura JWT"| FBAuth
    HTTP <-->|"4. REST JSON (Bearer Sanctum)"| Domain
    Domain <--> MySQL
    Domain --> Storage
    Domain --> Queue
    Queue <--> Redis
    Queue --> FBAdmin
    FBAdmin -->|"5. Envio Push"| FBFCM
    FBFCM -->|"6. Push Notification"| FCMClient
```

---

## 2. Princípios Arquiteturais e Separação de Responsabilidades

| Camada | Responsabilidades Permitidas | Estritamente Proibido |
| :--- | :--- | :--- |
| **Flutter (`peladeiros-mobile`)** | UI mobile-only, navegação, formulários e validação UX, estado de ecrã, Firebase Phone Auth, receção/roteamento de notificações FCM, armazenamento seguro do token Sanctum. | Regras críticas de negócio/autorização como fonte final, acesso direto ao MySQL, credenciais do Firebase Admin SDK, cálculo definitivo de estatísticas. |
| **Laravel (`peladeiros-api`)** | Validação server-side (`FormRequests`), autorização (`Policies`), regras de negócio (`Services`), serialização JSON (`API Resources`), gestão de utilizadores/sessões (`Sanctum`), verificação de Firebase ID Tokens, disparo de notificações (`Events`/`Jobs`), persistência em MySQL. | Misturar código Flutter no repositório, confiar em `user_id` enviado pelo cliente, finalizar resultados contestados automaticamente. |
| **MySQL** | Fonte primária normalizada com chaves estrangeiras, constraints de integridade, índices otimizados para descoberta geográfica e histórico de confrontos. | Armazenamento de segredos não encriptados ou estados inválidos sem constraint. |
| **Firebase** | Verificação de número de telefone via SMS OTP e entrega de push notifications (FCM). | Usar Firestore/Realtime DB como base de dados de negócio ou expor Service Account JSON no cliente mobile. |

---

## 3. Organização dos Repositórios

Os dois repositórios devem permanecer **100% separados** em versionamento, pipelines de CI/CD, dependências e deploy:

1. **`peladeiros-mobile`** — Repositório Flutter/Dart (detalhado em [FLUTTER_STRUCTURE.md](file:///Users/utilizador/Desktop/Build_new/peladeiro/docs/FLUTTER_STRUCTURE.md)).
2. **`peladeiros-api`** — Repositório Laravel/PHP/MySQL (detalhado em [DATABASE_SCHEMA.md](file:///Users/utilizador/Desktop/Build_new/peladeiro/docs/DATABASE_SCHEMA.md) e [API_SPECIFICATION.md](file:///Users/utilizador/Desktop/Build_new/peladeiro/docs/API_SPECIFICATION.md)).

> **Estado atual do workspace local (inspeção Fase 1):** o diretório `/Users/utilizador/Desktop/Build_new/peladeiro` ainda não possui nenhum dos dois repositórios inicializados nem repositório Git; contém apenas o export HTML do Google Stitch em `stitch_peladeiros_mobile_app_ui_ux/` e esta pasta `docs/`.

---

## 4. Domínios Funcionais e Módulos

### 4.1 Conta Unificada e Autenticação
- Cada utilizador autentica-se com um **número de telefone normalizado em formato E.164** (ex.: `+244923456789`), único no sistema.
- **Conta unificada:** não existem contas separadas para "Jogador" e "Equipa". Um único `User` autenticado pode:
  - Manter o seu perfil de jogador (`player_profiles`).
  - Criar e gerir uma ou mais equipas (`teams`, com `team_memberships.role = 'manager'`).
  - Pertencer como membro ativo a várias equipas (`team_memberships.role = 'member'`).
- **Fluxo pós-OTP automático:** o backend verifica se o `firebase_uid` / `phone_e164` já existe na tabela `users`. Utilizadores recorrentes entram diretamente na app (`onboarding_completed = true`), sem nunca serem forçados a criar nova conta.

### 4.2 Perfis de Jogador e Equipa (Fidelidade às Regras de Produto)
- **Perfil Público de Jogador (informativo):** nome completo, foto, província, município, posição principal (`goalkeeper`, `defender`, `midfielder`, `forward`), biografia curta; estatísticas (`Partidas`, `Golos`, `Equipas`); abas `Perfil`, `Equipas`, `Confrontos`. Sem selos de verificação, ratings, níveis, botão seguir ou desafiar.
- **Perfil Público de Equipa:** nome, emblema, capa, província, município, descrição, campo favorito, dias disponíveis; estatísticas principais (`Partidas`, `Jogadores`); abas `Perfil`, `Jogadores`, `Confrontos`; secções `Campo Favorito`, `Dias Disponíveis`, botão `Marcar Partida` e `Próximo Confronto`. Sem galeria, data de fundação, objetivos, categoria/nível ou vitórias/golos no cabeçalho principal.

### 4.3 Adesão a Equipas (`Memberships`, `Invitations` e `Requests`)
- Fluxo bidirecional com tabela de pedidos/convites (`team_membership_requests`) e tabela de vínculos (`team_memberships`):
  - **Jogador → Equipa (`player_to_team`):** pedido de adesão aprovado/recusado apenas por gestores autorizados da equipa.
  - **Equipa → Jogador (`team_to_player`):** convite enviado por gestor autorizado, aceite/recusado pelo jogador.
- Garantia de integridade no backend: impede vínculos ativos duplicados e preserva histórico completo (`pending`, `accepted`, `rejected`, `cancelled` / `active`, `left`, `removed`).

### 4.4 Descoberta (`Discovery`)
- Pesquisa de **Equipas**, **Jogadores** e **Oportunidades de Futebol** (ex.: equipas abertas a jogos ou vagas), com filtros por **província**, **município**, **posição** e **nome da equipa**.
- **Ordenação inteligente:** prioriza automaticamente a província e o município do utilizador autenticado (com índices compostos no MySQL).

### 4.5 Gestão de Partidas e Resultados (`Matches` & `Results`)
- **Ciclo de vida oficial (`matches.status`):**
  1. `proposed` (Azul `#1D63DC`) — convite enviado pela equipa anfitriã.
  2. `confirmed` (Verde `#087F14`) — convite aceite pela equipa convidada.
  3. `realized` (Cinza `#5A6056`) — jogo realizado com resultado validado/concluído.
  4. `cancelled` (Vermelho `#BA1A1A`) — proposta recusada ou partida cancelada antes da conclusão.
- **Validação bilateral de resultado (`match_results.status`):**
  1. Após a partida (`confirmed`), um gestor de uma das equipas submete o placar (e opcionalmente marcadores de golos) → `match_results.status = 'submitted'`.
  2. A equipa adversária é notificada via FCM e pode **Confirmar** (`confirmed`) ou **Contestar** (`contested`).
  3. Apenas quando confirmado por ambas as partes o resultado torna-se definitivo (`matches.status = 'realized'`, `matches.result_confirmed_at` preenchido) e um `Job` transacional atualiza as estatísticas de equipas e jogadores.
  4. **Regra crítica:** resultados contestados (`contested`), pendentes (`proposed`) ou cancelados (`cancelled`) **nunca** alteram estatísticas oficiais.

### 4.6 Notificações (`Notifications`)
- Orientadas a eventos no Laravel (`Domain Event → Listener → Persistir em notifications + Dispatch SendPushNotificationJob → Firebase Admin SDK → FCM`).
- Suporte a múltiplos dispositivos por utilizador (`device_tokens`), limpeza automática de tokens expirados/inválidos e payload estruturado para **deep-link navigation** no Flutter.

---

## 5. Requisitos de Segurança e Autorização

1. **Verificação de Identidade:** todo login troca um Firebase ID Token válido (assinatura, `aud`, `iss`, `exp` e revogação verificados via Firebase Admin SDK) por um Personal Access Token do **Laravel Sanctum** com expiração configurável e rotação/revogação no logout.
2. **Confiança Zero no Cliente:** o `user_id` autenticado provém sempre de `$request->user()` (Sanctum), nunca do corpo JSON.
3. **Policies por Entidade:**
   - `TeamPolicy`: apenas gestores ativos da equipa podem editar equipa, gerir plantel, enviar convites de adesão ou aprovar solicitações.
   - `MatchPolicy`: apenas gestores da equipa anfitriã podem criar/cancelar proposta; apenas gestores da equipa convidada podem aceitar/recusar proposta; apenas gestores da equipa que **não submeteu** o resultado podem confirmar ou contestar o placar.
   - `PlayerProfilePolicy`: apenas o próprio utilizador pode atualizar o seu perfil.
4. **Proteção contra Abuso:** Rate Limiting dedicado nos endpoints de autenticação (`/auth/firebase`), criação de convites e uploads; validação rigorosa de MIME/tamanho em uploads de imagens (máx. 5 MB, JPG/PNG/WebP).
5. **Gestão de Segredos:** credenciais do Firebase Admin SDK (`FIREBASE_CREDENTIALS`), chaves de BD e `APP_KEY` permanecem exclusivamente em variáveis de ambiente fora do Git (`.env`, com `.env.example` versionado).

---

## 6. Estratégia de Infraestrutura, Ambientes e Testes

- **Ambientes:** `local` (desenvolvimento), `staging` (validação QA com projeto Firebase separado) e `production` (Angola / região de menor latência, ex.: Europa Sul / África do Sul).
- **Processamento Assíncrono:** Laravel Queue (driver `database` em desenvolvimento inicial; `redis` + Horizon em produção) para envios FCM, lembretes de partida (`Laravel Scheduler`) e recálculo de estatísticas.
- **Estratégia de Testes:**
  - **Backend (`peladeiros-api`):** PHPUnit / Pest com testes de Feature para todos os endpoints, testes unitários de Services/Policies, verificação rigorosa de transições de estado de partidas e mock do Firebase Admin SDK em CI.
  - **Mobile (`peladeiros-mobile`):** testes unitários de repositórios/notifiers, widget tests dos componentes do Design System e testes de integração dos fluxos críticos (Auth, Adesão, Partidas).
