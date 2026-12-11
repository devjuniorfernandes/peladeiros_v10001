@extends('admin.layouts.app')

@section('title', 'Confrontos & Resultados')
@section('heading', 'Gestão de Confrontos e Moderação de Resultados')

@section('content')
<div class="card">
    <form class="filters" method="GET">
        <input type="text" name="q" value="{{ request('q') }}" placeholder="Pesquisar equipa ou campo..." style="min-width:220px;">
        <select name="filter">
            <option value="all" @selected($filter === 'all')>Todos</option>
            <option value="contested" @selected($filter === 'contested')>Resultados Contestados</option>
            <option value="open" @selected($filter === 'open')>Com Vagas Abertas</option>
            <option value="proposed" @selected($filter === 'proposed')>Propostos</option>
            <option value="confirmed" @selected($filter === 'confirmed')>Confirmados</option>
            <option value="realized" @selected($filter === 'realized')>Realizados</option>
            <option value="cancelled" @selected($filter === 'cancelled')>Cancelados</option>
        </select>
        <button type="submit" class="btn">Filtrar</button>
        <a href="{{ route('admin.matches.index') }}" class="btn btn-outline">Limpar</a>
    </form>

    <div class="table-wrap">
        <table>
            <thead>
                <tr>
                    <th># / Confronto</th>
                    <th>Data &amp; Campo</th>
                    <th>Estado</th>
                    <th>Resultado</th>
                    <th>Acções de Moderação</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($matches as $m)
                    <tr>
                        <td>
                            <strong>#{{ $m->id }} • {{ $m->invitingTeam?->name }} vs {{ $m->invitedTeam?->name }}</strong>
                            @if ($m->is_open_for_players)
                                <div><span class="badge badge-green">Vagas Abertas ({{ $m->open_participants_count }} inscritos)</span></div>
                            @endif
                        </td>
                        <td>
                            {{ $m->match_date?->format('d/m/Y') }} • {{ substr((string) $m->match_time, 0, 5) }}
                            <div class="kpi-sub">{{ $m->field_name }}</div>
                        </td>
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
                        <td>
                            @if ($m->result)
                                <strong>{{ $m->result->inviting_team_score }} – {{ $m->result->invited_team_score }}</strong>
                                <div>
                                    @if ($m->result->status === 'contested')
                                        <span class="badge badge-red">Contestado</span>
                                        <div class="kpi-sub">{{ $m->result->contested_reason }}</div>
                                    @elseif ($m->result->status === 'submitted')
                                        <span class="badge badge-amber">Aguarda confirmação</span>
                                    @else
                                        <span class="badge badge-green">Oficial</span>
                                    @endif
                                </div>
                            @else
                                <span class="kpi-sub">Sem placar</span>
                            @endif
                        </td>
                        <td>
                            <div class="actions">
                                <a href="{{ route('admin.matches.show', $m) }}" class="btn btn-sm btn-outline">Detalhes</a>
                                @if ($m->status !== 'cancelled')
                                    <form method="POST" action="{{ route('admin.matches.resolve-result', $m) }}" style="display:flex; gap:4px; align-items:center;">
                                        @csrf
                                        <input type="number" name="inviting_team_score" min="0" max="99" value="{{ $m->result?->inviting_team_score ?? 0 }}" style="width:54px; padding:4px 6px;">
                                        <span>–</span>
                                        <input type="number" name="invited_team_score" min="0" max="99" value="{{ $m->result?->invited_team_score ?? 0 }}" style="width:54px; padding:4px 6px;">
                                        <button type="submit" class="btn btn-sm">Finalizar</button>
                                    </form>
                                @endif
                                @if (in_array($m->status, ['proposed', 'confirmed'], true))
                                    <form method="POST" action="{{ route('admin.matches.cancel', $m) }}" onsubmit="return confirm('Cancelar este confronto?')">
                                        @csrf
                                        <button type="submit" class="btn btn-sm btn-danger">Cancelar</button>
                                    </form>
                                @endif
                            </div>
                        </td>
                    </tr>
                @empty
                    <tr><td colspan="5" class="kpi-sub">Nenhum confronto encontrado.</td></tr>
                @endforelse
            </tbody>
        </table>
    </div>
    <div class="pagination">
        <span>Página {{ $matches->currentPage() }} de {{ $matches->lastPage() }} ({{ $matches->total() }} registos)</span>
        @if ($matches->previousPageUrl()) <a href="{{ $matches->previousPageUrl() }}">← Anterior</a> @endif
        @if ($matches->nextPageUrl()) <a href="{{ $matches->nextPageUrl() }}">Seguinte →</a> @endif
    </div>
</div>
@endsection
