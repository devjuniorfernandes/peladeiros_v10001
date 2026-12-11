@extends('admin.layouts.app')

@section('title', 'Pedidos de Eliminação (48h)')
@section('heading', 'Pedidos de Eliminação de Contas e Equipas (Prazo 48h)')

@section('content')
<div class="card">
    <form class="filters" method="GET">
        <select name="status">
            <option value="pending" @selected($status === 'pending')>Pendentes (Aguardar Resposta)</option>
            <option value="approved" @selected($status === 'approved')>Aprovados</option>
            <option value="rejected" @selected($status === 'rejected')>Recusados</option>
            <option value="all" @selected($status === 'all')>Todos</option>
        </select>
        <button type="submit" class="btn">Filtrar</button>
    </form>

    <div class="table-wrap">
        <table>
            <thead>
                <tr>
                    <th>Tipo &amp; Alvo</th>
                    <th>Solicitante</th>
                    <th>Motivo</th>
                    <th>Prazo (48h)</th>
                    <th>Estado / Acção</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($requests as $r)
                    <tr>
                        <td>
                            @if ($r->target_type === 'account')
                                <span class="badge badge-red">Conta de Jogador</span>
                            @else
                                <span class="badge badge-amber">Equipa</span>
                                @if ($r->team)
                                    <div style="margin-top:4px;">
                                        <a href="{{ route('admin.teams.show', $r->team->id) }}" style="color:var(--brand); font-weight:700; text-decoration:none;">
                                            {{ $r->team->name }}
                                        </a>
                                    </div>
                                @endif
                            @endif
                        </td>
                        <td>
                            <strong>{{ $r->requester?->playerProfile?->full_name ?? $r->requester?->name ?? 'Utilizador' }}</strong>
                            <div class="kpi-sub">{{ $r->requester?->email ?? $r->requester?->phone_e164 }}</div>
                        </td>
                        <td style="max-width:260px;">
                            {{ $r->reason ?: 'Sem motivo especificado.' }}
                            <div class="kpi-sub">Pedido em {{ $r->created_at?->format('d/m/Y H:i') }}</div>
                        </td>
                        <td>
                            <strong>{{ $r->due_at?->format('d/m/Y H:i') }}</strong>
                            @if ($r->status === 'pending' && $r->due_at?->isPast())
                                <div><span class="badge badge-red">Prazo expirado</span></div>
                            @elseif ($r->status === 'pending')
                                <div class="kpi-sub">{{ $r->due_at?->diffForHumans() }}</div>
                            @endif
                        </td>
                        <td>
                            @if ($r->status === 'pending')
                                <form method="POST" action="{{ route('admin.deletion-requests.handle', $r) }}" style="display:flex; flex-direction:column; gap:6px; min-width:220px;">
                                    @csrf
                                    <input type="text" name="admin_notes" placeholder="Nota / resposta (opcional)" style="padding:5px 8px; font-size:12px;">
                                    <div class="actions">
                                        <button type="submit" name="action" value="approve" class="btn btn-sm btn-danger" onclick="return confirm('Aprovar e executar a eliminação solicitada?')">
                                            Aprovar e Eliminar
                                        </button>
                                        <button type="submit" name="action" value="reject" class="btn btn-sm btn-outline">
                                            Recusar
                                        </button>
                                    </div>
                                </form>
                            @elseif ($r->status === 'approved')
                                <span class="badge badge-green">Aprovado e Eliminado</span>
                                @if ($r->admin_notes) <div class="kpi-sub">{{ $r->admin_notes }}</div> @endif
                            @else
                                <span class="badge badge-gray">Recusado</span>
                                @if ($r->admin_notes) <div class="kpi-sub">{{ $r->admin_notes }}</div> @endif
                            @endif
                        </td>
                    </tr>
                @empty
                    <tr><td colspan="5" class="kpi-sub">Sem pedidos de eliminação neste estado.</td></tr>
                @endforelse
            </tbody>
        </table>
    </div>
    <div class="pagination">
        <span>Página {{ $requests->currentPage() }} de {{ $requests->lastPage() }} ({{ $requests->total() }} registos)</span>
        @if ($requests->previousPageUrl()) <a href="{{ $requests->previousPageUrl() }}">← Anterior</a> @endif
        @if ($requests->nextPageUrl()) <a href="{{ $requests->nextPageUrl() }}">Seguinte →</a> @endif
    </div>
</div>
@endsection
