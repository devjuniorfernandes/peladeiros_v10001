@extends('admin.layouts.app')

@section('title', 'Províncias & Localidades')
@section('heading', 'Gestão de Províncias e Localidades (Angola)')

@section('content')
<div class="card" style="margin-bottom:20px;">
    <h2>Adicionar Nova Localidade</h2>
    <form method="POST" action="{{ route('admin.locations.municipalities.store') }}" class="filters">
        @csrf
        <select name="province_id" required>
            <option value="">Escolher Província...</option>
            @foreach ($provinces as $p)
                <option value="{{ $p->id }}">{{ $p->name }}</option>
            @endforeach
        </select>
        <input type="text" name="name" required placeholder="Nome da localidade / município" style="min-width:240px;">
        <button type="submit" class="btn">+ Adicionar Localidade</button>
    </form>
</div>

<div class="grid grid-2">
    @foreach ($provinces as $p)
        <div class="card">
            <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:10px;">
                <h2 style="margin:0;">{{ $p->name }} <span class="kpi-sub">({{ $p->code }})</span></h2>
                <span class="badge badge-gray">{{ $p->teams_count }} equipas • {{ $p->player_profiles_count }} jog.</span>
            </div>
            <div style="display:flex; flex-wrap:wrap; gap:6px;">
                @foreach ($p->municipalities as $m)
                    <form method="POST" action="{{ route('admin.locations.municipalities.toggle', $m) }}">
                        @csrf
                        <button type="submit" class="badge {{ $m->is_active ? 'badge-green' : 'badge-red' }}" style="border:none; cursor:pointer;" title="Clica para activar/desactivar">
                            {{ $m->name }} {{ $m->is_active ? '✓' : '✕' }}
                        </button>
                    </form>
                @endforeach
            </div>
        </div>
    @endforeach
</div>
@endsection
