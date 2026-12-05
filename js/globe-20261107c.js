/**
 * LyerHost Globe
 * Interactive Three.js globe for the LyerHost product center.
 * Framework-agnostic: loads after THREE (global). Falls back silently if WebGL
 * or THREE is unavailable; the page must provide a list-based fallback itself.
 *
 * Public API:
 *   new aetherGlobe(container, options)
 *     options.onSelectCity(cityId)  - called when a city marker is clicked
 *   globe.setCatalog(regions)       - rebuild markers from catalog regions
 *   globe.selectCity(cityId)        - rotate the globe to face a city
 *   globe.resize()                  - re-measure the container
 *   globe.destroy()                 - dispose renderer & listeners
 */
(function (global) {
  'use strict';

  if (typeof THREE === 'undefined') {
    return;
  }

  var RADIUS = 1;
  var COLORS = {
    marker: 0x3b82f6,       // primary blue
    markerActive: 0xf97316, // warm orange
    sphere: 0x0b1220,
    graticule: 0x274a8a,
    atmosphere: 0x3b82f6
  };

  function latLngToVector3(lat, lng, radius) {
    var phi = (90 - lat) * Math.PI / 180;
    var theta = (lng + 180) * Math.PI / 180;
    var r = radius || RADIUS;
    return new THREE.Vector3(
      -r * Math.sin(phi) * Math.cos(theta),
      r * Math.cos(phi),
      r * Math.sin(phi) * Math.sin(theta)
    );
  }

  function makeDotTexture(size) {
    var c = document.createElement('canvas');
    c.width = c.height = size;
    var ctx = c.getContext('2d');
    var half = size / 2;
    var g = ctx.createRadialGradient(half, half, 0, half, half, half);
    g.addColorStop(0, 'rgba(255,255,255,1)');
    g.addColorStop(0.35, 'rgba(255,255,255,0.9)');
    g.addColorStop(1, 'rgba(255,255,255,0)');
    ctx.fillStyle = g;
    ctx.fillRect(0, 0, size, size);
    var tex = new THREE.CanvasTexture(c);
    tex.needsUpdate = true;
    return tex;
  }

  function aetherGlobe(container, options) {
    this.container = container;
    this.options = options || {};
    this.onSelectCountry = this.options.onSelectCountry || null;
    this.markers = {};   // countryCode -> { position, sprite, nodeCount }
    this.activeCode = null;
    this.rotX = 0;
    this.rotY = 0;
    this.targetRotX = 0;
    this.targetRotY = 0.4;
    this.isDragging = false;
    this.dragStart = null;
    this.autoRotate = !this._prefersReducedMotion();
    this.clock = new THREE.Clock();
    this.disposed = false;
    this.paused = false;
    this._initScene();
    this._bindEvents();
    this._startLoop();
  }

  aetherGlobe.prototype._prefersReducedMotion = function () {
    if (typeof window.matchMedia === 'function') {
      return window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    }
    return false;
  };

  aetherGlobe.prototype._clamp = function (v, min, max) {
    return Math.max(min, Math.min(max, v));
  };

  aetherGlobe.prototype._initScene = function () {
    var el = this.container;
    var w = el.clientWidth || el.offsetWidth || 320;
    var h = el.clientHeight || el.offsetHeight || 320;

    this.scene = new THREE.Scene();
    this.camera = new THREE.PerspectiveCamera(45, w / h, 0.1, 100);
    this.camera.position.set(0, 0, 3.1);

    this.renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true, preserveDrawingBuffer: true });
    this.renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
    this.renderer.setSize(w, h);
    this.renderer.setClearColor(0x000000, 0);
    el.appendChild(this.renderer.domElement);
    this.renderer.domElement.style.display = 'block';
    this.renderer.domElement.style.cursor = 'grab';
    this.renderer.domElement.style.touchAction = 'none';

    // Group that holds everything we rotate.
    this.globe = new THREE.Group();
    this.globe.rotation.order = 'YXZ';
    this.scene.add(this.globe);

    // Base sphere.
    var sphereGeo = new THREE.SphereGeometry(RADIUS, 64, 64);
    var sphereMat = new THREE.MeshBasicMaterial({ color: 0x050d1c });
    this.sphere = new THREE.Mesh(sphereGeo, sphereMat);
    this.globe.add(this.sphere);

    // Graticule (lat/lng grid) for a technical, "cloud region" look.
    var gridGroup = new THREE.Group();
    var gridMat = new THREE.LineBasicMaterial({ color: COLORS.graticule, transparent: true, opacity: 0.32, depthWrite: false });
    var pts, geo, i, a, lat, theta, phi;
    for (i = -60; i <= 60; i += 30) {
      pts = [];
      lat = i * Math.PI / 180;
      for (a = 0; a <= 128; a++) {
        theta = (a / 128) * Math.PI * 2;
        pts.push(new THREE.Vector3(
          RADIUS * Math.cos(lat) * Math.cos(theta),
          RADIUS * Math.sin(lat),
          RADIUS * Math.cos(lat) * Math.sin(theta)
        ));
      }
      geo = new THREE.BufferGeometry().setFromPoints(pts);
      gridGroup.add(new THREE.Line(geo, gridMat));
    }
    for (i = 0; i < 360; i += 30) {
      pts = [];
      theta = i * Math.PI / 180;
      for (a = 0; a <= 128; a++) {
        phi = (a / 128) * Math.PI - Math.PI / 2;
        pts.push(new THREE.Vector3(
          RADIUS * Math.cos(phi) * Math.cos(theta),
          RADIUS * Math.sin(phi),
          RADIUS * Math.cos(phi) * Math.sin(theta)
        ));
      }
      geo = new THREE.BufferGeometry().setFromPoints(pts);
      gridGroup.add(new THREE.Line(geo, gridMat));
    }
    this.globe.add(gridGroup);

    // Holographic atmosphere: fresnel rim on the surface + soft outer halo.
    var glowVS = 'varying vec3 vN; void main(){ vN = normalize(normalMatrix * normal); gl_Position = projectionMatrix * modelViewMatrix * vec4(position,1.0); }';
    var rimMat = new THREE.ShaderMaterial({
      vertexShader: glowVS,
      fragmentShader: 'varying vec3 vN; void main(){ float f = pow(1.0 - max(dot(vN, vec3(0.0,0.0,1.0)),0.0), 2.6); gl_FragColor = vec4(0.32,0.62,1.0,1.0) * f * 0.95; }',
      blending: THREE.AdditiveBlending, transparent: true, depthWrite: false
    });
    this.globe.add(new THREE.Mesh(new THREE.SphereGeometry(RADIUS * 1.002, 64, 64), rimMat));
    var haloMat = new THREE.ShaderMaterial({
      vertexShader: glowVS,
      fragmentShader: 'varying vec3 vN; void main(){ float f = pow(max(0.66 - dot(vN, vec3(0.0,0.0,1.0)),0.0), 3.2); gl_FragColor = vec4(0.25,0.55,1.0,1.0) * f * 1.6; }',
      blending: THREE.AdditiveBlending, side: THREE.BackSide, transparent: true, depthWrite: false
    });
    this.scene.add(new THREE.Mesh(new THREE.SphereGeometry(RADIUS * 1.13, 64, 64), haloMat));

    // Lights.
    // UTC-driven sunlight: the illuminated hemisphere follows the actual
    // subsolar longitude, while users may still rotate the globe freely.
    this.ambientLight = new THREE.AmbientLight(0x25405f, 0.28);
    this.scene.add(this.ambientLight);
    this.sunLight = new THREE.DirectionalLight(0xfff1d4, 1.42);
    this.scene.add(this.sunLight);
    var rim = new THREE.DirectionalLight(0x3b82f6, 0.5);
    rim.position.set(-3, -1, -2);
    this.scene.add(rim);
    this.rimLight = rim;
    this._updateSolarLight();

    this.markerGroup = new THREE.Group();
    this.globe.add(this.markerGroup);

    this.dotTexture = makeDotTexture(64);
    this.raycaster = new THREE.Raycaster();
    this.pointer = new THREE.Vector2();
  };

  aetherGlobe.prototype.setCatalog = function (countries) {
    var self = this;
    if (this.markerGroup) {
      while (this.markerGroup.children.length) {
        this.markerGroup.remove(this.markerGroup.children[0]);
      }
    }
    this.markers = {};

    if (!countries || !countries.length) {
      return;
    }

    countries.forEach(function (country) {
      var nodeCount = country.nodeCount || 1;
      var pos = latLngToVector3(country.lat, country.lng, RADIUS * 1.02);
      var mat = new THREE.SpriteMaterial({
        map: self.dotTexture,
        color: COLORS.marker,
        transparent: true,
        depthTest: true,
        depthWrite: false
      });
      var sprite = new THREE.Sprite(mat);
      sprite.frustumCulled = false;
      sprite.scale.set(nodeCount > 1 ? 0.085 : 0.06, nodeCount > 1 ? 0.085 : 0.06, 1);
      sprite.position.copy(pos);
      sprite.userData.countryCode = country.id;
      self.markerGroup.add(sprite);

      self.markers[country.id] = {
        country: country,
        sprite: sprite,
        position: pos.clone(),
        nodeCount: nodeCount
      };
    });
  };

  /**
   * Render real coastline + country borders (Natural Earth 110m) onto the
   * globe. `geo` = { coast: [[lng,lat,lng,lat,...],...], border: [...] }.
   */
  aetherGlobe.prototype.setGeo = function (geo) {
    if (!geo) {
      return;
    }
    if (!this.geoGroup) {
      this.geoGroup = new THREE.Group();
      this.globe.add(this.geoGroup);
    }
    while (this.geoGroup.children.length) {
      this.geoGroup.remove(this.geoGroup.children[0]);
    }

    var coastMat = new THREE.LineBasicMaterial({ color: 0xa8d4ff, transparent: true, opacity: 1, depthWrite: false });
    var borderMat = new THREE.LineBasicMaterial({ color: 0x4f7fc0, transparent: true, opacity: 0.45, depthWrite: false });
    var self = this;

    function addPaths(paths, mat) {
      if (!paths) return;
      for (var i = 0; i < paths.length; i++) {
        var flat = paths[i];
        var pts = [];
        for (var j = 0; j + 1 < flat.length; j += 2) {
          pts.push(latLngToVector3(flat[j + 1], flat[j], RADIUS * 1.015));
        }
        if (pts.length >= 2) {
          var lineGeo = new THREE.BufferGeometry().setFromPoints(pts);
          var line = new THREE.Line(lineGeo, mat);
          line.frustumCulled = false;
          self.geoGroup.add(line);
        }
      }
    }

    addPaths(geo.coast, coastMat);
    addPaths(geo.border, borderMat);
  };

  aetherGlobe.prototype._bindEvents = function () {
    var self = this;
    var dom = this.renderer.domElement;

    function toPointer(e) {
      var rect = dom.getBoundingClientRect();
      var x = (e.clientX !== undefined) ? e.clientX : e.touches[0].clientX;
      var y = (e.clientY !== undefined) ? e.clientY : e.touches[0].clientY;
      self.pointer.x = ((x - rect.left) / rect.width) * 2 - 1;
      self.pointer.y = -((y - rect.top) / rect.height) * 2 + 1;
    }

    dom.addEventListener('mousedown', function (e) {
      self.isDragging = true;
      self._dragMoved = false;
      self.dragStart = { x: e.clientX, y: e.clientY, rotX: self.targetRotX, rotY: self.targetRotY };
      self._pauseAuto();
    });
    dom.addEventListener('mousemove', function (e) {
      if (!self.isDragging) return;
      var dx = e.clientX - self.dragStart.x;
      var dy = e.clientY - self.dragStart.y;
      if (Math.abs(dx) + Math.abs(dy) > 3) self._dragMoved = true;
      // Drag direction follows the hand: right drag rotates the visible globe right.
      self.targetRotY = self.dragStart.rotY + dx * 0.005;
      self.targetRotX = self._clamp(self.dragStart.rotX - dy * 0.005, -1.4, 1.4);
    });
    dom.addEventListener('mouseup', function () {
      self.isDragging = false;
    });
    dom.addEventListener('mouseleave', function () {
      self.isDragging = false;
    });

    dom.addEventListener('touchstart', function (e) {
      if (e.touches.length === 1) {
        self.isDragging = true;
        self._dragMoved = false;
        self.dragStart = { x: e.touches[0].clientX, y: e.touches[0].clientY, rotX: self.targetRotX, rotY: self.targetRotY };
        self._pauseAuto();
      }
    }, { passive: true });
    dom.addEventListener('touchmove', function (e) {
      if (!self.isDragging || e.touches.length !== 1) return;
      e.preventDefault();
      var dx = e.touches[0].clientX - self.dragStart.x;
      var dy = e.touches[0].clientY - self.dragStart.y;
      if (Math.abs(dx) + Math.abs(dy) > 6) self._dragMoved = true;
      // Keep touch interaction consistent with mouse interaction.
      self.targetRotY = self.dragStart.rotY + dx * 0.005;
      self.targetRotX = self._clamp(self.dragStart.rotX - dy * 0.005, -1.4, 1.4);
    }, { passive: false });
    dom.addEventListener('touchend', function () {
      self.isDragging = false;
    });

    dom.addEventListener('click', function (e) {
      if (self._dragMoved) {
        self._dragMoved = false;
        return;
      }
      toPointer(e);
      self._pick();
    });

    window.addEventListener('resize', function () {
      self.resize();
    });
  };

  aetherGlobe.prototype._pick = function () {
    var sprites = this.markerGroup.children.filter(function (c) {
      return c.isSprite;
    });
    if (!sprites.length) return;
    this.raycaster.setFromCamera(this.pointer, this.camera);
    var hits = this.raycaster.intersectObjects(sprites);
    if (hits.length) {
      var countryCode = hits[0].object.userData.countryCode;
      if (this.onSelectCountry) {
        this.onSelectCountry(countryCode);
      }
    }
  };

  aetherGlobe.prototype.selectCountry = function (code) {
    var m = this.markers[code];
    if (!m) return;
    var p = m.position.clone().normalize();
    var yaw = -Math.atan2(p.x, p.z);
    var r = Math.sqrt(p.x * p.x + p.z * p.z);
    var pitch = Math.atan2(p.y, r);
    this.targetRotY = yaw;
    this.targetRotX = pitch;
    this._setActive(code);
    this._pauseAuto(5000);
  };

  aetherGlobe.prototype._setActive = function (code) {
    this.activeCode = code;
    for (var id in this.markers) {
      var m = this.markers[id];
      m.sprite.material.color.set(id === code ? COLORS.markerActive : COLORS.marker);
      m.sprite.material.needsUpdate = true;
    }
  };

  aetherGlobe.prototype._pauseAuto = function (ms) {
    this.autoRotate = false;
    var self = this;
    clearTimeout(this._autoTimer);
    if (ms && !this._prefersReducedMotion()) {
      this._autoTimer = setTimeout(function () {
        self.autoRotate = true;
      }, ms);
    }
  };

  aetherGlobe.prototype._startLoop = function () {
    var self = this;
    function tick() {
      if (self.disposed) return;
      if (!self.paused) {
        self._update();
        self.renderer.render(self.scene, self.camera);
      }
      requestAnimationFrame(tick);
    }
    requestAnimationFrame(tick);
  };

  aetherGlobe.prototype._update = function () {
    var dt = this.clock.getDelta();
    if (this.autoRotate && !this.isDragging) {
      this.targetRotY += dt * 0.08;
    }
    this.rotY += (this.targetRotY - this.rotY) * Math.min(1, dt * 8);
    this.rotX += (this.targetRotX - this.rotX) * Math.min(1, dt * 8);
    this.globe.rotation.set(this.rotX, this.rotY, 0);
    this._updateSolarLight();
  };

  aetherGlobe.prototype._updateSolarLight = function () {
    if (!this.sunLight) return;
    var now = new Date();
    var utcHours = now.getUTCHours() + now.getUTCMinutes() / 60 + now.getUTCSeconds() / 3600;
    var start = Date.UTC(now.getUTCFullYear(), 0, 0);
    var day = Math.floor((now.getTime() - start) / 86400000);
    var declination = 23.44 * Math.sin((2 * Math.PI * (day - 81)) / 365);
    // At 12:00 UTC the subsolar longitude is approximately 0°. Each hour
    // moves it 15° westward, matching the planet's day/night progression.
    var longitude = 180 - utcHours * 15;
    var p = latLngToVector3(declination, longitude, 4.2);
    this.sunLight.position.copy(p);
    this.ambientLight.intensity = 0.24;
    if (this.rimLight) this.rimLight.intensity = 0.18;
  };

  aetherGlobe.prototype.resize = function () {
    if (this.disposed) return;
    var w = this.container.clientWidth || this.container.offsetWidth || 320;
    var h = this.container.clientHeight || this.container.offsetHeight || 320;
    this.camera.aspect = w / h;
    this.camera.updateProjectionMatrix();
    this.renderer.setSize(w, h);
  };

  aetherGlobe.prototype.pause = function () {
    this.paused = true;
  };

  aetherGlobe.prototype.resume = function () {
    this.paused = false;
    this.clock.getDelta();
  };

  aetherGlobe.prototype.destroy = function () {
    this.disposed = true;
    clearTimeout(this._autoTimer);
    if (this.renderer && this.renderer.domElement && this.renderer.domElement.parentNode) {
      this.renderer.domElement.parentNode.removeChild(this.renderer.domElement);
    }
    if (this.renderer) {
      this.renderer.dispose();
    }
  };

  global.aetherGlobe = aetherGlobe;
})(window);

