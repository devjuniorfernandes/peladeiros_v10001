@extends('admin.layouts.app')

@section('title', 'App & Atualizações')
@section('heading', 'App Mobile — Lojas & Atualizações')

@section('content')
<form method="POST" action="{{ route('admin.app-settings.update') }}">
    @csrf

    <div class="grid grid-2" style="align-items:start;">
        {{-- 1. LINKS DAS LOJAS --}}
        <div class="card">
            <h2 style="margin-bottom:6px;">Links para Baixar a App nas Lojas</h2>
            <p style="font-size:13px; color:var(--muted); margin:0 0 18px;">
                Estes links são usados automaticamente na <strong>Landing Page pública</strong> e no botão
                <strong>"Atualizar Agora"</strong> dentro dos aplicativos Android e iOS.
            </p>

            <div style="display:flex; flex-direction:column; gap:14px;">
                <div>
                    <label for="google_play_url" style="display:block; font-size:13px; font-weight:600; margin-bottom:6px;">
                        Google Play Store (Android)
                    </label>
                    <input
                        id="google_play_url"
                        name="google_play_url"
                        type="url"
                        value="{{ old('google_play_url', $config['google_play_url'] ?? '') }}"
                        placeholder="https://play.google.com/store/apps/details?id=ao.peladeiros.app"
                        style="width:100%; padding:9px 12px; border:1px solid var(--border); border-radius:10px; font-size:14px;"
                    >
                    <div style="font-size:12px; color:var(--muted); margin-top:4px;">
                        Deixa em branco para mostrar "Google Play (Em breve)" na Landing Page.
                    </div>
                </div>

                <div>
                    <label for="app_store_url" style="display:block; font-size:13px; font-weight:600; margin-bottom:6px;">
                        Apple App Store (iOS)
                    </label>
                    <input
                        id="app_store_url"
                        name="app_store_url"
                        type="url"
                        value="{{ old('app_store_url', $config['app_store_url'] ?? '') }}"
                        placeholder="https://apps.apple.com/app/peladeiros/id1234567890"
                        style="width:100%; padding:9px 12px; border:1px solid var(--border); border-radius:10px; font-size:14px;"
                    >
                    <div style="font-size:12px; color:var(--muted); margin-top:4px;">
                        Deixa em branco para mostrar "App Store (Em breve)" na Landing Page.
                    </div>
                </div>
            </div>

            <div style="margin-top:18px; padding:12px 14px; background:var(--bg); border-radius:10px; font-size:12px; color:var(--muted);">
                <strong>Endpoint da App:</strong> <code>GET /api/v1/public/app-config</code>
            </div>
        </div>

        {{-- 2. AVISO DE NOVA ATUALIZAÇÃO NA APP --}}
        <div class="card">
            <div style="display:flex; align-items:center; justify-content:space-between; gap:10px; margin-bottom:6px;">
                <h2 style="margin:0;">Aviso de Nova Atualização na App</h2>
                @if ($config['update_notice']['enabled'])
                    <span class="badge badge-green">Visível nos Aplicativos</span>
                @else
                    <span class="badge badge-gray">Desativado</span>
                @endif
            </div>
            <p style="font-size:13px; color:var(--muted); margin:0 0 18px;">
                Ativa esta opção sempre que publicares uma nova versão nas lojas para notificar todos os utilizadores
                assim que abrirem o aplicativo.
            </p>

            <div style="display:flex; flex-direction:column; gap:14px;">
                <label style="display:flex; align-items:flex-start; gap:10px; padding:12px 14px; border:1px solid var(--border); border-radius:10px; cursor:pointer; background:{{ old('update_notice_enabled', $config['update_notice']['enabled']) ? '#F0F9F1' : '#fff' }};">
                    <input
                        type="checkbox"
                        name="update_notice_enabled"
                        value="1"
                        {{ old('update_notice_enabled', $config['update_notice']['enabled']) ? 'checked' : '' }}
                        style="margin-top:2px; width:18px; height:18px; accent-color:var(--brand);"
                    >
                    <div>
                        <div style="font-size:14px; font-weight:700;">Mostrar aviso de nova atualização nos aplicativos</div>
                        <div style="font-size:12px; color:var(--muted);">
                            Quando desmarcado, nenhuma mensagem de atualização aparece na App Mobile.
                        </div>
                    </div>
                </label>

                <label style="display:flex; align-items:flex-start; gap:10px; padding:12px 14px; border:1px solid var(--border); border-radius:10px; cursor:pointer;">
                    <input
                        type="checkbox"
                        name="update_notice_force"
                        value="1"
                        {{ old('update_notice_force', $config['update_notice']['force']) ? 'checked' : '' }}
                        style="margin-top:2px; width:18px; height:18px; accent-color:var(--amber);"
                    >
                    <div>
                        <div style="font-size:14px; font-weight:600;">Atualização obrigatória (ocultar botão "Mais tarde")</div>
                        <div style="font-size:12px; color:var(--muted);">
                            Usa apenas para atualizações críticas. Se desmarcado, o jogador pode fechar o aviso e continuar a usar a App.
                        </div>
                    </div>
                </label>

                <div>
                    <label for="update_notice_version" style="display:block; font-size:13px; font-weight:600; margin-bottom:6px;">
                        Versão mais recente (opcional)
                    </label>
                    <input
                        id="update_notice_version"
                        name="update_notice_version"
                        type="text"
                        value="{{ old('update_notice_version', $config['update_notice']['latest_version'] ?? '') }}"
                        placeholder="Ex.: 1.2.0"
                        style="width:100%;"
                    >
                </div>

                <div>
                    <label for="update_notice_title" style="display:block; font-size:13px; font-weight:600; margin-bottom:6px;">
                        Título do Aviso
                    </label>
                    <input
                        id="update_notice_title"
                        name="update_notice_title"
                        type="text"
                        value="{{ old('update_notice_title', $config['update_notice']['title']) }}"
                        placeholder="Nova atualização disponível!"
                        style="width:100%;"
                    >
                </div>

                <div>
                    <label for="update_notice_message" style="display:block; font-size:13px; font-weight:600; margin-bottom:6px;">
                        Mensagem do Aviso
                    </label>
                    <textarea
                        id="update_notice_message"
                        name="update_notice_message"
                        rows="3"
                        placeholder="Existe uma nova versão da App Peladeiros com melhorias e novidades."
                        style="width:100%; resize:vertical;"
                    >{{ old('update_notice_message', $config['update_notice']['message']) }}</textarea>
                </div>
            </div>
        </div>
    </div>

    <div style="margin-top:18px; display:flex; justify-content:flex-end;">
        <button type="submit" class="btn" style="padding:11px 22px; font-size:14px;">
            Guardar Configurações
        </button>
    </div>
</form>
@endsection
