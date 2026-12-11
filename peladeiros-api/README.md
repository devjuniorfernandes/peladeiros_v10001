# peladeiros-api

Backend REST API (`/api/v1`), **Landing Page Pública (`/`)** e **Backoffice Web Administrativo (`/admin`)** da plataforma **PELADEIROS** — comunidade digital de futebol amador em Angola.

> Consulta também o [**README.md principal na raiz do projeto**](../README.md) para a visão completa de arquitetura, regras de negócio e integração com a App Mobile.

## Stack Principal
- **Laravel 13** / **PHP 8.3+**
- **MySQL 8.0+** (fonte primária da verdade)
- **Laravel Sanctum** (autenticação Bearer Token da App Mobile)
- **Firebase Admin SDK (`kreait/firebase-php`)** (envio de Push Notifications FCM e verificação de tokens Firebase)
- **Blade Web UI** (Landing Page em tempo real + Painel Administrativo `/admin`)

## Setup Local Rápido
```bash
cp .env.example .env
composer install
php artisan key:generate
php artisan storage:link

# Configura DB_* (MySQL) e FIREBASE_CREDENTIALS no .env
php artisan migrate --seed

# Cria um utilizador Administrador Geral para aceder a /admin
php artisan peladeiros:make-admin admin@peladeiros.ao --password="admin123" --name="Admin Peladeiros"

# Inicia o servidor acessível na rede Wi-Fi local
php artisan serve --host=0.0.0.0 --port=8000
```

## Acessos Locais
- **Landing Page**: `http://127.0.0.1:8000/`
- **Backoffice Admin**: `http://127.0.0.1:8000/admin`
- **Healthcheck API**: `http://127.0.0.1:8000/api/v1/health`

## Testes Automatizados
```bash
php artisan test
```
