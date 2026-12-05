/**
 * LyerHost Cloud — Client Area console controller.
 *
 * Mounts the owned-regions globe (reusing the shared aetherGlobe module) and
 * wires the server list: country chips, status filter, search, "load more"
 * batching and globe<->list bidirectional sync. Falls back to the region
 * chips when WebGL/THREE is unavailable.
 *
 * DOM contract:
 *   #ac-globe                       globe mount point
 *   #lyer-client-globe-data       JSON: [{id,name,lat,lng,nodeCount}, ...]
 *   .ac-chips > .ac-chip[data-country]
 *   .ac-servers > .ac-server[data-country][data-status][data-search]
 *   #ac-search / #ac-status-filter / #ac-loadmore / #ac-loadmore-btn
 */
(function (global) {
  'use strict';

  var PAGE = 8; // servers revealed per "load more" step

  function webglAvailable() {
    if (typeof THREE === 'undefined') return false;
    try {
      var c = document.createElement('canvas');
      return !!(window.WebGLRenderingContext && (c.getContext('webgl') || c.getContext('experimental-webgl')));
    } catch (e) {
      return false;
    }
  }

  function aetherClientArea(options) {
    options = options || {};
    this.globe = options.globe || null;
    this.serversWrap = options.serversWrap || null;
    this.searchInput = options.searchInput || null;
    this.statusFilter = options.statusFilter || null;
    this.regionWrap = options.regionWrap || null;
    this.loadMoreWrap = options.loadMoreWrap || null;
    this.loadMoreBtn = options.loadMoreBtn || null;
    this.emptyEl = options.emptyEl || null;
    this.currentCountry = 'all';
    this.limit = PAGE;
    this._bind();
    this._apply();
  }

  aetherClientArea.prototype._servers = function () {
    if (!this.serversWrap) return [];
    return Array.prototype.slice.call(this.serversWrap.querySelectorAll('.ac-server'));
  };

  aetherClientArea.prototype._bind = function () {
    var self = this;

    if (this.searchInput) {
      this.searchInput.addEventListener('input', function () {
        self._apply();
      });
    }

    if (this.statusFilter) {
      this.statusFilter.addEventListener('change', function () {
        self._apply();
      });
    }

    if (this.regionWrap) {
      this.regionWrap.addEventListener('click', function (e) {
        var sel = e.target.closest ? e.target.closest('.ac-region, .ac-chip') : null;
        if (!sel) return;
        self.selectCountry(sel.getAttribute('data-country'));
      });
    }

    if (this.loadMoreBtn) {
      this.loadMoreBtn.addEventListener('click', function () {
        self.limit += PAGE;
        self._apply();
      });
    }
  };

  aetherClientArea.prototype.selectCountry = function (code, opts) {
    opts = opts || {};
    this.currentCountry = code || 'all';

    var sels = document.querySelectorAll('.ac-region, .ac-chip');
    for (var i = 0; i < sels.length; i++) {
      sels[i].classList.toggle('is-active', sels[i].getAttribute('data-country') === this.currentCountry);
    }

    this._apply();

    if (this.globe && opts.rotate !== false && this.currentCountry !== 'all') {
      this.globe.selectCountry(this.currentCountry);
    }
  };

  aetherClientArea.prototype._statusMatches = function (server, statusValue) {
    var sg = server.getAttribute('data-status');
    if (statusValue === 'all') return true;
    if (statusValue === 'current') return sg === 'active' || sg === 'attention';
    return sg === statusValue;
  };

  aetherClientArea.prototype._apply = function () {
    var servers = this._servers();
    var q = this.searchInput ? (this.searchInput.value || '').trim().toLowerCase() : '';
    var statusValue = this.statusFilter ? this.statusFilter.value : 'current';
    var shown = 0;
    var visible = 0;

    for (var i = 0; i < servers.length; i++) {
      var s = servers[i];
      var country = s.getAttribute('data-country') || '';
      var countryMatch = this.currentCountry === 'all' || country === this.currentCountry;
      var statusMatch = this._statusMatches(s, statusValue);
      var hay = (s.getAttribute('data-search') || '').toLowerCase();
      var searchMatch = !q || hay.indexOf(q) >= 0;

      var pass = countryMatch && statusMatch && searchMatch;
      if (pass) visible++;

      if (pass && shown < this.limit) {
        s.classList.remove('is-hidden');
        shown++;
      } else {
        s.classList.add('is-hidden');
      }
    }

    if (this.emptyEl) {
      this.emptyEl.style.display = visible === 0 ? 'flex' : 'none';
    }

    if (this.loadMoreWrap) {
      this.loadMoreWrap.style.display = visible > shown ? 'block' : 'none';
    }
  };

  function init() {
    var dataEl = document.getElementById('lyer-client-globe-data');
    var countries = [];
    if (dataEl) {
      try {
        countries = JSON.parse(dataEl.textContent);
      } catch (e) {
        countries = [];
      }
    }

    var globeEl = document.getElementById('ac-globe');
    var globePanel = document.getElementById('ac-globe-panel');
    var noticeEl = document.getElementById('ac-webgl-notice');
    var globe = null;

    if (webglAvailable() && globeEl && global.aetherGlobe) {
      globe = new aetherGlobe(globeEl, {
        onSelectCountry: function (code) {
          if (center) center.selectCountry(code, { rotate: false, scroll: false });
        }
      });
      globe.setCatalog(countries);
      if (global.AETHER_GEO) globe.setGeo(global.AETHER_GEO);
    } else if (globePanel) {
      // WebGL unavailable -> fall back to the region chips (already rendered).
      globePanel.style.display = 'none';
      if (noticeEl) noticeEl.style.display = 'block';
    }

    var center = new aetherClientArea({
      globe: globe,
      serversWrap: document.getElementById('ac-servers'),
      searchInput: document.getElementById('ac-search'),
      statusFilter: document.getElementById('ac-status-filter'),
      regionWrap: document.getElementById('ac-region-list') || document.getElementById('ac-chips'),
      loadMoreWrap: document.getElementById('ac-loadmore'),
      loadMoreBtn: document.getElementById('ac-loadmore-btn'),
      emptyEl: document.getElementById('ac-servers-empty')
    });

    global.__acCenter = center;
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})(window);

