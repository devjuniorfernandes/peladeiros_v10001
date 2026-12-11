@extends('admin.layouts.app')

@section('title', 'Denúncias de Equipas')
@section('heading', 'Denúncias de Equipas')

@section('content')
<div class="card">
    <form class="filters" method="GET">
        <select name="status">
            <option value="pending" @selected($status === 'pending')>Pendentes</option>
            <option value="resolved" @selected($status === 'resolved')>Resolvidas</option>
            <option value="dismissed" @selected($status === 'dismissed')>Arquivadas</option>
            <option value="all" @selected($status === 'all')>Todas</option>
        </select>
        <button type="submit" class="btn">Filtrar</button>
    </form>

    <div class="table-wrap">
        <table>
            <thead>
                <tr>
                    <th>Equipa Denunciada</th>
                    <th>Motivo &amp; Descrição</th>
                    <th>Denunciante</th>
                    <th>Estado</th>
                    <th>Acção do Gestor</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($reports as $r)
                    <tr>
                        <td>
                            @if ($r->team)
                                <a href="{{ route('admin.teams.show', $r->team->id) }}" style="color:var(--brand); font-weight:700; text-decoration:none;">
                                    {{ $r->team->name }}
                                </a>
                                <div class="kpi-sub">{{ $r->team->municipality?->name }}, {{ $r->team->province?->name }}</div>
                            @else
                                <span class="kpi-sub">Equipa removida</span>
                            @endif
                        </td>
                        <td style="max-width:300px;">
                            <strong>{{ $r->reasonLabel() }}</strong>
                            @if ($r->description)
                                <div class="kpi-sub" style="margin-top:3px;">{{ $r->description }}</div>
                            @endif
                        </td>
                        <td>
                            {{ $r->reporter?->playerProfile?->full_name ?? $r->reporter?->name ?? $r->reporter?->email }}
                            <div class="kpi-sub">{{ $r->created_at?->format('d/m/Y H:i') }}</div>
                        </td>
                        <td>
                            @if ($r->status === 'pending')
                                <span class="badge badge-red">Pendente</span>
                            @elseif ($r->status === 'resolved')
                                <span class="badge badge-green">Resolvida</span>
                            @else
                                <span class="badge badge-gray">Arquivada</span>
                            @endif
                        </td>
                        <td>
                            <form method="POST" action="{{ route('admin.reports.update', $r) }}" style="display:flex; flex-direction:column; gap:6px; min-width:210px;">
                                @csrf
                                <input type="text" name="admin_notes" value="{{ $r->admin_notes }}" placeholder="Nota interna (opcional)" style="padding:5px 8px; font-size:12px;">
                                <div class="actions">
                                    <button type="submit" name="status" value="resolved" class="btn btn-sm">Resolver</button>
                                    <button type="submit" name="status" value="dismissed" class="btn btn-sm btn-outline">Arquivar</button>
                                </div>
                            </form>
                        </td>
                    </tr>
                @empty
                    <tr><td colspan="5" class="kpi-sub">Sem denúncias neste estado.</td></tr>
                @endforelse
            </tbody>
        </table>
    </div>
    <div class="pagination">
        <span>Página {{ $reports->currentPage() }} de {{ $reports->lastPage() }} ({{ $reports->total() }} registos)</span>
        @if ($reports->previousPageUrl()) <a href="{{ $reports->previousPageUrl() }}">← Anterior</a> @endif
        @if ($reports->nextPageUrl()) <a href="{{ $reports->nextPageUrl() }}">Seguinte →</a> @endif
    </div>
</div>
@endsection
