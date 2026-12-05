import * as THREE from './vendor/three.module.js';

const ROOT = '/templates/aethertech-cloud';
const reduceMotion = matchMedia('(prefers-reduced-motion: reduce)').matches;
const toVector = (lat, lng, radius = 2) => {
  const phi = (90 - lat) * Math.PI / 180;
  const theta = (lng + 180) * Math.PI / 180;
  return new THREE.Vector3(-radius * Math.sin(phi) * Math.cos(theta), radius * Math.cos(phi), radius * Math.sin(phi) * Math.sin(theta));
};

function statusLabel(status) {
  return status === 'online' ? '可用' : status === 'limited' ? '余量有限' : '维护中';
}

export async function mountGlobe(root, options = {}) {
  const canvas = root.querySelector('canvas');
  const panel = root.querySelector('[data-globe-panel]');
  const fallback = root.querySelector('[data-globe-fallback]');
  if (!canvas) return;

  const [nodes, world] = await Promise.all([
    fetch(`${ROOT}/data/nodes.json?v=20261017c`).then((response) => response.json()),
    fetch(`${ROOT}/data/world-lines.json?v=20261017c`).then((response) => response.json())
  ]);

  const renderer = new THREE.WebGLRenderer({ canvas, alpha: true, antialias: true, powerPreference: 'high-performance' });
  renderer.setPixelRatio(Math.min(devicePixelRatio, 1.75));
  renderer.outputColorSpace = THREE.SRGBColorSpace;
  const scene = new THREE.Scene();
  const camera = new THREE.PerspectiveCamera(36, 1, .1, 100);
  camera.position.set(0, .1, options.mode === 'store' ? 7.4 : 6.4);
  scene.add(new THREE.AmbientLight(0x77aacc, 1.3));
  const light = new THREE.DirectionalLight(0xaadfff, 3.4);
  light.position.set(-3, 4, 5);
  scene.add(light);

  const globe = new THREE.Group();
  globe.rotation.set(.12, -2.35, -.05);
  scene.add(globe);
  const sphere = new THREE.Mesh(
    new THREE.SphereGeometry(1.96, 48, 32),
    new THREE.MeshPhongMaterial({ color: 0x061b2b, emissive: 0x03101b, specular: 0x4caee8, shininess: 24, transparent: true, opacity: .96 })
  );
  globe.add(sphere);
  globe.add(new THREE.Mesh(
    new THREE.SphereGeometry(2.025, 48, 32),
    new THREE.MeshBasicMaterial({ color: 0x49bfff, wireframe: true, transparent: true, opacity: .055, depthWrite: false })
  ));

  const borderMaterial = new THREE.LineBasicMaterial({ color: 0x7ed8ff, transparent: true, opacity: .38, depthWrite: false });
  for (const line of [...world.rings, ...world.internal]) {
    const points = line.filter((_, index) => index % 2 === 0 || index === line.length - 1).map(([lng, lat]) => toVector(lat, lng, 2.015));
    if (points.length > 1) globe.add(new THREE.Line(new THREE.BufferGeometry().setFromPoints(points), borderMaterial));
  }

  const cityCounts = new Map();
  const cityIndexes = new Map();
  nodes.forEach((node) => cityCounts.set(node.city, (cityCounts.get(node.city) || 0) + 1));
  const markerGroup = new THREE.Group();
  globe.add(markerGroup);
  const markers = [];
  for (const node of nodes) {
    const index = cityIndexes.get(node.city) || 0;
    cityIndexes.set(node.city, index + 1);
    const count = cityCounts.get(node.city);
    const offset = count > 1 ? (index - (count - 1) / 2) * 1.25 : 0;
    const position = toVector(node.latitude + offset, node.longitude + offset, 2.08);
    const group = new THREE.Group();
    group.position.copy(position);
    group.lookAt(new THREE.Vector3(0, 0, 0));
    const color = node.status === 'online' ? 0x65dcff : 0xff985e;
    const dot = new THREE.Mesh(new THREE.SphereGeometry(.055, 14, 10), new THREE.MeshBasicMaterial({ color }));
    dot.userData.node = node;
    group.add(dot);
    const halo = new THREE.Mesh(new THREE.RingGeometry(.085, .13, 24), new THREE.MeshBasicMaterial({ color, transparent: true, opacity: .7, side: THREE.DoubleSide, depthWrite: false }));
    halo.userData.node = node;
    halo.position.z = -.002;
    group.add(halo);
    markerGroup.add(group);
    markers.push(dot, halo);
  }

  const starsGeometry = new THREE.BufferGeometry();
  const stars = new Float32Array(900 * 3);
  for (let index = 0; index < stars.length; index += 3) {
    const radius = 8 + Math.random() * 10;
    const theta = Math.random() * Math.PI * 2;
    const phi = Math.acos(2 * Math.random() - 1);
    stars[index] = radius * Math.sin(phi) * Math.cos(theta);
    stars[index + 1] = radius * Math.cos(phi);
    stars[index + 2] = radius * Math.sin(phi) * Math.sin(theta);
  }
  starsGeometry.setAttribute('position', new THREE.BufferAttribute(stars, 3));
  scene.add(new THREE.Points(starsGeometry, new THREE.PointsMaterial({ color: 0xb9e9ff, size: .018, transparent: true, opacity: .55 })));

  const route = location.pathname.split('/store/')[1]?.split('/')[0] || new URLSearchParams(location.search).get('rp')?.split('/store/')[1];
  let selected = nodes.find((node) => node.route === route) || nodes.find((node) => node.id === options.selectedId) || nodes[0];
  const buttons = [];
  const showNode = (node) => {
    selected = node;
    const previewTheme = new URLSearchParams(location.search).get('systpl');
    const themeParam = previewTheme ? `&systpl=${encodeURIComponent(previewTheme)}` : '';
    const productUrl = `${location.origin}/index.php?rp=/store/${node.route}&aetherNode=${encodeURIComponent(node.id)}${themeParam}`;
    if (panel) panel.innerHTML = `<div class="lyer-node-eyebrow"><span></span>${node.id}</div><h3>${node.name}</h3><p>${node.latitude.toFixed(4)}°, ${node.longitude.toFixed(4)}°</p><div class="lyer-node-metrics"><b>${statusLabel(node.status)}</b><span>${node.latency} ms <small>模拟延迟</small></span><span>${node.types.join(' / ')}</span></div>${options.mode === 'store' ? `<a class="lyer-enter-node" href="${productUrl}">进入node products舱 <b>→</b></a>` : ''}<small class="lyer-demo-label">status、库存与延迟均为原型演示数据</small>`;
    buttons.forEach((button) => button.classList.toggle('is-active', button.dataset.node === node.id));
  };

  if (fallback) {
    fallback.innerHTML = nodes.map((node) => `<button type="button" data-node="${node.id}"><span>${node.city}</span><small>${node.types.join(' · ')}</small></button>`).join('');
    fallback.querySelectorAll('button').forEach((button) => {
      buttons.push(button);
      button.addEventListener('click', () => showNode(nodes.find((node) => node.id === button.dataset.node)));
    });
  }
  showNode(selected);

  const raycaster = new THREE.Raycaster();
  const pointer = new THREE.Vector2();
  let dragging = false;
  let moved = false;
  let previousX = 0;
  let previousY = 0;
  canvas.addEventListener('pointerdown', (event) => { dragging = true; moved = false; previousX = event.clientX; previousY = event.clientY; canvas.setPointerCapture(event.pointerId); });
  canvas.addEventListener('pointermove', (event) => {
    if (!dragging) return;
    const dx = event.clientX - previousX;
    const dy = event.clientY - previousY;
    moved ||= Math.abs(dx) + Math.abs(dy) > 3;
    globe.rotation.y += dx * .006;
    globe.rotation.x = THREE.MathUtils.clamp(globe.rotation.x + dy * .004, -1.1, 1.1);
    previousX = event.clientX;
    previousY = event.clientY;
  });
  canvas.addEventListener('pointerup', (event) => {
    dragging = false;
    if (moved) return;
    const rect = canvas.getBoundingClientRect();
    pointer.set((event.clientX - rect.left) / rect.width * 2 - 1, -((event.clientY - rect.top) / rect.height) * 2 + 1);
    raycaster.setFromCamera(pointer, camera);
    const hit = raycaster.intersectObjects(markers, false)[0];
    if (hit?.object.userData.node) showNode(hit.object.userData.node);
  });
  canvas.addEventListener('wheel', (event) => { event.preventDefault(); camera.position.z = THREE.MathUtils.clamp(camera.position.z + event.deltaY * .004, 4.6, 9); }, { passive: false });

  const resize = () => {
    const width = root.clientWidth;
    const height = root.clientHeight;
    renderer.setSize(width, height, false);
    camera.aspect = width / Math.max(height, 1);
    camera.updateProjectionMatrix();
  };
  const observer = new ResizeObserver(resize);
  observer.observe(root);
  resize();
  root.classList.add('is-ready');
  let frame = 0;
  const render = () => {
    frame = requestAnimationFrame(render);
    if (!reduceMotion && !dragging) globe.rotation.y += .0007;
    renderer.render(scene, camera);
  };
  render();
  document.addEventListener('visibilitychange', () => {
    if (document.hidden) cancelAnimationFrame(frame);
    else render();
  });
}
