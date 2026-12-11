# PELADEIROS — Especificação da API REST (`API_SPECIFICATION.md`)

> **Base URL:** `https://api.peladeiros.ao/api/v1` *(local: `http://127.0.0.1:8000/api/v1`)*  
> **Formato:** `application/json` (e `multipart/form-data` para uploads de imagem)  
> **Autenticação:** `Authorization: Bearer <sanctum_token>` (exceto endpoints públicos de auth/health/localizações)  
> **Idioma das mensagens de erro/validação:** Português (`pt-AO`)

---

## 1. Convenções Gerais de Contrato

### 1.1 Envelope de Sucesso (Recurso Único)
```json
{
  "data": { ... },
  "message": "Operação concluída com sucesso."
}
```

### 1.2 Envelope de Lista Paginada (Cursor / Page Pagination)
```json
{
  "data": [ ... ],
  "meta": {
    "current_page": 1,
    "per_page": 20,
    "total": 42,
    "last_page": 3
  }
}
```

### 1.3 Envelope de Erro Padronizado
```json
{
  "message": "Os dados fornecidos são inválidos.",
  "error_code": "VALIDATION_ERROR",
  "errors": {
    "match_date": ["A data do jogo deve ser igual ou posterior a hoje."]
  }
}
```

| Código HTTP | Uso Padrão |
| :---: | :--- |
| `200 OK` | Leitura ou ação concluída |
| `201 Created` | Criação de recurso (perfil, equipa, pedido, partida) |
| `204 No Content` | Eliminação ou logout sem corpo |
| `401 Unauthorized` | Token Sanctum ausente, inválido ou revogado; Firebase ID Token inválido |
| `403 Forbidden` | Utilizador autenticado mas sem permissão (Policy) |
| `404 Not Found` | Recurso inexistente |
| `409 Conflict` | Conflito de domínio (ex.: já existe vínculo ativo ou pedido pendente) |
| `422 Unprocessable Entity` | Erro de validação (`FormRequest`) ou transição de estado inválida |
| `429 Too Many Requests` | Rate limit excedido |

---

## 2. Endpoints de Sistema e Localizações (Angola)

| Método | Endpoint | Auth | Descrição |
| :---: | :--- | :---: | :--- |
| `GET` | `/health` | Pública | Verificação de saúde da API e ligação MySQL |
| `GET` | `/locations/provinces` | Pública | Lista todas as províncias ativas de Angola |
| `GET` | `/locations/provinces/{provinceId}/municipalities` | Pública | Lista municípios pertencentes à província |
| `GET` | `/fields?province_id=&municipality_id=&q=` | Sanctum | Pesquisa campos de futebol verificados e comunitários |
| `POST` | `/fields` | Sanctum | Sugere/cria um novo campo (associado a província e município) |

---

## 3. Autenticação e Conta (`Authentication`)

| Método | Endpoint | Auth | Rate Limit | Descrição |
| :---: | :--- | :---: | :---: | :--- |
| `POST` | `/auth/firebase` | Pública | `10/min por IP` | Valida `firebase_id_token` via Firebase Admin SDK, cria ou encontra `User`, normaliza telefone E.164 e emite token **Sanctum** |
| `GET` | `/auth/me` | Sanctum | Padrão | Devolve estado da conta unificada, perfil do jogador, equipas geridas/membro e contadores de notificações/convites pendentes |
| `POST` | `/auth/logout` | Sanctum | Padrão | Revoga o token Sanctum atual e desvincula opcionalmente o `fcm_token` enviado |
| `DELETE` | `/auth/account` | Sanctum | `3/hora` | Desativa/soft-delete da conta e revoga todos os tokens ativos |

### Exemplo — `POST /auth/firebase`
**Request:**
```json
{
  "firebase_id_token": "<jwt_from_firebase_sdk>",
  "device_name": "iPhone 15 Pro",
  "platform": "ios",
  "fcm_token": "<optional_fcm_token>"
}
```
**Response (`200 OK`):**
```json
{
  "data": {
    "token": "1|SanctumPlainTextToken...",
    "token_type": "Bearer",
    "is_new_user": false,
    "onboarding_completed": true,
    "user": {
      "id": 12,
      "phone_e164": "+244923456789",
      "has_player_profile": true,
      "managed_teams_count": 1,
      "player_profile": {
        "full_name": "Júnior Fernandes",
        "photo_url": "https://.../avatar.webp",
        "province": { "id": 11, "name": "Luanda" },
        "municipality": { "id": 45, "name": "Talatona" },
        "position": "midfielder"
      }
    }
  }
}
```

---

## 4. Home e Descoberta (`Home` & `Discovery`)

| Método | Endpoint | Auth | Descrição |
| :---: | :--- | :---: | :--- |
| `GET` | `/home` | Sanctum | Agregador da aba **Início**: próximo confronto confirmado/proposto, resumo de convites/solicitações pendentes (como jogador e como gestor), equipas locais recomendadas |
| `GET` | `/discovery/teams` | Sanctum | Pesquisa equipas (`?q=&province_id=&municipality_id=&day=&accepting_players=&page=`). Prioriza província/município do utilizador |
| `GET` | `/discovery/players` | Sanctum | Pesquisa jogadores (`?q=&province_id=&municipality_id=&position=&page=`). Prioriza província/município do utilizador |
| `GET` | `/discovery/opportunities` | Sanctum | Lista oportunidades (equipas que aceitam jogadores ou disponíveis para marcar partida na região do utilizador) |

---

## 5. Perfis de Jogador (`Players`)

| Método | Endpoint | Auth | Autorização | Descrição |
| :---: | :--- | :---: | :--- | :--- |
| `POST` | `/profile/player` | Sanctum | Próprio | Cria perfil de jogador no onboarding (conclui onboarding) |
| `GET` | `/profile/player` | Sanctum | Próprio | Obtém perfil completo do utilizador autenticado |
| `PATCH` | `/profile/player` | Sanctum | Próprio | Atualiza nome, província, município, posição e bio curta |
| `POST` | `/profile/player/photo` | Sanctum | Próprio | Upload de foto de perfil (`multipart/form-data`, máx. 5 MB) |
| `GET` | `/players/{userId}` | Sanctum | Qualquer autenticado | Perfil público do jogador (respeitando proibições: apenas dados informativos, `matches_count`, `goals_count`, `active_teams_count`, equipas e histórico recente) |
| `GET` | `/players/{userId}/teams` | Sanctum | Qualquer autenticado | Lista equipas ativas às quais o jogador pertence |
| `GET` | `/players/{userId}/matches` | Sanctum | Qualquer autenticado | Histórico paginado de confrontos realizados do jogador |

---

## 6. Equipas e Plantel (`Teams` & `Memberships`)

| Método | Endpoint | Auth | Autorização (Policy) | Descrição |
| :---: | :--- | :---: | :--- | :--- |
| `GET` | `/my-teams` | Sanctum | Próprio | Hub **Minhas Equipas**: separa equipas em que o utilizador é `manager` e equipas em que é `member` |
| `POST` | `/teams` | Sanctum | Qualquer autenticado | Cria equipa e associa automaticamente o criador em `team_memberships` com `role = 'manager'` |
| `GET` | `/teams/{teamId}` | Sanctum | Qualquer autenticado | Perfil público da equipa + contexto do visualizador (`viewer_role`: `manager` / `member` / `none`, `pending_request_status`, `upcoming_match`) |
| `PATCH` | `/teams/{teamId}` | Sanctum | `TeamPolicy@update` (manager) | Atualiza nome, província, município, descrição, campo favorito, dias disponíveis e `is_accepting_players` |
| `POST` | `/teams/{teamId}/emblem` | Sanctum | `TeamPolicy@update` | Upload do emblema da equipa |
| `POST` | `/teams/{teamId}/cover` | Sanctum | `TeamPolicy@update` | Upload da foto de capa da equipa |
| `GET` | `/teams/{teamId}/players?q=` | Sanctum | Qualquer autenticado | Lista jogadores ativos da equipa com filtro por nome/posição e número de camisola |
| `PATCH` | `/teams/{teamId}/players/{userId}` | Sanctum | `TeamPolicy@manageRoster` | Atualiza `jersey_number` ou promove/altera `role` |
| `DELETE` | `/teams/{teamId}/players/{userId}` | Sanctum | `TeamPolicy@manageRoster` | Remove jogador da equipa (`status = 'removed'`, preserva histórico) |
| `POST` | `/teams/{teamId}/leave` | Sanctum | Membro ativo | Jogador sai voluntariamente da equipa (`status = 'left'`; impede saída se for o único gestor) |
| `GET` | `/teams/{teamId}/matches` | Sanctum | Qualquer autenticado | Estatísticas agregadas (`wins`, `draws`, `losses`) + histórico paginado de confrontos da equipa |

---

## 7. Convites e Solicitações de Adesão (`Membership Requests & Invitations`)

| Método | Endpoint | Auth | Autorização | Descrição |
| :---: | :--- | :---: | :--- | :--- |
| `POST` | `/teams/{teamId}/join-requests` | Sanctum | Jogador não-membro | Jogador solicita entrada na equipa (`direction = 'player_to_team'`, `status = 'pending'`) → notifica gestores |
| `POST` | `/teams/{teamId}/invitations` | Sanctum | `TeamPolicy@invitePlayer` (manager) | Gestor convida jogador (`player_user_id`, `direction = 'team_to_player'`) → notifica jogador |
| `GET` | `/me/membership-requests?direction=&status=` | Sanctum | Próprio | Alimenta `Convites e Solicitações` do jogador (`Convites` recebidos + `Minhas Solicitações` enviadas) |
| `GET` | `/teams/{teamId}/membership-requests?direction=&status=` | Sanctum | `TeamPolicy@manageRoster` (manager) | Alimenta gestão de adesões do gestor (solicitações recebidas de jogadores + convites enviados pela equipa) |
| `POST` | `/membership-requests/{requestId}/accept` | Sanctum | Recetor autorizado | Aceita pedido/convite em transação: atualiza `status = 'accepted'`, cria `team_memberships` (`active`), recalcula contadores e envia FCM |
| `POST` | `/membership-requests/{requestId}/reject` | Sanctum | Recetor autorizado | Recusa pedido/convite (`status = 'rejected'`) e envia FCM |
| `POST` | `/membership-requests/{requestId}/cancel` | Sanctum | Remetente | Cancela pedido/convite ainda `pending` (`status = 'cancelled'`) |

---

## 8. Partidas e Resultados (`Matches` & `Results`)

| Método | Endpoint | Auth | Autorização | Descrição |
| :---: | :--- | :---: | :--- | :--- |
| `GET` | `/matches?filter=all\|received\|sent&status=&team_id=&page=` | Sanctum | Utilizador autenticado | Lista confrontos das equipas do utilizador (filtros oficiais `all`, `received`, `sent` + filtro opcional por estado) |
| `POST` | `/matches` | Sanctum | Gestor da `inviting_team_id` | Cria confronto com estado `proposed`, grava `match_status_logs` e dispara FCM `match_invitation_received` |
| `GET` | `/matches/{matchId}` | Sanctum | Qualquer autenticado | Detalhes completos: equipas, campo, data/hora, dias alternativos, observações, resultado (se houver), `status_logs` e `allowed_actions` calculadas pelo servidor |
| `POST` | `/matches/{matchId}/accept` | Sanctum | Gestor da `invited_team_id` | Transita `proposed → confirmed` e envia FCM `match_invitation_accepted` |
| `POST` | `/matches/{matchId}/reject` | Sanctum | Gestor da `invited_team_id` | Transita `proposed → cancelled` (com motivo opcional) e envia FCM `match_invitation_rejected` |
| `POST` | `/matches/{matchId}/cancel` | Sanctum | Gestor de qualquer equipa participante | Transita `proposed\|confirmed → cancelled` (com motivo obrigatório se já `confirmed`) e notifica adversário |
| `POST` | `/matches/{matchId}/result` | Sanctum | Gestor de qualquer equipa em partida `confirmed` | Submete placar (`inviting_team_score`, `invited_team_score`, `goals[]` opcional) → `match_results.status = 'submitted'` e envia FCM `match_result_submitted` |
| `POST` | `/matches/{matchId}/result/confirm` | Sanctum | Gestor da equipa **oposta** à que submeteu | Confirma resultado em transação: `match_results.status = 'confirmed'`, `matches.status = 'realized'`, dispara `RecalculateStatisticsJob` e FCM `match_result_confirmed` |
| `POST` | `/matches/{matchId}/result/contest` | Sanctum | Gestor da equipa **oposta** à que submeteu | Contesta resultado (`contested_reason` obrigatório): `match_results.status = 'contested'`, **não atualiza estatísticas** e envia FCM `match_result_contested` |

### Campo `allowed_actions` em `GET /matches/{matchId}`
Para evitar duplicação de regras de negócio no Flutter, a API devolve explicitamente quais ações o utilizador autenticado pode executar:
```json
"allowed_actions": {
  "can_accept": false,
  "can_reject": false,
  "can_cancel": true,
  "can_submit_result": true,
  "can_confirm_result": false,
  "can_contest_result": false
}
```

---

## 9. Dispositivos FCM e Notificações (`Notifications`)

| Método | Endpoint | Auth | Descrição |
| :---: | :--- | :---: | :--- |
| `POST` | `/devices/fcm-token` | Sanctum | Regista ou atualiza `fcm_token` + `platform` (`android`/`ios`) + `device_name` do utilizador autenticado |
| `DELETE` | `/devices/fcm-token` | Sanctum | Remove o token do dispositivo (ex.: no logout) |
| `GET` | `/notifications?unread_only=&page=` | Sanctum | Lista histórico de notificações do utilizador + `unread_count` |
| `PATCH` | `/notifications/{notificationId}/read` | Sanctum | Marca uma notificação como lida |
| `POST` | `/notifications/read-all` | Sanctum | Marca todas as notificações do utilizador como lidas |

---

## 10. Regras de Validação e Segurança da API

- Todas as entradas passam por **Laravel Form Requests** dedicados (`StoreMatchRequest`, `SubmitMatchResultRequest`, etc.).
- Autorização aplicada em todas as rotas de mutação via **Laravel Policies** (`TeamPolicy`, `MatchPolicy`, `MembershipRequestPolicy`).
- Uploads de imagem validados por MIME real (`jpeg`, `png`, `webp`), dimensão máxima e tamanho máximo (`5120 KB`), com nomes gerados por UUID (nunca usar o nome original do ficheiro).
- Documentação viva da API (OpenAPI / Scramble ou Scribe) gerada automaticamente no repositório `peladeiros-api` a partir dos Form Requests e Resources.
