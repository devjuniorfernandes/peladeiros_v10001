@extends('admin.layouts.app')

@section('title', 'Campos')
@section('heading', 'Gestão de Campos Oficiais e de Equipas')

@section('content')
<div class="card" style="margin-bottom:20px;">
    <h2>Registar Novo Campo Oficial</h2>
    <form method="POST" action="{{ route('admin.fields.store') }}" class="filters">
        @csrf
        <input type="text" name="name" required placeholder="Nome do campo (ex.: Estádio da Cidadela)" style="min-width:240px;">
        <select name="province_id" id="field-province" required>
            <option value="">Província...</option>
            @foreach ($provinces as $p)
                <option value="{{ $p->id }}">{{ $p->name }}</option>
            @endforeach
        </select>
        <select name="municipality_id" id="field-municipality" required>
            <option value="">Localidade...</option>
        </select>
        <input type="text" name="address" placeholder="Morada / Referência (opcional)">
        <input type="hidden" name="is_verified" value="1">
        <button type="submit" class="btn">+ Adicionar Campo Oficial</button>
    </form>
</div>

<div class="card">
    <form class="filters" method="GET">
        <input type="text" name="q" value="{{ request('q') }}" placeholder="Pesquisar campo..." style="min-width:220px;">
        <select name="province_id">
            <option value="">Todas as províncias</option>
            @foreach ($provinces as $p)
                <option value="{{ $p->id }}" @selected(request('province_id') == $p->id)>{{ $p->name }}</option>
            @endforeach
        </select>
        <select name="official">
            <option value="">Todos os tipos</option>
            <option value="1" @selected(request('official') === '1')>Campos Oficiais</option>
            <option value="0" @selected(request('official') === '0')>Campos de Equipas / Comunitários</option>
        </select>
        <button type="submit" class="btn">Filtrar</button>
        <a href="{{ route('admin.fields.index') }}" class="btn btn-outline">Limpar</a>
    </form>

    <div class="table-wrap">
        <table>
            <thead>
                <tr>
                    <th>Campo</th>
                    <th>Localização</th>
                    <th>Origem / Tipo</th>
                    <th>Acções</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($fields as $field)
                    <tr>
                        <td>
                            <strong>{{ $field->name }}</strong>
                            @if ($field->address)
                                <div class="kpi-sub">{{ $field->address }}</div>
                            @endif
                        </td>
                        <td>{{ $field->municipality?->name }}, {{ $field->province?->name }}</td>
                        <td>
                            @if ($field->is_verified)
                                <span class="badge badge-green">Campo Oficial</span>
                            @elseif ($field->team)
                                <span class="badge badge-blue">Equipa: {{ $field->team->name }}</span>
                            @else
                                <span class="badge badge-gray">Comunitário</span>
                            @endif
                        </td>
                        <td>
                            <div class="actions">
                                <form method="POST" action="{{ route('admin.fields.update', $field) }}" style="display:flex; gap:4px; align-items:center; flex-wrap:wrap;">
                                    @csrf
                                    @method('PUT')
                                    <input type="text" name="name" value="{{ $field->name }}" required style="width:160px; padding:4px 8px; font-size:12px;">
                                    <input type="text" name="address" value="{{ $field->address }}" placeholder="Morada" style="width:130px; padding:4px 8px; font-size:12px;">
                                    <input type="hidden" name="is_verified" value="{{ $field->is_verified ? 1 : 0 }}">
                                    <button type="submit" class="btn btn-sm btn-outline">Guardar</button>
                                </form>
                                <form method="POST" action="{{ route('admin.fields.toggle-official', $field) }}">
                                    @csrf
                                    <button type="submit" class="btn btn-sm {{ $field->is_verified ? 'btn-outline' : '' }}">
                                        {{ $field->is_verified ? 'Remover Oficial' : 'Tornar Oficial' }}
                                    </button>
                                </form>
                                <form method="POST" action="{{ route('admin.fields.destroy', $field) }}" onsubmit="return confirm('Eliminar este campo?')">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit" class="btn btn-sm btn-danger">Eliminar</button>
                                </form>
                            </div>
                        </td>
                    </tr>
                @empty
                    <tr><td colspan="4" class="kpi-sub">Nenhum campo encontrado.</td></tr>
                @endforelse
            </tbody>
        </table>
    </div>
    <div class="pagination">
        <span>Página {{ $fields->currentPage() }} de {{ $fields->lastPage() }} ({{ $fields->total() }} registos)</span>
        @if ($fields->previousPageUrl()) <a href="{{ $fields->previousPageUrl() }}">← Anterior</a> @endif
        @if ($fields->nextPageUrl()) <a href="{{ $fields->nextPageUrl() }}">Seguinte →</a> @endif
    </div>
</div>

<script>
    const provinceMuns = @json($provinces->mapWithKeys(fn ($p) => [$p->id => $p->municipalities->map(fn ($m) => ['id' => $m->id, 'name' => $m->name])]));
    const provSelect = document.getElementById('field-province');
    const munSelect = document.getElementById('field-municipality');
    provSelect.addEventListener('change', () => {
        const list = provinceMuns[provSelect.value] || [];
        munSelect.innerHTML = '<option value="">Localidade...</option>' + list.map(m => `<option value="${m.id}">${m.name}</option>`).join('');
    });
</script>
@endsection
