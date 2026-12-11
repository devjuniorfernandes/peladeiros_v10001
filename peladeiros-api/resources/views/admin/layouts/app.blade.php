<!DOCTYPE html>
<html lang="pt-AO">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>@yield('title', 'Painel de Gestão') — Peladeiros Backoffice</title>
    <link rel="icon" type="image/png" href="/images/peladeiros-icon.png">
    <link rel="shortcut icon" type="image/png" href="/images/peladeiros-icon.png">
    <link rel="apple-touch-icon" href="/images/peladeiros-icon.png">
    <style>
        :root {
            --brand: #087F14;
            --brand-dark: #06630F;
            --brand-soft: #E6F4E7;
            --bg: #F5F7F5;
            --surface: #FFFFFF;
            --border: #E2E8E2;
            --text: #111813;
            --muted: #5C6B60;
            --blue: #1D4ED8;
            --blue-soft: #EFF6FF;
            --amber: #B45309;
            --amber-soft: #FEF3C7;
            --red: #B91C1C;
            --red-soft: #FEE2E2;
            --radius: 14px;
        }
        * { box-sizing: border-box; }
        body {
            margin: 0;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Plus Jakarta Sans", sans-serif;
            background: var(--bg);
            color: var(--text);
            display: flex;
            min-height: 100vh;
        }
        .sidebar {
            width: 248px;
            background: #0D1F10;
            color: #E8F3E9;
            display: flex;
            flex-direction: column;
            padding: 20px 14px;
            position: sticky;
            top: 0;
            height: 100vh;
        }
        .brand {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 6px 10px 20px;
            border-bottom: 1px solid rgba(255,255,255,0.1);
            margin-bottom: 16px;
        }
        .brand-badge {
            width: 36px;
            height: 36px;
            border-radius: 10px;
            background: var(--brand);
            display: grid;
            place-items: center;
            font-weight: 800;
            color: #fff;
            font-size: 18px;
        }
        .brand-title { font-weight: 700; font-size: 16px; line-height: 1.2; }
        .brand-sub { font-size: 11px; color: #9BB89F; }
        .nav { display: flex; flex-direction: column; gap: 4px; flex: 1; }
        .nav a {
            text-decoration: none;
            color: #C7DAC9;
            padding: 10px 12px;
            border-radius: 10px;
            font-size: 14px;
            font-weight: 500;
            display: flex;
            align-items: center;
            justify-content: space-between;
            transition: background 0.15s;
        }
        .nav a:hover { background: rgba(255,255,255,0.08); color: #fff; }
        .nav a.active { background: var(--brand); color: #fff; font-weight: 600; }
        .sidebar-footer {
            border-top: 1px solid rgba(255,255,255,0.1);
            padding-top: 14px;
            font-size: 12px;
            color: #9BB89F;
        }
        .main {
            flex: 1;
            display: flex;
            flex-direction: column;
            min-width: 0;
        }
        .topbar {
            background: var(--surface);
            border-bottom: 1px solid var(--border);
            padding: 16px 28px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 16px;
        }
        .topbar h1 { margin: 0; font-size: 20px; font-weight: 700; }
        .content { padding: 24px 28px; max-width: 1320px; width: 100%; }
        .grid { display: grid; gap: 16px; }
        .grid-4 { grid-template-columns: repeat(auto-fit, minmax(210px, 1fr)); }
        .grid-2 { grid-template-columns: repeat(auto-fit, minmax(360px, 1fr)); }
        .card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: var(--radius);
            padding: 18px 20px;
        }
        .card h2, .card h3 { margin: 0 0 12px; font-size: 16px; }
        .kpi-label { font-size: 12px; color: var(--muted); font-weight: 600; text-transform: uppercase; letter-spacing: 0.03em; }
        .kpi-value { font-size: 28px; font-weight: 800; margin: 6px 0 2px; font-variant-numeric: tabular-nums; }
        .kpi-sub { font-size: 12px; color: var(--muted); }
        .badge {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            padding: 3px 9px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 600;
            white-space: nowrap;
        }
        .badge-green { background: var(--brand-soft); color: var(--brand-dark); }
        .badge-blue { background: var(--blue-soft); color: var(--blue); }
        .badge-amber { background: var(--amber-soft); color: var(--amber); }
        .badge-red { background: var(--red-soft); color: var(--red); }
        .badge-gray { background: #ECEFED; color: #4A554D; }
        .btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
            padding: 8px 14px;
            border-radius: 10px;
            border: 1px solid transparent;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            text-decoration: none;
            background: var(--brand);
            color: #fff;
        }
        .btn:hover { background: var(--brand-dark); }
        .btn-sm { padding: 5px 10px; font-size: 12px; border-radius: 8px; }
        .btn-outline { background: var(--surface); color: var(--text); border-color: var(--border); }
        .btn-outline:hover { background: var(--bg); }
        .btn-danger { background: var(--red-soft); color: var(--red); }
        .btn-danger:hover { background: #FECACA; }
        .btn-amber { background: var(--amber-soft); color: var(--amber); }
        .filters {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
            align-items: center;
            margin-bottom: 16px;
        }
        input[type="text"], input[type="email"], input[type="password"], input[type="number"], select, textarea {
            padding: 9px 12px;
            border: 1px solid var(--border);
            border-radius: 10px;
            font-size: 14px;
            background: #fff;
            color: var(--text);
            font-family: inherit;
        }
        table { width: 100%; border-collapse: collapse; font-size: 14px; }
        th {
            text-align: left;
            font-size: 12px;
            color: var(--muted);
            font-weight: 600;
            padding: 10px 12px;
            border-bottom: 1px solid var(--border);
            background: #FAFBF9;
        }
        td { padding: 12px; border-bottom: 1px solid var(--border); vertical-align: middle; }
        tr:last-child td { border-bottom: none; }
        .table-wrap { overflow-x: auto; }
        .alert {
            padding: 12px 16px;
            border-radius: 10px;
            margin-bottom: 16px;
            font-size: 14px;
            font-weight: 500;
        }
        .alert-success { background: var(--brand-soft); color: var(--brand-dark); border: 1px solid #B7E1BB; }
        .alert-error { background: var(--red-soft); color: var(--red); border: 1px solid #FCA5A5; }
        .actions { display: flex; flex-wrap: wrap; gap: 6px; }
        .pagination { margin-top: 16px; display: flex; gap: 8px; align-items: center; font-size: 13px; color: var(--muted); }
        .pagination a { color: var(--brand); text-decoration: none; font-weight: 600; }
        @media (max-width: 840px) {
            body { flex-direction: column; }
            .sidebar { width: 100%; height: auto; position: static; }
            .nav { flex-direction: row; flex-wrap: wrap; }
            .content { padding: 16px; }
        }
    </style>
</head>
<body>
<aside class="sidebar">
    <div class="brand">
        <img src="/images/peladeiros-icon.png" alt="Peladeiros" class="brand-badge" style="object-fit:cover; display:block; padding:0;">
        <div>
            <div class="brand-title">Peladeiros</div>
            <div class="brand-sub">Backoffice de Gestão</div>
        </div>
    </div>
    <nav class="nav">
        <a href="{{ route('admin.dashboard') }}" class="{{ request()->routeIs('admin.dashboard') ? 'active' : '' }}">Dashboard</a>
        <a href="{{ route('admin.teams.index') }}" class="{{ request()->routeIs('admin.teams.*') ? 'active' : '' }}">Equipas</a>
        <a href="{{ route('admin.fields.index') }}" class="{{ request()->routeIs('admin.fields.*') ? 'active' : '' }}">Campos</a>
        <a href="{{ route('admin.matches.index') }}" class="{{ request()->routeIs('admin.matches.*') ? 'active' : '' }}">Confrontos &amp; Resultados</a>
        <a href="{{ route('admin.reports.index') }}" class="{{ request()->routeIs('admin.reports.*') ? 'active' : '' }}">
            <span>Denúncias</span>
            @php $pendingReportsCount = \App\Models\TeamReport::query()->where('status', 'pending')->count(); @endphp
            @if ($pendingReportsCount > 0)
                <span class="badge badge-red">{{ $pendingReportsCount }}</span>
            @endif
        </a>
        <a href="{{ route('admin.deletion-requests.index') }}" class="{{ request()->routeIs('admin.deletion-requests.*') ? 'active' : '' }}">
            <span>Pedidos de Eliminação</span>
            @php $pendingDelCount = \App\Models\DeletionRequest::query()->where('status', 'pending')->count(); @endphp
            @if ($pendingDelCount > 0)
                <span class="badge badge-red">{{ $pendingDelCount }}</span>
            @endif
        </a>
        <a href="{{ route('admin.users.index') }}" class="{{ request()->routeIs('admin.users.*') ? 'active' : '' }}">Utilizadores &amp; Jogadores</a>
        <a href="{{ route('admin.locations.index') }}" class="{{ request()->routeIs('admin.locations.*') ? 'active' : '' }}">Províncias &amp; Localidades</a>
        <a href="{{ route('admin.notifications.index') }}" class="{{ request()->routeIs('admin.notifications.*') ? 'active' : '' }}">Comunicados Push</a>
        <a href="{{ route('admin.app-settings.index') }}" class="{{ request()->routeIs('admin.app-settings.*') ? 'active' : '' }}">
            <span>App &amp; Atualizações</span>
            @php $updateNoticeActive = \App\Models\AppSetting::appDistributionConfig()['update_notice']['enabled']; @endphp
            @if ($updateNoticeActive)
                <span class="badge badge-green">ATIVO</span>
            @endif
        </a>
    </nav>
    <div class="sidebar-footer">
        <div style="margin-bottom:8px;">
            <strong style="color:#fff;">{{ auth()->user()->name ?? auth()->user()->email }}</strong><br>
            <span>Administrador Geral</span>
        </div>
        <form method="POST" action="{{ route('admin.logout') }}">
            @csrf
            <button type="submit" class="btn btn-sm btn-outline" style="width:100%;">Terminar Sessão</button>
        </form>
    </div>
</aside>

<main class="main">
    <header class="topbar">
        <h1>@yield('heading', 'Dashboard')</h1>
        <span class="badge badge-green">Peladeiros Angola • API v1</span>
    </header>
    <div class="content">
        @if (session('success'))
            <div class="alert alert-success">{{ session('success') }}</div>
        @endif
        @if ($errors->any())
            <div class="alert alert-error">
                @foreach ($errors->all() as $error)
                    <div>{{ $error }}</div>
                @endforeach
            </div>
        @endif
        @yield('content')
    </div>
</main>
</body>
</html>
