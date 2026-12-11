@extends('admin.layouts.app')

@section('title', 'Equipas')
@section('heading', 'Gestão de Equipas')

@section('content')
<div class="card" style="margin-bottom:20px;">
    <h2>Criar Nova Equipa Oficial</h2>
    <form method="POST" action="{{ route('admin.teams.store') }}" class="filters">
        @csrf
        <input type="text" name="name" required placeholder="Nome da equipa (ex.: Petro Amador)" style="min-width:210px;">
        <select name="province_id" id="team-province" required>
            <option value="">Província...</option>
            @foreach ($provinces as $p)
                <option value="{{ $p->id }}">{{ $p->name }}</option>
            @endforeach
        </select>
        <select name="municipality_id" id="team-municipality" required>
            <option value="">Localidade...</option>
        </select>
        <input type="text" name="favorite_field_custom" placeholder="Campo favorito (opcional)">
        <input type="text" name="description" required placeholder="Descrição breve da equipa..." style="min-width:260px;">
        <input type="hidden" name="is_official" value="1">
        <button type="submit" class="btn">+ Criar Equipa Oficial</button>
    </form>
</div>

<div class="card">
    <form class="filters" method="GET">
        <input type="text" name="q" value="{{ request('q') }}" placeholder="Pesquisar equipa pelo nome..." style="min-width:240px;">
        <select name="province_id">
            <option value="">Todas as províncias</option>
            @foreach ($provinces as $p)
                <option value="{{ $p->id }}" @selected(request('province_id') == $p->id)>{{ $p->name }}</option>
            @endforeach
        </select>
        <select name="official">
            <option value="">Todos os tipos</option>
            <option value="1" @selected(request('official') === '1')>Equipas Oficiais</option>
            <option value="0" @selected(request('official') === '0')>Criadas por Jogadores</option>
        </select>
        <button type="submit" class="btn">Filtrar</button>
        <a href="{{ route('admin.teams.index') }}" class="btn btn-outline">Limpar</a>
    </form>

    <div class="table-wrap">
        <table>
            <thead>
                <tr>
                    <th>Equipa</th>
                    <th>Localização</th>
                    <th>Tipo</th>
                    <th>Avaliação</th>
                    <th>Jogadores / Jogos</th>
                    <th>Acções</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($teams as $team)
                    <tr>
                        <td>
                            <strong>{{ $team->name }}</strong>
                            @if ($team->trashed())
                                <span class="badge badge-red">Desactivada</span>
                            @endif
                        </td>
                        <td>{{ $team->municipality?->name }}, {{ $team->province?->name }}</td>
                        <td>
                            @if ($team->is_official)
                                <span class="badge badge-green">Equipa Oficial</span>
                            @else
                                <span class="badge badge-gray">Criada por Jogador</span>
                            @endif
                        </td>
                        <td>
                            @if ($team->received_ratings_count > 0)
                                ★ {{ number_format((float) $team->received_ratings_avg_rating, 1) }} ({{ $team->received_ratings_count }})
                            @else
                                <span class="kpi-sub">Sem avaliações</span>
                            @endif
                        </td>
                        <td>{{ $team->active_players_count }} jog. • {{ $team->matches_count }} jogos</td>
                        <td>
                            <div class="actions">
                                <a href="{{ route('admin.teams.show', $team->id) }}" class="btn btn-sm btn-outline">Detalhes</a>
                                <form method="POST" action="{{ route('admin.teams.toggle-official', $team->id) }}">
                                    @csrf
                                    <button type="submit" class="btn btn-sm {{ $team->is_official ? 'btn-outline' : '' }}">
                                        {{ $team->is_official ? 'Remover Oficial' : 'Tornar Oficial' }}
                                    </button>
                                </form>
                                <form method="POST" action="{{ route('admin.teams.toggle-active', $team->id) }}">
                                    @csrf
                                    <button type="submit" class="btn btn-sm {{ $team->trashed() ? 'btn-outline' : 'btn-danger' }}">
                                        {{ $team->trashed() ? 'Restaurar' : 'Desactivar' }}
                                    </button>
                                </form>
                            </div>
                        </td>
                    </tr>
                @empty
                    <tr><td colspan="6" class="kpi-sub">Nenhuma equipa encontrada.</td></tr>
                @endforelse
            </tbody>
        </table>
    </div>
    <div class="pagination">
        <span>Página {{ $teams->currentPage() }} de {{ $teams->lastPage() }} ({{ $teams->total() }} registos)</span>
        @if ($teams->previousPageUrl()) <a href="{{ $teams->previousPageUrl() }}">← Anterior</a> @endif
        @if ($teams->nextPageUrl()) <a href="{{ $teams->nextPageUrl() }}">Seguinte →</a> @endif
    </div>
</div>

<script>
    const teamProvMuns = @json($provinces->mapWithKeys(fn ($p) => [$p->id => $p->municipalities->map(fn ($m) => ['id' => $m->id, 'name' => $m->name])]));
    const teamProvSel = document.getElementById('team-province');
    const teamMunSel = document.getElementById('team-municipality');
    teamProvSel.addEventListener('change', () => {
        const list = teamProvMuns[teamProvSel.value] || [];
        teamMunSel.innerHTML = '<option value="">Localidade...</option>' + list.map(m => `<option value="${m.id}">${m.name}</option>`).join('');
    });
</script>
@endsection
