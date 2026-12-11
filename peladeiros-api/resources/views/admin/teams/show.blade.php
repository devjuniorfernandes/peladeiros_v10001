@extends('admin.layouts.app')

@section('title', $team->name)
@section('heading', 'Detalhes da Equipa — ' . $team->name)

@section('content')
<div style="margin-bottom:14px; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">
    <a href="{{ route('admin.teams.index') }}" class="btn btn-sm btn-outline">← Voltar às Equipas</a>
    <form method="POST" action="{{ route('admin.teams.force-delete', $team->id) }}" onsubmit="return confirm('ELIMINAR DEFINITIVAMENTE esta equipa da base de dados? Esta acção não pode ser desfeita!')">
        @csrf
        @method('DELETE')
        <button type="submit" class="btn btn-sm btn-danger">Eliminar Definitivamente dos Dados</button>
    </form>
</div>

@php
    $activeAdminsCount = $team->activeMemberships->filter(fn ($m) => $m->role === 'manager' && $m->user && $m->user->status === 'active')->count();
@endphp

@if ($activeAdminsCount === 0 || $team->trashed())
    <div class="alert alert-error" style="margin-bottom:16px;">
        <strong>Equipa Desactivada / Sem Administrador Activo:</strong> Esta equipa não aparece na aplicação. Atribui abaixo um novo administrador para a reactivar, ou elimina-a definitivamente dos dados.
    </div>
@endif

<div class="card" style="margin-bottom:20px;">
    <h2>Atribuir Novo Administrador à Equipa</h2>
    <form method="POST" action="{{ route('admin.teams.assign-admin', $team->id) }}" class="filters" style="margin-bottom:0;">
        @csrf
        <input type="email" name="email" required placeholder="Email do utilizador activo (ex.: jogador@peladeiros.ao)" style="min-width:290px;">
        <button type="submit" class="btn">Definir como Administrador e Reactivar</button>
    </form>
</div>

<div class="grid grid-2" style="margin-bottom:20px;">
    <div class="card">
        <h2>Editar Dados da Equipa</h2>
        <form method="POST" action="{{ route('admin.teams.update', $team->id) }}" style="display:flex; flex-direction:column; gap:12px;">
            @csrf
            @method('PUT')
            <div>
                <label class="kpi-label">Nome</label>
                <input type="text" name="name" value="{{ old('name', $team->name) }}" required style="width:100%;">
            </div>
            <div style="display:grid; grid-template-columns:1fr 1fr; gap:10px;">
                <div>
                    <label class="kpi-label">Província</label>
                    <select name="province_id" id="edit-team-prov" required style="width:100%;">
                        @foreach ($provinces as $p)
                            <option value="{{ $p->id }}" @selected($team->province_id === $p->id)>{{ $p->name }}</option>
                        @endforeach
                    </select>
                </div>
                <div>
                    <label class="kpi-label">Localidade</label>
                    <select name="municipality_id" id="edit-team-mun" required style="width:100%;">
                        @foreach ($provinces->firstWhere('id', $team->province_id)?->municipalities ?? [] as $m)
                            <option value="{{ $m->id }}" @selected($team->municipality_id === $m->id)>{{ $m->name }}</option>
                        @endforeach
                    </select>
                </div>
            </div>
            <div>
                <label class="kpi-label">Campo Favorito</label>
                <input type="text" name="favorite_field_custom" value="{{ old('favorite_field_custom', $team->favoriteField?->name ?? $team->favorite_field_custom) }}" style="width:100%;">
            </div>
            <div>
                <label class="kpi-label">Descrição</label>
                <textarea name="description" rows="3" required style="width:100%;">{{ old('description', $team->description) }}</textarea>
            </div>
            <label style="display:flex; align-items:center; gap:8px; font-size:14px;">
                <input type="checkbox" name="is_official" value="1" @checked($team->is_official)>
                <strong>Equipa Oficial (verificada)</strong>
            </label>
            <div class="actions">
                <button type="submit" class="btn">Guardar Alterações</button>
            </div>
        </form>
    </div>

    <div class="card">
        <h2>Resumo e Estatísticas</h2>
        <div class="grid grid-2" style="margin-bottom:14px;">
            <div>
                <div class="kpi-label">Partidas / V-E-D</div>
                <div class="kpi-value">{{ $team->matches_count }}</div>
                <div class="kpi-sub">{{ $team->wins_count }}V • {{ $team->draws_count }}E • {{ $team->losses_count }}D</div>
            </div>
            <div>
                <div class="kpi-label">Avaliação Média</div>
                <div class="kpi-value">
                    @if ($team->receivedRatings->count() > 0)
                        ★ {{ number_format((float) $team->receivedRatings->avg('rating'), 1) }}
                    @else
                        —
                    @endif
                </div>
                <div class="kpi-sub">{{ $team->receivedRatings->count() }} avaliação(ões)</div>
            </div>
        </div>
        <h3>Campos Próprios ({{ $team->fields->count() }})</h3>
        @forelse ($team->fields as $f)
            <div style="padding:6px 0; border-bottom:1px solid var(--border); font-size:13px;">
                <strong>{{ $f->name }}</strong>
                <span class="badge {{ $f->is_verified ? 'badge-green' : 'badge-gray' }}">{{ $f->is_verified ? 'Oficial' : 'Da Equipa' }}</span>
                @if ($f->address) <div class="kpi-sub">{{ $f->address }}</div> @endif
            </div>
        @empty
            <p class="kpi-sub">Nenhum campo próprio registado.</p>
        @endforelse
    </div>
</div>

<div class="grid grid-2" style="margin-bottom:20px;">
    <div class="card">
        <h2>Plantel Activo ({{ $team->activeMemberships->count() }})</h2>
        <div class="table-wrap">
            <table>
                <thead>
                    <tr>
                        <th>Jogador</th>
                        <th>Papel</th>
                        <th>Camisola</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse ($team->activeMemberships as $m)
                        <tr>
                            <td>
                                <strong>{{ $m->user?->playerProfile?->full_name ?? $m->user?->name ?? $m->user?->email }}</strong>
                                <div class="kpi-sub">{{ $m->user?->playerProfile?->position ?? '' }}</div>
                            </td>
                            <td>
                                <span class="badge {{ $m->role === 'manager' ? 'badge-green' : 'badge-gray' }}">
                                    {{ $m->role === 'manager' ? 'Administrador' : 'Jogador' }}
                                </span>
                            </td>
                            <td>{{ $m->jersey_number ?? '—' }}</td>
                        </tr>
                    @empty
                        <tr><td colspan="3" class="kpi-sub">Sem membros activos.</td></tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>

    <div class="card">
        <h2>Denúncias Recebidas ({{ $team->reports->count() }})</h2>
        @forelse ($team->reports as $r)
            <div style="padding:10px 0; border-bottom:1px solid var(--border); font-size:13px;">
                <div style="display:flex; justify-content:space-between; align-items:center;">
                    <strong>{{ $r->reasonLabel() }}</strong>
                    <span class="badge {{ $r->status === 'pending' ? 'badge-red' : 'badge-gray' }}">{{ ucfirst($r->status) }}</span>
                </div>
                @if ($r->description)
                    <div style="margin-top:4px;">{{ $r->description }}</div>
                @endif
                <div class="kpi-sub" style="margin-top:4px;">
                    Por: {{ $r->reporter?->playerProfile?->full_name ?? $r->reporter?->email }} • {{ $r->created_at?->format('d/m/Y H:i') }}
                </div>
            </div>
        @empty
            <p class="kpi-sub">Esta equipa não tem denúncias.</p>
        @endforelse
    </div>
</div>

<div class="grid grid-2">
    <div class="card">
        <h2>Confrontos Recentes ({{ $matches->count() }})</h2>
        <div class="table-wrap">
            <table>
                <thead>
                    <tr>
                        <th>Jogo</th>
                        <th>Data</th>
                        <th>Estado</th>
                        <th></th>
                    </tr>
                </thead>
                <tbody>
                    @forelse ($matches as $gm)
                        <tr>
                            <td><strong>{{ $gm->invitingTeam?->name }}</strong> vs <strong>{{ $gm->invitedTeam?->name }}</strong></td>
                            <td>{{ $gm->match_date?->format('d/m/Y') }}</td>
                            <td><span class="badge badge-gray">{{ ucfirst($gm->status) }}</span></td>
                            <td><a class="btn btn-sm btn-outline" href="{{ route('admin.matches.show', $gm) }}">Ver</a></td>
                        </tr>
                    @empty
                        <tr><td colspan="4" class="kpi-sub">Sem confrontos registados.</td></tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>

    <div class="card">
        <h2>Avaliações Recebidas ({{ $team->receivedRatings->count() }})</h2>
        @forelse ($team->receivedRatings as $rt)
            <div style="padding:8px 0; border-bottom:1px solid var(--border); font-size:13px;">
                <strong>★ {{ $rt->rating }}/5</strong> — {{ $rt->rater?->playerProfile?->full_name ?? $rt->rater?->name ?? 'Jogador' }}
                @if ($rt->comment)
                    <div class="kpi-sub">{{ $rt->comment }}</div>
                @endif
            </div>
        @empty
            <p class="kpi-sub">Ainda sem avaliações.</p>
        @endforelse
    </div>
</div>

<script>
    const editProvMuns = @json($provinces->mapWithKeys(fn ($p) => [$p->id => $p->municipalities->map(fn ($m) => ['id' => $m->id, 'name' => $m->name])]));
    const eProv = document.getElementById('edit-team-prov');
    const eMun = document.getElementById('edit-team-mun');
    eProv.addEventListener('change', () => {
        const list = editProvMuns[eProv.value] || [];
        eMun.innerHTML = list.map(m => `<option value="${m.id}">${m.name}</option>`).join('');
    });
</script>
@endsection
