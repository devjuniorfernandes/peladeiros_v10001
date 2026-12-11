@extends('admin.layouts.app')

@section('title', 'Dashboard')
@section('heading', 'Visão Geral da Plataforma')

@section('content')
<div class="grid grid-4" style="margin-bottom: 20px;">
    <div class="card">
        <div class="kpi-label">Utilizadores</div>
        <div class="kpi-value">{{ $stats['users_total'] }}</div>
        <div class="kpi-sub">{{ $stats['players_total'] }} perfis de jogadores</div>
    </div>
    <div class="card">
        <div class="kpi-label">Equipas</div>
        <div class="kpi-value">{{ $stats['teams_total'] }}</div>
        <div class="kpi-sub">{{ $stats['teams_official'] }} Oficiais • {{ $stats['teams_total'] - $stats['teams_official'] }} Comunitárias</div>
    </div>
    <div class="card">
        <div class="kpi-label">Campos</div>
        <div class="kpi-value">{{ $stats['fields_total'] }}</div>
        <div class="kpi-sub">{{ $stats['fields_official'] }} Campos Oficiais</div>
    </div>
    <div class="card">
        <div class="kpi-label">Confrontos</div>
        <div class="kpi-value">{{ $stats['matches_total'] }}</div>
        <div class="kpi-sub">{{ $stats['matches_realized'] }} realizados • {{ $stats['matches_open'] }} com Vagas Abertas</div>
    </div>
</div>

@if ($stats['results_contested'] > 0)
    <div class="alert alert-error" style="display:flex; justify-content:space-between; align-items:center; gap:12px;">
        <span><strong>Atenção:</strong> Existem {{ $stats['results_contested'] }} resultado(s) contestado(s) à espera de mediação.</span>
        <a class="btn btn-sm btn-danger" href="{{ route('admin.matches.index', ['filter' => 'contested']) }}">Moderar Agora</a>
    </div>
@endif

@if ($stats['reports_pending'] > 0)
    <div class="alert alert-error" style="display:flex; justify-content:space-between; align-items:center; gap:12px; background: var(--amber-soft); color: var(--amber); border-color: #FCD34D;">
        <span><strong>Denúncias:</strong> Existem {{ $stats['reports_pending'] }} denúncia(s) de equipas por analisar.</span>
        <a class="btn btn-sm btn-amber" href="{{ route('admin.reports.index', ['status' => 'pending']) }}">Ver Denúncias</a>
    </div>
@endif

@if ($stats['deletion_requests_pending'] > 0)
    <div class="alert alert-error" style="display:flex; justify-content:space-between; align-items:center; gap:12px;">
        <span><strong>Pedidos de Eliminação (48h):</strong> Existem {{ $stats['deletion_requests_pending'] }} pedido(s) a aguardar resposta.</span>
        <a class="btn btn-sm btn-danger" href="{{ route('admin.deletion-requests.index', ['status' => 'pending']) }}">Responder Agora</a>
    </div>
@endif

<div class="grid grid-2">
    <div class="card">
        <h2>Últimos Confrontos</h2>
        <div class="table-wrap">
            <table>
                <thead>
                    <tr>
                        <th>Confronto</th>
                        <th>Data</th>
                        <th>Estado</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse ($recentMatches as $m)
                        <tr>
                            <td>
                                <strong>{{ $m->invitingTeam?->name ?? 'Equipa A' }}</strong> vs <strong>{{ $m->invitedTeam?->name ?? 'Equipa B' }}</strong>
                                <div class="kpi-sub">{{ $m->field_name }}</div>
                            </td>
                            <td>{{ $m->match_date?->format('d/m/Y') }} {{ substr((string) $m->match_time, 0, 5) }}</td>
                            <td>
                                @if ($m->status === 'confirmed')
                                    <span class="badge badge-green">Confirmado</span>
                                @elseif ($m->status === 'proposed')
                                    <span class="badge badge-blue">Proposto</span>
                                @elseif ($m->status === 'realized')
                                    <span class="badge badge-gray">Realizado</span>
                                @else
                                    <span class="badge badge-red">Cancelado</span>
                                @endif
                            </td>
                        </tr>
                    @empty
                        <tr><td colspan="3" class="kpi-sub">Ainda sem confrontos registados.</td></tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>

    <div class="card">
        <h2>Actividade por Província</h2>
        <div class="table-wrap">
            <table>
                <thead>
                    <tr>
                        <th>Província</th>
                        <th>Equipas</th>
                        <th>Jogadores</th>
                    </tr>
                </thead>
                <tbody>
                    @foreach ($topProvinces as $p)
                        <tr>
                            <td><strong>{{ $p->name }}</strong></td>
                            <td>{{ $p->teams_count }}</td>
                            <td>{{ $p->player_profiles_count }}</td>
                        </tr>
                    @endforeach
                </tbody>
            </table>
        </div>
    </div>
</div>
@endsection
