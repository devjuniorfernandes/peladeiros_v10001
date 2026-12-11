# PELADEIROS — Esquema da Base de Dados MySQL (`DATABASE_SCHEMA.md`)

> **Motor:** MySQL 8.0+ (`InnoDB`, `utf8mb4`, `utf8mb4_unicode_ci`)  
> **Gestão de Schema:** Laravel Migrations, Seeders e Factories (`peladeiros-api`)  
> **Princípio:** MySQL é a fonte primária única da verdade. Integridade referencial obrigatória com chaves estrangeiras, índices compostos, constraints e histórico auditável.

---

## 1. Diagrama Entidade-Relacionamento (DER)

```mermaid
erDiagram
    PROVINCES ||--o{ MUNICIPALITIES : "contem"
    MUNICIPALITIES ||--o{ FIELDS : "localiza"
    USERS ||--o| PLAYER_PROFILES : "possui"
    USERS ||--o{ DEVICE_TOKENS : "regista"
    USERS ||--o{ NOTIFICATIONS : "recebe"
    USERS ||--o{ TEAMS : "cria"
    USERS ||--o{ TEAM_MEMBERSHIPS : "participa"
    TEAMS ||--o{ TEAM_MEMBERSHIPS : "tem_plantel"
    USERS ||--o{ TEAM_MEMBERSHIP_REQUESTS : "solicita_ou_convidado"
    TEAMS ||--o{ TEAM_MEMBERSHIP_REQUESTS : "recebe_ou_convida"
    TEAMS ||--o{ MATCHES : "anfitriao_ou_convidado"
    FIELDS ||--o{ MATCHES : "acolhe"
    MATCHES ||--o| MATCH_RESULTS : "possui_resultado"
    MATCHES ||--o{ MATCH_STATUS_LOGS : "regista_historico"
    MATCHES ||--o{ MATCH_GOALS : "regista_golos"
    USERS ||--o{ MATCH_GOALS : "marca"
    PROVINCES ||--o{ PLAYER_PROFILES : "origem"
    MUNICIPALITIES ||--o{ PLAYER_PROFILES : "origem"
    PROVINCES ||--o{ TEAMS : "sede"
    MUNICIPALITIES ||--o{ TEAMS : "sede"
```

---

## 2. Tabelas Geográficas e de Referência (Angola)

Normalizar províncias, municípios e campos evita inconsistências de texto livre nos filtros de descoberta e priorização geográfica.

### 2.1 `provinces`
| Coluna | Tipo MySQL | Constraints / Notas |
| :--- | :--- | :--- |
| `id` | `BIGINT UNSIGNED` | `PK`, `AUTO_INCREMENT` |
| `name` | `VARCHAR(100)` | `NOT NULL`, `UNIQUE` (ex.: `Luanda`, `Benguela`, `Huambo`, `Huíla`, ... — catálogo completo de Angola) |
| `code` | `VARCHAR(10)` | `NOT NULL`, `UNIQUE` (ex.: `LUA`, `BGU`) |
| `is_active` | `BOOLEAN` | `NOT NULL DEFAULT TRUE` |
| `created_at` / `updated_at` | `TIMESTAMP` | Padrão Laravel |

### 2.2 `municipalities`
| Coluna | Tipo MySQL | Constraints / Notas |
| :--- | :--- | :--- |
| `id` | `BIGINT UNSIGNED` | `PK`, `AUTO_INCREMENT` |
| `province_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → provinces.id (ON DELETE RESTRICT)` |
| `name` | `VARCHAR(120)` | `NOT NULL` (ex.: `Talatona`, `Kilamba Kiaxi`, `Luanda`, `Viana`) |
| `is_active` | `BOOLEAN` | `NOT NULL DEFAULT TRUE` |
| `created_at` / `updated_at` | `TIMESTAMP` | Padrão Laravel |
- **Índices:** `UNIQUE (province_id, name)`, `INDEX (province_id, is_active)`.

### 2.3 `fields` (Campos de Futebol)
| Coluna | Tipo MySQL | Constraints / Notas |
| :--- | :--- | :--- |
| `id` | `BIGINT UNSIGNED` | `PK`, `AUTO_INCREMENT` |
| `name` | `VARCHAR(150)` | `NOT NULL` (ex.: `Campo do Kilamba`) |
| `province_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → provinces.id` |
| `municipality_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → municipalities.id` |
| `address` | `VARCHAR(255)` | `NULL` |
| `created_by_user_id` | `BIGINT UNSIGNED` | `NULL`, `FK → users.id (ON DELETE SET NULL)` |
| `is_verified` | `BOOLEAN` | `NOT NULL DEFAULT FALSE` (campos semeados pela plataforma = `TRUE`) |
| `created_at` / `updated_at` | `TIMESTAMP` | Padrão Laravel |
- **Índices:** `INDEX (province_id, municipality_id)`, `INDEX (name)`.

---

## 3. Utilizadores, Sessões e Perfil de Jogador

### 3.1 `users` (Conta Unificada)
| Coluna | Tipo MySQL | Constraints / Notas |
| :--- | :--- | :--- |
| `id` | `BIGINT UNSIGNED` | `PK`, `AUTO_INCREMENT` |
| `firebase_uid` | `VARCHAR(128)` | `NOT NULL`, `UNIQUE` (identificador imutável validado pelo Firebase Admin SDK) |
| `phone_e164` | `VARCHAR(20)` | `NOT NULL`, `UNIQUE` (normalizado E.164, ex.: `+244923456789`) |
| `onboarding_completed_at` | `TIMESTAMP` | `NULL` (define se o utilizador já concluiu o registo inicial) |
| `status` | `ENUM('active','suspended','deleted')` | `NOT NULL DEFAULT 'active'` |
| `last_login_at` | `TIMESTAMP` | `NULL` |
| `created_at` / `updated_at` / `deleted_at` | `TIMESTAMP` | Com `SoftDeletes` para preservar integridade de histórico |
- **Índices:** `UNIQUE (firebase_uid)`, `UNIQUE (phone_e164)`, `INDEX (status)`.
- **Sanctum:** usa a tabela padrão `personal_access_tokens` do Laravel Sanctum com `expires_at` e rotação por dispositivo.

### 3.2 `player_profiles`
| Coluna | Tipo MySQL | Constraints / Notas |
| :--- | :--- | :--- |
| `id` | `BIGINT UNSIGNED` | `PK`, `AUTO_INCREMENT` |
| `user_id` | `BIGINT UNSIGNED` | `NOT NULL`, `UNIQUE`, `FK → users.id (ON DELETE CASCADE)` |
| `full_name` | `VARCHAR(120)` | `NOT NULL` |
| `photo_path` | `VARCHAR(255)` | `NULL` (caminho relativo no Storage) |
| `province_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → provinces.id` |
| `municipality_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → municipalities.id` |
| `position` | `ENUM('goalkeeper','defender','midfielder','forward')` | `NOT NULL` |
| `bio` | `VARCHAR(300)` | `NULL` (biografia curta) |
| `matches_count` | `INT UNSIGNED` | `NOT NULL DEFAULT 0` (cache desnormalizado atualizado apenas por jogos concluídos e confirmados) |
| `goals_count` | `INT UNSIGNED` | `NOT NULL DEFAULT 0` (cache desnormalizado) |
| `active_teams_count` | `INT UNSIGNED` | `NOT NULL DEFAULT 0` (cache desnormalizado) |
| `created_at` / `updated_at` | `TIMESTAMP` | Padrão Laravel |
- **Índices:** `INDEX (province_id, municipality_id, position)`, `INDEX (position)`, `INDEX (full_name)`.
- **Conformidade:** não contém colunas de `is_verified`, `rating` nem `level` (proibidos pelas regras do produto).

---

## 4. Equipas e Adesões (Memberships & Requests)

### 4.1 `teams`
| Coluna | Tipo MySQL | Constraints / Notas |
| :--- | :--- | :--- |
| `id` | `BIGINT UNSIGNED` | `PK`, `AUTO_INCREMENT` |
| `created_by_user_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → users.id` |
| `name` | `VARCHAR(120)` | `NOT NULL` |
| `slug` | `VARCHAR(140)` | `NOT NULL`, `UNIQUE` |
| `emblem_path` | `VARCHAR(255)` | `NULL` |
| `cover_path` | `VARCHAR(255)` | `NULL` |
| `province_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → provinces.id` |
| `municipality_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → municipalities.id` |
| `description` | `VARCHAR(500)` | `NOT NULL` |
| `favorite_field_id` | `BIGINT UNSIGNED` | `NULL`, `FK → fields.id (ON DELETE SET NULL)` |
| `favorite_field_custom` | `VARCHAR(150)` | `NULL` (fallback caso o campo ainda não esteja no catálogo) |
| `available_days` | `JSON` | `NULL` (array validado de `["mon","tue","wed","thu","fri","sat","sun"]`) |
| `is_accepting_players` | `BOOLEAN` | `NOT NULL DEFAULT TRUE` (usado na Descoberta de oportunidades) |
| `matches_count` | `INT UNSIGNED` | `NOT NULL DEFAULT 0` (jogos concluídos e confirmados) |
| `active_players_count` | `INT UNSIGNED` | `NOT NULL DEFAULT 0` |
| `wins_count` | `INT UNSIGNED` | `NOT NULL DEFAULT 0` (exibido apenas na aba `Confrontos`, nunca no header principal) |
| `draws_count` | `INT UNSIGNED` | `NOT NULL DEFAULT 0` |
| `losses_count` | `INT UNSIGNED` | `NOT NULL DEFAULT 0` |
| `created_at` / `updated_at` / `deleted_at` | `TIMESTAMP` | `SoftDeletes` |
- **Índices:** `INDEX (province_id, municipality_id)`, `INDEX (name)`, `INDEX (is_accepting_players, province_id)`.

### 4.2 `team_memberships` (Plantel e Histórico de Vínculos)
| Coluna | Tipo MySQL | Constraints / Notas |
| :--- | :--- | :--- |
| `id` | `BIGINT UNSIGNED` | `PK`, `AUTO_INCREMENT` |
| `team_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → teams.id (ON DELETE CASCADE)` |
| `user_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → users.id (ON DELETE CASCADE)` |
| `role` | `ENUM('manager','member')` | `NOT NULL DEFAULT 'member'` |
| `status` | `ENUM('active','left','removed')` | `NOT NULL DEFAULT 'active'` |
| `active_flag` | `TINYINT` *(GENERATED STORED: `IF(status = 'active', 1, NULL)`)* | Permite `UNIQUE (team_id, user_id, active_flag)` — **impede vínculos ativos duplicados no nível do MySQL**, preservando histórico de entradas/saídas! |
| `jersey_number` | `TINYINT UNSIGNED` | `NULL` (`1..99`) |
| `joined_at` | `TIMESTAMP` | `NOT NULL` |
| `ended_at` | `TIMESTAMP` | `NULL` |
| `created_at` / `updated_at` | `TIMESTAMP` | Padrão Laravel |
- **Índices:** `UNIQUE (team_id, user_id, active_flag)`, `INDEX (user_id, status)`, `INDEX (team_id, role, status)`.

### 4.3 `team_membership_requests` (Convites e Solicitações)
Unifica os dois fluxos (solicitação do jogador e convite da equipa) com estado e rastreabilidade completos.

| Coluna | Tipo MySQL | Constraints / Notas |
| :--- | :--- | :--- |
| `id` | `BIGINT UNSIGNED` | `PK`, `AUTO_INCREMENT` |
| `team_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → teams.id (ON DELETE CASCADE)` |
| `player_user_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → users.id (ON DELETE CASCADE)` |
| `initiated_by_user_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → users.id` (o jogador ou o gestor que enviou) |
| `direction` | `ENUM('player_to_team','team_to_player')` | `NOT NULL` |
| `status` | `ENUM('pending','accepted','rejected','cancelled')` | `NOT NULL DEFAULT 'pending'` |
| `pending_flag` | `TINYINT` *(GENERATED STORED: `IF(status = 'pending', 1, NULL)`)* | `UNIQUE (team_id, player_user_id, pending_flag)` — impede múltiplos pedidos/convites pendentes simultâneos entre o mesmo jogador e a mesma equipa |
| `message` | `VARCHAR(300)` | `NULL` |
| `responded_by_user_id` | `BIGINT UNSIGNED` | `NULL`, `FK → users.id` |
| `responded_at` | `TIMESTAMP` | `NULL` |
| `created_at` / `updated_at` | `TIMESTAMP` | Padrão Laravel |
- **Índices:** `UNIQUE (team_id, player_user_id, pending_flag)`, `INDEX (player_user_id, direction, status)`, `INDEX (team_id, direction, status)`.

---

## 5. Partidas, Histórico de Estados e Resultados

### 5.1 `matches`
| Coluna | Tipo MySQL | Constraints / Notas |
| :--- | :--- | :--- |
| `id` | `BIGINT UNSIGNED` | `PK`, `AUTO_INCREMENT` |
| `inviting_team_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → teams.id` (equipa anfitriã/proponente) |
| `invited_team_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → teams.id` (equipa convidada) |
| `created_by_user_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → users.id` |
| `field_id` | `BIGINT UNSIGNED` | `NULL`, `FK → fields.id (ON DELETE SET NULL)` |
| `field_name` | `VARCHAR(150)` | `NOT NULL` (snapshot do nome do campo na data da partida) |
| `match_date` | `DATE` | `NOT NULL` |
| `match_time` | `TIME` | `NOT NULL` |
| `scheduled_at` | `DATETIME` | `NOT NULL` (combinado para ordenação e lembretes) |
| `alternative_days` | `JSON` | `NULL` (ex.: `["wed","fri","sat"]`) |
| `observations` | `TEXT` | `NULL` |
| `status` | `ENUM('proposed','confirmed','realized','cancelled')` | `NOT NULL DEFAULT 'proposed'` |
| `cancellation_reason` | `VARCHAR(300)` | `NULL` |
| `cancelled_by_user_id` | `BIGINT UNSIGNED` | `NULL`, `FK → users.id` |
| `confirmed_at` | `TIMESTAMP` | `NULL` |
| `realized_at` | `TIMESTAMP` | `NULL` (preenchido apenas quando o resultado é confirmado por ambas as equipas) |
| `cancelled_at` | `TIMESTAMP` | `NULL` |
| `reminder_sent_at` | `TIMESTAMP` | `NULL` (evita duplicar notificações `match_reminder`) |
| `created_at` / `updated_at` | `TIMESTAMP` | Padrão Laravel |
- **Constraint:** `CHECK (inviting_team_id <> invited_team_id)`.
- **Índices:** `INDEX (inviting_team_id, status, scheduled_at)`, `INDEX (invited_team_id, status, scheduled_at)`, `INDEX (status, scheduled_at)`.

### 5.2 `match_results` (Validação Bilateral de Resultado)
| Coluna | Tipo MySQL | Constraints / Notas |
| :--- | :--- | :--- |
| `id` | `BIGINT UNSIGNED` | `PK`, `AUTO_INCREMENT` |
| `match_id` | `BIGINT UNSIGNED` | `NOT NULL`, `UNIQUE`, `FK → matches.id (ON DELETE CASCADE)` |
| `inviting_team_score` | `TINYINT UNSIGNED` | `NOT NULL` |
| `invited_team_score` | `TINYINT UNSIGNED` | `NOT NULL` |
| `submitted_by_team_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → teams.id` |
| `submitted_by_user_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → users.id` |
| `status` | `ENUM('submitted','confirmed','contested')` | `NOT NULL DEFAULT 'submitted'` |
| `confirmed_by_user_id` | `BIGINT UNSIGNED` | `NULL`, `FK → users.id` |
| `confirmed_at` | `TIMESTAMP` | `NULL` |
| `contested_by_user_id` | `BIGINT UNSIGNED` | `NULL`, `FK → users.id` |
| `contested_reason` | `VARCHAR(400)` | `NULL` |
| `contested_at` | `TIMESTAMP` | `NULL` |
| `stats_applied_at` | `TIMESTAMP` | `NULL` (garante idempotência no recálculo de estatísticas) |
| `created_at` / `updated_at` | `TIMESTAMP` | Padrão Laravel |

> **Alinhamento Stitch ↔ Regras Oficiais:**
> - Stepper fase 1 (`Proposto`): `matches.status = 'proposed'`
> - Stepper fase 2 (`Confirmado`): `matches.status = 'confirmed'` e sem `match_results`
> - Stepper fase 3 (`Realizado` / aguardando confirmação): `matches.status = 'confirmed'` e `match_results.status IN ('submitted','contested')`
> - Stepper fase 4 (`Concluído` / estatísticas aplicadas): `matches.status = 'realized'` e `match_results.status = 'confirmed'`

### 5.3 `match_goals` (Opcional / Recomendado para Estatística `Golos` do Jogador)
| Coluna | Tipo MySQL | Constraints / Notas |
| :--- | :--- | :--- |
| `id` | `BIGINT UNSIGNED` | `PK`, `AUTO_INCREMENT` |
| `match_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → matches.id (ON DELETE CASCADE)` |
| `team_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → teams.id` |
| `player_user_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → users.id` |
| `goals_count` | `TINYINT UNSIGNED` | `NOT NULL DEFAULT 1` (`CHECK goals_count > 0`) |
| `created_at` / `updated_at` | `TIMESTAMP` | Padrão Laravel |
- **Índices:** `UNIQUE (match_id, team_id, player_user_id)`, `INDEX (player_user_id)`.

### 5.4 `match_status_logs` (Histórico Auditável do Ciclo de Vida)
| Coluna | Tipo MySQL | Constraints / Notas |
| :--- | :--- | :--- |
| `id` | `BIGINT UNSIGNED` | `PK`, `AUTO_INCREMENT` |
| `match_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → matches.id (ON DELETE CASCADE)` |
| `from_status` | `VARCHAR(30)` | `NULL` |
| `to_status` | `VARCHAR(30)` | `NOT NULL` |
| `actor_user_id` | `BIGINT UNSIGNED` | `NULL`, `FK → users.id (ON DELETE SET NULL)` |
| `metadata` | `JSON` | `NULL` (ex.: placar submetido, motivo de cancelamento/contestação) |
| `created_at` | `TIMESTAMP` | `NOT NULL` |
- **Índices:** `INDEX (match_id, created_at)`.

---

## 6. Notificações e Dispositivos FCM

### 6.1 `device_tokens`
| Coluna | Tipo MySQL | Constraints / Notas |
| :--- | :--- | :--- |
| `id` | `BIGINT UNSIGNED` | `PK`, `AUTO_INCREMENT` |
| `user_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → users.id (ON DELETE CASCADE)` |
| `fcm_token` | `VARCHAR(512)` | `NOT NULL`, `UNIQUE` |
| `platform` | `ENUM('android','ios')` | `NOT NULL` |
| `device_name` | `VARCHAR(120)` | `NULL` |
| `last_seen_at` | `TIMESTAMP` | `NOT NULL` |
| `created_at` / `updated_at` | `TIMESTAMP` | Padrão Laravel |
- **Índices:** `INDEX (user_id, platform)`.

### 6.2 `notifications`
| Coluna | Tipo MySQL | Constraints / Notas |
| :--- | :--- | :--- |
| `id` | `CHAR(36)` | `PK` (UUID) |
| `user_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FK → users.id (ON DELETE CASCADE)` |
| `type` | `VARCHAR(64)` | `NOT NULL` (os 11 eventos oficiais) |
| `title` | `VARCHAR(160)` | `NOT NULL` |
| `body` | `VARCHAR(400)` | `NOT NULL` |
| `data` | `JSON` | `NOT NULL` (`entity_type`, `entity_id`, `route`) |
| `read_at` | `TIMESTAMP` | `NULL` |
| `sent_via_fcm_at` | `TIMESTAMP` | `NULL` |
| `created_at` / `updated_at` | `TIMESTAMP` | Padrão Laravel |
- **Índices:** `INDEX (user_id, read_at, created_at)`.

---

## 7. Estratégia de Seeders e Factories

1. **`AngolaLocationsSeeder` (Obrigatório em produção e desenvolvimento):** semeia todas as províncias e municípios oficiais de Angola, permitindo dropdowns completos nos formulários e filtros de descoberta.
2. **`FieldsSeeder`:** campos populares iniciais em Luanda (`Campo do Kilamba`, `Campo da Cidadela`, `Campo do Prenda`, `Campo de Talatona`) e principais províncias.
3. **`DevelopmentDemoSeeder` (Apenas `local`/`staging`):** cria jogadores, equipas (`Peladeiros FC`, `Kilamba FC`, `Bairro FC`, `Estrela FC`, `Sonair FC`), vínculos, convites/solicitações e confrontos em todos os estados para validação visual fiel ao Stitch.
