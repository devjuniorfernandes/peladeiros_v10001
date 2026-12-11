# PELADEIROS — Comunidade Digital de Futebol Amador em Angola

<p align="center">
  <img src="./icon_app.png" alt="Peladeiros" width="96" />
</p>

**Peladeiros** é uma plataforma digital completa para organizar o futebol amador em **Angola** (`pt-AO`), ligando jogadores, administradores de equipas, campos desportivos e comunidades locais através de uma **Aplicação Mobile (Android & iOS)**, uma **API REST escalável**, uma **Landing Page pública em tempo real** e um **Backoffice Web de Administração**.

---

## Índice

1. [Visão Geral do Produto](#1-visão-geral-do-produto)
2. [Arquitetura e Repositórios](#2-arquitetura-e-repositórios)
3. [Stack Tecnológica](#3-stack-tecnológica)
4. [Módulos e Regras de Negócio](#4-módulos-e-regras-de-negócio)
5. [Backoffice Web (`/admin`) e Landing Page (`/`)](#5-backoffice-web-admin-e-landing-page-)
6. [Principais Endpoints da API (`/api/v1`)](#6-principais-endpoints-da-api-apiv1)
7. [Como Rodar o Projeto Localmente](#7-como-rodar-o-projeto-localmente)
8. [Testes Automatizados](#8-testes-automatizados)
9. [Guia de Produção e Publicação nas Lojas](#9-guia-de-produção-e-publicação-nas-lojas)
10. [Documentação Técnica Complementar](#10-documentação-técnica-complementar)

---

## 1. Visão Geral do Produto

O **Peladeiros** resolve a desorganização das peladas e jogos amadores permitindo num único ecossistema:
- Criar um **perfil de jogador** com posição em campo, localização (Província e Localidade), fotografia recortada e estatísticas reais (partidas, golos e equipas);
- Criar e gerir **equipas amadoras** (distinguindo **Equipas Oficiais** com selo verificado de equipas criadas por jogadores);
- Registar e selecionar **campos de futebol** (oficiais ou próprios de cada equipa);
- **Descobrir** equipas, jogadores e **vagas abertas** filtradas pela zona do utilizador;
- **Marcar confrontos**, gerir convites recebidos/enviados e confirmar presenças (**"Vou jogar / Não posso"**);
- **Submeter, confirmar ou contestar resultados** com registo individual de marcadores de golos;
- **Avaliar o Fair-Play** da equipa adversária após cada partida concluída;
- Receber **notificações Push em tempo real** (Firebase Cloud Messaging).

---

## 2. Arquitetura e Repositórios

O projeto segue uma separação estrita em **dois repositórios independentes** dentro do workspace:

```text
peladeiro/
├── peladeiros-api/        # Backend Laravel 13 + MySQL + Backoffice Web (/admin) + Landing Page (/)
├── peladeiros-mobile/     # App Mobile Flutter (Android & iOS) baseada no Design System Google Stitch
├── docs/                  # Documentação técnica detalhada (Arquitetura, BD, API, Design System, Firebase)
├── icon_app.png           # Ícone oficial da aplicação
└── README.md              # Este documento geral do projeto
```

### Princípios Arquiteturais
- **MySQL** é a única fonte primária da verdade para todos os dados do negócio.
- **Laravel (`peladeiros-api`)** centraliza toda a lógica de negócio, validações (`FormRequest`), permissões (`Policies`), estatísticas, notificações, Backoffice e API REST JSON.
- **Flutter (`peladeiros-mobile`)** é exclusivamente responsável pela experiência mobile nativa (Android e iOS), navegação (`GoRouter`), gestão de estado (`Riverpod`), recorte de media e receção de notificações Push.
- **Firebase** é utilizado para **Cloud Messaging (FCM)** (entrega de notificações Push via Firebase Admin SDK no backend) e suporte preparado para **Phone Auth (SMS OTP)** controlado por flag (`AUTH_PHONE_ENABLED`).

---

## 3. Stack Tecnológica

### Mobile (`peladeiros-mobile`)
- **Flutter** & **Dart** (`>=3.4.0 <4.0.0`)
- **UI & Design System**: Fidelidade visual ao projeto **Google Stitch** (*Peladeiros Mobile App UI/UX*), suporte a **Modo Claro e Modo Escuro** persistido, cabeçalhos expansíveis `SliverAppBar` nos perfis
- **Gestão de Estado**: `flutter_riverpod`
- **Navegação**: `go_router` (com guardas de autenticação e permissões de administrador de equipa)
- **Rede & Segurança**: `dio` + `flutter_secure_storage` (tokens Bearer Sanctum)
- **Media**: `image_picker`, `image_cropper` (com suporte Android 15 edge-to-edge) e `cached_network_image`
- **Notificações**: `firebase_core`, `firebase_messaging`, `flutter_local_notifications`
- **Integração com Lojas**: `url_launcher`

### Backend & Web (`peladeiros-api`)
- **Laravel 13** / **PHP 8.3+**
- **Base de Dados**: **MySQL 8.0+** (migrations normalizadas, chaves estrangeiras, soft deletes e seeders das 18 províncias e municípios de Angola)
- **Autenticação API**: **Laravel Sanctum** (Email + Palavra-passe ativo; Firebase Phone Auth pronto para ativação futura)
- **Push Notifications**: **Firebase Admin SDK** (`kreait/firebase-php`)
- **Web Views**: Blade Templates (Landing Page pública responsiva + Painel Administrativo `/admin`)
- **Testes**: PHPUnit / Laravel Feature Tests

---

## 4. Módulos e Regras de Negócio

### 4.1 Conta Unificada e Perfis
- Uma única conta autenticada permite ao utilizador ter **Perfil de Jogador**, pertencer a várias equipas e ser **Administrador (`manager`)** de uma ou mais equipas.
- É obrigatório definir **Província e Localidade** no perfil do jogador, servindo como zona predefinida na **Home**, **Descobrir** e **Vagas**.
- Seletor rápido de localização no topo da **Home** sincroniza instantaneamente os dados regionais da aplicação.

### 4.2 Equipas, Selo Oficial e Administradores
- Qualquer utilizador pode criar uma equipa, tornando-se automaticamente seu **Administrador**.
- **Equipas Oficiais (`is_official = true`)** exibem o **selo verde verificado** nos cartões/tiles e diferenciam-se das equipas criadas por jogadores.
- **Avaliação sempre visível**: Todos os tiles de equipa (Home, Descobrir, Minhas Equipas e Perfil) mostram a média de estrelas e total de avaliações.
- **Regra de Equipa Ativa**: Equipas que fiquem **sem nenhum administrador ativo** ou que sejam **desativadas no Backoffice** deixam imediatamente de aparecer nas listagens públicas e desaparecem das listas e contadores de equipas dos jogadores. O Backoffice pode atribuir um novo administrador (reativando a equipa) ou eliminá-la definitivamente.

### 4.3 Adesão e Plantel (Memberships)
- **Fluxo 1 — Jogador solicita entrada**: Envia pedido no perfil público da equipa -> Administrador aprova ou recusa.
- **Fluxo 2 — Equipa convida jogador**: Administrador convida a partir do perfil do jogador -> Jogador aceita ou recusa.
- Prevenção automática de membros duplicados e histórico completo de estados (`pending`, `accepted`, `rejected`, `cancelled`, `removed`).

### 4.4 Campos de Futebol
- Suporte a **Campos Oficiais** (criados/verificados pelo Backoffice) e **Campos de Equipa** (criados pelos administradores de cada equipa).

### 4.5 Confrontos, Vagas Abertas e Presenças (RSVP)
- **Permissão de Marcação**: Apenas utilizadores que são **Administradores de pelo menos uma equipa** podem marcar partidas.
- **Ciclo de Vida Oficial**:
  1. `Proposed` (Proposto — Azul)
  2. `Confirmed` (Confirmado — Verde)
  3. `Realized` (Realizado — Cinzento)
  4. `Cancelled` (Cancelado — Vermelho)
- **Visibilidade em Confrontos**: Cada utilizador vê apenas os confrontos enviados ou recebidos pelas equipas às quais pertence.
- **Confirmação de Presença (RSVP)**: Em jogos confirmados, membros das equipas confirmam **"Vou jogar"** ou **"Não posso"**.
- **Vagas Abertas (`is_open_for_players`)**: Quem marca o jogo pode abrir vagas (com limite opcional) para que qualquer jogador da região se junte à partida na aba **Vagas**. As vagas fecham automaticamente assim que o jogo é concluído/resultado registado.

### 4.6 Resultados, Estatísticas e Avaliação Fair-Play
- Após a data/hora do jogo confirmado, a partida exibe alerta visual de **"Aguarda registo de resultado"** e sai da secção de *Próximos Confrontos*.
- Uma equipa submete o placar + marcadores de golos -> a equipa adversária recebe notificação para **Confirmar** ou **Contestar**.
- Resultados contestados nunca são finalizados automaticamente (podem ser mediados pelo Backoffice).
- Apenas jogos `realized` com resultado `confirmed` contam para as estatísticas de equipas e jogadores.
- Após o confronto, cada equipa pode **avaliar a equipa adversária (1 a 5 estrelas)** e enviar **denúncias** caso ocorra conduta antidesportiva.

### 4.7 Pedidos de Eliminação (Prazo de 48 Horas)
- Jogadores e administradores não apagam contas ou equipas de forma abrupta na App: submetem um **Pedido de Eliminação** (`deletion_requests`) que entra na fila do Backoffice com SLA de **48 horas**.
- Quando aprovado (ou quando uma conta é desativada), o sistema limpa em segurança todos os vínculos de plantel, presenças, contadores e desativa equipas órfãs, evitando qualquer referência nula.

### 4.8 Gestão de Lojas e Aviso Dinâmico de Nova Atualização
- A partir do Backoffice (`/admin/app-settings`), o administrador gere:
  - Os links oficiais da **Google Play Store** e **Apple App Store** (refletidos automaticamente na Landing Page e na App);
  - O **Aviso de Nova Atualização** dentro da App Mobile (ativar/desativar, atualização opcional ou obrigatória, número da versão, título e mensagem personalizada).

---

## 5. Backoffice Web (`/admin`) e Landing Page (`/`)

### Landing Page Pública (`GET /`)
- Hero visual, apresentação das funcionalidades (incluindo Fair-Play), guia rápido de utilização da App;
- **Estatísticas reais em tempo real** (total de equipas, jogadores e partidas registadas na base de dados);
- **Explorador interativo por Província e Localidade** para visitantes consultarem próximos jogos, resultados confirmados e vagas abertas em Angola;
- Botões de download dinâmicos ligados à Google Play e App Store.

### Painel de Administração (`GET /admin`)
Acesso restrito a utilizadores com `is_admin = true`:
- **Dashboard**: KPIs globais, alertas de resultados contestados, denúncias pendentes e pedidos de eliminação;
- **Equipas**: Criar, editar, atribuir/remover selo **Oficial**, ver detalhes completos, desativar/restaurar, **atribuir novo administrador** a equipas sem gestor ou eliminar definitivamente;
- **Campos**: Criar, editar, marcar como Campo Oficial e remover;
- **Confrontos & Resultados**: Inspecionar detalhes, resolver resultados contestados e cancelar jogos;
- **Denúncias**: Triagem e resolução de denúncias feitas a equipas;
- **Pedidos de Eliminação (48h)**: Aprovar (com limpeza automática de dados) ou recusar pedidos de contas e equipas;
- **Utilizadores & Jogadores**: Pesquisar, suspender/reativar contas e promover administradores gerais;
- **Províncias & Localidades**: Gestão das localidades ativas por província;
- **Comunicados Push**: Envio imediato de notificações Push (FCM + histórico in-app) para toda a plataforma ou filtrado por província;
- **App & Atualizações**: Gestão dos links da App Store / Google Play e ativação da mensagem de nova versão nos aplicativos.

---

## 6. Principais Endpoints da API (`/api/v1`)

| Grupo | Método & Rota | Descrição |
|---|---|---|
| **Público** | `GET /api/v1/health` | Estado de saúde da API e ligação à BD |
| **Público** | `GET /api/v1/public/stats` | Estatísticas reais da plataforma em tempo real |
| **Público** | `GET /api/v1/public/matches` | Próximos jogos e resultados por província/localidade |
| **Público** | `GET /api/v1/public/app-config` | Links das lojas e configuração do aviso de atualização |
| **Localizações** | `GET /api/v1/locations/provinces` | Lista de províncias e municípios ativos de Angola |
| **Autenticação** | `POST /api/v1/auth/register` / `login` | Registo e login com Email + Palavra-passe (Sanctum) |
| **Autenticação** | `GET /api/v1/auth/me` / `PATCH /api/v1/auth/password` | Sessão atual, contadores e alteração de palavra-passe |
| **Home & Descoberta** | `GET /api/v1/home` | Resumo regional, próximo jogo, alertas e equipas da zona |
| **Home & Descoberta** | `GET /api/v1/discovery/teams` / `players` / `open-matches` | Pesquisa paginada com filtros de zona, posição e tipo |
| **Jogadores** | `POST/PATCH /api/v1/player-profile` | Criação, edição e upload de foto do perfil de jogador |
| **Equipas** | `GET /api/v1/my-teams` / `POST /api/v1/teams` | Equipas geridas/participadas, criação, capa, emblema e denúncia |
| **Adesões** | `POST /api/v1/teams/{team}/join-requests` / `invitations` | Solicitações de entrada, convites, aceitação e recusa |
| **Confrontos** | `GET/POST /api/v1/matches` | Listagem (`all`/`received`/`sent`), criação, confirmação e cancelamento |
| **Vagas & RSVP** | `POST /api/v1/matches/{match}/join` / `attendance` | Entrar em vaga aberta e confirmar presença ("Vou / Não posso") |
| **Resultados** | `POST /api/v1/matches/{match}/result` / `confirm` / `contest` | Submeter resultado + golos, confirmar, contestar e avaliar equipa |
| **Notificações** | `GET /api/v1/notifications` / `POST /api/v1/devices/fcm-token` | Histórico de notificações, leitura e registo de token FCM |
| **Eliminação (48h)** | `GET /api/v1/deletion-requests/mine` / `POST /api/v1/deletion-requests` | Pedidos de eliminação de conta ou equipa para o Backoffice |

---

## 7. Como Rodar o Projeto Localmente

### Pré-requisitos
- **PHP 8.3+** e **Composer**
- **MySQL 8.0+** em execução na porta `3306`
- **Flutter SDK 3.24+** (Dart `3.4+`), Android Studio / Xcode

### Passo 1 — Configurar e Iniciar o Backend (`peladeiros-api`)

```bash
cd peladeiros-api

# 1. Instalar dependências PHP
composer install

# 2. Configurar variáveis de ambiente
cp .env.example .env
php artisan key:generate

# 3. Configurar no ficheiro .env:
#    DB_DATABASE=peladeiros_v1
#    DB_USERNAME=root
#    DB_PASSWORD=...
#    QUEUE_CONNECTION=sync
#    FIREBASE_CREDENTIALS=storage/app/firebase/service-account.json

# 4. Criar link público para uploads (fotos e emblemas)
php artisan storage:link

# 5. Executar migrations e popular as províncias/municípios de Angola
php artisan migrate --seed

# 6. Criar a tua conta de Administrador Geral do Backoffice
php artisan peladeiros:make-admin admin@peladeiros.ao --password="TuaPasswordSegura" --name="Administrador Peladeiros"

# 7. Iniciar o servidor acessível na tua rede Wi-Fi local
php artisan serve --host=0.0.0.0 --port=8000
```

Acessos Web locais (substitui `192.168.88.244` pelo IP da tua máquina na Wi-Fi):
- **Landing Page**: `http://192.168.88.244:8000/`
- **Backoffice Admin**: `http://192.168.88.244:8000/admin`

### Passo 2 — Configurar e Iniciar a App Mobile (`peladeiros-mobile`)

```bash
cd peladeiros-mobile

# 1. Instalar pacotes Flutter
flutter pub get

# 2. Executar num telemóvel físico ou emulador apontando para o IP da API
flutter run --dart-define=API_BASE_URL=http://192.168.88.244:8000/api/v1
```

> **Nota**: Podes também ajustar o `defaultValue` em `peladeiros-mobile/lib/core/config/app_config.dart` caso o IP da tua rede Wi-Fi mude. Os URLs das imagens (`/storage/...`) são gerados dinamicamente pela API com base no host do pedido.

---

## 8. Testes Automatizados

O backend conta com uma suíte completa de testes de integração (`Feature Tests`) cobrindo autenticação, equipas oficiais, equipas órfãs sem administrador, confrontos, vagas abertas, presenças RSVP, resultados, avaliações pós-jogo, pedidos de eliminação 48h, Backoffice e configurações das lojas:

```bash
cd peladeiros-api
php artisan test
```

Para validar análise estática e testes na aplicação Flutter:

```bash
cd peladeiros-mobile
flutter analyze
flutter test
```

---

## 9. Guia de Produção e Publicação nas Lojas

1. **Servidor & Domínio HTTPS (`peladeiros-api`)**:
   - Configurar `APP_ENV=production`, `APP_DEBUG=false` e `APP_URL=https://teudominio.ao` no `.env`.
   - Configurar servidor SMTP real para envio de emails transacionais (recuperação de palavra-passe).
   - Colocar o JSON da Service Account do Firebase fora da pasta `public/` e apontar `FIREBASE_CREDENTIALS`.
   - Executar `php artisan migrate --force`, `php artisan storage:link` e `php artisan config:cache`.
2. **Build Mobile de Produção (`peladeiros-mobile`)**:
   - Configurar assinatura de release Android (`key.properties` / `.jks`) e certificados Apple Developer + chave **APNs** no Firebase Console (iOS).
   - Gerar os pacotes apontando para o domínio HTTPS oficial:
     ```bash
     # Android (Google Play App Bundle)
     flutter build appbundle --release --dart-define=API_BASE_URL=https://teudominio.ao/api/v1 --dart-define=APP_ENV=prod

     # iOS (App Store IPA)
     flutter build ipa --release --dart-define=API_BASE_URL=https://teudominio.ao/api/v1 --dart-define=APP_ENV=prod
     ```
3. **Ativar Links das Lojas e Atualizações**:
   - Após publicação, aceder a `https://teudominio.ao/admin/app-settings` para inserir os links da **Google Play** e **App Store** e gerir os avisos de novas versões da App.

---

## 10. Documentação Técnica Complementar

Consulta a pasta [`docs/`](./docs) para especificações detalhadas de engenharia:
- `SYSTEM_ARCHITECTURE.md` — Arquitetura geral do sistema e fluxos entre camadas
- `DATABASE_SCHEMA.md` — Modelo relacional e estrutura das tabelas MySQL
- `API_SPECIFICATION.md` — Contratos JSON detalhados da API REST
- `FLUTTER_STRUCTURE.md` — Organização de módulos Clean/Feature-first no Flutter
- `MOBILE_DESIGN_SYSTEM.md` — Tokens de cor, tipografia, espaçamento e componentes Stitch
- `FIREBASE_INTEGRATION.md` — Configuração do Firebase Auth e Cloud Messaging (FCM)
- `DEVELOPMENT_ROADMAP.md` — Fases de evolução do produto
# peladeiros_v10001
# peladeiros_v10001
