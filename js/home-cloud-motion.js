(function () {
    'use strict';
    var layers = document.querySelectorAll('.home-cloud-motion');
    if (!layers.length || (window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches)) return;
    function syncPlayback() {
        document.body.classList.toggle('at-home-cloud-paused', document.hidden);
    }
    document.addEventListener('visibilitychange', syncPlayback);
    syncPlayback();
}());
