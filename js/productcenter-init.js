/**
 * LyerHost Product Center — theme initializer (WHMCS).
 * The catalog panel is already rendered server-side by Smarty; this only
 * mounts the globe (from the embedded JSON payload) and wires interaction.
 */
(function () {
  'use strict';

  function webglAvailable() {
    if (typeof THREE === 'undefined') return false;
    try {
      var c = document.createElement('canvas');
      return !!(window.WebGLRenderingContext && (c.getContext('webgl') || c.getContext('experimental-webgl')));
    } catch (e) {
      return false;
    }
  }

  function init() {
    var globeEl = document.getElementById('pc-globe');
    var panelEl = document.getElementById('pc-panel');
    var dataEl = document.getElementById('lyer-globe-data');
    var noticeEl = document.getElementById('pc-webgl-notice');
    var center = null;
    var countries = [];

    if (dataEl) {
      try {
        countries = JSON.parse(dataEl.textContent);
      } catch (e) {
        countries = [];
      }
    }

    var globe = null;
    if (webglAvailable() && globeEl) {
      globe = new aetherGlobe(globeEl, {
        onSelectCountry: function (code) {
          if (center) center.selectCountry(code, { rotate: false, scroll: true });
        }
      });
      globe.setCatalog(countries);
      if (window.AETHER_GEO) globe.setGeo(window.AETHER_GEO);
    } else if (noticeEl) {
      noticeEl.style.display = 'block';
    }
    window.__aetherGlobe = globe;

    center = new aetherProductCenter({
      panel: panelEl,
      globe: globe,
      filterInput: document.getElementById('pc-filter'),
      drawerToggle: document.getElementById('pc-drawer-toggle')
    });
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})();
