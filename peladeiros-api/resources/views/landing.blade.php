<!DOCTYPE html>
<html lang="pt-AO">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Peladeiros — A Comunidade Digital de Futebol Amador em Angola</title>
    <link rel="icon" type="image/png" href="/images/peladeiros-icon.png">
    <link rel="shortcut icon" type="image/png" href="/images/peladeiros-icon.png">
    <link rel="apple-touch-icon" href="/images/peladeiros-icon.png">
    <meta name="description"
        content="Organiza equipas, marca confrontos, confirma presenças e encontra vagas abertas de futebol amador em toda Angola.">
    <style>
        :root {
            --brand: #087F14;
            --brand-bright: #16A34A;
            --brand-dark: #055A0E;
            --brand-soft: #E6F6E8;
            --lime: #D9F99D;
            --bg: #EEF2EE;
            --surface: #FFFFFF;
            --dark: #0A120C;
            --dark-card: #121D15;
            --text: #0F1711;
            --muted: #5A6A5E;
            --border: #E0E6E1;
            --amber: #F59E0B;
            --radius-xl: 28px;
            --radius-lg: 20px;
            --radius-md: 14px;
        }

        * {
            box-sizing: border-box;
        }

        html {
            scroll-behavior: smooth;
        }

        body {
            margin: 0;
            font-family: -apple-system, BlinkMacSystemFont, "Plus Jakarta Sans", "Segoe UI", Roboto, sans-serif;
            background: var(--bg);
            color: var(--text);
            -webkit-font-smoothing: antialiased;
        }

        .page {
            max-width: 1180px;
            margin: 0 auto;
            padding: 18px 18px 0;
            display: flex;
            flex-direction: column;
            gap: 22px;
        }

        /* ── HERO SECTION ─────────────────────────────────────────────── */
        .hero {
            position: relative;
            border-radius: var(--radius-xl);
            overflow: hidden;
            min-height: 560px;
            background:
                linear-gradient(180deg, rgba(4, 24, 9, 0.62) 0%, rgba(5, 34, 12, 0.28) 46%, rgba(4, 24, 9, 0.68) 100%),
                url('/images/landing/hero-pitch.jpg') center 62% / cover no-repeat;
            color: #fff;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            padding: 22px 28px 0;
            isolation: isolate;
        }

        .hero-nav {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 16px;
            position: relative;
            z-index: 3;
        }

        .nav-brand {
            display: inline-flex;
            align-items: center;
            gap: 10px;
            color: #fff;
            text-decoration: none;
            font-weight: 800;
            font-size: 16px;
            letter-spacing: -0.02em;
        }

        .nav-brand img {
            width: 32px;
            height: 32px;
            border-radius: 9px;
            background: #fff;
            padding: 2px;
        }

        .nav-links {
            display: flex;
            align-items: center;
            gap: 6px;
            background: rgba(255, 255, 255, 0.12);
            backdrop-filter: blur(10px);
            padding: 5px;
            border-radius: 999px;
            border: 1px solid rgba(255, 255, 255, 0.16);
        }

        .nav-links a {
            color: rgba(255, 255, 255, 0.9);
            text-decoration: none;
            font-size: 13px;
            font-weight: 600;
            padding: 6px 14px;
            border-radius: 999px;
            transition: background 0.18s;
        }

        .nav-links a:hover,
        .nav-links a.active {
            background: rgba(255, 255, 255, 0.22);
            color: #fff;
        }

        .nav-cta {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            background: #fff;
            color: var(--dark);
            text-decoration: none;
            font-size: 13px;
            font-weight: 700;
            padding: 9px 16px;
            border-radius: 999px;
            transition: transform 0.15s;
        }

        .nav-cta:hover {
            transform: translateY(-1px);
        }

        .hero-middle {
            display: grid;
            grid-template-columns: 1fr 1fr;
            align-items: center;
            position: relative;
            z-index: 2;
            padding: 36px 0 18px;
        }

        .hero-tagline {
            max-width: 320px;
            padding-left: 20px;
        }

        .hero-tagline p {
            margin: 0 0 12px;
            font-size: 20px;
            line-height: 1.3;
            font-weight: 500;
            color: rgba(255, 255, 255, 0.94);
        }

        .hero-dot-row {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            font-size: 12px;
            font-weight: 600;
            background: rgba(0, 0, 0, 0.26);
            padding: 6px 12px;
            border-radius: 999px;
            color: var(--lime);
        }

        .hero-dot {
            width: 8px;
            height: 8px;
            border-radius: 50%;
            background: var(--lime);
            box-shadow: 0 0 10px var(--lime);
        }

        /* Sculpted Editorial Football matching Granger's basketball placement */
        .hero-ball-wrap {
            display: flex;
            justify-content: center;
            position: relative;
        }

        .hero-ball {
            width: 290px;
            height: 290px;
            filter: drop-shadow(-38px 30px 26px rgba(3, 25, 9, 0.58));
            transform: rotate(-14deg);
            transition: transform 0.4s ease;
        }

        .hero:hover .hero-ball {
            transform: rotate(-6deg) scale(1.03);
        }

        .hero-wordmark {
            font-size: clamp(54px, 13.4vw, 174px);
            font-weight: 800;
            letter-spacing: -0.055em;
            line-height: 0.82;
            text-align: center;
            color: rgba(255, 255, 255, 0.96);
            user-select: none;
            margin: 0 -10px -8px;
            position: relative;
            z-index: 1;
        }

        /* ── SHARED UI PRIMITIVES ─────────────────────────────────────── */
        .bento-card {
            background: var(--surface);
            border-radius: var(--radius-xl);
            padding: 28px;
            border: 1px solid var(--border);
        }

        .eyebrow {
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.08em;
            color: var(--muted);
            margin-bottom: 10px;
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }

        .heading-lg {
            margin: 0;
            font-size: clamp(26px, 3.4vw, 38px);
            font-weight: 700;
            line-height: 1.12;
            letter-spacing: -0.03em;
        }

        .inline-pill-icon {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 44px;
            height: 28px;
            border-radius: 999px;
            background: var(--brand-soft);
            color: var(--brand);
            vertical-align: middle;
            margin: 0 4px;
            font-size: 16px;
        }

        .pill {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 5px 12px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 600;
            background: var(--bg);
            color: var(--text);
        }

        .pill-green {
            background: var(--brand-soft);
            color: var(--brand-dark);
        }

        .pill-dark {
            background: var(--dark);
            color: #fff;
        }

        .btn-pill {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 11px 20px;
            border-radius: 999px;
            font-size: 13px;
            font-weight: 700;
            text-decoration: none;
            background: var(--dark);
            color: #fff;
            border: none;
            cursor: pointer;
            transition: background 0.15s, transform 0.15s;
        }

        .btn-pill:hover {
            background: var(--brand);
            transform: translateY(-1px);
        }

        .btn-circle {
            width: 46px;
            height: 46px;
            border-radius: 50%;
            border: none;
            display: inline-grid;
            place-items: center;
            cursor: pointer;
            font-size: 18px;
            font-weight: 700;
            background: var(--brand);
            color: #fff;
            text-decoration: none;
            transition: transform 0.15s, background 0.15s;
        }

        .btn-circle:hover {
            background: var(--brand-dark);
            transform: scale(1.06);
        }

        .btn-circle-outline {
            background: var(--surface);
            color: var(--text);
            border: 1px solid var(--border);
        }

        /* ── SECTION 2: EXPLORE SPLIT ─────────────────────────────────── */
        .split-2 {
            display: grid;
            grid-template-columns: 0.95fr 1.25fr;
            gap: 20px;
            align-items: stretch;
        }

        .feature-list {
            margin-top: 22px;
            display: flex;
            flex-direction: column;
            gap: 10px;
        }

        .feature-item {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: var(--radius-md);
            padding: 14px 16px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            text-decoration: none;
            color: var(--text);
            transition: border-color 0.15s;
        }

        .feature-item:hover {
            border-color: var(--brand);
        }

        .feature-item strong {
            display: block;
            font-size: 14px;
        }

        .feature-item span {
            font-size: 12px;
            color: var(--muted);
        }

        .highlight-bento {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 18px;
            align-items: stretch;
        }

        .pitch-visual-card {
            border-radius: var(--radius-lg);
            padding: 18px;
            color: #fff;
            position: relative;
            overflow: hidden;
            min-height: 260px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            background:
                radial-gradient(circle at 80% 20%, rgba(217, 249, 157, 0.28), transparent 45%),
                linear-gradient(160deg, #064E18 0%, #087F14 55%, #0F9D24 100%);
        }

        .pitch-visual-card::after {
            content: "";
            position: absolute;
            inset: 14px;
            border: 1.5px solid rgba(255, 255, 255, 0.25);
            border-radius: 12px;
            pointer-events: none;
        }

        .floating-mini-card {
            background: rgba(255, 255, 255, 0.96);
            color: var(--text);
            border-radius: 14px;
            padding: 12px 14px;
            position: relative;
            z-index: 2;
            box-shadow: 0 12px 24px rgba(0, 0, 0, 0.16);
        }

        /* ── SECTION 3: ELEVATE CAROUSEL ──────────────────────────────── */
        .elevate-grid {
            display: grid;
            grid-template-columns: 0.75fr 1.25fr;
            gap: 18px;
            margin-top: 26px;
            align-items: stretch;
        }

        .index-num {
            font-size: 46px;
            font-weight: 800;
            letter-spacing: -0.04em;
            line-height: 1;
            font-variant-numeric: tabular-nums;
        }

        .index-total {
            font-size: 16px;
            color: var(--muted);
            font-weight: 600;
        }

        .dark-feature-card {
            background: var(--dark);
            color: #fff;
            border-radius: var(--radius-lg);
            padding: 34px 36px;
            display: flex;
            flex-direction: column;
            justify-content: center;
            gap: 12px;
            min-height: 230px;
        }

        .dark-feature-card h3 {
            margin: 0;
            font-size: 13px;
            font-weight: 700;
            letter-spacing: 0.06em;
            text-transform: uppercase;
            color: var(--lime);
        }

        .dark-feature-card p {
            margin: 0;
            font-size: clamp(20px, 2.2vw, 25px);
            line-height: 1.4;
            font-weight: 600;
            letter-spacing: -0.02em;
            max-width: 560px;
            color: rgba(255, 255, 255, 0.96);
        }

        /* ── SECTION 4: ACTIVITY & LIVE STATS ─────────────────────────── */
        .stats-photo-card {
            border-radius: var(--radius-xl);
            padding: 28px;
            min-height: 360px;
            display: grid;
            place-items: center;
            background:
                radial-gradient(circle at 20% 20%, rgba(217, 249, 157, 0.35), transparent 45%),
                linear-gradient(145deg, #0D5E24 0%, #093C18 100%);
            position: relative;
            overflow: hidden;
        }

        .metrics-glass {
            background: rgba(255, 255, 255, 0.97);
            border-radius: 22px;
            padding: 22px;
            width: 100%;
            max-width: 340px;
            box-shadow: 0 24px 48px rgba(0, 0, 0, 0.25);
        }

        .metrics-big {
            font-size: 38px;
            font-weight: 800;
            letter-spacing: -0.04em;
            font-variant-numeric: tabular-nums;
            margin: 6px 0;
        }

        .metrics-row {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 8px;
            margin-top: 14px;
            padding-top: 14px;
            border-top: 1px solid var(--border);
            text-align: center;
        }

        .metrics-row strong {
            display: block;
            font-size: 16px;
            font-variant-numeric: tabular-nums;
        }

        .metrics-row span {
            font-size: 11px;
            color: var(--muted);
        }

        /* ── SECTION 5: DARK VAGAS / OPPORTUNITIES ────────────────────── */
        .dark-section {
            background: var(--dark);
            color: #fff;
            border-radius: var(--radius-xl);
            padding: 36px 30px;
        }

        .dark-header {
            margin-bottom: 24px;
        }

        .dark-header .heading-lg {
            max-width: 620px;
        }

        .vagas-list {
            display: flex;
            flex-direction: column;
            gap: 8px;
        }

        .vaga-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 16px;
            padding: 18px 20px;
            border-radius: 16px;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
            cursor: pointer;
            transition: background 0.2s, transform 0.15s;
        }

        .vaga-row:hover,
        .vaga-row.active {
            background: var(--brand);
            border-bottom-color: transparent;
            transform: translateX(4px);
        }

        .vaga-title {
            font-size: 17px;
            font-weight: 700;
        }

        .vaga-meta {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            margin-top: 6px;
            font-size: 12px;
            color: rgba(255, 255, 255, 0.78);
        }

        .vaga-row.active .vaga-meta {
            color: rgba(255, 255, 255, 0.96);
        }

        /* ── SECTION 6: TESTIMONIAL & CTA CARD ────────────────────────── */
        .testimonial-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
        }

        .quote-text {
            font-size: 20px;
            line-height: 1.45;
            font-weight: 600;
            letter-spacing: -0.02em;
            margin: 14px 0 18px;
        }

        .stars {
            color: var(--amber);
            font-size: 16px;
            letter-spacing: 2px;
        }

        .cta-sky-card {
            border-radius: var(--radius-xl);
            padding: 28px;
            color: #fff;
            min-height: 300px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            background:
                radial-gradient(circle at 75% 25%, rgba(217, 249, 157, 0.35), transparent 42%),
                linear-gradient(155deg, #0A6F22 0%, #087F14 50%, #054A14 100%);
        }

        /* ── SECTION 7: FOOTER + OVERSIZED WORDMARK ───────────────────── */
        .footer-card {
            background: var(--surface);
            border-radius: var(--radius-xl) var(--radius-xl) 0 0;
            padding: 34px 30px 18px;
            border: 1px solid var(--border);
            border-bottom: none;
            overflow: hidden;
        }

        .footer-top {
            display: grid;
            grid-template-columns: 1.4fr 1fr 1fr;
            gap: 24px;
            padding-bottom: 28px;
            border-bottom: 1px solid var(--border);
        }

        .footer-links {
            display: flex;
            flex-direction: column;
            gap: 8px;
        }

        .footer-links a {
            color: var(--muted);
            text-decoration: none;
            font-size: 13px;
            font-weight: 600;
        }

        .footer-links a:hover {
            color: var(--brand);
        }

        .footer-wordmark {
            font-size: clamp(54px, 13.5vw, 176px);
            font-weight: 800;
            letter-spacing: -0.055em;
            line-height: 0.84;
            text-align: center;
            color: var(--dark);
            margin: 18px -10px 0;
            user-select: none;
        }

        .footer-bottom {
            display: flex;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 10px;
            padding-top: 14px;
            font-size: 12px;
            color: var(--muted);
        }

        @media (max-width: 860px) {

            .hero-middle,
            .split-2,
            .highlight-bento,
            .elevate-grid,
            .dark-header,
            .testimonial-grid,
            .footer-top {
                grid-template-columns: 1fr;
            }

            .nav-links {
                display: none;
            }

            .hero-tagline {
                padding-left: 0;
            }

            .hero-ball {
                width: 210px;
                height: 210px;
            }
        }
    </style>
</head>

<body>
    <div class="page">

        {{-- ── 1. HERO BANNER ─────────────────────────────────────────────── --}}
        <section class="hero">
            <header class="hero-nav">
                <a href="{{ route('landing') }}" class="nav-brand">
                    <img src="/images/landing/peladeiros-icon.png" alt="Peladeiros">
                    <span>Peladeiros</span>
                </a>
                <nav class="nav-links" aria-label="Navegação principal">
                    <a href="#funcionalidades" class="active">Funcionalidades</a>
                    <a href="#estatisticas">Estatísticas</a>
                    <a href="#vagas">Vagas Abertas</a>
                    <a href="#comunidade">Comunidade</a>
                </nav>
                <a href="#baixar" class="nav-cta">Baixar App →</a>
            </header>

            <div
                style="flex:1; display:flex; align-items:center; justify-content:center; text-align:center; padding:32px 16px; position:relative; z-index:2;">
                <h1
                    style="margin:0; font-size:clamp(40px, 5.8vw, 72px); font-weight:800; letter-spacing:-0.035em; line-height:1.06; color:#fff; text-shadow:0 8px 28px rgba(0,0,0,0.48);">
                    Junta os seus amigos.<br>E entra em campo.
                </h1>
            </div>
        </section>

        {{-- ── 2. HOW TO USE THE APP (BENTO) ──────────────────────────────── --}}
        <section id="funcionalidades" class="split-2">
            <div class="bento-card" style="display:flex; flex-direction:column; justify-content:space-between;">
                <div>
                    <div class="eyebrow">COMO UTILIZAR A APP</div>
                    <h2 class="heading-lg">
                        Começa a jogar em 3 passos simples.
                    </h2>
                    <div style="display:flex; gap:8px; flex-wrap:wrap; margin-top:14px;">
                        <span class="pill pill-green">Rápido</span>
                        <span class="pill">Gratuito</span>
                        <span class="pill">Fair-Play ★</span>
                    </div>
                </div>

                <div class="feature-list">
                    <a href="#baixar" class="feature-item">
                        <div>
                            <strong>1. Cria a tua conta e define a tua zona</strong>
                            <span>Escolhe a tua posição, Província e Localidade para ver jogos perto de ti.</span>
                        </div>
                        <span>→</span>
                    </a>
                    <a href="#vagas" class="feature-item">
                        <div>
                            <strong>2. Entra numa equipa, cria a tua ou vai às Vagas</strong>
                            <span>Pede adesão a equipas, administra a tua ou entra em jogos abertos.</span>
                        </div>
                        <span>→</span>
                    </a>
                    <a href="#estatisticas" class="feature-item">
                        <div>
                            <strong>3. Confirma presença, joga e avalia o Fair-Play</strong>
                            <span>Clica em "Vou jogar", regista o placar oficial e avalia a equipa adversária.</span>
                        </div>
                        <span>→</span>
                    </a>
                </div>
            </div>

            <div class="bento-card highlight-bento">
                <div style="display:flex; flex-direction:column; justify-content:space-between; gap:16px;">
                    <div>
                        <span class="pill pill-green">EM MENOS DE 2 MINUTOS</span>
                        <p style="color:var(--muted); font-size:14px; line-height:1.55; margin-top:14px;">
                            Define a tua localidade no ecrã inicial para descobrir equipas e jogos abertos da tua zona.
                            Se criares uma equipa, és logo o Administrador e podes marcar confrontos e abrir vagas
                            quando faltarem jogadores.
                        </p>
                    </div>
                    <div>
                        <h3 style="margin:0 0 12px; font-size:22px; letter-spacing:-0.02em;">Tudo organizado no teu
                            telemóvel</h3>
                        <a href="#baixar" class="btn-pill">Começar Agora →</a>
                    </div>
                </div>

                <div class="pitch-visual-card">
                    <div style="display:flex; justify-content:space-between; position:relative; z-index:2;">
                        <span class="pill" style="background:rgba(255,255,255,0.2); color:#fff;">Angola • 18
                            Províncias</span>
                        <span class="pill" style="background:var(--lime); color:var(--dark);">★ Fair-Play</span>
                    </div>
                    <div class="floating-mini-card">
                        <div style="font-size:11px; color:var(--muted); font-weight:700;">COMUNIDADE EM TEMPO REAL</div>
                        <div style="font-size:24px; font-weight:800; margin:2px 0; font-variant-numeric:tabular-nums;">
                            <span id="hero-teams-count">{{ $metrics['teams'] }}</span> Equipas
                        </div>
                        <div style="font-size:12px; color:var(--brand); font-weight:600;">
                            <span id="hero-players-count">{{ $metrics['players'] }}</span> jogadores • <span
                                id="hero-fields-count">{{ $metrics['fields'] }}</span> campos
                        </div>
                    </div>
                </div>
            </div>
        </section>

        {{-- ── 3. ELEVATE CAROUSEL CARD ───────────────────────────────────── --}}
        <section class="bento-card">
            <div>
                <h2 class="heading-lg" style="max-width:620px;">
                    Eleva a tua experiência com recursos feitos para o campo.
                </h2>
            </div>

            <div class="elevate-grid">
                <div
                    style="display:flex; flex-direction:column; justify-content:space-between; gap:20px; padding:6px 0;">
                    <div>
                        <div class="index-num"><span id="slide-idx">01</span> <span class="index-total">/ 04</span>
                        </div>
                        <div id="slide-label"
                            style="margin-top:14px; font-size:18px; font-weight:700; letter-spacing:-0.02em;">Gestão de
                            Plantel
                        </div>
                        <div id="slide-sub"
                            style="font-size:14px; line-height:1.5; color:var(--muted); margin-top:6px; max-width:260px;">
                            Administradores, camisolas e convites num só lugar.</div>
                    </div>
                    <div style="display:flex; gap:10px;">
                        <button type="button" class="btn-circle btn-circle-outline" id="prev-slide"
                            aria-label="Anterior">←</button>
                        <button type="button" class="btn-circle" id="next-slide" aria-label="Seguinte">→</button>
                    </div>
                </div>

                <div class="dark-feature-card">
                    <h3 id="slide-kicker">Gestão de Plantel</h3>
                    <p id="slide-quote">
                        Qualquer jogador pode criar a sua própria equipa, gerir o plantel e marcar jogos com total
                        controlo.
                    </p>
                </div>
            </div>
        </section>

        {{-- ── 4. LIVE STATS (SINGLE CLEAN CARD) ──────────────────────────── --}}
        <section id="estatisticas" class="bento-card">
            <div style="display:flex; justify-content:space-between; align-items:flex-start; flex-wrap:wrap; gap:14px;">
                <div>
                    <div class="eyebrow">DESEMPENHO &amp; PRESENÇAS</div>
                    <h2 class="heading-lg">Aqui encontras estatísticas reais.</h2>
                    <p style="margin:10px 0 0; max-width:600px; font-size:15px; line-height:1.55; color:var(--muted);">
                        Acompanha em tempo real o crescimento da comunidade Peladeiros em Angola — cada equipa criada,
                        jogador registado e partida marcada reflecte-se aqui de imediato.
                    </p>
                </div>
            </div>

            <div
                style="display:grid; grid-template-columns:repeat(auto-fit, minmax(180px, 1fr)); gap:16px; margin-top:28px; padding-top:24px; border-top:1px solid var(--border);">
                <div>
                    <div class="metrics-big" id="live-teams" style="color:var(--brand); margin:0;">
                        {{ $metrics['teams'] }}</div>
                    <div style="font-size:14px; font-weight:700; margin-top:4px;">Equipas cadastradas</div>
                    <div style="font-size:12px; color:var(--muted);">Oficiais e criadas por jogadores</div>
                </div>
                <div>
                    <div class="metrics-big" id="live-players" style="color:var(--brand); margin:0;">
                        {{ $metrics['players'] }}</div>
                    <div style="font-size:14px; font-weight:700; margin-top:4px;">Jogadores registados</div>
                    <div style="font-size:12px; color:var(--muted);">Perfis activos em campo</div>
                </div>
                <div>
                    <div class="metrics-big" id="live-matches-total" style="color:var(--brand); margin:0;">
                        {{ $metrics['matches_total'] }}</div>
                    <div style="font-size:14px; font-weight:700; margin-top:4px;">Partidas registadas</div>
                    <div style="font-size:12px; color:var(--muted);"><span
                            id="live-matches-realized">{{ $metrics['matches_realized'] }}</span> concluídas • <span
                            id="live-open-matches">{{ $metrics['open_matches'] }}</span> vagas abertas</div>
                </div>
                <div>
                    <div class="metrics-big" id="live-fields" style="color:var(--brand); margin:0;">
                        {{ $metrics['fields'] }}</div>
                    <div style="font-size:14px; font-weight:700; margin-top:4px;">Campos registados</div>
                    <div style="font-size:12px; color:var(--muted);">Oficiais e campos de equipas</div>
                </div>
            </div>
        </section>

        {{-- ── 5. DARK SECTION: JOGOS & RESULTADOS POR LOCALIDADE ─────────── --}}
        <section id="vagas" class="dark-section">
            <div class="dark-header">
                <h2 class="heading-lg" style="color:#fff;">
                    Escolhe a tua zona e acompanha<br>os próximos jogos e resultados.
                </h2>
            </div>

            <div
                style="display:flex; flex-wrap:wrap; gap:10px; align-items:center; justify-content:space-between; margin-bottom:22px;">
                <div style="display:flex; flex-wrap:wrap; gap:10px; align-items:center;">
                    <select id="landing-province" aria-label="Escolher Província"
                        style="background:#142117; color:#fff; border:1px solid rgba(255,255,255,0.18); border-radius:12px; padding:10px 14px; font-size:13px; font-weight:600; min-width:190px;">
                        <option value="">Todas as províncias</option>
                        @foreach ($provinces as $p)
                            <option value="{{ $p->id }}">{{ $p->name }}</option>
                        @endforeach
                    </select>
                    <select id="landing-municipality" aria-label="Escolher Localidade" disabled
                        style="background:#142117; color:rgba(255,255,255,0.7); border:1px solid rgba(255,255,255,0.14); border-radius:12px; padding:10px 14px; font-size:13px; font-weight:600; min-width:200px;">
                        <option value="">Todas as localidades</option>
                    </select>
                </div>

                <div
                    style="display:inline-flex; background:rgba(255,255,255,0.08); padding:4px; border-radius:999px; gap:4px;">
                    <button type="button" id="tab-upcoming" class="btn-pill"
                        style="background:var(--brand); color:#fff; padding:8px 16px;">
                        Próximos Jogos
                    </button>
                    <button type="button" id="tab-results" class="btn-pill"
                        style="background:transparent; color:rgba(255,255,255,0.8); padding:8px 16px;">
                        Resultados
                    </button>
                </div>
            </div>

            <div class="vagas-list" id="landing-matches-list">
                <div style="padding:24px; text-align:center; color:rgba(255,255,255,0.68); font-size:14px;">
                    A carregar jogos...
                </div>
            </div>
        </section>

        {{-- ── 6. TESTIMONIALS & CTA ──────────────────────────────────────── --}}
        <section id="comunidade">
            <div
                style="display:flex; justify-content:space-between; align-items:flex-end; flex-wrap:wrap; gap:12px; margin-bottom:16px; padding:0 6px;">
                <h2 class="heading-lg">
                    O que os peladeiros dizem agora
                </h2>
            </div>

            <div class="testimonial-grid">
                <div class="bento-card" style="display:flex; flex-direction:column; justify-content:space-between;">
                    <div>
                        <div class="eyebrow">DEPOIMENTO</div>
                        <p class="quote-text">
                            "Antes perdíamos horas nos grupos a confirmar quem ia jogar. Com o Peladeiros marcamos o
                            jogo, todos clicam em 'Vou jogar' e se faltar gente abrimos vagas na hora."
                        </p>
                        <div class="stars">★★★★★ <span
                                style="color:var(--text); font-weight:700; font-size:13px; letter-spacing:0;">5.0</span>
                        </div>
                    </div>
                    <div style="margin-top:24px;">
                        <strong style="display:block; font-size:15px;">Mateus Domingos</strong>
                        <span style="font-size:12px; color:var(--muted);">Administrador • Talatona FC, Luanda</span>
                    </div>
                </div>

                <div id="baixar" class="cta-sky-card">
                    <div style="display:flex; gap:8px; flex-wrap:wrap;">
                        <span class="pill" style="background:rgba(255,255,255,0.2); color:#fff;">Android &amp;
                            iOS</span>
                        <span class="pill" style="background:rgba(255,255,255,0.2); color:#fff;">Grátis para
                            Sempre</span>
                    </div>
                    <div>
                        <h3 style="margin:0 0 8px; font-size:34px; line-height:1.05; letter-spacing:-0.03em;">Entra em
                            Campo Hoje</h3>
                        <p style="margin:0 0 18px; font-size:14px; opacity:0.92; max-width:340px;">
                            Cria o teu perfil de jogador ou regista a tua equipa e descobre peladas na tua localidade.
                        </p>
                        @php
                            $googlePlayUrl = $appConfig['google_play_url'] ?? null;
                            $appStoreUrl = $appConfig['app_store_url'] ?? null;
                        @endphp
                        <div style="display:flex; gap:10px; flex-wrap:wrap; align-items:center;">
                            @if ($googlePlayUrl)
                                <a href="{{ $googlePlayUrl }}" target="_blank" rel="noopener noreferrer" class="btn-pill"
                                    style="background:#fff; color:var(--dark);">Baixar no Google Play</a>
                            @else
                                <a href="#funcionalidades" class="btn-pill"
                                    style="background:#fff; color:var(--dark); opacity:0.85;">Google Play (Em breve)</a>
                            @endif

                            @if ($appStoreUrl)
                                <a href="{{ $appStoreUrl }}" target="_blank" rel="noopener noreferrer" class="btn-pill"
                                    style="background:rgba(0,0,0,0.45); color:#fff;">Baixar na App Store</a>
                            @else
                                <a href="#funcionalidades" class="btn-pill"
                                    style="background:rgba(0,0,0,0.32); color:#fff; opacity:0.85;">App Store (Em breve)</a>
                            @endif
                        </div>
                    </div>
                </div>
            </div>
        </section>

        {{-- ── 7. FOOTER + OVERSIZED WORDMARK ─────────────────────────────── --}}
        <footer class="footer-card">
            <div class="footer-top">
                <div>
                    <h3
                        style="margin:0 0 10px; font-size:24px; line-height:1.2; letter-spacing:-0.02em; max-width:360px;">
                        Estamos a construir o futuro do futebol amador em Angola.
                    </h3>
                    <div style="display:flex; gap:8px; flex-wrap:wrap; margin-top:14px;">
                        <span class="pill pill-green">Luanda</span>
                        <span class="pill">Benguela</span>
                        <span class="pill">Huambo</span>
                        <span class="pill">+15 Províncias</span>
                    </div>
                </div>

                <div class="footer-links">
                    <div class="eyebrow">PLATAFORMA</div>
                    <a href="#funcionalidades">Funcionalidades</a>
                    <a href="#estatisticas">Estatísticas</a>
                    <a href="#vagas">Vagas Abertas</a>
                    <a href="#baixar">Baixar Aplicação</a>
                </div>

                <div class="footer-links">
                    <div class="eyebrow">GESTÃO &amp; CONTACTO</div>
                    <a href="{{ route('admin.login') }}">Painel Backoffice (Admin)</a>
                    <a href="/api/v1/health">Estado da API</a>
                    <span style="font-size:13px; color:var(--muted);">suporte@peladeiros.ao</span>
                </div>
            </div>

            <div class="footer-wordmark">Peladeiros</div>

            <div class="footer-bottom">
                <span>© {{ date('Y') }} Peladeiros Angola. Todos os direitos reservados.</span>
                <span>Feito para a comunidade de futebol amador 🇦🇴</span>
            </div>
        </footer>

    </div>

    <script>
        const slides = [{
                idx: '01',
                label: 'Gestão de Plantel',
                sub: 'Administradores, camisolas e convites.',
                quote: 'Qualquer jogador pode criar a sua própria equipa, gerir o plantel e marcar jogos oficiais com total controlo.',
                tag: 'Modo Administrador',
            },
            {
                idx: '02',
                label: 'Vagas Abertas',
                sub: 'Jogos abertos na tua localidade.',
                quote: 'Faltam jogadores para completar a pelada? Liga as Vagas Abertas e recebe jogadores da tua zona em segundos.',
                tag: 'Descobrir > Vagas',
            },
            {
                idx: '03',
                label: 'Confirmação de Presença',
                sub: 'Vou jogar / Não posso em 1 toque.',
                quote: 'Acaba com a dúvida antes do apito inicial. Todos os membros confirmam presença diretamente no confronto.',
                tag: 'Jogos Confirmados',
            },
            {
                idx: '04',
                label: 'Resultados & Fair-Play',
                sub: 'Placar bilateral e avaliação por estrelas.',
                quote: 'Os resultados só contam para as estatísticas depois de confirmados pelas duas equipas, com avaliação pós-jogo.',
                tag: 'Estatísticas Reais',
            },
        ];
        let currentSlide = 0;

        function renderSlide() {
            const s = slides[currentSlide];
            document.getElementById('slide-idx').textContent = s.idx;
            document.getElementById('slide-label').textContent = s.label;
            document.getElementById('slide-sub').textContent = s.sub;
            document.getElementById('slide-kicker').textContent = s.label;
            document.getElementById('slide-quote').textContent = s.quote;
        }

        document.getElementById('prev-slide').addEventListener('click', () => {
            currentSlide = (currentSlide - 1 + slides.length) % slides.length;
            renderSlide();
        });
        document.getElementById('next-slide').addEventListener('click', () => {
            currentSlide = (currentSlide + 1) % slides.length;
            renderSlide();
        });

        function selectVaga(el) {
            document.querySelectorAll('.vaga-row').forEach(r => r.classList.remove('active'));
            el.classList.add('active');
        }

        // ── Public Matches & Results Explorer by Province / Locality ──────
        const landingProvinceMuns = @json($provinces->mapWithKeys(fn($p) => [$p->id => $p->municipalities->map(fn($m) => ['id' => $m->id, 'name' => $m->name])]));
        const lpSelect = document.getElementById('landing-province');
        const lmSelect = document.getElementById('landing-municipality');
        const tabUpcoming = document.getElementById('tab-upcoming');
        const tabResults = document.getElementById('tab-results');
        const matchesListEl = document.getElementById('landing-matches-list');
        let currentMatchType = 'upcoming';

        function escapeHtml(str) {
            return String(str ?? '').replace(/[&<>"']/g, c => ({
                '&': '&amp;',
                '<': '&lt;',
                '>': '&gt;',
                '"': '&quot;',
                "'": '&#39;'
            } [c]));
        }

        async function loadLandingMatches() {
            const params = new URLSearchParams({
                type: currentMatchType
            });
            if (lpSelect.value) params.set('province_id', lpSelect.value);
            if (lmSelect.value) params.set('municipality_id', lmSelect.value);

            matchesListEl.innerHTML =
                '<div style="padding:24px; text-align:center; color:rgba(255,255,255,0.68); font-size:14px;">A carregar...</div>';

            try {
                const res = await fetch(`/api/v1/public/matches?${params.toString()}`, {
                    headers: {
                        'Accept': 'application/json'
                    }
                });
                const json = await res.json();
                const items = Array.isArray(json.data) ? json.data : [];

                if (items.length === 0) {
                    const emptyText = currentMatchType === 'results' ?
                        'Ainda sem resultados concluídos para esta localização.' :
                        'Sem próximos jogos agendados para esta localização.';
                    matchesListEl.innerHTML =
                        `<div style="padding:28px; text-align:center; color:rgba(255,255,255,0.72); font-size:14px; border:1px dashed rgba(255,255,255,0.18); border-radius:16px;">${emptyText}</div>`;
                    return;
                }

                matchesListEl.innerHTML = items.map((m, idx) => {
                    const openBadge = m.is_open_for_players && currentMatchType === 'upcoming' ?
                        `<span style="background:rgba(217,249,157,0.2); color:var(--lime); padding:2px 8px; border-radius:999px; font-weight:700;">Vagas Abertas (${m.open_participants_count}${m.open_slots_limit ? '/' + m.open_slots_limit : ''})</span>` :
                        '';
                    const rightBadge = m.score ?
                        `<span style="background:rgba(255,255,255,0.16); color:#fff; padding:6px 14px; border-radius:10px; font-weight:800; font-size:16px; font-variant-numeric:tabular-nums; white-space:nowrap;">${escapeHtml(m.score)}</span>` :
                        `<span style="font-size:13px; font-weight:700; color:var(--lime); white-space:nowrap;">${m.status === 'confirmed' ? 'Confirmado' : 'Proposto'} →</span>`;

                    return `
                        <div class="vaga-row ${idx === 0 ? 'active' : ''}" onclick="selectVaga(this)">
                            <div>
                                <div class="vaga-title">${escapeHtml(m.inviting_team)} vs ${escapeHtml(m.invited_team)}</div>
                                <div class="vaga-meta">
                                    <span>📅 ${escapeHtml(m.match_date)} • ${escapeHtml(m.match_time)}</span>
                                    <span>🏟️ ${escapeHtml(m.field_name)}</span>
                                    <span>📍 ${escapeHtml(m.location)}</span>
                                    ${openBadge}
                                </div>
                            </div>
                            ${rightBadge}
                        </div>
                    `;
                }).join('');
            } catch (_) {
                matchesListEl.innerHTML =
                    '<div style="padding:24px; text-align:center; color:rgba(255,255,255,0.68); font-size:14px;">Não foi possível carregar os jogos neste momento.</div>';
            }
        }

        lpSelect.addEventListener('change', () => {
            const provId = lpSelect.value;
            if (!provId) {
                lmSelect.innerHTML = '<option value="">Todas as localidades</option>';
                lmSelect.disabled = true;
                lmSelect.style.color = 'rgba(255,255,255,0.7)';
            } else {
                const list = landingProvinceMuns[provId] || [];
                lmSelect.innerHTML = '<option value="">Todas as localidades</option>' +
                    list.map(m => `<option value="${m.id}">${escapeHtml(m.name)}</option>`).join('');
                lmSelect.disabled = false;
                lmSelect.style.color = '#fff';
            }
            loadLandingMatches();
        });

        lmSelect.addEventListener('change', loadLandingMatches);

        tabUpcoming.addEventListener('click', () => {
            currentMatchType = 'upcoming';
            tabUpcoming.style.background = 'var(--brand)';
            tabUpcoming.style.color = '#fff';
            tabResults.style.background = 'transparent';
            tabResults.style.color = 'rgba(255,255,255,0.8)';
            loadLandingMatches();
        });

        tabResults.addEventListener('click', () => {
            currentMatchType = 'results';
            tabResults.style.background = 'var(--brand)';
            tabResults.style.color = '#fff';
            tabUpcoming.style.background = 'transparent';
            tabUpcoming.style.color = 'rgba(255,255,255,0.8)';
            loadLandingMatches();
        });

        loadLandingMatches();

        // ── Real-Time Live Stats Polling ──────────────────────────
        function applyLiveStats(payload) {
            if (!payload || !payload.metrics) return;
            const m = payload.metrics;
            const setTxt = (id, val) => {
                const el = document.getElementById(id);
                if (el) el.textContent = String(val);
            };
            setTxt('live-matches-total', m.matches_total ?? 0);
            setTxt('live-matches-realized', m.matches_realized ?? 0);
            setTxt('live-open-matches', m.open_matches ?? 0);
            setTxt('live-teams', m.teams ?? 0);
            setTxt('live-players', m.players ?? 0);
            setTxt('live-fields', m.fields ?? 0);
            setTxt('hero-teams-count', m.teams ?? 0);
            setTxt('hero-players-count', m.players ?? 0);
            setTxt('hero-fields-count', m.fields ?? 0);
        }

        setInterval(async () => {
            try {
                const res = await fetch('/api/v1/public/stats', {
                    headers: {
                        'Accept': 'application/json'
                    }
                });
                if (!res.ok) return;
                const json = await res.json();
                applyLiveStats(json.data);
            } catch (_) {}
        }, 15000);
    </script>
</body>

</html>
