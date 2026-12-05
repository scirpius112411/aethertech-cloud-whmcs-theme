<div class="home">
    <div class="home-bg-crossfade" aria-hidden="true"><i></i><i></i></div>
    <div class="home-time" aria-live="polite">Where the time is <span>--:--:--</span></div>
    <section class="home-hero">
        <h1>High-performance servers for builders<br>Fast, reliable, and ready when you are</h1>
        <p>{$companyname} delivers high-performance compute for developers, teams, and demanding workloads. Deploy your next project with confidence.</p>
        <div class="home-actions">
            <a href="{$WEB_ROOT}/productcenter.php" class="pc-btn pc-btn-primary pc-btn-lg">Explore global locations</a>
            {if $loggedin}
                <a href="{$WEB_ROOT}/clientarea.php" class="pc-btn pc-btn-ghost pc-btn-lg">Open workspace</a>
            {else}
                <a href="{$WEB_ROOT}/register.php" class="pc-btn pc-btn-ghost pc-btn-lg">Sign up free</a>
            {/if}
        </div>
    </section>

    <section class="home-features">
        <div class="home-feature"><h3>KVM</h3><p>Full virtualization</p></div>
        <div class="home-feature"><h3>SSD</h3><p>High-speed storage</p></div>
        <div class="home-feature"><h3>Open source</h3><p>Developer friendly</p></div>
        <div class="home-feature"><h3>IPv4/IPv6</h3><p>Modern networking</p></div>
        <div class="home-feature"><h3>Self-service</h3><p>Deploy on demand</p></div>
    </section>

    {if $announcements}
    <section class="home-news">
        <h2>Latest announcements</h2>
        <div class="home-news-list">
            {foreach $announcements as $announcement}
                <a class="home-news-item" href="{routePath('announcement-view', $announcement.id)}">
                    <span>{$announcement.title}</span>
                    <time>{$announcement.date}</time>
                </a>
            {/foreach}
        </div>
    </section>
    {/if}
</div>

<style>

/* ============ Homepage — cloud scene + liquid iOS-style actions ============ */
body.hx-home {
    background-color: #eaf0f8;
    background-image:
        linear-gradient(180deg, rgba(239, 246, 255, .82) 0%, rgba(241, 245, 249, .68) 46%, rgba(246, 248, 252, .94) 100%),
        url('/templates/aethertech-cloud/img/aether-stratosphere-dawn-v1.webp');
    background-position: center top, center top;
    background-size: cover, cover;
    background-attachment: fixed, fixed;
}

body.primary-bg-color.hx-home {
    background-color: #eaf0f8 !important;
    background-image:
        linear-gradient(180deg, rgba(239, 246, 255, .82) 0%, rgba(241, 245, 249, .68) 46%, rgba(246, 248, 252, .94) 100%),
        url('/templates/aethertech-cloud/img/aether-stratosphere-dawn-v1.webp') !important;
    background-position: center top, center top !important;
    background-size: cover, cover !important;
    background-attachment: fixed, fixed !important;
}

.home {
    max-width: 1120px;
    min-height: calc(100vh - 56px);
    padding: 28px 24px 48px;
}

.home-hero {
    position: relative;
    overflow: hidden;
    padding: 82px 28px 60px;
    border: 1px solid rgba(255, 255, 255, .62);
    border-radius: 32px;
    background:
        radial-gradient(circle at 50% 4%, rgba(255, 255, 255, .80), rgba(255, 255, 255, .22) 48%, rgba(221, 233, 247, .18) 100%),
        linear-gradient(115deg, rgba(255, 255, 255, .45), rgba(255, 255, 255, .16));
    box-shadow: 0 24px 65px rgba(25, 57, 91, .16), inset 0 1px 0 rgba(255, 255, 255, .75);
    backdrop-filter: blur(10px) saturate(118%);
    -webkit-backdrop-filter: blur(10px) saturate(118%);
}

.home-hero h1 {
    max-width: 720px;
    margin-left: auto;
    margin-right: auto;
    color: #13233c;
    text-shadow: 0 1px 0 rgba(255, 255, 255, .65);
}

.home-hero p {
    color: #4e6380;
    text-wrap: balance;
}

.home-eyebrow {
    padding: 7px 12px;
    border: 1px solid rgba(37, 99, 235, .16);
    border-radius: 999px;
    background: rgba(239, 246, 255, .62);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, .8);
}

.home .pc-btn {
    min-height: 48px;
    padding: 0 21px;
    border-width: 1px;
    border-radius: 999px;
    font-weight: 650;
    letter-spacing: -.1px;
    box-shadow: 0 7px 18px rgba(25, 57, 91, .12), inset 0 1px 0 rgba(255, 255, 255, .52);
    transition: transform 180ms ease, box-shadow 180ms ease, background 180ms ease;
}

.home .pc-btn-primary {
    border-color: rgba(37, 99, 235, .26);
    background: linear-gradient(180deg, #4f8cff 0%, #2469e9 100%);
    box-shadow: 0 9px 22px rgba(37, 99, 235, .28), inset 0 1px 0 rgba(255, 255, 255, .42);
}

.home .pc-btn-ghost {
    border-color: rgba(255, 255, 255, .72);
    background: rgba(255, 255, 255, .52);
    color: #162641;
    backdrop-filter: blur(12px) saturate(130%);
    -webkit-backdrop-filter: blur(12px) saturate(130%);
}

.home .pc-btn:hover {
    transform: translateY(-2px);
    text-decoration: none;
    box-shadow: 0 12px 26px rgba(25, 57, 91, .18), inset 0 1px 0 rgba(255, 255, 255, .60);
}

.home .pc-btn:active { transform: translateY(1px) scale(.985); }
.home .pc-btn:focus-visible { outline: 3px solid rgba(37, 99, 235, .38); outline-offset: 3px; }

.home-features { margin: 22px 0 32px; }
.home-feature,
.home-news-item {
    border-color: rgba(255, 255, 255, .65);
    background: rgba(255, 255, 255, .74);
    box-shadow: 0 10px 24px rgba(25, 57, 91, .07), inset 0 1px 0 rgba(255, 255, 255, .76);
    backdrop-filter: blur(10px) saturate(116%);
    -webkit-backdrop-filter: blur(10px) saturate(116%);
}

.home-feature { border-radius: 20px; }
.home-news-item { border-radius: 16px; }

@media (max-width: 768px) {
    body.hx-home,
    body.primary-bg-color.hx-home {
        background-image:
            linear-gradient(180deg, rgba(224, 236, 252, .16) 0%, rgba(233, 241, 251, .18) 48%, rgba(244, 247, 252, .28) 100%),
            url('/templates/aethertech-cloud/img/lyer-stratosphere-mobile-v1.webp') !important;
        background-position: center top, center top !important;
        background-size: cover, cover !important;
        background-attachment: scroll, scroll !important;
    }
    .home { padding: 16px 14px 32px; }
    .home-hero { padding: 58px 18px 42px; border-radius: 25px; }
    .home .pc-btn { width: 100%; justify-content: center; }
    .home-actions { width: min(100%, 320px); margin: 0 auto; }
}

@media (prefers-reduced-motion: reduce) {
    .home .pc-btn { transition: none; }
    .home .pc-btn:hover, .home .pc-btn:active { transform: none; }
}

/* Local-time atmosphere: four restrained light presets over the same cloud photograph. */
body.hx-home { transition: background-color 900ms ease, background-image 900ms ease; }
body.hx-home::before { content:""; position:fixed; inset:0; pointer-events:none; z-index:-1; background:rgba(255,255,255,.04); transition:background 900ms ease; }
.home-time { margin: 0 auto 14px; text-align:center; color:#496887; font-size:12px; letter-spacing:.08em; }
.home-time span { color:#6c86a4; }
.home-bg-crossfade { position:fixed; inset:0; z-index:0; pointer-events:none; overflow:hidden; }
.home { position:relative; z-index:1; }
body.hx-home #header { position:relative; z-index:5; }
.home-bg-crossfade i { position:absolute; inset:0; display:block; background-position:center top; background-size:cover; background-repeat:no-repeat; opacity:0; transition:opacity 1.6s ease; }
.home-bg-crossfade i.is-active { opacity:1; }
body[data-at-phase="morning"].hx-home, body.primary-bg-color[data-at-phase="morning"].hx-home { background-image:url('/templates/aethertech-cloud/img/aether-time-morning.webp') !important; }
body[data-at-phase="noon"].hx-home, body.primary-bg-color[data-at-phase="noon"].hx-home { background-image:url('/templates/aethertech-cloud/img/aether-time-noon.webp') !important; }
body[data-at-phase="dusk"].hx-home, body.primary-bg-color[data-at-phase="dusk"].hx-home { background-image:url('/templates/aethertech-cloud/img/aether-time-dusk.webp') !important; }
body[data-at-phase="night"].hx-home, body.primary-bg-color[data-at-phase="night"].hx-home { background-image:url('/templates/aethertech-cloud/img/aether-time-night.webp') !important; }
body[data-at-phase="night"].hx-home { background-color:#071329!important; background-image:url('/templates/aethertech-cloud/img/aether-time-night.webp')!important; }
body[data-at-phase="morning"] .home-time span { color:#b87543; }
body[data-at-phase="noon"] .home-time span { color:#3979b8; }
body[data-at-phase="dusk"] .home-time span { color:#d88b68; }
body[data-at-phase="night"] .home-time, body[data-at-phase="night"] .home-time span { color:#b3c8e8; }
@media (max-width: 640px) {
    body.hx-home, body.primary-bg-color.hx-home { background-image:url('/templates/aethertech-cloud/img/aether-time-mobile.webp') !important; background-position:center top !important; background-size:cover !important; background-attachment:scroll !important; }
    body[data-at-phase="morning"].hx-home { background-image:url('/templates/aethertech-cloud/img/aether-time-mobile.webp') !important; }
    body[data-at-phase="noon"].hx-home { background-image:url('/templates/aethertech-cloud/img/aether-time-noon.webp') !important; }
    body[data-at-phase="dusk"].hx-home { background-image:url('/templates/aethertech-cloud/img/aether-time-dusk.webp') !important; }
    body[data-at-phase="night"].hx-home { background-image:url('/templates/aethertech-cloud/img/aether-time-night.webp') !important; }
    .home { padding:18px 14px 34px; }
    .home-time { margin-bottom:10px; font-size:11px; }
    .home-bg-crossfade i { background-position:center top; }
    .home-hero { padding:56px 20px 40px; border-radius:24px; }
}

</style>

<style>

/* Homepage cloud-scene contrast adjustment */
body.primary-bg-color.hx-home {
    background-image:
        linear-gradient(180deg, rgba(226, 238, 253, .15) 0%, rgba(235, 242, 250, .20) 48%, rgba(244, 247, 252, .34) 100%),
        url('/templates/aethertech-cloud/img/aether-stratosphere-dawn-v1.webp') !important;
}
.home-hero {
    background:
        radial-gradient(circle at 50% 4%, rgba(255, 255, 255, .68), rgba(255, 255, 255, .16) 48%, rgba(216, 231, 249, .12) 100%),
        linear-gradient(115deg, rgba(255, 255, 255, .34), rgba(255, 255, 255, .10));
}

</style>

<style>

/* Homepage atmospheric scene: fixed architecture, moving cloud light only. */
body.hx-home {
    --home-scene-wash: rgba(219, 233, 249, .10);
    --home-panel-bg: rgba(255, 255, 255, .38);
    --home-panel-border: rgba(255, 255, 255, .68);
    --home-panel-shadow: rgba(24, 52, 84, .16);
}

body.hx-home::before,
body.hx-home::after {
    content: "";
    position: fixed;
    top: 56px;
    right: 0;
    bottom: 0;
    left: 0;
    pointer-events: none;
}

body.hx-home::before {
    z-index: 0;
    background: var(--home-scene-wash);
    transition: background 900ms ease;
}

body.hx-home::after {
    z-index: 0;
    opacity: .34;
    background-image:
        radial-gradient(ellipse at 18% 66%, rgba(255,255,255,.78) 0 7%, transparent 26%),
        radial-gradient(ellipse at 78% 58%, rgba(255,255,255,.58) 0 9%, transparent 28%),
        radial-gradient(ellipse at 48% 88%, rgba(255,255,255,.42) 0 10%, transparent 30%);
    background-size: 145% 100%, 135% 100%, 160% 100%;
    background-position: 0 0, 100% 0, 45% 0;
    mix-blend-mode: screen;
    animation: at-cloud-drift 150s linear infinite alternate;
}

.home { position: relative; z-index: 1; }
.home-hero,
.home-feature,
.home-news-item {
    background: var(--home-panel-bg);
    border-color: var(--home-panel-border);
    box-shadow: 0 24px 65px var(--home-panel-shadow), inset 0 1px 0 rgba(255,255,255,.72);
    transition: background 900ms ease, border-color 900ms ease, box-shadow 900ms ease;
}

body[data-at-phase="dawn"] {
    --home-scene-wash: rgba(255, 204, 169, .22);
    --home-panel-bg: rgba(255, 246, 239, .43);
    --home-panel-border: rgba(255, 230, 207, .82);
}
body[data-at-phase="day"] {
    --home-scene-wash: rgba(220, 237, 255, .12);
    --home-panel-bg: rgba(255, 255, 255, .36);
}
body[data-at-phase="dusk"] {
    --home-scene-wash: rgba(244, 161, 118, .25);
    --home-panel-bg: rgba(255, 238, 222, .42);
    --home-panel-border: rgba(255, 214, 177, .78);
    --home-panel-shadow: rgba(107, 53, 35, .19);
}
body[data-at-phase="night"] {
    --home-scene-wash: rgba(13, 32, 67, .54);
    --home-panel-bg: rgba(18, 35, 61, .58);
    --home-panel-border: rgba(183, 213, 246, .32);
    --home-panel-shadow: rgba(4, 16, 35, .38);
}
body[data-at-phase="deep-night"] {
    --home-scene-wash: rgba(5, 18, 43, .67);
    --home-panel-bg: rgba(14, 29, 52, .64);
    --home-panel-border: rgba(168, 201, 237, .25);
    --home-panel-shadow: rgba(2, 10, 24, .45);
}

body[data-at-phase="night"] .home-hero h1,
body[data-at-phase="deep-night"] .home-hero h1,
body[data-at-phase="night"] .home-feature h3,
body[data-at-phase="deep-night"] .home-feature h3,
body[data-at-phase="night"] .home-news h2,
body[data-at-phase="deep-night"] .home-news h2 {
    color: #f5f9ff;
}
body[data-at-phase="night"] .home-hero p,
body[data-at-phase="deep-night"] .home-hero p,
body[data-at-phase="night"] .home-feature p,
body[data-at-phase="deep-night"] .home-feature p,
body[data-at-phase="night"] .home-news-item,
body[data-at-phase="deep-night"] .home-news-item {
    color: #d7e5f5;
}
body[data-at-phase="night"] .home-news-item time,
body[data-at-phase="deep-night"] .home-news-item time { color: #a9bfd8; }
body[data-at-phase="night"] .home .pc-btn-ghost,
body[data-at-phase="deep-night"] .home .pc-btn-ghost {
    background: rgba(236, 246, 255, .16);
    border-color: rgba(236, 246, 255, .35);
    color: #f5f9ff;
}

@keyframes at-cloud-drift {
    from { background-position: 0 0, 100% 0, 45% 0; transform: scale(1.02); }
    to { background-position: -16% 1%, 116% -1%, 58% 1%; transform: scale(1.06); }
}

@media (prefers-reduced-motion: reduce) {
    body.hx-home::after { animation: none; }
    .home-hero, .home-feature, .home-news-item { transition: none; }
}

</style>
<script src="/templates/aethertech-cloud/js/home-motion.js?v=20261018-1" defer></script>
<script>
(function () {
    var bgLayers = document.querySelectorAll('.home-bg-crossfade i');
    var activeLayer = 0;
    function backgroundFor(phase) {
        if (phase === 'morning') return '/templates/aethertech-cloud/img/aether-time-morning.webp';
        if (phase === 'noon') return '/templates/aethertech-cloud/img/aether-time-noon.webp';
        if (phase === 'dusk') return '/templates/aethertech-cloud/img/aether-time-dusk.webp';
        return '/templates/aethertech-cloud/img/aether-time-night.webp';
    }
    function setPhase() {
        var hour = new Date().getHours();
        var phase = hour < 6 ? 'night' : hour < 11 ? 'morning' : hour < 17 ? 'noon' : hour < 20 ? 'dusk' : 'night';
        document.body.setAttribute('data-at-phase', phase);
        if (bgLayers.length) {
            var nextLayer = (activeLayer + 1) % bgLayers.length;
            bgLayers[nextLayer].style.backgroundImage = 'url(' + backgroundFor(phase) + ')';
            bgLayers[nextLayer].className = 'is-active';
            bgLayers[activeLayer].className = '';
            activeLayer = nextLayer;
        }
        var label = document.querySelector('.home-time span');
        if (label) label.textContent = new Date().toLocaleTimeString();
    }
    setPhase();
    window.setInterval(setPhase, 1000);
}());
</script>
