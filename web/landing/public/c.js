// Kith landing: idioma, waitlist, historia del sobre ligada al scroll, mapa y marca líquida. Sin dependencias.
const $ = (s, root = document) => root.querySelector(s);
const $$ = (s, root = document) => [...root.querySelectorAll(s)];
const root = document.documentElement;
const reduce = matchMedia('(prefers-reduced-motion: reduce)');
const clamp = x => Math.max(0, Math.min(1, x));

/* ---------- Idioma (inglés por defecto; ?lang= y localStorage) ---------- */
const T = {
  en: {
    title: 'Kith · A blind coffee in Madrid',
    skip: 'Skip to content', how: 'How it works', join: 'Join', cta: 'Join the waitlist',
    location: 'Coming soon to Madrid',
    h1: 'You won’t<br>know who.<br>You’ll know why.',
    lead: 'A blind coffee with someone from your community. First you find out what you can bring each other. Names come when you meet.',
    open: 'Open the envelope', shut: 'Close the envelope',
    letter: '<strong>A coffee in Madrid</strong>You know design.<br>Someone knows sales.<br>Swap ideas?',
    hint: 'Scroll to open',
    tag: 'Nova House · Thursday, 6:30 pm', ana: 'Sales · Madrid', 'ana-q': '“How did you get your first client to say yes?”',
    'close-h': 'Shall we save you a seat?', 'close-p': 'We’ll email you when we open in Madrid. No spam, and you can leave anytime.',
    top: 'Kith, back to top', legal: 'Terms &amp; privacy', close: 'Close',
    'd-title': 'Join the waitlist', 'd-info': 'We’ll let you know when we open in Madrid.',
    'f-name': 'Name', 'f-name-ph': 'Your name', 'f-email': 'Email', 'f-email-ph': 'you@email.com',
    'f-busca': 'What are you looking for in Kith?',
    o0: 'Choose one', o1: 'Meet people', o2: 'Find someone to build with', o3: 'Learn from others', o4: 'Share what I know', o5: 'Just exploring',
    consent: 'I accept Kith’s <a href="/legal" target="_blank" rel="noopener">terms and privacy policy</a>.',
    eName: 'Tell us your name.', eEmail: 'That email doesn’t look right.', eBusca: 'Pick the one that fits best.', eAcepto: 'We need your OK to save your seat.',
    saving: 'Saving…', eServer: 'We couldn’t save your spot. Please try again.', eNet: 'No connection. Check your internet and try again.',
    eCheck: 'Please check your details and try again.',
    'ok-title': 'You’re in!', 'ok-p': 'We’ll write to you as soon as Kith opens in Madrid.', 'ok-again': 'Welcome back! We’ve updated your details.',
    'ok-back': 'Back to Kith', onList: 'You’re on the list ✓',
  },
  es: {
    title: 'Kith · Un café a ciegas en Madrid',
    skip: 'Saltar al contenido', how: 'Cómo funciona', join: 'Apuntarme', cta: 'Apuntarme a la waitlist',
    location: 'Próximamente en Madrid',
    h1: 'No sabrás<br>con quién.<br>Sabrás por qué.',
    lead: 'Un café a ciegas con alguien de tu comunidad. Primero descubres qué podéis aportaros. Los nombres, al conoceros.',
    open: 'Abrir el sobre', shut: 'Cerrar el sobre',
    letter: '<strong>Un café en Madrid</strong>Tú sabes diseñar.<br>Alguien sabe vender.<br>¿Compartís ideas?',
    hint: 'Desliza para abrir',
    tag: 'Nova House · Jueves, 18:30', ana: 'Ventas · Madrid', 'ana-q': '«¿Cómo conseguiste que tu primer cliente te dijera que sí?»',
    'close-h': '¿Te guardamos sitio?', 'close-p': 'Te escribimos cuando abramos en Madrid. Sin spam, y te borras cuando quieras.',
    top: 'Kith, volver arriba', legal: 'Términos y privacidad', close: 'Cerrar',
    'd-title': 'Apúntate a la waitlist', 'd-info': 'Te avisamos cuando abramos en Madrid.',
    'f-name': 'Nombre', 'f-name-ph': 'Tu nombre', 'f-email': 'Correo', 'f-email-ph': 'tu@correo.com',
    'f-busca': '¿Qué buscas en Kith?',
    o0: 'Elige una opción', o1: 'Conocer gente', o2: 'Buscar con quién colaborar', o3: 'Aprender de otros', o4: 'Compartir lo que sé', o5: 'Explorar sin más',
    consent: 'Acepto los <a href="/legal" target="_blank" rel="noopener">términos y la privacidad</a> de Kith.',
    eName: 'Dinos tu nombre.', eEmail: 'Revisa el correo, parece que falta algo.', eBusca: 'Elige la opción que más encaje.', eAcepto: 'Necesitamos tu permiso para guardarte sitio.',
    saving: 'Guardando…', eServer: 'No hemos podido guardar tu sitio. Prueba otra vez.', eNet: 'Sin conexión. Revisa tu internet y prueba otra vez.',
    eCheck: 'Revisa tus datos y prueba otra vez.',
    'ok-title': '¡Ya estás dentro!', 'ok-p': 'Te escribiremos en cuanto Kith abra en Madrid.', 'ok-again': '¡Hola otra vez! Hemos actualizado tus datos.',
    'ok-back': 'Volver a Kith', onList: 'Ya estás en la lista ✓',
  },
};
let lang = root.lang === 'es' ? 'es' : 'en';
const t = key => T[lang][key];
let registered = false;

function applyLang(next, remember) {
  lang = next === 'es' ? 'es' : 'en';
  root.lang = lang;
  if (remember) {
    try { localStorage.setItem('kith-lang', lang); } catch {}
    const url = new URL(location.href);
    if (url.searchParams.has('lang')) { url.searchParams.delete('lang'); history.replaceState(history.state, '', url); }
  }
  document.title = t('title');
  for (const node of $$('[data-i18n]')) {
    const value = t(node.dataset.i18n);
    if (value !== undefined) node.innerHTML = value;
  }
  for (const node of $$('[data-i18n-attr]')) {
    for (const pair of node.dataset.i18nAttr.split(';')) {
      const [attr, key] = pair.split(':');
      node.setAttribute(attr, t(key));
    }
  }
  for (const button of $$('[data-lang]')) button.setAttribute('aria-pressed', button.dataset.lang === lang);
  syncEnvelopeLabels();
  if (registered) markRegistered();
  if (!$('.success').hidden) $('#signup-title').textContent = t('ok-title');
  for (const input of $$('[aria-invalid=true]')) validate(input);
}
for (const button of $$('[data-lang]')) button.onclick = () => applyLang(button.dataset.lang, true);

/* ---------- Origen y contadores anónimos ---------- */
const params = new URLSearchParams(location.search);
// ?src=n|cc|ex (enlaces cortos) o utm_*; se guarda en la sesión por si la persona vuelve de /legal sin la query.
const origin = (() => {
  const fromUrl = (params.get('src') || params.get('utm_campaign') || params.get('utm_source') || '').trim().toLowerCase().slice(0, 40);
  try {
    if (fromUrl) sessionStorage.setItem('kith-src', fromUrl);
    return fromUrl || sessionStorage.getItem('kith-src') || 'web';
  } catch { return fromUrl || 'web'; }
})();
const community = (params.get('utm_source') || '').trim().slice(0, 100) || undefined;
function count(tipo) {
  const key = 'kith-ev-' + tipo;
  try { if (sessionStorage.getItem(key)) return; sessionStorage.setItem(key, '1'); } catch {}
  fetch('/api/evento', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ tipo, origen: origin }), keepalive: true }).catch(() => {});
}
count('visita');

/* ---------- Waitlist ---------- */
const signup = $('#signup');
const form = $('form', signup);
const submit = $('.btn[type=submit]', form);
const statusText = $('.status', form);
const success = $('.success', signup);
const nativeDialog = typeof signup.showModal === 'function';
let opener = null;
let veil = null;

function openSignup(from) {
  opener = from || document.activeElement;
  count('formulario');
  if (nativeDialog) {
    if (!signup.open) signup.showModal();
  } else {
    // Sin <dialog> (navegadores viejos): mismo aspecto con un velo y foco a mano.
    veil = veil || Object.assign(document.createElement('div'), { className: 'dialog-veil', onclick: closeSignup });
    document.body.append(veil);
    signup.classList.add('fallback');
    signup.setAttribute('open', '');
    signup.setAttribute('role', 'dialog');
    signup.setAttribute('aria-modal', 'true');
  }
  // En móvil no abrimos el teclado de golpe: el foco va al diálogo y la persona elige el campo.
  const first = !success.hidden ? $('.done', signup) : matchMedia('(pointer: coarse)').matches ? signup : form.elements.nombre;
  setTimeout(() => first.focus({ preventScroll: true }), nativeDialog ? 0 : 30);
}
function closeSignup() {
  if (nativeDialog) { if (signup.open) signup.close(); return; }
  signup.removeAttribute('open');
  veil?.remove();
  afterClose();
}
function afterClose() {
  if (opener && document.contains(opener) && opener.offsetParent) opener.focus({ preventScroll: true });
  if (location.hash === '#lista') history.replaceState(history.state, '', location.pathname + location.search);
}
signup.addEventListener('close', afterClose);
$('.close', signup).onclick = closeSignup;
$('.done', signup).onclick = closeSignup;
document.addEventListener('keydown', event => {
  if (event.key === 'Escape' && !nativeDialog && signup.hasAttribute('open')) closeSignup();
});
signup.addEventListener('click', event => {
  if (event.target !== signup) return;
  const r = signup.getBoundingClientRect();
  if (event.clientX < r.left || event.clientX > r.right || event.clientY < r.top || event.clientY > r.bottom) closeSignup();
});
for (const link of $$('[data-signup]')) {
  link.setAttribute('aria-haspopup', 'dialog');
  link.addEventListener('click', event => { event.preventDefault(); openSignup(link); });
}

const errors = { nombre: 'eName', email: 'eEmail', busca: 'eBusca', acepto: 'eAcepto' };
const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
function validate(input) {
  const ok = input.name === 'email' ? EMAIL.test(input.value.trim())
    : input.type === 'checkbox' ? input.checked
    : input.value.trim() !== '';
  input.setAttribute('aria-invalid', !ok);
  $('#' + input.getAttribute('aria-describedby')).textContent = ok ? '' : t(errors[input.name]);
  return ok;
}
for (const name of Object.keys(errors)) {
  const input = form.elements[name];
  // Se corrige en cuanto escribes; el error solo aparece al salir del campo o al enviar.
  input.addEventListener(input.type === 'checkbox' || input.tagName === 'SELECT' ? 'change' : 'input', () => {
    if (input.getAttribute('aria-invalid') === 'true') validate(input);
  });
  if (input.type !== 'checkbox') input.addEventListener('blur', () => { if (input.value.trim()) validate(input); });
}

function markRegistered() {
  for (const label of $$('[data-signup] .t')) label.textContent = t('onList');
}
let sending = false;
form.addEventListener('submit', async event => {
  event.preventDefault();
  if (sending) return;
  const invalid = Object.keys(errors).map(name => form.elements[name]).filter(input => !validate(input));
  statusText.className = 'status';
  if (invalid.length) { statusText.textContent = ''; invalid[0].focus(); return; }
  sending = true;
  submit.setAttribute('aria-busy', 'true');
  statusText.textContent = t('saving');
  const data = Object.fromEntries(new FormData(form));
  try {
    const response = await fetch('/api/alta', {
      method: 'POST', headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ ...data, email: data.email.trim(), comunidad: community, acepto: data.acepto === 'on', rol: 'profesional', ciudad: 'Madrid', origen: origin }),
      signal: AbortSignal.timeout?.(12000),
    });
    const result = await response.json().catch(() => ({}));
    if (!response.ok || result.ok !== true) {
      statusText.className = 'status bad';
      statusText.textContent = response.status === 400 ? (lang === 'es' && result.error ? result.error + '.' : t('eCheck')) : t('eServer');
      return;
    }
    registered = true;
    const again = result.nuevo === false;
    form.reset();
    for (const input of $$('[aria-invalid]', form)) input.removeAttribute('aria-invalid');
    statusText.textContent = '';
    form.hidden = true;
    $('#signup-info').hidden = true;
    $('#signup-title').textContent = t('ok-title');
    $('.success-text').textContent = again ? t('ok-again') : t('ok-p');
    success.hidden = false;
    $('.done', signup).focus({ preventScroll: true });
    markRegistered();
  } catch {
    statusText.className = 'status bad';
    statusText.textContent = t('eNet');
  } finally {
    sending = false;
    submit.removeAttribute('aria-busy');
  }
});

/* ---------- Sobre: la portada cuenta una historia con el scroll ---------- */
// --p va de 0 a 1 a lo largo de la portada: el sobre va al centro, se abre y la carta crece hasta llenar la pantalla.
// Con animation-timeline lo mueve el CSS (story-css); sin él, render() escribe --p. Con reduced motion no hay recorrido
// y el sobre se abre al tocarlo.
const sky = $('.sky');
const scene = $('.scene');
const envelope = $('.envelope');
const supportsScrollTimeline = window.CSS?.supports?.('animation-timeline: scroll()') ?? false;
const story = () => !reduce.matches;
function syncEnvelopeLabels() {
  const open = envelope.getAttribute('aria-expanded') === 'true';
  $('.sr', envelope).textContent = open ? t('shut') : t('open');
}
function setOpen(open) {
  if (open === (envelope.getAttribute('aria-expanded') === 'true')) return;
  envelope.setAttribute('aria-expanded', open);
  syncEnvelopeLabels();
}
const trackLength = () => Math.max(1, sky.offsetHeight - innerHeight);
const PAPER = .415; // --p en el que la carta ya es la página y empieza el contenido
// Scroll guiado y suave (1,8 s); cualquier gesto de la persona lo corta.
let glideFrame = 0;
function glide(target) {
  cancelAnimationFrame(glideFrame);
  const from = scrollY, delta = target - from, start = performance.now(), ms = 1800;
  const ease = t => t < .5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2;
  root.style.scrollBehavior = 'auto';
  const step = now => {
    const t = clamp((now - start) / ms);
    scrollTo(0, from + delta * ease(t));
    if (t < 1) glideFrame = requestAnimationFrame(step);
    else root.style.scrollBehavior = '';
  };
  glideFrame = requestAnimationFrame(step);
}
for (const type of ['wheel', 'touchstart', 'keydown']) addEventListener(type, () => { if (glideFrame) { cancelAnimationFrame(glideFrame); glideFrame = 0; root.style.scrollBehavior = ''; } }, { passive: true });
envelope.onclick = () => {
  const open = envelope.getAttribute('aria-expanded') === 'true';
  // En la historia, tocar el sobre lleva el scroll al momento en que la carta ya ha salido (o de vuelta arriba).
  if (story()) glide(open ? 0 : sky.offsetTop + trackLength() * PAPER);
  else setOpen(!open);
};
function useScrollMotion() {
  sky.classList.toggle('story-on', story());
  sky.classList.toggle('story-css', story() && supportsScrollTimeline);
  if (!story()) scene.style.removeProperty('--p');
}
// Cuánto tiene que crecer la carta para tapar la pantalla (la carta mide ~88 % × 58 % del sobre).
function measureFill() {
  const w = $('.art').offsetWidth * 1.08;
  const fill = Math.max(innerWidth / (w * .88), innerHeight / (w * .58)) * 1.12 - 1;
  scene.style.setProperty('--fill', fill.toFixed(2));
}
useScrollMotion();

/* ---------- Scroll: portada, mapa, cierre y color de bordes ---------- */
const stage = $('.stage');
const footer = $('footer');
const route = $('.ruta');
const walker = $('.walker');
const meters = $('.metros');
const distance = route.getTotalLength();
// Huellas alternas a lo largo de la ruta, como en la app.
const prints = Array.from({ length: 14 }, (_, i) => {
  const at = (i + .5) / 14;
  const p = route.getPointAtLength(distance * at);
  const q = route.getPointAtLength(Math.min(distance, distance * at + 1));
  const angle = Math.atan2(q.y - p.y, q.x - p.x) * 180 / Math.PI + 90;
  const shape = document.createElementNS(route.namespaceURI, 'path');
  shape.setAttribute('d', 'M-5 0a5 7.5 0 1 0 10 0a5 7.5 0 1 0-10 0');
  shape.setAttribute('transform', `translate(${p.x} ${p.y}) rotate(${angle}) translate(${i % 2 ? 8 : -8} 0)`);
  $('.pasos').append(shape);
  return { shape, at };
});
let lastTravel = -1;
let frame = 0;
const paper = $('.paper');
const pins = $$('.pin');
const mapPin = $('.pin-map');
function showSteps(holder, items, index) {
  if (holder.dataset.step === String(index)) return;
  holder.dataset.step = index;
  items.forEach((item, i) => {
    item.classList.toggle('on', i === index);
    item.classList.toggle('past', i < index);
  });
}
// Mapa: la ruta se dibuja (0–.4), la brújula cuenta los metros (.42–.68) y aparece Ana (.72).
function mapStory(q, still) {
  const travel = still ? 1 : clamp(q / .38);
  const beat = still ? 0 : q < .4 ? 0 : q < .7 ? 1 : 2;
  showSteps(mapPin, $$('.beat', mapPin), beat);
  $('.cerca').textContent = String(Math.round((1 - clamp((q - .42) / .26)) * 30) / 10).replace('.', lang === 'es' ? ',' : '.') + ' m';
  if (travel === lastTravel) return;
  lastTravel = travel;
  stage.style.setProperty('--remaining', 1 - travel);
  const point = route.getPointAtLength(distance * travel);
  walker.setAttribute('cx', point.x);
  walker.setAttribute('cy', point.y);
  walker.style.opacity = travel > .985 ? 0 : 1;
  for (const { shape, at } of prints) shape.style.opacity = travel > at ? .5 : 0;
  meters.textContent = Math.round((1 - travel) * 35) * 10 + ' m';
  stage.classList.toggle('llegado', travel > .985);
}
// Por qué es distinto: las tres cartas se reparten una a una y luego la frase final.
function bandStory(q, still) {
  const points = $$('.point', pinBand);
  const shown = still ? 3 : [.06, .3, .54].filter(at => q > at).length;
  points.forEach((point, i) => {
    point.classList.toggle('on', i < shown);
    point.classList.toggle('under', i < shown - 1);
  });
  $('.later', pinBand).classList.toggle('on', still || q > .74);
}
const pinBand = $('.pin-band');
function render() {
  frame = 0;
  const h = Math.max(1, innerHeight);
  const still = reduce.matches;
  const hero = sky.getBoundingClientRect();
  const end = footer.getBoundingClientRect();
  const p = still ? 0 : clamp(scrollY / trackLength());
  if (!still && !supportsScrollTimeline) scene.style.setProperty('--p', p.toFixed(4));
  if (!still) setOpen(p > .2);
  // Papel: tres pasos repartidos entre --p .46 y 1.
  showSteps(paper, $$('.step', paper), still ? -1 : p < .44 ? -1 : Math.min(2, Math.floor(clamp((p - .46) / .5) * 3)));
  // Secciones fijadas: --q de 0 a 1 mientras la sección está en pantalla.
  for (const pin of pins) {
    const r = pin.getBoundingClientRect();
    const q = still ? 1 : clamp(-r.top / Math.max(1, r.height - h));
    pin.style.setProperty('--q', q.toFixed(4));
    if (pin === mapPin) mapStory(q, still);
    else bandStory(q, still);
  }
  const close = still ? 1 : clamp((h - end.top) / Math.max(1, end.height));
  footer.style.setProperty('--float', 48 * (1 - close) + 'px');
  footer.style.setProperty('--size', .9 + close * .1);
  footer.style.setProperty('--blue-y', close * 100 + '%');
  liquid?.scroll(close);
  // Bordes de Safari: azul mientras se ve el cielo o el cierre; blanco cuando la carta ya llenó la pantalla.
  root.classList.toggle('mid', (still ? hero.bottom < 40 : p > .3) && end.top > h - 40);
}
function schedule() { if (!frame) frame = requestAnimationFrame(render); }
addEventListener('scroll', schedule, { passive: true });
addEventListener('resize', () => { measureFill(); schedule(); });
addEventListener('pageshow', schedule);
reduce.addEventListener('change', () => { useScrollMotion(); schedule(); });
document.fonts?.ready.then(schedule);

/* ---------- Entradas al hacer scroll (sin view() en CSS: IntersectionObserver) ---------- */
const viewTimeline = window.CSS?.supports?.('animation-timeline: view()') ?? false;
if (!viewTimeline && 'IntersectionObserver' in window) {
  const seen = new IntersectionObserver(entries => {
    for (const e of entries) if (e.isIntersecting) { e.target.classList.add('in'); seen.unobserve(e.target); }
  }, { rootMargin: '0px 0px -12% 0px' });
  for (const node of $$('.reveal')) seen.observe(node);
} else if (!viewTimeline) {
  for (const node of $$('.reveal')) node.classList.add('in');
}

/* ---------- Marca de cristal blanca que se comporta como agua ---------- */
// Una sola imagen, /kith/kith-cristal.png (cambiarla es reemplazar ese archivo). WebGL: un quad con la imagen como textura. Lente y brillo siguen al puntero, cada toque deja una onda y, en móvil,
// el brillo se mueve con el scroll (o con la inclinación si el navegador la da). Solo dibuja mientras se ve y algo se mueve.
const liquid = (() => {
  const link = $('.wordmark');
  const img = $('img', link);
  if (reduce.matches) return null;
  const canvas = document.createElement('canvas');
  canvas.setAttribute('aria-hidden', 'true');
  const gl = canvas.getContext('webgl', { alpha: true, premultipliedAlpha: true, antialias: false, powerPreference: 'low-power' });
  if (!gl) return null;
  const vs = 'attribute vec2 p;varying vec2 v;void main(){v=vec2(p.x*.5+.5,.5-p.y*.5);gl_Position=vec4(p,0.,1.);}';
  const fs = `precision mediump float;varying vec2 v;uniform sampler2D t;uniform vec2 m;uniform float s,time,aspect;uniform vec3 d0,d1,d2;
  vec2 drop(vec3 d,vec2 uv){if(d.z<0.||d.z>2.4)return vec2(0.);vec2 q=(uv-d.xy)*vec2(aspect,1.);float r=length(q);
   float w=sin(r*34.-d.z*10.)*exp(-r*4.)*exp(-d.z*1.7)*smoothstep(d.z*.75+.05,d.z*.75-.1,r);return q/(r+1e-4)*w*.014;}
  void main(){vec2 uv=v;vec2 q=(uv-m)*vec2(aspect,1.);float r=length(q);
   float lens=exp(-r*r*10.)*s;
   vec2 off=-q/vec2(aspect,1.)*lens*.09;
   off+=q/(r+1e-4)*sin(r*28.-time*4.)*exp(-r*5.)*.006*s;
   off+=vec2(sin(uv.y*11.+time*1.3),cos(uv.x*8.+time*1.1))*.0016*s;
   off+=drop(d0,uv)+drop(d1,uv)+drop(d2,uv);
   vec4 c=texture2D(t,uv+off);float a=c.a;vec3 rgb=a>.001?c.rgb/a:vec3(0.);
   rgb+=exp(-r*r*34.)*.38*s+lens*.05-.1*exp(-pow((r-.2)*11.,2.))*s;
   gl_FragColor=vec4(clamp(rgb,0.,1.)*a,a);}`;
  const shader = (type, src) => { const sh = gl.createShader(type); gl.shaderSource(sh, src); gl.compileShader(sh); return gl.getShaderParameter(sh, gl.COMPILE_STATUS) ? sh : null; };
  const vsh = shader(gl.VERTEX_SHADER, vs), fsh = shader(gl.FRAGMENT_SHADER, fs);
  if (!vsh || !fsh) return null;
  const prog = gl.createProgram();
  gl.attachShader(prog, vsh); gl.attachShader(prog, fsh); gl.linkProgram(prog);
  if (!gl.getProgramParameter(prog, gl.LINK_STATUS)) return null;
  gl.useProgram(prog);
  gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 1, -1, -1, 1, 1, 1]), gl.STATIC_DRAW);
  const loc = gl.getAttribLocation(prog, 'p');
  gl.enableVertexAttribArray(loc);
  gl.vertexAttribPointer(loc, 2, gl.FLOAT, false, 0, 0);
  const u = name => gl.getUniformLocation(prog, name);
  const U = { m: u('m'), s: u('s'), time: u('time'), aspect: u('aspect'), d: [u('d0'), u('d1'), u('d2')] };
  const coarse = matchMedia('(pointer: coarse)').matches;
  const state = { mx: .5, my: .5, tx: .5, ty: .5, s: 0, ts: 0, visible: false, ready: false, drops: [], raf: 0, last: 0, start: performance.now(), tilt: false };
  const now = () => (performance.now() - state.start) / 1000;

  function size() {
    const dpr = Math.min(2, devicePixelRatio || 1);
    const w = Math.round(link.clientWidth * dpr), h = Math.round(link.clientWidth * 471 / 1200 * dpr);
    if (canvas.width !== w || canvas.height !== h) { canvas.width = w; canvas.height = h; gl.viewport(0, 0, w, h); }
    gl.uniform1f(U.aspect, w / Math.max(1, h));
    draw();
  }
  function draw() {
    const time = now();
    gl.uniform2f(U.m, state.mx, state.my);
    gl.uniform1f(U.s, state.s);
    gl.uniform1f(U.time, time);
    for (let i = 0; i < 3; i++) {
      const d = state.drops[i];
      gl.uniform3f(U.d[i], d ? d.x : 0, d ? d.y : 0, d ? time - d.t : -1);
    }
    gl.clearColor(0, 0, 0, 0);
    gl.clear(gl.COLOR_BUFFER_BIT);
    gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
  }
  function tick(ms) {
    state.raf = 0;
    const k = 1 - Math.exp(-(ms - (state.last || ms)) / 90);
    state.last = ms;
    state.mx += (state.tx - state.mx) * k;
    state.my += (state.ty - state.my) * k;
    state.s += (state.ts - state.s) * k * .8;
    const time = now();
    state.drops = state.drops.filter(d => time - d.t < 2.4);
    draw();
    const moving = Math.abs(state.tx - state.mx) + Math.abs(state.ty - state.my) > .001 || Math.abs(state.ts - state.s) > .002 || state.s > .01 || state.drops.length;
    if (state.visible && moving) state.raf = requestAnimationFrame(tick);
    else state.last = 0;
  }
  function wake() { if (state.ready && state.visible && !state.raf) state.raf = requestAnimationFrame(tick); }
  function point(event) {
    const r = canvas.getBoundingClientRect();
    return { x: (event.clientX - r.left) / r.width, y: (event.clientY - r.top) / r.height };
  }
  const addDrop = (x, y, delay = 0) => { state.drops = [...state.drops.slice(-2), { x, y, t: now() + delay }]; wake(); };
  footer.addEventListener('pointermove', event => {
    if (event.pointerType === 'touch') return;
    const p = point(event);
    state.tx = p.x; state.ty = p.y;
    // Sobre las letras el efecto es pleno; al alejarse se apaga poco a poco.
    const dx = Math.max(0, Math.abs(p.x - .5) - .5), dy = Math.max(0, Math.abs(p.y - .5) - .5);
    state.ts = Math.max(0, 1 - Math.hypot(dx * 2, dy * 3));
    wake();
  }, { passive: true });
  footer.addEventListener('pointerleave', () => { if (!coarse) { state.ts = 0; wake(); } });
  link.addEventListener('pointerdown', event => { const p = point(event); addDrop(p.x, p.y); }, { passive: true });
  addEventListener('deviceorientation', event => {
    if (event.gamma == null || !state.visible) return;
    state.tilt = true;
    state.tx = clamp(.5 + event.gamma / 50);
    state.ty = clamp(.5 + (event.beta - 45) / 60);
    state.ts = .7;
    wake();
  }, { passive: true });
  new IntersectionObserver(([entry]) => {
    const was = state.visible;
    state.visible = entry.isIntersecting;
    // Al aparecer cae una gota sobre el punto de la i.
    if (state.visible && !was) addDrop(.455, .2, .2);
    wake();
  }).observe(link);
  new ResizeObserver(() => state.ready && size()).observe(link);
  const texture = new Image();
  texture.onload = () => {
    gl.bindTexture(gl.TEXTURE_2D, gl.createTexture());
    gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL, true);
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, texture);
    for (const [key, val] of [[gl.TEXTURE_MIN_FILTER, gl.LINEAR], [gl.TEXTURE_MAG_FILTER, gl.LINEAR], [gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE], [gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE]]) gl.texParameteri(gl.TEXTURE_2D, key, val);
    link.append(canvas);
    link.classList.add('gl');
    state.ready = true;
    size();
    wake();
  };
  // Se carga cuando el pie se acerca, como la imagen (loading=lazy).
  new IntersectionObserver(([entry], io) => {
    if (!entry.isIntersecting) return;
    io.disconnect();
    texture.src = img.currentSrc || img.src;
  }, { rootMargin: '600px 0px' }).observe(link);
  return {
    // En táctil sin inclinación, el brillo recorre las letras con el scroll.
    scroll(progress) {
      if (!coarse || state.tilt || !state.visible) return;
      state.tx = .15 + .7 * progress; state.ty = .45; state.ts = .65;
      wake();
    },
  };
})();

applyLang(lang, false);
measureFill();
render();
if (location.hash === '#lista') openSignup($('.land'));
