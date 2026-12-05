/**
 * LyerHost Product Center — interaction controller.
 * Country -> product group -> product accordion. The panel is rendered
 * server-side by Smarty (production) or by the preview renderer; this only
 * enhances interaction: expand/collapse, filter, globe<->panel sync.
 *
 * DOM contract:
 *   .pc-country[data-code][data-name] > .pc-country-toggle + .pc-country-detail
 *   .pc-group[data-name] > .pc-group-toggle + .pc-group-detail
 *   .pc-product[data-name] > .pc-product-toggle + .pc-product-detail
 */
(function (global) {
  'use strict';

  function aetherProductCenter(options) {
    options = options || {};
    this.panel = options.panel || null;
    this.globe = options.globe || null;
    this.filterInput = options.filterInput || null;
    this._bind();
  }

  aetherProductCenter.prototype._bind = function () {
    var self = this;

    if (this.panel) {
      this.panel.addEventListener('click', function (e) {
        var countryToggle = e.target.closest ? e.target.closest('.pc-country-toggle') : null;
        var groupToggle = e.target.closest ? e.target.closest('.pc-group-toggle') : null;
        var productToggle = e.target.closest ? e.target.closest('.pc-product-toggle') : null;
        var notesToggle = e.target.closest ? e.target.closest('.pc-notes-toggle') : null;

        if (countryToggle) {
          var country = countryToggle.closest('.pc-country');
          country.classList.toggle('is-open');
          var code = country.getAttribute('data-code');
          if (country.classList.contains('is-open') && self.globe) {
            self.globe.selectCountry(code);
          }
          return;
        }
        if (groupToggle) {
          groupToggle.closest('.pc-group').classList.toggle('is-open');
          return;
        }
        if (productToggle) {
          productToggle.closest('.pc-product').classList.toggle('is-open');
          return;
        }
        if (notesToggle) {
          // Notes live inside an expanded product group. Stop this click from
          // being interpreted by any parent accordion and update ARIA in lockstep.
          e.preventDefault();
          e.stopPropagation();
          var notes = notesToggle.closest('.pc-notes');
          if (notes) {
            var open = notes.classList.toggle('is-open');
            notesToggle.setAttribute('aria-expanded', open ? 'true' : 'false');
          }
          return;
        }
      });
    }

    if (this.filterInput) {
      this.filterInput.addEventListener('input', function () {
        self._applyFilter(this.value);
      });
    }
  };

  aetherProductCenter.prototype.selectCountry = function (code, opts) {
    opts = opts || {};
    var panel = this.panel;
    if (panel) {
      var prev = panel.querySelectorAll('.pc-country.is-open');
      for (var i = 0; i < prev.length; i++) {
        prev[i].classList.remove('is-open');
      }
      var country = panel.querySelector('.pc-country[data-code="' + code + '"]');
      if (country) {
        country.classList.add('is-open');
        if (opts.scroll !== false && typeof country.scrollIntoView === 'function') {
          try { country.scrollIntoView({ behavior: 'smooth', block: 'start' }); }
          catch (err) { country.scrollIntoView(); }
        }
      }
    }
    if (this.globe && opts.rotate !== false) {
      this.globe.selectCountry(code);
    }
  };

  aetherProductCenter.prototype._applyFilter = function (q) {
    if (!this.panel) return;
    q = (q || '').trim().toLowerCase();

    var products = this.panel.querySelectorAll('.pc-product');
    for (var i = 0; i < products.length; i++) {
      var p = products[i];
      var pname = (p.getAttribute('data-name') || '').toLowerCase();
      var group = p.closest('.pc-group');
      var country = p.closest('.pc-country');
      var gname = group ? (group.getAttribute('data-name') || '').toLowerCase() : '';
      var cname = country ? (country.getAttribute('data-name') || '').toLowerCase() : '';
      var match = !q || pname.indexOf(q) >= 0 || gname.indexOf(q) >= 0 || cname.indexOf(q) >= 0;
      p.classList.toggle('is-hidden', !match);
    }

    var groups = this.panel.querySelectorAll('.pc-group');
    for (i = 0; i < groups.length; i++) {
      var g = groups[i];
      g.classList.toggle('is-hidden', g.querySelectorAll('.pc-product:not(.is-hidden)').length === 0);
    }

    var countries = this.panel.querySelectorAll('.pc-country');
    for (i = 0; i < countries.length; i++) {
      var c = countries[i];
      c.classList.toggle('is-hidden', c.querySelectorAll('.pc-product:not(.is-hidden)').length === 0);
    }
  };

  global.aetherProductCenter = aetherProductCenter;
})(window);
