// Kith landing: idioma, waitlist, sobre y mapa ligados al scroll y botón fijo. Sin dependencias.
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
    hint: 'Scroll or tap the seal', hintClose: 'Tap to close',
    tag: 'Nova House · Thursday, 6:30 pm', ana: 'Sales · Madrid', 'ana-q': '“How did you get your first client to say yes?”',
    steps: [
      ['From envelope to coffee.', 'If you both tap “I’d like to meet”, Kith suggests a place and a time in Madrid.', 'Find them at the café'],
      ['Follow the arrow.', 'Once you’re there, Kith’s compass guides you both to the same table. Try moving the arrow.', 'We found each other'],
      ['Now you’re kith.', 'Now you know Ana. Kith suggests an icebreaker and saves the meeting in “Your kith”.', 'Play it again'],
    ],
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
    hint: 'Desliza o toca el sello', hintClose: 'Toca para cerrar',
    tag: 'Nova House · Jueves, 18:30', ana: 'Ventas · Madrid', 'ana-q': '«¿Cómo conseguiste que tu primer cliente te dijera que sí?»',
    steps: [
      ['Del sobre al café.', 'Si los dos pulsáis «Quiero conocerte», Kith os propone un sitio y una hora en Madrid.', 'Buscar en el café'],
      ['Sigue la flecha.', 'Al llegar, la brújula de Kith os guía hasta la misma mesa. Prueba a mover la flecha.', 'Ya nos vemos'],
      ['Ya sois kith.', 'Ahora conoces a Ana. Kith os sugiere cómo romper el hielo y guarda el encuentro en «Tus kith».', 'Repetir el encuentro'],
    ],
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
let step = 0;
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
  renderStep();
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
  syncFloating();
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
  syncFloating();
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

/* ---------- Sobre ---------- */
const art = $('.art');
const envelope = $('.envelope');
const hint = $('.hint');
const supportsScrollTimeline = window.CSS?.supports?.('animation-timeline: scroll()') ?? false;
let manual = false;
function syncEnvelopeLabels() {
  const open = envelope.getAttribute('aria-expanded') === 'true';
  $('.sr', envelope).textContent = open ? t('shut') : t('open');
  hint.textContent = t('hint');
}
function setOpen(open) {
  if (open === (envelope.getAttribute('aria-expanded') === 'true')) return;
  envelope.setAttribute('aria-expanded', open);
  art.classList.toggle('opened', open);
  syncEnvelopeLabels();
}
envelope.onclick = () => {
  // El toque manda sobre el scroll: se quita la animación ligada al scroll y el cambio sigue con transición
  // desde donde estaba el sobre.
  const open = envelope.getAttribute('aria-expanded') === 'true';
  manual = true;
  art.classList.add('manual');
  setOpen(!open);
};
function useScrollMotion() {
  art.classList.toggle('scrolly', supportsScrollTimeline && !reduce.matches);
  $('#mesa').classList.toggle('scrolly-map', supportsScrollTimeline && !reduce.matches);
}
useScrollMotion();

/* ---------- Demo: del sobre al café ---------- */
const panels = $$('.stage > div');
const next = $('#paso');
function renderStep() {
  const [h, p, b] = t('steps')[step];
  $('.story h2').textContent = h;
  $('.story p').textContent = p;
  $('.t', next).textContent = b;
  next.lastElementChild.textContent = step === 2 ? '↻' : '→';
}
next.onclick = () => {
  step = (step + 1) % 3;
  panels.forEach((panel, i) => { panel.hidden = i !== step; });
  $$('.progress i').forEach((dot, i) => dot.classList.toggle('active', i <= step));
  renderStep();
  schedule();
};
const dial = $('.dial');
function aim(event) {
  const box = dial.getBoundingClientRect();
  const x = event.clientX - box.left - box.width / 2;
  const y = event.clientY - box.top - box.height / 2;
  if (Math.hypot(x, y) > 5) dial.firstElementChild.style.transform = `rotate(${Math.atan2(x, -y)}rad)`;
}
dial.onpointerdown = event => { dial.setPointerCapture(event.pointerId); aim(event); };
dial.onpointermove = aim;

/* ---------- Scroll: fondo, mapa, cierre, color de bordes y botón fijo ---------- */
const sky = $('.sky');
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
function render() {
  frame = 0;
  const h = Math.max(1, innerHeight);
  const still = reduce.matches;
  const hero = sky.getBoundingClientRect();
  const map = stage.getBoundingClientRect();
  const end = footer.getBoundingClientRect();
  const progress = clamp(-hero.top / Math.max(1, hero.height));
  // Sin animaciones de scroll en CSS, el sobre se abre con un umbral (y transición) y se cierra al volver arriba.
  if (!manual && !still && !art.classList.contains('scrolly')) {
    if (scrollY > h * .06) setOpen(true);
    else if (scrollY < h * .02) setOpen(false);
  } else if (!manual && art.classList.contains('scrolly')) {
    // Con CSS manda la animación; aquí solo se mantienen el estado accesible y el texto de ayuda.
    setOpen(scrollY > h * .12);
  }
  sky.style.setProperty('--sky-y', (50 + progress * 40) + '%');
  const enter = still ? 1 : clamp((h - map.top) / (h * .5));
  stage.style.setProperty('--rise', (1 - enter) * 28 + 'px');
  stage.style.setProperty('--zoom', .95 + .05 * enter);
  if (!$('#mesa').classList.contains('scrolly-map')) stage.style.setProperty('--turn', still ? 0 : 1 - clamp((h - map.top) / (h * .75)));
  const travel = still ? 1 : clamp((h * .8 - map.top) / (h * .55));
  if (travel !== lastTravel) {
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
  const close = still ? 1 : clamp((h - end.top) / Math.max(1, end.height));
  footer.style.setProperty('--float', 48 * (1 - close) + 'px');
  footer.style.setProperty('--size', .9 + close * .1);
  footer.style.setProperty('--blue-y', close * 100 + '%');
  // Bordes de Safari: azul mientras el cielo llega arriba o el cierre llega abajo; blanco en medio.
  root.classList.toggle('mid', hero.bottom < 40 && end.top > h - 40);
  syncFloating();
}
function schedule() { if (!frame) frame = requestAnimationFrame(render); }
addEventListener('scroll', schedule, { passive: true });
addEventListener('resize', schedule);
addEventListener('pageshow', schedule);
reduce.addEventListener('change', () => { useScrollMotion(); schedule(); });
document.fonts?.ready.then(schedule);

/* Botón fijo: entra cuando los botones de la portada se van y hace pop al llegar el botón del cierre,
   que lo recibe con un pequeño salto. Al volver a subir, vuelve a entrar. */
const floating = $('.float-cta');
const heroButtons = $$('.sky [data-signup]');
const landing = $('.land');
let floatState = 'hidden';
function syncFloating() {
  const h = innerHeight;
  const heroVisible = heroButtons.some(b => { const r = b.getBoundingClientRect(); return r.bottom > 0 && r.top < h; });
  const landTop = landing.getBoundingClientRect().top;
  const arrived = landTop < h - (floatState === 'landed' ? 40 : 80);
  const blocked = signup.open || signup.hasAttribute('open');
  let state = heroVisible || blocked ? 'hidden' : arrived ? 'landed' : 'shown';
  if (state === floatState) return;
  const previous = floatState;
  floatState = state;
  const visible = state === 'shown';
  floating.classList.toggle('show', visible);
  floating.classList.toggle('pop', state === 'landed' && previous === 'shown');
  floating.inert = !visible;
  floating.setAttribute('aria-hidden', !visible);
  floating.tabIndex = visible ? 0 : -1;
  if (state === 'landed' && previous === 'shown' && !reduce.matches) {
    landing.classList.remove('landed');
    void landing.offsetWidth;
    landing.classList.add('landed');
  }
}
landing.addEventListener('animationend', () => landing.classList.remove('landed'));

applyLang(lang, false);
render();
if (location.hash === '#lista') openSignup($('.land'));
