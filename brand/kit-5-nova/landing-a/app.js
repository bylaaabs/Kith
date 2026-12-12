/* Kith landing A: idioma, demo del teléfono, regla, locales, lista de espera */
(function () {
  'use strict';
  var $ = function (s, r) { return (r || document).querySelector(s); };
  var $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };
  var reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var params = new URLSearchParams(location.search);
  function store(k, v) { try { if (v === undefined) return localStorage.getItem(k); localStorage.setItem(k, v); return true; } catch (e) { return v === undefined ? null : false; } }

  /* ---------- Idioma ---------- */
  var EN = {
    skip: 'Skip to content', kTitle: 'A K with a gap between the stem and the arrow', logoAria: 'Kith, home', navAria: 'Main', langAria: 'Language',
    n1: 'How it works', n2: 'The rule', n3: 'For venues', n4: 'FAQ', navCta: 'Join the list',
    heroEyebrow: 'iOS app · blind professional coffees',
    h1a: "You won't know who.", h1b: "You'll know why.",
    heroLead: 'A blind coffee with someone who can help you, and whom you can help. Day, time and bar already picked.',
    heroCta1: 'Join the waiting list', heroCta2: 'See how it works', novaLine: 'Built for the Nova community.', novaLine2: 'Built for the Nova community.',
    demoAria: 'App demo on an iPhone', scenesAria: 'Demo scenes', pause: 'Pause demo', play: 'Resume demo',
    t0: 'The why', t1: 'The date', t2: 'Find', t3: "Coffee's over",
    s0Label: 'Blind coffee', s0Why: 'Your why',
    s0Text: "You're looking for someone who has sold to big chains. This person has, and is looking for what you know: building a product from scratch.",
    s0Hid: "What you don't know yet", hName: 'name', hCompany: 'company', hRole: 'role',
    accept: 'Accept coffee', notNow: 'Not now', s0No: "No problem. We won't tell the other person anything.",
    s1Label: 'Coffee accepted', s1Day: 'Thu 17 Dec', featured: 'Featured', sampleBar: 'Example bar', s1Why: 'Your why',
    s1Text: "You're looking for someone who has sold to big chains...", s1Note: 'Turn on location so you can find each other.', s1a: 'day and time set', s1b: 'bar picked by Kith', s1c: 'who it is: after the coffee',
    s2Hint: 'Hold your phones close to find each other.', s3k1: 'coffee', s3v1: 'Bar Alameda · Thursday 17 Dec', s3k2: 'length', s3v2: '1 h 12 min',
    s2Label: 'Find', s3Label: 'At the bar', s3Pre: "You've been here over an hour. Both of you, press.",
    endCoffee: "Coffee's over", s3Wait: 'Waiting for the other person...', s3Known: 'Now you know who it was.',
    s3Role: 'Head of product · Fintech', s3Text: 'Has sold to big chains and wants to build a product from scratch.', s3Save: 'Save contact', s3Sample: 'example profile',
    dEy: 'Why in person', dH: "The relationships that matter aren't built with messages.", dSrc: 'Nova dataset: 200 professionals, 415 relationships.',
    d1: 'often get messages that look written by AI', d2: 'of relationships are weak', d3: 'of relationships: the person would not dare to ask for help',
    d4: 'feel uncomfortable networking', d5: 'ask for something face to face when describing their ideal tool',
    cEy: 'How it works', cH: 'Six steps, and the last one happens at a table.', cLead: 'You bring the questionnaire and the coffee. Kith brings the day, the time, the bar and the why.',
    p1h: 'You sign in with Apple and answer a short questionnaire',
    p1: 'What you want now, where you can help, sector, level, your challenge, who you would like to meet and what makes you answer a stranger.',
    p2h: 'Claude pairs two people who both gain', p2: 'Each can help with what the other is looking for, and your availability overlaps. The date creates itself: day, time and bar.',
    p3h: 'You get only the why', p3: 'No name, no photo, no company, no role. One short sentence you understand in five seconds. You accept or not. If not, no problem.',
    p4h: 'You find each other by holding your phones close', p4: "Arrow and distance, like Apple's Find My. That small awkwardness of looking for each other is part of the plan.",
    p5h: 'You have the coffee', p5: 'One hour minimum, and it only counts if you both showed up.',
    p6h: "Coffee's over", p6: 'You both press it and everything about the other person is revealed. Now you know who it was.',
    rEy: 'The rule', rH: 'It only counts if you meet.',
    rLead: "Kith isn't a contact list. Until you both press «Coffee's over», the other person stays nameless. Try it.",
    kYou: 'you', kGap: "what you don't know", kOther: 'the other person',
    rTime: 'Time at the bar', rHelp: 'The button unlocks after one hour.', rYouBtn: "You: Coffee's over", rOtherBtn: "The other person: Coffee's over",
    rS0: "You haven't met yet. The other person has no name.", rReset: 'Start over',
    lEy: 'For bars and restaurants', lH: 'Your venue, as the place for the date.',
    lLead: "Two people who accepted each other arrive at your table at the agreed time. If a venue in your area pays to be featured, the date goes there.",
    l1: 'You pay to be featured, not per visit.', l2: "Both people have accepted to come: no name, no half-booked table.", l3: "The coffee lasts an hour or more. It's an occupied table, not a passing visit.",
    lCta: 'I want my venue featured', zoneAria: 'Area of the date', zPaga: 'Area with a featured venue', zLibre: 'Area without a featured venue',
    zRes: 'The date goes to', zSample: 'Example bars, made up.',
    fEy: 'FAQ', fH: 'What you will want to know before going.',
    q1: "What if the why doesn't convince me?", a1: "You press «Not now» and that's it. No problem. We won't tell the other person anything.",
    q2: "Why don't I see a photo or name beforehand?", a2: 'So you arrive without labels. There is only one reason to meet, explained in a sentence. Everything else is revealed after the coffee.',
    q3: "What if the other person doesn't show up?", a3: "«Coffee's over» only works if you both showed up and at least an hour has passed. If you haven't met, there is no connection.",
    q4: 'What exactly does Claude do?', a4: 'It reads both questionnaires, finds two people who both gain and whose availability overlaps, and creates the date: day, time and bar. It also writes the why.',
    q5: 'Can I download it already?', a5: "Not yet. We're on the waiting list stage. Your email is saved only in this browser and we don't send emails yet.",
    wH: 'Join the waiting list.', wLead: "Just an email. When there's coffee in your area, you'll know.", wWho: "I'm", wPerson: 'A professional', wVenue: 'A bar or restaurant',
    wLabel: 'Email for the waiting list', wBtn: 'Join', wOk: "You're on the list. Saved in this browser; we don't send emails yet.", wChange: 'Use another email',
    fLine: 'Kith · Claude Community × Nova Hackathon, Madrid, 2026 · laaabs.'
  };
  var T = {
    es: {
      dist: 'Está a {m} m. Sigue la flecha.', here: 'Ya estáis cerca. Mirad a vuestro alrededor.',
      rS1: 'Ya podéis pulsar «Fin del café». Falta que lo hagáis los dos.', rS2: 'Falta la otra persona. Sigue sin nombre.',
      rS3: 'Los dos habéis pulsado. El hueco se cierra y ya sabes quién era.',
      min: function (n) { return n + ' min'; },
      zWhyPaga: 'Es el único local destacado de la zona.', zWhyLibre: 'Ningún local de la zona está destacado. Kith elige uno que os venga bien a los dos.',
      errVacio: 'Escribe tu correo para apuntarte.', errMal: 'A ese correo le falta algo. Revisa la @ y el dominio.',
      errGuardar: 'No hemos podido guardar en este navegador. Revisa que no esté en modo privado y vuelve a intentarlo.',
      title: 'Kith · Cafés profesionales a ciegas',
      desc: 'No sabrás con quién. Sabrás por qué. Kith te cita a un café a ciegas con alguien que puede ayudarte y a quien puedes ayudar. Día, hora y bar ya elegidos.'
    },
    en: {
      dist: '{m} m away. Follow the arrow.', here: "You're close. Look around.",
      rS1: "You can press «Coffee's over» now. Both of you need to.", rS2: 'The other person still has to press it. They stay nameless.',
      rS3: 'You both pressed. The gap closes and now you know who it was.',
      min: function (n) { return n + ' min'; },
      zWhyPaga: 'It is the only featured venue in the area.', zWhyLibre: 'No venue in the area is featured. Kith picks one that suits you both.',
      errVacio: 'Enter your email to join.', errMal: "That email is missing something. Check the @ and the domain.",
      errGuardar: "We couldn't save in this browser. Check it isn't in private mode and try again.",
      title: 'Kith · Blind professional coffees',
      desc: "You won't know who. You'll know why. Kith sets you up for a blind coffee with someone who can help you and whom you can help. Day, time and bar already picked."
    }
  };
  var ES = {};
  $$('[data-i]').forEach(function (el) { ES[el.dataset.i] = el.textContent; });
  $$('[data-i-aria]').forEach(function (el) { ES[el.dataset.iAria] = el.getAttribute('aria-label'); });
  ES.pause = 'Pausar demo'; ES.play = 'Reanudar demo';
  var lang = 'es';
  var refreshers = [];
  function t(k) { return lang === 'es' ? ES[k] : (EN[k] != null ? EN[k] : ES[k]); }
  function setLang(l, persist) {
    lang = l === 'en' ? 'en' : 'es';
    document.documentElement.lang = lang;
    $$('[data-i]').forEach(function (el) { var v = t(el.dataset.i); if (v != null) el.textContent = v; });
    $$('[data-i-aria]').forEach(function (el) { var v = t(el.dataset.iAria); if (v != null) el.setAttribute('aria-label', v); });
    $$('.idioma button').forEach(function (b) { b.setAttribute('aria-pressed', String(b.dataset.lang === lang)); });
    document.title = T[lang].title;
    $('meta[name="description"]').setAttribute('content', T[lang].desc);
    $('meta[property="og:locale"]').setAttribute('content', lang === 'es' ? 'es_ES' : 'en_GB');
    $('meta[property="og:title"]').setAttribute('content', lang === 'es' ? 'Kith · No sabrás con quién. Sabrás por qué.' : "Kith · You won't know who. You'll know why.");
    $('meta[property="og:description"]').setAttribute('content', lang === 'es' ? 'Cafés profesionales a ciegas en bares y restaurantes. La conexión solo existe si os habéis visto en persona.' : 'Blind professional coffees in bars and restaurants. The connection only exists if you have met in person.');
    refreshers.forEach(function (f) { f(); });
    if (persist) store('kith-idioma', lang);
  }
  $$('.idioma button').forEach(function (b) { b.addEventListener('click', function () { setLang(b.dataset.lang, true); }); });

  /* ---------- Demo del teléfono ---------- */
  var demo = $('#demo'), tel = $('#telefono');
  var escenas = $$('.escena', tel), tabs = $$('.escenas button'), pausaBtn = $('#pausa');
  var DUR = [5400, 4600, 5400, 7600];
  var cur = 0, paused = reduced, visible = true, timers = [], m = 12;

  function clearTimers() { timers.forEach(clearTimeout); timers = []; }
  function later(fn, ms) { timers.push(setTimeout(fn, ms)); }
  function renderDist() {
    $('#distN').textContent = m + ' m';
    $('#distTxt').textContent = m <= 4 ? T[lang].here : T[lang].dist.replace('{m}', m);
  }
  refreshers.push(renderDist);
  function renderPause() {
    pausaBtn.setAttribute('aria-pressed', String(paused));
    $('span', pausaBtn).textContent = t(paused ? 'play' : 'pause');
    demo.classList.toggle('is-pausada', paused);
    demo.classList.toggle('is-estatica', reduced && paused);
  }
  refreshers.push(renderPause);

  function runDist() {
    var s2 = escenas[2];
    s2.classList.remove('is-cerca');
    if (reduced) { m = 4; s2.classList.add('is-cerca'); renderDist(); return; }
    for (var n = 1; n <= 8; n++) (function (n) {
      later(function () {
        m = 12 - n;
        renderDist();
        if (m <= 4) s2.classList.add('is-cerca');
      }, 700 + n * 330);
    })(n);
  }
  function revelar() {
    var f = escenas[3];
    f.classList.remove('is-revelado');
    f.classList.add('is-esperando');
    later(function () { f.classList.remove('is-esperando'); f.classList.add('is-revelado'); }, reduced ? 0 : 1100);
  }
  function enter(i) {
    var f = escenas[3];
    if (i === 0) { $('[data-aviso="rechazo"]', tel).hidden = true; }
    if (i === 2) { m = 12; renderDist(); runDist(); }
    if (i === 3) {
      f.classList.remove('is-revelado', 'is-esperando');
      if (!paused) {
        var b = $('[data-accion="fin"]', tel);
        later(function () { b.classList.add('is-tap'); later(function () { b.classList.remove('is-tap'); }, 180); }, 1500);
        later(revelar, 1700);
      }
    }
  }
  function schedule() {
    clearTimeout(schedule.t);
    if (paused || !visible || document.hidden) return;
    schedule.t = setTimeout(function () { go((cur + 1) % escenas.length); }, DUR[cur]);
  }
  function go(i) {
    clearTimers();
    cur = i;
    escenas.forEach(function (e, n) {
      var on = n === i;
      e.classList.toggle('is-on', on);
      if (on) { e.removeAttribute('inert'); e.removeAttribute('aria-hidden'); } else { e.setAttribute('inert', ''); e.setAttribute('aria-hidden', 'true'); }
    });
    tabs.forEach(function (b) { b.removeAttribute('aria-current'); });
    void tel.offsetWidth;
    tabs[i].style.setProperty('--dur', DUR[i] + 'ms');
    tabs[i].setAttribute('aria-current', 'true');
    tel.dataset.escena = i;
    enter(i);
    schedule();
  }
  tabs.forEach(function (b) { b.addEventListener('click', function () { go(Number(b.dataset.ir)); }); });
  pausaBtn.addEventListener('click', function () {
    paused = !paused; renderPause();
    if (paused) { clearTimers(); clearTimeout(schedule.t); } else { go(cur); }
  });
  function userTook() { if (!paused) { paused = true; renderPause(); clearTimeout(schedule.t); } }
  tel.addEventListener('click', function (e) {
    var b = e.target.closest('[data-accion]');
    if (!b) return;
    var a = b.dataset.accion;
    if (a === 'aceptar') { userTook(); go(1); }
    else if (a === 'rechazar') { userTook(); $('[data-aviso="rechazo"]', tel).hidden = false; }
    else if (a === 'fin') { userTook(); clearTimers(); revelar(); }
    else if (a === 'guardar') { b.textContent = lang === 'es' ? 'Contacto guardado' : 'Contact saved'; b.disabled = true; }
  });
  if ('IntersectionObserver' in window) {
    new IntersectionObserver(function (en) { visible = en[0].isIntersecting; schedule(); }, { threshold: 0.2 }).observe(demo);
  }
  document.addEventListener('visibilitychange', schedule);
  var q = params.get('escena');
  if (params.get('pausa') === '1' || q != null) paused = true;
  renderPause();
  go(q != null ? Math.max(0, Math.min(3, Number(q) || 0)) : 0);
  if (q === '3' && params.get('revelado') === '1') { escenas[3].classList.add('is-revelado'); }

  /* ---------- La regla ---------- */
  var rd = $('#reglaDemo'), sl = $('#minutos'), bTu = $('#btnTu'), bOtra = $('#btnOtra');
  function pulsado(b) { return b.getAttribute('aria-pressed') === 'true'; }
  function renderRegla() {
    var min = Number(sl.value), ok = min >= 60, a = pulsado(bTu), b = pulsado(bOtra), cerrado = a && b;
    $('#minOut').textContent = T[lang].min(min);
    bTu.disabled = !ok || cerrado; bOtra.disabled = !ok || cerrado;
    rd.dataset.estado = cerrado ? 'cerrado' : 'abierto';
    var k = !ok ? 'rS0' : cerrado ? 'rS3' : (a || b) ? 'rS2' : 'rS1';
    $('#reglaEstado').textContent = k === 'rS0' ? t('rS0') : T[lang][k];
    $('#minAyuda').hidden = ok;
    $('#reglaReset').hidden = !cerrado;
  }
  refreshers.push(renderRegla);
  sl.addEventListener('input', function () {
    if (Number(sl.value) < 60) { bTu.setAttribute('aria-pressed', 'false'); bOtra.setAttribute('aria-pressed', 'false'); }
    renderRegla();
  });
  [bTu, bOtra].forEach(function (b) { b.addEventListener('click', function () { b.setAttribute('aria-pressed', 'true'); renderRegla(); }); });
  $('#reglaReset').addEventListener('click', function () {
    sl.value = 0; bTu.setAttribute('aria-pressed', 'false'); bOtra.setAttribute('aria-pressed', 'false'); renderRegla(); sl.focus();
  });
  renderRegla();

  /* ---------- Locales ---------- */
  var zona = $('#zona'), BARES = ['Bar Alameda', 'Café Lorenza', 'Taberna del Norte'];
  var zonaSel = 'paga';
  function renderZona() {
    var d = zonaSel === 'paga' ? 0 : 1;
    zona.dataset.zona = zonaSel;
    $$('.pin', zona).forEach(function (p, n) { p.classList.toggle('is-dest', n === d); });
    $$('.zona__lista li', zona).forEach(function (li, n) { li.classList.toggle('is-dest', n === d); });
    $('#zonaDest').textContent = BARES[d];
    $('#zonaPeq').textContent = T[lang][zonaSel === 'paga' ? 'zWhyPaga' : 'zWhyLibre'];
    $$('[data-zona]', $('.seg')).forEach(function (b) { b.setAttribute('aria-pressed', String(b.dataset.zona === zonaSel)); });
  }
  refreshers.push(renderZona);
  $$('.seg [data-zona]').forEach(function (b) { b.addEventListener('click', function () { zonaSel = b.dataset.zona; renderZona(); }); });
  renderZona();

  /* ---------- Lista de espera ---------- */
  var KEY = 'kith.espera';
  var form = $('#form'), email = $('#email'), err = $('#emailErr'), ok = $('#exito');
  function leer() { try { return JSON.parse(store(KEY) || '[]'); } catch (e) { return []; } }
  function mostrar(hecho) { form.hidden = hecho; ok.hidden = !hecho; }
  function setErr(msg) { err.textContent = msg || ''; if (msg) email.setAttribute('aria-invalid', 'true'); else email.removeAttribute('aria-invalid'); }
  form.addEventListener('submit', function (e) {
    e.preventDefault();
    var v = email.value.trim();
    if (!v) { setErr(T[lang].errVacio); email.focus(); return; }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(v)) { setErr(T[lang].errMal); email.focus(); return; }
    var lista = leer().filter(function (x) { return x.email !== v.toLowerCase(); });
    lista.push({ email: v.toLowerCase(), tipo: form.tipo.value, fecha: new Date().toISOString() });
    if (!store(KEY, JSON.stringify(lista))) { setErr(T[lang].errGuardar); return; }
    setErr(''); mostrar(true); ok.querySelector('.exito__t').setAttribute('tabindex', '-1'); ok.querySelector('.exito__t').focus();
  });
  email.addEventListener('input', function () { if (err.textContent) setErr(''); });
  $('#cambiar').addEventListener('click', function () { email.value = ''; mostrar(false); email.focus(); });
  refreshers.push(function () { if (err.textContent) setErr(T[lang][!email.value.trim() ? 'errVacio' : 'errMal']); });
  $$('[data-tipo]').forEach(function (a) {
    a.addEventListener('click', function () { var r = $('input[name="tipo"][value="' + a.dataset.tipo + '"]'); if (r) r.checked = true; });
  });
  mostrar(leer().length > 0 && params.get('nuevo') !== '1');

  /* ---------- Navegación: enlace activo y aparición ---------- */
  var links = $$('.barra__nav a');
  if ('IntersectionObserver' in window) {
    var secs = links.map(function (a) { return $(a.getAttribute('href')); });
    var ioNav = new IntersectionObserver(function (en) {
      en.forEach(function (x) {
        if (!x.isIntersecting) return;
        links.forEach(function (a) { a.removeAttribute('aria-current'); if ('#' + x.target.id === a.getAttribute('href')) a.setAttribute('aria-current', 'true'); });
      });
    }, { rootMargin: '-45% 0px -50% 0px' });
    secs.forEach(function (s) { if (s) ioNav.observe(s); });

    var rev = $$('.libro__fila, .pasos li, .acordeon details, .zona, .regla__demo, .lista__caja');
    rev.forEach(function (el, n) { if (!el.classList.contains('libro__fila')) el.classList.add('revela'); el.style.setProperty('--i', n % 6); });
    var ioRev = new IntersectionObserver(function (en) {
      en.forEach(function (x) { if (x.isIntersecting) { x.target.classList.add('is-visto'); ioRev.unobserve(x.target); } });
    }, { threshold: 0.15 });
    rev.forEach(function (el) { ioRev.observe(el); });
  } else {
    $$('.libro__fila').forEach(function (el) { el.classList.add('is-visto'); });
  }

  var pl = params.get('lang') || store('kith-idioma') || store('kith.lang');
  if (pl === 'en') setLang('en', false); else renderPause();
})();
