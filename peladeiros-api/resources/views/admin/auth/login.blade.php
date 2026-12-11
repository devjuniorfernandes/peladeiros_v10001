<!DOCTYPE html>
<html lang="pt-AO">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Entrar — Peladeiros Backoffice</title>
    <link rel="icon" type="image/png" href="/images/peladeiros-icon.png">
    <link rel="shortcut icon" type="image/png" href="/images/peladeiros-icon.png">
    <link rel="apple-touch-icon" href="/images/peladeiros-icon.png">
    <style>
        body {
            margin: 0;
            min-height: 100vh;
            display: grid;
            place-items: center;
            background: #F5F7F5;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
            color: #111813;
        }
        .box {
            width: 100%;
            max-width: 400px;
            background: #fff;
            border: 1px solid #E2E8E2;
            border-radius: 18px;
            padding: 32px;
            box-shadow: 0 10px 30px rgba(8, 127, 20, 0.06);
        }
        .logo {
            width: 48px;
            height: 48px;
            border-radius: 14px;
            background: #087F14;
            color: #fff;
            display: grid;
            place-items: center;
            font-weight: 800;
            font-size: 22px;
            margin-bottom: 14px;
        }
        h1 { margin: 0 0 6px; font-size: 22px; }
        p { margin: 0 0 22px; color: #5C6B60; font-size: 14px; }
        label { display: block; font-size: 13px; font-weight: 600; margin-bottom: 6px; }
        input[type="email"], input[type="password"] {
            width: 100%;
            padding: 11px 12px;
            border: 1px solid #D4DDD5;
            border-radius: 10px;
            font-size: 14px;
            margin-bottom: 16px;
            box-sizing: border-box;
        }
        button {
            width: 100%;
            padding: 12px;
            background: #087F14;
            color: #fff;
            border: none;
            border-radius: 10px;
            font-size: 15px;
            font-weight: 700;
            cursor: pointer;
        }
        button:hover { background: #06630F; }
        .err {
            background: #FEE2E2;
            color: #B91C1C;
            padding: 10px 12px;
            border-radius: 10px;
            font-size: 13px;
            margin-bottom: 16px;
        }
    </style>
</head>
<body>
<div class="box">
    <img src="/images/peladeiros-icon.png" alt="Peladeiros" class="logo" style="object-fit:cover; display:block;">
    <h1>Peladeiros Backoffice</h1>
    <p>Inicia sessão com a tua conta de Administrador Geral.</p>

    @if ($errors->any())
        <div class="err">{{ $errors->first() }}</div>
    @endif

    <form method="POST" action="{{ route('admin.login.submit') }}">
        @csrf
        <label for="email">Email</label>
        <input id="email" type="email" name="email" value="{{ old('email') }}" required autofocus placeholder="admin@peladeiros.ao">

        <label for="password">Palavra-passe</label>
        <input id="password" type="password" name="password" required placeholder="••••••••">

        <button type="submit">Entrar no Painel</button>
    </form>
</div>
</body>
</html>
