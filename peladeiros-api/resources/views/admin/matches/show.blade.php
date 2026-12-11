@extends('admin.layouts.app')

@section('title', 'Confronto #' . $match->id)
@section('heading', 'Detalhes do Confronto #' . $match->id)

@section('content')
<div style="margin-bottom:14px;">
    <a href="{{ route('admin.matches.index') }}" class="btn btn-sm btn-outline">← Voltar aos Confrontos</a>
</div>

<div class="card" style="margin-bottom:20px;">
    <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px;">
        <div>
            <h2 style="margin:0 0 6px;">
                <a href="{{ route('admin.teams.show', $match->inviting_team_id) }}" style="color:var(--text); text-decoration:none;">{{ $match->invitingTeam?->name }}</a>
                <span class="badge badge-green" style="margin:0 8px;">
                    {{ $match->result ? ($match->result->inviting_team_score . ' – ' . $match->result->invited_team_score) : 'VS' }}
                </span>
                <a href="{{ route('admin.teams.show', $match->invited_team_id) }}" style="color:var(--text); text-decoration:none;">{{ $match->invitedTeam?->name }}</a>
            </h2>
            <div class="kpi-sub">
                {{ $match->match_date?->format('d/m/Y') }} às {{ substr((string) $match->match_time, 0, 5) }} • Campo: <strong>{{ $match->field_name }}</strong>
            </div>
        </div>
        <div class="actions">
            <span class="badge badge-blue">Estado: {{ ucfirst($match->status) }}</span>
            @if ($match->is_open_for_players)
                <span class="badge badge-green">Vagas Abertas</span>
            @endif
        </div>
    </div>

    @if ($match->observations)
        <div style="margin-top:12px; padding-top:12px; border-top:1px solid var(--border); font-size:14px;">
            <strong>Observações:</strong> {{ $match->observations }}
        </div>
    @endif

    @if ($match->result?->status === 'contested')
        <div class="alert alert-error" style="margin-top:14px; margin-bottom:0;">
            <strong>Resultado Contestado:</strong> {{ $match->result->contested_reason }}
        </div>
    @endif
</div>

<div class="grid grid-2" style="margin-bottom:20px;">
    <div class="card">
        <h2>Confirmações de Presença ({{ $match->attendances->count() }})</h2>
        @forelse ($match->attendances as $a)
            <div style="display:flex; justify-content:space-between; padding:8px 0; border-bottom:1px solid var(--border); font-size:13px;">
                <span><strong>{{ $a->user?->playerProfile?->full_name ?? $a->user?->name ?? $a->user?->email }}</strong></span>
                <span class="badge {{ $a->status === 'going' ? 'badge-green' : 'badge-red' }}">
                    {{ $a->status === 'going' ? 'Vou jogar' : 'Não posso' }}
                </span>
            </div>
        @empty
            <p class="kpi-sub">Sem confirmações de presença registadas.</p>
        @endforelse
    </div>

    <div class="card">
        <h2>Jogadores Inscritos em Vagas Abertas ({{ $match->openParticipants->count() }})</h2>
        @forelse ($match->openParticipants as $p)
            <div style="padding:8px 0; border-bottom:1px solid var(--border); font-size:13px;">
                <strong>{{ $p->user?->playerProfile?->full_name ?? $p->user?->name ?? $p->user?->email }}</strong>
                <span class="kpi-sub">• {{ $p->joined_at?->format('d/m/Y H:i') }}</span>
            </div>
        @empty
            <p class="kpi-sub">Nenhum jogador externo inscrito.</p>
        @endforelse
    </div>
</div>

<div class="grid grid-2">
    <div class="card">
        <h2>Marcadores de Golos ({{ $match->goals->count() }})</h2>
        @forelse ($match->goals as $g)
            <div style="display:flex; justify-content:space-between; padding:8px 0; border-bottom:1px solid var(--border); font-size:13px;">
                <span>{{ $g->player?->playerProfile?->full_name ?? 'Jogador #' . $g->player_user_id }}</span>
                <strong>{{ $g->goals_count }} golo(s)</strong>
            </div>
        @empty
            <p class="kpi-sub">Sem marcadores registados.</p>
        @endforelse
    </div>

    <div class="card">
        <h2>Avaliações Pós-Confronto ({{ $match->teamRatings->count() }})</h2>
        @forelse ($match->teamRatings as $r)
            <div style="padding:8px 0; border-bottom:1px solid var(--border); font-size:13px;">
                <strong>★ {{ $r->rating }}/5</strong> — {{ $r->rater?->playerProfile?->full_name ?? $r->rater?->name ?? 'Jogador' }} → <strong>{{ $r->ratedTeam?->name }}</strong>
                @if ($r->comment) <div class="kpi-sub">{{ $r->comment }}</div> @endif
            </div>
        @empty
            <p class="kpi-sub">Ainda sem avaliações neste confronto.</p>
        @endforelse
    </div>
</div>
@endsection
