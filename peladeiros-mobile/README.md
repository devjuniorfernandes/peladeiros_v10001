# peladeiros-mobile

Aplicação mobile oficial (**Android & iOS**) da plataforma **PELADEIROS**, construída em **Flutter / Dart** com base no Design System do **Google Stitch** (*Peladeiros Mobile App UI/UX*).

> Consulta também o [**README.md principal na raiz do projeto**](../README.md) para a visão completa de arquitetura, regras de negócio, API e Backoffice.

## Principais Características
- Autenticação por **Email e Palavra-passe** via Laravel Sanctum (com opção de Telefone/SMS preparada por flag);
- Perfis de **Jogador** e de **Clube/Equipa** com `SliverAppBar` expansível, recorte de fotos/capas (`image_cropper` compatível com Android 15) e **Modo Claro / Escuro** persistido;
- Distinção de **Equipas Oficiais** (selo verificado) e avaliações de Fair-Play visíveis em todos os cartões;
- Seletor rápido de **Província e Localidade** na Home sincronizado com **Descobrir** e **Vagas Abertas**;
- Gestão completa de **Confrontos**, confirmação de presença (**"Vou jogar / Não posso"**), registo/confirmação/contestação de resultados com marcadores de golos e denúncias;
- **Pedidos de Eliminação** de conta/equipa com SLA de 48h para o Backoffice;
- **Notificações Push (FCM)** com deep-link e **Aviso Dinâmico de Nova Atualização** controlado pelo Backoffice (`/admin/app-settings`).

## Setup e Execução Local
```bash
# 1. Instalar dependências
flutter pub get

# 2. Correr a aplicação apontando para o IP local da API Laravel na Wi-Fi
flutter run --dart-define=API_BASE_URL=http://192.168.88.244:8000/api/v1
```

## Análise Estática e Testes
```bash
flutter analyze
flutter test
```

## Build de Produção
```bash
# Android (.aab para Google Play)
flutter build appbundle --release --dart-define=API_BASE_URL=https://teudominio.ao/api/v1 --dart-define=APP_ENV=prod

# iOS (.ipa para App Store)
flutter build ipa --release --dart-define=API_BASE_URL=https://teudominio.ao/api/v1 --dart-define=APP_ENV=prod
```
