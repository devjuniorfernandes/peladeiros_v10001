@extends('admin.layouts.app')

@section('title', 'Utilizadores & Jogadores')
@section('heading', 'Gestão de Utilizadores e Jogadores')

@section('content')
<div class="card">
    <form class="filters" method="GET">
        <input type="text" name="q" value="{{ request('q') }}" placeholder="Nome, email ou telefone..." style="min-width:240px;">
        <select name="status">
            <option value="">Todos os estados</option>
            <option value="active" @selected(request('status') === 'active')>Activos</option>
            <option value="suspended" @selected(request('status') === 'suspended')>Suspensos</option>
        </select>
        <label style="display:flex; align-items:center; gap:6px; font-size:13px;">
            <input type="checkbox" name="admins_only" value="1" @checked(request()->boolean('admins_only'))>
            Apenas Admins
        </label>
        <button type="submit" class="btn">Filtrar</button>
        <a href="{{ route('admin.users.index') }}" class="btn btn-outline">Limpar</a>
    </form>

    <div class="table-wrap">
        <table>
            <thead>
                <tr>
                    <th>Utilizador</th>
                    <th>Perfil Jogador</th>
                    <th>Equipas</th>
                    <th>Estado / Função</th>
                    <th>Acções</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($users as $u)
                    <tr>
                        <td>
                            <strong>{{ $u->playerProfile?->full_name ?? $u->name ?? 'Sem nome' }}</strong>
                            <div class="kpi-sub">{{ $u->email ?? $u->phone_e164 }}</div>
                        </td>
                        <td>
                            @if ($u->playerProfile)
                                {{ ucfirst($u->playerProfile->position) }} • {{ $u->playerProfile->municipality?->name }}, {{ $u->playerProfile->province?->name }}
                            @else
                                <span class="kpi-sub">Sem perfil jogador</span>
                            @endif
                        </td>
                        <td>{{ $u->active_memberships_count }} equipa(s)</td>
                        <td>
                            @if ($u->is_admin)
                                <span class="badge badge-green">Admin Geral</span>
                            @endif
                            @if ($u->status === 'active' && ! $u->trashed())
                                <span class="badge badge-blue">Activo</span>
                            @else
                                <span class="badge badge-red">Suspenso</span>
                            @endif
                        </td>
                        <td>
                            @if ($u->id !== auth()->id())
                                <div class="actions">
                                    <form method="POST" action="{{ route('admin.users.toggle-status', $u->id) }}">
                                        @csrf
                                        <button type="submit" class="btn btn-sm {{ $u->status === 'active' ? 'btn-danger' : 'btn-outline' }}">
                                            {{ $u->status === 'active' ? 'Suspender' : 'Reactivar' }}
                                        </button>
                                    </form>
                                    <form method="POST" action="{{ route('admin.users.toggle-admin', $u->id) }}">
                                        @csrf
                                        <button type="submit" class="btn btn-sm btn-outline">
                                            {{ $u->is_admin ? 'Remover Admin' : 'Tornar Admin' }}
                                        </button>
                                    </form>
                                </div>
                            @else
                                <span class="kpi-sub">Conta actual</span>
                            @endif
                        </td>
                    </tr>
                @empty
                    <tr><td colspan="5" class="kpi-sub">Nenhum utilizador encontrado.</td></tr>
                @endforelse
            </tbody>
        </table>
    </div>
    <div class="pagination">
        <span>Página {{ $users->currentPage() }} de {{ $users->lastPage() }} ({{ $users->total() }} registos)</span>
        @if ($users->previousPageUrl()) <a href="{{ $users->previousPageUrl() }}">← Anterior</a> @endif
        @if ($users->nextPageUrl()) <a href="{{ $users->nextPageUrl() }}">Seguinte →</a> @endif
    </div>
</div>
@endsection
