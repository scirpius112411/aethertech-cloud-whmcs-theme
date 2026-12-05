(function () {
  'use strict';

  var root = document.querySelector('.home');
  if (!root) return;

  var reduced = window.matchMedia('(prefers-reduced-motion: reduce)');
  var phases = [
    { name: 'dawn', start: 5, end: 8 },
    { name: 'day', start: 8, end: 17 },
    { name: 'dusk', start: 17, end: 20 },
    { name: 'night', start: 20, end: 24 },
    { name: 'deep-night', start: 0, end: 5 }
  ];

  function phaseForHour(hour) {
    for (var i = 0; i < phases.length; i += 1) {
      if (hour >= phases[i].start && hour < phases[i].end) return phases[i].name;
    }
    return 'day';
  }

  function updateScene() {
    var now = new Date();
    var phase = phaseForHour(now.getHours());
    document.body.setAttribute('data-at-phase', phase);
    document.body.style.setProperty('--at-local-hour', String(now.getHours()));
    document.body.classList.toggle('at-reduced-motion', reduced.matches);
  }

  updateScene();
  window.setInterval(updateScene, 60000);
  document.addEventListener('visibilitychange', function () {
    if (!document.hidden) updateScene();
  });
  if (reduced.addEventListener) reduced.addEventListener('change', updateScene);

  // Development-only override: ?atTime=06, ?atTime=13, ?atTime=18, ?atTime=22, ?atTime=02
  var query = new URLSearchParams(window.location.search);
  var simulated = query.get('atTime');
  if (simulated !== null && /^([01]?\d|2[0-3])$/.test(simulated)) {
    document.body.setAttribute('data-at-phase', phaseForHour(Number(simulated)));
  }
}());
