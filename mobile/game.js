import * as THREE from 'https://unpkg.com/three@0.160.0/build/three.module.js';

if ('serviceWorker' in navigator) {
  navigator.serviceWorker.register('./service-worker.js').catch(() => {});
}

const canvas = document.getElementById('game-canvas');
const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, powerPreference: 'high-performance' });
renderer.setPixelRatio(Math.min(window.devicePixelRatio, 1.8));
renderer.setSize(window.innerWidth, window.innerHeight);
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap;

const scene = new THREE.Scene();
scene.background = new THREE.Color(0x6ec6ff);
scene.fog = new THREE.FogExp2(0x89d4ff, 0.0042);

const camera = new THREE.PerspectiveCamera(62, window.innerWidth / window.innerHeight, 0.5, 450);

const hemiLight = new THREE.HemisphereLight(0xbbeeff, 0x3a4a3a, 0.9);
scene.add(hemiLight);

const sunLight = new THREE.DirectionalLight(0xfff4d6, 1.6);
sunLight.position.set(80, 120, 60);
sunLight.castShadow = true;
sunLight.shadow.mapSize.set(1024, 1024);
const d = 110;
sunLight.shadow.camera.left = -d; sunLight.shadow.camera.right = d;
sunLight.shadow.camera.top = d; sunLight.shadow.camera.bottom = -d;
scene.add(sunLight);

const state = {
  money: 500, wanted: 0, timeHours: 14, weather: 'Sonnig',
  inVehicle: null, camYaw: Math.PI, camPitch: 0.35, sprint: false,
  missionActive: true, missionIndex: 0, joystick: { x: 0, y: 0 }, keys: {}
};

const missions = [
  { name: 'Lieferung zum Ocean Beach', pos: new THREE.Vector3(38, 0.5, 30), reward: 350 },
  { name: 'Abholung Downtown Vice City', pos: new THREE.Vector3(-42, 0.5, -25), reward: 500 },
  { name: 'Treffpunkt Port Gellhorn', pos: new THREE.Vector3(-85, 0.5, 65), reward: 650 },
  { name: 'Fahrt durch Grassrivers', pos: new THREE.Vector3(75, 0.5, -75), reward: 800 }
];

function getDistrict(x, z) {
  if (x > 55 && z > 20) return 'Leonida Beach';
  if (x < -55 && z > 30) return 'Port Gellhorn';
  if (x > 40 && z < -40) return 'Grassrivers';
  if (x < -40 && z < -40) return 'Mount Kalaga';
  if (z < -15 && Math.abs(x) < 40) return 'Vice City Downtown';
  return 'Vice City';
}

const ground = new THREE.Mesh(new THREE.PlaneGeometry(360, 360), new THREE.MeshStandardMaterial({ color: 0x3b7a47, roughness: 0.95 }));
ground.rotation.x = -Math.PI / 2; ground.receiveShadow = true; scene.add(ground);

const beach = new THREE.Mesh(new THREE.PlaneGeometry(90, 360), new THREE.MeshStandardMaterial({ color: 0xeed49b, roughness: 0.98 }));
beach.rotation.x = -Math.PI / 2; beach.position.set(110, 0.03, 0); beach.receiveShadow = true; scene.add(beach);

const water = new THREE.Mesh(new THREE.PlaneGeometry(240, 460, 16, 16), new THREE.MeshStandardMaterial({
  color: 0x0088bb, roughness: 0.15, metalness: 0.35, transparent: true, opacity: 0.86
}));
water.rotation.x = -Math.PI / 2; water.position.set(185, -0.35, 0); scene.add(water);

const roadMat = new THREE.MeshStandardMaterial({ color: 0x2a2d34, roughness: 0.88 });
function addRoad(x, z, w, h) {
  const m = new THREE.Mesh(new THREE.PlaneGeometry(w, h), roadMat);
  m.rotation.x = -Math.PI / 2; m.position.set(x, 0.06, z); m.receiveShadow = true; scene.add(m);
}
addRoad(0, 0, 180, 12); addRoad(0, 45, 180, 10); addRoad(0, -45, 180, 10);
addRoad(-45, 0, 10, 180); addRoad(0, 0, 12, 180); addRoad(45, 0, 10, 180);

const buildingColors = [0xff8fab, 0x7bdff2, 0xf2f2f2, 0xffd166, 0x8d99ae, 0xc77dff];
for (let ix = -2; ix <= 1; ix++) {
  for (let iz = -2; iz <= 1; iz++) {
    const bx = ix * 32 - 14, bz = iz * 32 - 14;
    if (Math.abs(bx) < 12 || Math.abs(bz) < 12 || Math.abs(bx + 45) < 10 || Math.abs(bz + 45) < 10) continue;
    const h = 10 + Math.random() * 28;
    const mesh = new THREE.Mesh(new THREE.BoxGeometry(14, h, 14), new THREE.MeshStandardMaterial({
      color: buildingColors[Math.floor(Math.random() * buildingColors.length)], roughness: 0.65
    }));
    mesh.position.set(bx, h / 2, bz); mesh.castShadow = true; mesh.receiveShadow = true; scene.add(mesh);
  }
}

const hill = new THREE.Mesh(new THREE.ConeGeometry(38, 28, 12), new THREE.MeshStandardMaterial({ color: 0x2f5e3b, roughness: 0.98 }));
hill.position.set(-95, 13, -95); scene.add(hill);

for (let i = 0; i < 28; i++) {
  const x = 75 + Math.random() * 28, z = (Math.random() - 0.5) * 180;
  const trunk = new THREE.Mesh(new THREE.CylinderGeometry(0.3, 0.45, 7, 6), new THREE.MeshStandardMaterial({ color: 0x7a5230 }));
  trunk.position.set(x, 3.5, z); scene.add(trunk);
  const top = new THREE.Mesh(new THREE.DodecahedronGeometry(2.2, 0), new THREE.MeshStandardMaterial({ color: 0x2b9348 }));
  top.position.set(x, 7.2, z); scene.add(top);
}

const player = new THREE.Group();
const bodyMesh = new THREE.Mesh(new THREE.CapsuleGeometry(0.45, 1.0, 4, 8), new THREE.MeshStandardMaterial({ color: 0xff2a85, roughness: 0.6 }));
bodyMesh.position.y = 1.0; bodyMesh.castShadow = true; player.add(bodyMesh);
const headMesh = new THREE.Mesh(new THREE.SphereGeometry(0.32, 10, 10), new THREE.MeshStandardMaterial({ color: 0xffd1b3 }));
headMesh.position.y = 1.85; player.add(headMesh);
player.position.set(8, 0, 12); scene.add(player);

let playerVelY = 0, isGrounded = true;

const vehicles = [];
function createVehicle(type, x, z, color) {
  const g = new THREE.Group();
  let length = 4.2, width = 2.0, height = 1.2, maxSpeed = 28;
  if (type === 'bike') { length = 2.2; width = 0.7; height = 1.0; maxSpeed = 34; }
  else if (type === 'boat') { length = 5.4; width = 2.4; height = 1.0; maxSpeed = 26; }
  else if (type === 'police') { maxSpeed = 30; }
  const mesh = new THREE.Mesh(new THREE.BoxGeometry(width, height, length), new THREE.MeshStandardMaterial({ color, roughness: 0.4, metalness: 0.45 }));
  mesh.position.y = height / 2 + 0.25; mesh.castShadow = true; g.add(mesh);
  g.position.set(x, 0, z); scene.add(g);
  const v = { type, mesh: g, speed: 0, maxSpeed, yaw: 0, axis: Math.random() > 0.5 ? 'x' : 'z', dir: Math.random() > 0.5 ? 1 : -1 };
  vehicles.push(v);
  return v;
}
createVehicle('car', 14, 6, 0xff4d6d);
createVehicle('car', -12, 18, 0x00f5d4);
createVehicle('bike', 6, 20, 0xffee32);
createVehicle('boat', 112, 25, 0xffffff);
createVehicle('police', -35, 0, 0x1a1a2e);
for (let i = 0; i < 6; i++) createVehicle('traffic', (Math.random() - 0.5) * 90, 0, 0x4cc9f0);

const marker = new THREE.Mesh(new THREE.CylinderGeometry(2.2, 2.2, 0.4, 20), new THREE.MeshBasicMaterial({ color: 0xff2a85, transparent: true, opacity: 0.8 }));
scene.add(marker);
function updateMarker() {
  const m = missions[state.missionIndex % missions.length];
  marker.position.set(m.pos.x, 0.25, m.pos.z);
  document.getElementById('mission-box').textContent = `Mission: ${m.name} ($${m.reward})`;
}
updateMarker();

const toastEl = document.getElementById('toast');
let toastTimer;
function showToast(msg) {
  toastEl.textContent = msg; toastEl.classList.remove('hidden');
  clearTimeout(toastTimer); toastTimer = setTimeout(() => toastEl.classList.add('hidden'), 2600);
}

function updateHUD() {
  document.getElementById('money').textContent = `$${state.money}`;
  document.getElementById('phone-money').textContent = `$${state.money}`;
  document.getElementById('stars').textContent = '★'.repeat(state.wanted);
  const pos = state.inVehicle ? state.inVehicle.mesh.position : player.position;
  const dist = getDistrict(pos.x, pos.z);
  document.getElementById('district-label').textContent = dist;
  document.getElementById('phone-district').textContent = dist;
  document.getElementById('time-box').textContent = `${Math.floor(state.timeHours).toString().padStart(2, '0')}:00`;
}

const joyBase = document.getElementById('joystick-base');
const joyStick = document.getElementById('joystick-stick');
let joyActive = false, joyCenter = { x: 0, y: 0 };
joyBase.addEventListener('touchstart', (e) => {
  e.preventDefault(); joyActive = true;
  const r = joyBase.getBoundingClientRect();
  joyCenter = { x: r.left + r.width / 2, y: r.top + r.height / 2 };
});
joyBase.addEventListener('touchmove', (e) => {
  if (!joyActive) return;
  const t = e.touches[0];
  let dx = t.clientX - joyCenter.x, dy = t.clientY - joyCenter.y;
  const maxR = 44, len = Math.hypot(dx, dy);
  if (len > maxR) { dx = (dx / len) * maxR; dy = (dy / len) * maxR; }
  joyStick.style.transform = `translate(calc(-50% + ${dx}px), calc(-50% + ${dy}px))`;
  state.joystick.x = dx / maxR; state.joystick.y = dy / maxR;
});
function resetJoy() { joyActive = false; state.joystick.x = 0; state.joystick.y = 0; joyStick.style.transform = 'translate(-50%, -50%)'; }
joyBase.addEventListener('touchend', resetJoy); joyBase.addEventListener('touchcancel', resetJoy);

const lookZone = document.getElementById('look-zone');
let lastLook = null;
lookZone.addEventListener('touchstart', (e) => { lastLook = { x: e.touches[0].clientX, y: e.touches[0].clientY }; });
lookZone.addEventListener('touchmove', (e) => {
  if (!lastLook) return;
  const t = e.touches[0];
  state.camYaw -= (t.clientX - lastLook.x) * 0.008;
  state.camPitch = Math.max(0.15, Math.min(0.85, state.camPitch + (t.clientY - lastLook.y) * 0.005));
  lastLook = { x: t.clientX, y: t.clientY };
});
lookZone.addEventListener('touchend', () => { lastLook = null; });

document.getElementById('btn-jump').addEventListener('click', () => { if (!state.inVehicle && isGrounded) { playerVelY = 8.5; isGrounded = false; } });
document.getElementById('btn-sprint').addEventListener('click', () => { state.sprint = !state.sprint; showToast(state.sprint ? 'Sprint AN' : 'Sprint AUS'); });
document.getElementById('btn-enter').addEventListener('click', tryEnterVehicle);
document.getElementById('btn-exit').addEventListener('click', exitVehicle);

const phoneModal = document.getElementById('phone-modal');
document.getElementById('btn-phone').addEventListener('click', () => phoneModal.classList.remove('hidden'));
document.getElementById('btn-phone-close').addEventListener('click', () => phoneModal.classList.add('hidden'));
document.getElementById('btn-weather-toggle').addEventListener('click', () => {
  state.weather = state.weather === 'Sonnig' ? 'Abendsonne' : state.weather === 'Abendsonne' ? 'Nebel' : 'Sonnig';
  document.getElementById('phone-weather').textContent = state.weather;
  scene.fog.density = state.weather === 'Nebel' ? 0.011 : 0.0042;
});
document.getElementById('btn-time-skip').addEventListener('click', () => { state.timeHours = (state.timeHours + 6) % 24; showToast('Zeit vorgespult'); });
document.getElementById('btn-respawn').addEventListener('click', () => { exitVehicle(); player.position.set(85, 0, 12); phoneModal.classList.add('hidden'); });
document.getElementById('btn-mission-start').addEventListener('click', () => { state.missionActive = true; updateMarker(); phoneModal.classList.add('hidden'); showToast('GPS-Marker gesetzt'); });

window.addEventListener('keydown', (e) => {
  state.keys[e.code] = true;
  if (e.code === 'KeyE') state.inVehicle ? exitVehicle() : tryEnterVehicle();
  if (e.code === 'Space' && !state.inVehicle && isGrounded) { playerVelY = 8.5; isGrounded = false; }
});
window.addEventListener('keyup', (e) => { state.keys[e.code] = false; });

function getNearestVehicle() {
  let best = null, minDist = 6.0;
  for (const v of vehicles) {
    if (v.type === 'traffic') continue;
    const dist = player.position.distanceTo(v.mesh.position);
    if (dist < minDist) { minDist = dist; best = v; }
  }
  return best;
}
function tryEnterVehicle() {
  const v = getNearestVehicle(); if (!v) return;
  state.inVehicle = v; player.visible = false;
  document.getElementById('btn-enter').classList.add('hidden');
  document.getElementById('btn-exit').classList.remove('hidden');
  showToast(`Eingestiegen: ${v.type.toUpperCase()}`);
}
function exitVehicle() {
  if (!state.inVehicle) return;
  player.position.copy(state.inVehicle.mesh.position).add(new THREE.Vector3(2.8, 0, 0));
  player.visible = true; state.inVehicle = null;
  document.getElementById('btn-exit').classList.add('hidden');
}

const mmCtx = document.getElementById('minimap').getContext('2d');
function drawMinimap() {
  mmCtx.fillStyle = '#141b2d'; mmCtx.fillRect(0, 0, 120, 120);
  const scale = 0.45, cx = 60, cy = 60;
  mmCtx.fillStyle = '#006699'; mmCtx.fillRect(cx + 110 * scale, 0, 120, 120);
  mmCtx.strokeStyle = '#444b5e'; mmCtx.lineWidth = 3;
  mmCtx.beginPath(); mmCtx.moveTo(0, cy); mmCtx.lineTo(120, cy); mmCtx.moveTo(cx, 0); mmCtx.lineTo(cx, 120); mmCtx.stroke();
  mmCtx.fillStyle = '#ff2a85'; mmCtx.beginPath(); mmCtx.arc(cx + marker.position.x * scale, cy + marker.position.z * scale, 4, 0, Math.PI * 2); mmCtx.fill();
  const p = state.inVehicle ? state.inVehicle.mesh.position : player.position;
  mmCtx.fillStyle = '#3dff8f'; mmCtx.beginPath(); mmCtx.arc(cx + p.x * scale, cy + p.z * scale, 3.5, 0, Math.PI * 2); mmCtx.fill();
}

let lastTime = performance.now();
function animate(now) {
  requestAnimationFrame(animate);
  const dt = Math.min(0.05, (now - lastTime) / 1000); lastTime = now;
  state.timeHours = (state.timeHours + dt * 0.08) % 24;
  const isNight = state.timeHours < 6 || state.timeHours > 20;
  scene.background.setHex(isNight ? 0x0b1026 : 0x6ec6ff);
  sunLight.intensity = isNight ? 0.35 : 1.55;

  let inX = state.joystick.x, inY = state.joystick.y;
  if (state.keys['KeyA']) inX = -1; if (state.keys['KeyD']) inX = 1;
  if (state.keys['KeyW']) inY = -1; if (state.keys['KeyS']) inY = 1;

  if (!state.inVehicle) {
    const speed = state.sprint ? 12 : 7;
    const forward = new THREE.Vector3(-Math.sin(state.camYaw), 0, -Math.cos(state.camYaw));
    const right = new THREE.Vector3(Math.cos(state.camYaw), 0, -Math.sin(state.camYaw));
    const move = new THREE.Vector3().addScaledVector(forward, -inY).addScaledVector(right, inX);
    if (move.lengthSq() > 0.01) {
      move.normalize().multiplyScalar(speed * dt);
      player.position.add(move);
      player.rotation.y = Math.atan2(move.x, move.z);
    }
    playerVelY -= 20 * dt; player.position.y += playerVelY * dt;
    if (player.position.x > 118) { player.position.y = Math.max(-0.2, player.position.y); playerVelY = 0; isGrounded = true; }
    else if (player.position.y <= 0) { player.position.y = 0; playerVelY = 0; isGrounded = true; }
    document.getElementById('btn-enter').classList.toggle('hidden', !getNearestVehicle());
  } else {
    const v = state.inVehicle;
    v.speed += (-inY) * 18 * dt; v.speed *= 0.96; v.speed = Math.max(-10, Math.min(v.maxSpeed, v.speed));
    if (Math.abs(v.speed) > 0.5) v.yaw -= inX * 2.1 * dt * (v.speed >= 0 ? 1 : -1);
    v.mesh.rotation.y = v.yaw;
    v.mesh.position.x += Math.sin(v.yaw) * v.speed * dt;
    v.mesh.position.z += Math.cos(v.yaw) * v.speed * dt;
  }

  for (const v of vehicles) {
    if (v.type !== 'traffic') continue;
    v.mesh.position[v.axis] += v.dir * 8 * dt;
    if (Math.abs(v.mesh.position[v.axis]) > 95) v.dir *= -1;
  }

  const activePos = state.inVehicle ? state.inVehicle.mesh.position : player.position;
  if (state.missionActive && activePos.distanceTo(marker.position) < 4.5) {
    const m = missions[state.missionIndex % missions.length];
    state.money += m.reward; state.missionIndex++; updateMarker();
    showToast(`Mission erfüllt! +$${m.reward}`);
  }

  const target = state.inVehicle ? state.inVehicle.mesh.position : player.position;
  const dist = state.inVehicle ? 14 : 9.5;
  camera.position.set(
    target.x + Math.sin(state.camYaw) * Math.cos(state.camPitch) * dist,
    target.y + Math.sin(state.camPitch) * dist + 2.5,
    target.z + Math.cos(state.camYaw) * Math.cos(state.camPitch) * dist
  );
  camera.lookAt(target.x, target.y + 1.4, target.z);

  updateHUD(); drawMinimap(); renderer.render(scene, camera);
}

window.addEventListener('resize', () => {
  camera.aspect = window.innerWidth / window.innerHeight;
  camera.updateProjectionMatrix();
  renderer.setSize(window.innerWidth, window.innerHeight);
});

showToast('Willkommen in Leonida! Gehe zum pinken Marker.');
requestAnimationFrame(animate);
