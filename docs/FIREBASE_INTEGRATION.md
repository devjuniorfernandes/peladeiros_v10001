# PELADEIROS — Integração Firebase (`FIREBASE_INTEGRATION.md`)

> **Âmbito Estrito do Firebase:**  
> 1. **Firebase Authentication (Phone Auth / SMS OTP)** — verificação de identidade do utilizador.  
> 2. **Firebase Cloud Messaging (FCM)** — entrega de notificações push Android e iOS.  
> 3. **Firebase Admin SDK (exclusivo no Laravel)** — verificação de Firebase ID Tokens e envio de mensagens FCM.  
> **Restrição absoluta:** Nunca usar Firestore/Realtime Database como base de dados primária da aplicação (a fonte de verdade é o **MySQL**) e **nunca** expor credenciais de Service Account no `peladeiros-mobile`.

---

## 1. Fluxo Ponta a Ponta de Autenticação (Phone Auth → Laravel Sanctum)

```mermaid
sequenceDiagram
    actor U as Utilizador (Angola +244)
    participant F as peladeiros-mobile (Flutter)
    participant FA as Firebase Authentication
    participant L as peladeiros-api (Laravel + Firebase Admin SDK)
    participant DB as MySQL

    U->>F: Introduz número (+244 9XX XXX XXX)
    F->>FA: verifyPhoneNumber(phoneNumber)
    FA-->>U: Envia SMS com código OTP de 6 dígitos
    U->>F: Introduz código OTP
    F->>FA: signInWithCredential(PhoneAuthCredential)
    FA-->>F: Sucesso (UserCredential)
    F->>FA: currentUser.getIdToken(forceRefresh: true)
    FA-->>F: Firebase ID Token (JWT assinado)
    F->>L: POST /api/v1/auth/firebase { firebase_id_token, platform, fcm_token }
    L->>FA: Admin SDK verifyIdToken(token, checkRevoked: true)
    FA-->>L: Claims válidas (uid, phone_number)
    L->>DB: Normaliza phone_e164 + encontra ou cria User (sem duplicar conta)
    L->>DB: Cria token Laravel Sanctum + guarda/atualiza device_tokens (se enviado)
    L-->>F: 200 OK { token, is_new_user, onboarding_completed, user }
    F->>F: Guarda Sanctum token em flutter_secure_storage
    Note over F,L: Todas as chamadas seguintes usam Authorization: Bearer <sanctum_token>
```

### Regras de Segurança e Resiliência na Autenticação
- **Normalização E.164:** o backend extrai `phone_number` exclusivamente das claims verificadas do Firebase ID Token (nunca confia num telefone ou `user_id` enviado em texto pelo cliente), normaliza para E.164 (`+244...`) e garante unicidade no MySQL (`UNIQUE phone_e164`, `UNIQUE firebase_uid`).
- **Utilizadores recorrentes:** se `firebase_uid` ou `phone_e164` já existir em `users`, o Laravel reutiliza a conta existente e devolve `onboarding_completed: true` — o utilizador entra diretamente na aba `Início`, sem nunca recriar conta.
- **Reenvio e expiração OTP:** o Flutter usa `forceResendingToken` do Firebase após o cooldown de 45s (`00:45`, fiel à tela `Verificação SMS`).
- **Revogação e Logout:** no `POST /api/v1/auth/logout`, o Laravel revoga o token Sanctum atual e remove o `fcm_token` do dispositivo; no Flutter, chama `FirebaseAuth.instance.signOut()` e limpa `flutter_secure_storage`.
- **Proteção contra abuso:**
  - Ativar **Firebase App Check** (Play Integrity no Android; App Attest / DeviceCheck no iOS) para proteger quotas de SMS em Angola contra ataques de *SMS pumping*.
  - Rate limit no Laravel (`10 req/min/IP`) em `POST /api/v1/auth/firebase`.
  - Configurar **Números de Teste Firebase** (ex.: `+244900000001` → OTP `123456`) nos ambientes `local` e `staging` para evitar custos de SMS durante desenvolvimento e testes.

---

## 2. Arquitetura de Notificações Push (FCM Controlado pelo Laravel)

### 2.1 Ciclo de Vida do Token FCM
1. **Registo inicial:** após login bem-sucedido (e pedido explícito de permissão no Android 13+ e iOS), o Flutter obtém `FirebaseMessaging.instance.getToken()` e envia para `POST /api/v1/devices/fcm-token` com `platform` (`android`/`ios`) e `device_name`.
2. **Refresh automático:** o Flutter escuta `FirebaseMessaging.instance.onTokenRefresh` e sincroniza o novo token com o Laravel sempre que houver sessão ativa.
3. **Múltiplos dispositivos:** um utilizador pode ter vários registos em `device_tokens` (ex.: telemóvel pessoal + segundo dispositivo).
4. **Limpeza automática:** quando o `SendFcmNotificationJob` recebe erros `UNREGISTERED` ou `INVALID_ARGUMENT` do FCM, o Laravel elimina automaticamente o registo inválido da tabela `device_tokens`.
5. **Logout:** o Flutter envia o `fcm_token` atual no logout para que o dispositivo pare imediatamente de receber notificações daquela conta.

### 2.2 Os 11 Eventos Oficiais e Payloads de Deep-Link

Todas as mensagens FCM devem incluir um objeto `data` padronizado para navegação direta no `GoRouter` do Flutter:

| # | `type` (Evento) | Destinatário(s) | `route` (Deep-Link Flutter) | Título Exemplo (`pt-AO`) |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `team_invitation_received` | Jogador convidado | `/invitations?tab=convites` | Novo convite de equipa |
| 2 | `membership_request_received` | Gestores da equipa | `/teams/{teamId}/roster?tab=pedidos` | Novo pedido de adesão |
| 3 | `membership_accepted` | Jogador / Gestor | `/teams/{teamId}` | Adesão aceite! |
| 4 | `membership_rejected` | Jogador / Gestor | `/invitations?tab=solicitacoes` | Atualização do pedido |
| 5 | `match_invitation_received` | Gestores da equipa convidada | `/matches/{matchId}` | Novo convite de partida |
| 6 | `match_invitation_accepted` | Gestores da equipa anfitriã | `/matches/{matchId}` | Partida confirmada! |
| 7 | `match_invitation_rejected` | Gestores da equipa anfitriã | `/matches/{matchId}` | Convite de partida recusado |
| 8 | `match_reminder` | Membros de ambas as equipas | `/matches/{matchId}` | Lembrete: partida hoje! |
| 9 | `match_result_submitted` | Gestores da equipa adversária | `/matches/{matchId}` | Resultado submetido — confirma o placar |
| 10 | `match_result_confirmed` | Membros de ambas as equipas | `/matches/{matchId}` | Resultado oficial confirmado |
| 11 | `match_result_contested` | Gestores da equipa que submeteu | `/matches/{matchId}` | Resultado contestado |

#### Estrutura Padrão do Payload FCM
```json
{
  "notification": {
    "title": "Novo convite de partida",
    "body": "Peladeiros FC convidou a tua equipa para 10 Dez 2026 • 20h00."
  },
  "data": {
    "notification_id": "uuid-v4",
    "type": "match_invitation_received",
    "entity_type": "match",
    "entity_id": "42",
    "route": "/matches/42"
  }
}
```

### 2.3 Tratamento dos 3 Estados no Flutter
- **Foreground (`FirebaseMessaging.onMessage`):** exibe notificação local via `flutter_local_notifications` (canal Android de alta importância `peladeiros_alerts`) e atualiza o badge de notificações não lidas.
- **Background (`FirebaseMessaging.onMessageOpenedApp`):** lê `message.data['route']` e navega via `GoRouter.push(route)` após validar que o utilizador está autenticado.
- **Terminated (`FirebaseMessaging.instance.getInitialMessage()`):** processa o `route` pendente logo após o bootstrap de autenticação concluir.

---

## 3. Configuração por Plataforma e Segurança de Credenciais

### 3.1 Ambientes Firebase Separados
Recomenda-se criar **dois projetos Firebase** distintos:
- `peladeiros-dev` (desenvolvimento e staging)
- `peladeiros-prod` (produção)

### 3.2 Configuração no `peladeiros-api` (Laravel)
- Pacote recomendado: `kreait/laravel-firebase`.
- Variável de ambiente em `.env` (nunca commitada):
  - `FIREBASE_CREDENTIALS=/caminho/seguro/firebase-service-account.json` (ou JSON em secret manager no deploy).
  - `FIREBASE_PROJECT_ID=peladeiros-dev`
- Ficheiro `.env.example` documenta as chaves sem valores reais; `.gitignore` bloqueia `storage/app/firebase*.json` e `*firebase-adminsdk*.json`.

### 3.3 Configuração no `peladeiros-mobile` (Flutter)
- Gerar `lib/firebase_options.dart` via `flutterfire configure` (por ambiente/flavor).
- **Android:**
  - `android/app/google-services.json` (por flavor `dev`/`prod`).
  - Registar SHA-1 e SHA-256 (debug e release) no Firebase Console (obrigatório para Phone Auth + Play Integrity).
  - Permissão `POST_NOTIFICATIONS` no `AndroidManifest.xml` (Android 13+).
- **iOS:**
  - `ios/Runner/GoogleService-Info.plist`.
  - Ativar capabilities **Push Notifications** e **Background Modes → Remote notifications** no Xcode.
  - Configurar chave **APNs (.p8)** no Firebase Console (obrigatório tanto para FCM quanto para verificação silenciosa do Phone Auth no iOS).
  - Adicionar `REVERSED_CLIENT_ID` em `CFBundleURLTypes` no `Info.plist` (fallback reCAPTCHA do Phone Auth).

---

## 4. Estratégia de Testes da Integração Firebase

1. **Testes Unitários/Feature no Laravel:** injetar uma interface `FirebaseTokenVerifierInterface` e `PushNotificationDispatcherInterface` para usar fakes em PHPUnit/Pest, validando tokens expirados, revogados, criação idempotente de utilizador, limpeza de tokens inválidos e disparo dos 11 eventos.
2. **Testes em Dispositivo Real (Android + iOS):** obrigatórios na Fase 3 (Phone Auth SMS real/teste) e na Fase 9 (FCM push real, especialmente no iOS onde o simulador tem limitações de APNs/Phone Auth).
