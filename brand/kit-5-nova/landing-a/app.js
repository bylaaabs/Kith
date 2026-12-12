/* Kith landing A: brújula (Encontrarse), porqué, cita, fin del café, locales, lista de espera, idioma */
(function () {
  'use strict';
  var $ = function (s, r) { return (r || document).querySelector(s); };
  var $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };
  var reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var params = new URLSearchParams(location.search);
  function store(k, v) { try { if (v === undefined) return localStorage.getItem(k); localStorage.setItem(k, v); return true; } catch (e) { return v === undefined ? null : false; } }
  function repro(el, cls) { el.classList.remove(cls); void el.offsetWidth; el.classList.add(cls); }
  function descubrir(el) { if (!reduced) repro(el, 'desc'); }

  /* ---------- Textos ---------- */
  var EN = {
    skip: 'Skip to content', logoAria: 'Kith, home', navAria: 'Main', langAria: 'Language',
    n1: 'The why', n2: "Coffee's over", n3: 'Venues', n4: 'FAQ', navCta: 'Join the list',
    h1: "Find someone you've never met in a busy bar.", lead: 'Hold your phones close: arrow and distance, like Find.',
    app: 'Kith is an iOS app for blind professional coffees. Right now, a waiting list.', cta: 'Join the list', buscar: 'Find',
    pH: 'The why', pFrase: 'You want to meet someone who has sold to big chains. This person has, and is looking for someone who knows logistics.',
    pNota: 'Example why, written by us.', aceptar: 'Accept', ahoraNo: 'Not now',
    pTexto: "It's the only thing you know before the coffee. Name, photo, company and role stay hidden. Claude pairs two people who both gain and sets up the date on its own.",
    cH: 'The date', sello: 'Featured bar, example', cTexto: 'Kith picks the day, time and bar. You only decide whether to go.', otraCita: 'Another example date',
    fH: 'The name arrives after the coffee.', fTexto: "After an hour, and only if you both showed up, you both press «Coffee's over» and it reveals who it was.",
    fMin: 'Time at the bar', fOtra: 'The other person came too', fBtn: "Coffee's over", fOculto: "Name, photo, company and role: hidden until the coffee's over.",
    fNombre: 'Inés, example person', fRol: 'Has sold to big chains and is looking for someone who knows logistics. Example profile.', repetir: 'Repeat',
    lH: 'If your venue pays, the date is there.', lLead: 'Bars and restaurants pay to be featured as the place for the date, not per visit. If a venue in the area pays, the date goes there.',
    lCta: 'I want my venue featured', zoneAria: 'Area of the date', zPaga: 'Area with a featured venue', zLibre: 'Area without a featured venue',
    b1: 'Example bar Alameda', b2: 'Example café Lorenza', b3: 'Example tavern del Norte', destacado: 'Featured, example',
    qH: 'What you will want to know before going.',
    q1: "What if the why doesn't convince me?", a1: "You press «Not now» and that's it. We won't tell the other person anything.",
    q2: "Why don't I see a photo or name beforehand?", a2: 'So you arrive without labels. There is only one reason to meet, in one sentence. Everything else is revealed after the coffee.',
    q3: "What if the other person doesn't show up?", a3: "«Coffee's over» only works if you both showed up and at least an hour has passed. If you haven't met, there is no connection.",
    q4: 'What exactly does Claude do?', a4: 'It reads both questionnaires, finds two people who both gain and whose availability overlaps, and creates the date: day, time and bar. It also writes the why.',
    q5: 'Can I download it already?', a5: "Not yet. We're at the waiting list stage. Your email is saved only in this browser and we don't send emails yet.",
    wH: 'Join the waiting list.', wLead: "Just an email. When there's coffee in your area, you'll know.", wWho: "I'm", wPerson: 'A professional', wVenue: 'A bar or restaurant',
    wLabel: 'Email for the waiting list', wBtn: 'Join', wOk: "You're on the list. Saved in this browser; we don't send emails yet.", wChange: 'Use another email',
    fLine: 'Claude Community × Nova Hackathon, Madrid, 11-13 Dec 2026. Team laaabs.', fRepo: 'Private repo during the hackathon. Built for the Nova community.'
  };
  var DIN = {
    es: {
      found: 'Estáis en la misma mesa.', acepto: 'Aceptado. Día, hora y bar ya están elegidos.', rechazo: 'Sin problema. No le decimos nada a la otra persona.',
      min: function (n) { return n + ' min'; },
      ayMin: 'Hace falta una hora como mínimo.', ayOtra: 'Solo cuenta si los dos fuisteis.', ayOk: 'Listo para pulsar.',
      citas: [['Jueves', '18:30', 'Bar de ejemplo Alameda'], ['Martes', '08:45', 'Café de ejemplo Lorenza'], ['Miércoles', '13:15', 'Taberna de ejemplo del Norte']],
      bares: ['Bar de ejemplo Alameda', 'Café de ejemplo Lorenza', 'Taberna de ejemplo del Norte'],
      zPaga: 'Es el único local destacado de la zona, así que la cita va allí.', zLibre: 'No hay ningún local destacado en esta zona. Kith elige otro sitio.',
      errVacio: 'Escribe tu correo.', errMal: 'Revisa el correo: falta algo.', errGuardar: 'No hemos podido guardarlo en este navegador.'
    },
    en: {
      found: "You're at the same table.", acepto: 'Accepted. Day, time and bar are already picked.', rechazo: "No problem. We won't tell the other person anything.",
      min: function (n) { return n + ' min'; },
      ayMin: 'At least one hour is needed.', ayOtra: 'It only counts if you both went.', ayOk: 'Ready to press.',
      citas: [['Thursday', '18:30', 'Example bar Alameda'], ['Tuesday', '08:45', 'Example café Lorenza'], ['Wednesday', '13:15', 'Example tavern del Norte']],
      bares: ['Example bar Alameda', 'Example café Lorenza', 'Example tavern del Norte'],
      zPaga: "It's the only featured venue in the area, so the date goes there.", zLibre: 'There is no featured venue in this area. Kith picks another place.',
      errVacio: 'Enter your email.', errMal: 'Check the email: something is missing.', errGuardar: "We couldn't save it in this browser."
    }
  };
  var lang = 'es', refreshers = [];
  var ES = {}, ESA = {}, ES_TITLE = document.title, ES_DESC = $('meta[name="description"]').content;
  $$('[data-i]').forEach(function (el) { ES[el.dataset.i] = el.innerHTML; });
  $$('[data-i-aria]').forEach(function (el) { ESA[el.dataset.iAria] = el.getAttribute('aria-label'); });
  var EN_ARIA = { logoAria: 'Kith, home', navAria: 'Main', langAria: 'Language', zoneAria: 'Area of the date' };
  var D = function () { return DIN[lang]; };
  function setLang(l, save) {
    lang = l; document.documentElement.lang = l;
    $$('[data-i]').forEach(function (el) { var k = el.dataset.i; var v = l === 'en' ? EN[k] : ES[k]; if (v != null) el.innerHTML = v; });
    $$('[data-i-aria]').forEach(function (el) { var k = el.dataset.iAria; el.setAttribute('aria-label', l === 'en' ? EN_ARIA[k] : ESA[k]); });
    $$('[data-lang]').forEach(function (b) { b.setAttribute('aria-pressed', String(b.dataset.lang === l)); });
    document.title = l === 'en' ? 'Kith: blind professional coffees' : ES_TITLE;
    $('meta[name="description"]').content = l === 'en' ? "Find someone you've never met in a busy bar. Kith sets you up for a blind coffee with someone who can help you and whom you can help. You only know why." : ES_DESC;
    if (save !== false) store('kith-idioma', l);
    refreshers.forEach(function (f) { f(); });
  }
  $$('[data-lang]').forEach(function (b) { b.addEventListener('click', function () { setLang(b.dataset.lang); }); });

  /* ---------- 1. Brújula: Encontrarse ---------- */
  var br = $('#brujula'), dist = $('#distN'), estado = $('#estado'), btn = $('#buscar');
  var timers = [], corriendo = false, hecho = false;
  function limpiar() { timers.forEach(clearTimeout); timers = []; }
  function reposo() {
    limpiar(); corriendo = false;
    ['gira', 'luz', 'avanza'].forEach(function (c) { br.classList.remove(c); });
    dist.textContent = '12'; estado.textContent = ''; estado.classList.remove('desc');
  }
  function t(ms, f) { timers.push(setTimeout(f, ms)); }
  function encontrarse() {
    if (corriendo) return;
    if (reduced) { // sin movimiento: pasa directo al estado final
      dist.textContent = '0'; br.classList.add('avanza'); estado.textContent = D().found; hecho = true; return;
    }
    reposo(); void br.getBoundingClientRect(); corriendo = true;
    btn.setAttribute('aria-disabled', 'true');
    br.classList.add('gira');
    var PASOS = [12, 10, 8, 6, 4, 2, 0], T0 = 900, PASO = 240;
    PASOS.forEach(function (v, n) {
      t(T0 + n * PASO, function () {
        dist.textContent = String(v);
        if (v === 4) repro(br, 'luz');
        if (v === 0) {
          br.classList.add('avanza');
          t(520, function () { estado.textContent = D().found; descubrir(estado); corriendo = false; hecho = true; btn.removeAttribute('aria-disabled'); });
        }
      });
    });
  }
  btn.addEventListener('click', function () {
    if (corriendo) return;
    if (hecho) { hecho = false; reposo(); }
    encontrarse();
  });
  refreshers.push(function () { if (estado.textContent) estado.textContent = D().found; });
  if (params.get('reposo') !== '1' && !reduced) t(1000, encontrarse);

  /* ---------- 2. El porqué ---------- */
  var res = $('#porqueRes'), aceptar = $('#aceptar'), no = $('#ahoraNo'), porqueEstado = null;
  function porque(k) { porqueEstado = k; res.textContent = D()[k]; descubrir(res); }
  aceptar.addEventListener('click', function () { porque('acepto'); });
  no.addEventListener('click', function () { porque('rechazo'); });
  refreshers.push(function () { if (porqueEstado) res.textContent = D()[porqueEstado]; });

  /* ---------- 3. La cita ---------- */
  var citaN = 0, cEls = [$('#cDia'), $('#cHora'), $('#cBar')];
  function pintaCita(anim) {
    var c = D().citas[citaN];
    cEls.forEach(function (el, i) { el.textContent = c[i]; if (anim) descubrir(el); });
  }
  $('#otraCita').addEventListener('click', function () { citaN = (citaN + 1) % 3; pintaCita(true); descubrir($('#cSello')); });
  refreshers.push(function () { pintaCita(false); });
  pintaCita(false);

  /* ---------- 4. Fin del café ---------- */
  var sl = $('#minutos'), otra = $('#otraFue'), fb = $('#finBtn'), ayuda = $('#finAyuda'), ficha = $('#ficha'), perfil = $('#perfil'), oculto = $('#oculto');
  function puede() { return Number(sl.value) >= 60 && otra.checked; }
  function renderFin() {
    $('#minOut').textContent = D().min(Number(sl.value));
    var ok = puede();
    fb.setAttribute('aria-disabled', String(!ok));
    ayuda.textContent = Number(sl.value) < 60 ? D().ayMin : !otra.checked ? D().ayOtra : D().ayOk;
  }
  refreshers.push(renderFin);
  function ocultar() { perfil.hidden = true; oculto.hidden = false; }
  sl.addEventListener('input', function () { renderFin(); if (!puede()) ocultar(); });
  otra.addEventListener('change', function () { renderFin(); if (!puede()) ocultar(); });
  fb.addEventListener('click', function () {
    if (!puede() || !perfil.hidden) return;
    oculto.hidden = true; perfil.hidden = false; descubrir(ficha);
  });
  $('#repetir').addEventListener('click', function () { ocultar(); descubrir(ficha); fb.focus(); });
  renderFin();

  /* ---------- 5. Locales ---------- */
  var zona = $('#zona'), zonaSel = 'paga', zres = $('#zonaRes'), zonaInit = true;
  function renderZona() {
    var d = zonaSel === 'paga' ? 0 : 1;
    zona.dataset.zona = zonaSel;
    $$('.pin', zona).forEach(function (p, n) { p.classList.toggle('is-dest', n === d); });
    $$('.zona__lista li', zona).forEach(function (li, n) { li.classList.toggle('is-dest', n === d); });
    $('#zonaDest').textContent = D().bares[d];
    $('#zonaPeq').textContent = D()[zonaSel === 'paga' ? 'zPaga' : 'zLibre'];
    $$('.seg [data-zona]').forEach(function (b) { b.setAttribute('aria-pressed', String(b.dataset.zona === zonaSel)); });
  }
  refreshers.push(renderZona);
  $$('.seg [data-zona]').forEach(function (b) {
    b.addEventListener('click', function () {
      if (zonaSel === b.dataset.zona) return;
      zonaSel = b.dataset.zona; renderZona();
      if (!reduced) { repro(zres, 'luz'); descubrir(zres); }
    });
  });
  renderZona();

  /* ---------- 7. Lista de espera ---------- */
  var KEY = 'kith.espera';
  var form = $('#form'), email = $('#email'), err = $('#emailErr'), ok = $('#exito'), campo = $('#campo'), errKey = null;
  function leer() { try { return JSON.parse(store(KEY) || '[]'); } catch (e) { return []; } }
  function mostrar(hecho) { form.hidden = hecho; ok.hidden = !hecho; }
  function setErr(k) {
    errKey = k; err.textContent = k ? D()[k] : '';
    if (k) { email.setAttribute('aria-invalid', 'true'); campo.removeAttribute('data-estado'); void campo.offsetWidth; campo.dataset.estado = 'error'; descubrir(err); }
    else { email.removeAttribute('aria-invalid'); campo.removeAttribute('data-estado'); }
  }
  form.addEventListener('submit', function (e) {
    e.preventDefault();
    var v = email.value.trim();
    if (!v) { setErr('errVacio'); email.focus(); return; }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(v)) { setErr('errMal'); email.focus(); return; }
    var lista = leer().filter(function (x) { return x.email !== v.toLowerCase(); });
    lista.push({ email: v.toLowerCase(), tipo: form.tipo.value, fecha: new Date().toISOString() });
    if (!store(KEY, JSON.stringify(lista))) { setErr('errGuardar'); return; }
    setErr(null); campo.dataset.estado = 'ok';
    setTimeout(function () { mostrar(true); var x = $('#exitoT'); descubrir(x); x.focus(); }, reduced ? 0 : 900);
  });
  email.addEventListener('input', function () { if (errKey) setErr(null); });
  $('#cambiar').addEventListener('click', function () { email.value = ''; campo.removeAttribute('data-estado'); mostrar(false); email.focus(); });
  refreshers.push(function () { if (errKey) err.textContent = D()[errKey]; });
  $$('[data-tipo]').forEach(function (a) {
    a.addEventListener('click', function () { var r = $('input[name="tipo"][value="' + a.dataset.tipo + '"]'); if (r) r.checked = true; });
  });
  mostrar(leer().length > 0 && params.get('nuevo') !== '1');

  var pl = params.get('lang') || store('kith-idioma');
  if (pl === 'en') setLang('en', false);
})();
