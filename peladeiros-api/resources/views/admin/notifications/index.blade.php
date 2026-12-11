@extends('admin.layouts.app')

@section('title', 'Comunicados Push')
@section('heading', 'Enviar Comunicado / Notificação Global')

@section('content')
<div class="card" style="max-width:640px;">
    <h2>Nova Notificação para a Comunidade</h2>
    <p class="kpi-sub" style="margin-bottom:16px;">
        A mensagem é entregue na aba Notificações da app e enviada por Push (FCM) para os dispositivos registados.
    </p>
    <form method="POST" action="{{ route('admin.notifications.broadcast') }}" style="display:flex; flex-direction:column; gap:14px;">
        @csrf
        <div>
            <label style="display:block; font-size:13px; font-weight:600; margin-bottom:6px;">Público-alvo</label>
            <select name="province_id" style="width:100%;">
                <option value="">Todos os utilizadores activos (Angola inteira)</option>
                @foreach ($provinces as $p)
                    <option value="{{ $p->id }}">Apenas província: {{ $p->name }}</option>
                @endforeach
            </select>
        </div>
        <div>
            <label style="display:block; font-size:13px; font-weight:600; margin-bottom:6px;">Título</label>
            <input type="text" name="title" required maxlength="120" placeholder="Ex.: Torneio Comunitário de Luanda" style="width:100%;">
        </div>
        <div>
            <label style="display:block; font-size:13px; font-weight:600; margin-bottom:6px;">Mensagem</label>
            <textarea name="body" rows="4" required maxlength="400" placeholder="Escreve o comunicado para os jogadores e administradores de equipas..." style="width:100%;"></textarea>
        </div>
        <div>
            <button type="submit" class="btn">Enviar Comunicado</button>
        </div>
    </form>
</div>
@endsection
