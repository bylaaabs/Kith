(function () {
  'use strict';
  var d = document, root = d.documentElement;
  var reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var $ = function (s, c) { return (c || d).querySelector(s); };
  var $$ = function (s, c) { return Array.prototype.slice.call((c || d).querySelectorAll(s)); };
  root.classList.add('js');

  /* ── Idioma ── */
  var T = {
    es: { title: 'Kith · No sabrás con quién. Sabrás por qué.', desc: 'Kith junta a dos profesionales a ciegas para un café de una hora en un bar. Antes de la cita solo sabes por qué. Al terminar el café, lo sabes todo.',
      full: 'Café lleno', mid: 'Quedan dos sorbos', low: 'Queda un sorbo', done: 'Café terminado',
      d: ['Está a 24 m, al fondo.', 'Está a 14 m, a tu izquierda.', 'Está a 9 m, un poco a tu derecha.', 'Está a 4 m. Levanta la vista.'],
      eVacio: 'Escribe tu correo.', eMal: 'Ese correo no está completo. Revisa lo que va después de la @.' },
    en: { title: "Kith · You won't know who. You'll know why.", desc: 'Kith pairs two professionals blind for an hour of coffee in a bar. Before the meeting you only know why. When the coffee ends, you know everything.',
      full: 'Full cup', mid: 'Two sips left', low: 'One sip left', done: "Coffee's done",
      d: ["They're 24 m away, at the back.", "They're 14 m away, on your left.", "They're 9 m away, slightly to your right.", "They're 4 m away. Look up."],
      eVacio: 'Enter your email.', eMal: "That email isn't complete. Check what comes after the @." }
  };
  var lang = 'es';
  try { lang = localStorage.getItem('kith-kit3-idioma') || 'es'; } catch (e) {}
  if (lang !== 'en') lang = 'es';

  function setLang(l, persist) {
    lang = l; root.lang = l;
    $$('.idioma button').forEach(function (b) { b.setAttribute('aria-pressed', String(b.dataset.lang === l)); });
    d.title = T[l].title;
    var m = $('meta[name="description"]'); if (m) m.content = T[l].desc;
    var og = $('meta[property="og:title"]'); if (og) og.content = T[l].title;
    var od = $('meta[property="og:description"]'); if (od) od.content = T[l].desc;
    $$('[data-ph-es]').forEach(function (i) { i.placeholder = i.getAttribute('data-ph-' + l); });
    if (persist) { try { localStorage.setItem('kith-kit3-idioma', l); } catch (e) {} }
    actualizarCopaPie(); brujulaTexto(); palabras(); errorActual();
  }
  $$('.idioma button').forEach(function (b) { b.addEventListener('click', function () { setLang(b.dataset.lang, true); }); });

  /* ── Reveal ── */
  var io = 'IntersectionObserver' in window ? new IntersectionObserver(function (es) {
    es.forEach(function (e) { if (e.isIntersecting) { e.target.classList.add('visto'); io.unobserve(e.target); } });
  }, { threshold: 0.12, rootMargin: '0px 0px -6% 0px' }) : null;
  $$('.rv, .cifra').forEach(function (el) { if (io) io.observe(el); else el.classList.add('visto'); });

  /* Contadores */
  var cuentaIO = 'IntersectionObserver' in window ? new IntersectionObserver(function (es) {
    es.forEach(function (e) {
      if (!e.isIntersecting) return;
      cuentaIO.unobserve(e.target);
      var fin = +e.target.getAttribute('data-cuenta');
      if (reduce) { e.target.textContent = fin; return; }
      var t0 = performance.now(), dur = 1100;
      (function paso(t) {
        var k = Math.min(1, (t - t0) / dur); k = 1 - Math.pow(1 - k, 3);
        e.target.textContent = Math.round(fin * k);
        if (k < 1) requestAnimationFrame(paso);
      })(t0);
    });
  }, { threshold: 0.5 }) : null;
  $$('[data-cuenta]').forEach(function (el) { if (cuentaIO && !reduce) { el.textContent = '0'; cuentaIO.observe(el); } });

  /* ── Palabras del manifiesto, iluminadas con el scroll ── */
  var man = $('[data-palabras]');
  var spansLang = man ? $$('[lang]', man) : [];
  spansLang.forEach(function (s) {
    var txt = s.textContent.trim().split(/\s+/);
    s.setAttribute('aria-label', txt.join(' '));
    s.innerHTML = txt.map(function (w) { return '<span class="w" aria-hidden="true">' + w + '</span>'; }).join(' ');
  });
  function palabras() {
    var vis = spansLang.filter(function (s) { return s.lang === lang; })[0];
    if (!vis) return;
    var ws = $$('.w', vis), r = vis.getBoundingClientRect(), vh = window.innerHeight;
    var p = reduce ? 1 : Math.max(0, Math.min(1, (vh * 0.85 - r.top) / (r.height + vh * 0.35)));
    var n = Math.round(p * ws.length * 1.08);
    ws.forEach(function (w, i) { w.classList.toggle('on', i < n); });
  }

  /* ── Cabecera: barra de lectura, capítulo activo, fondo ── */
  var cab = $('#cab'), caps = $$('section[data-cap]'), links = $$('.cab__nav a');
  function cabecera() {
    var y = window.scrollY, h = root.scrollHeight - window.innerHeight;
    cab.style.setProperty('--p', h > 0 ? (y / h).toFixed(4) : 0);
    cab.classList.toggle('fuera', y > $('#inicio').offsetHeight - 80);
    var actual = '';
    caps.forEach(function (s) { var r = s.getBoundingClientRect(); if (r.top < window.innerHeight * 0.4 && r.bottom > window.innerHeight * 0.4) actual = s.dataset.cap; });
    links.forEach(function (a) { if (a.dataset.cap === actual) a.setAttribute('aria-current', 'true'); else a.removeAttribute('aria-current'); });
  }

  /* ── Escena del café ── */
  var esc = $('#escena'), actos = $$('.acto', esc), pie = $('#copaPie');
  var niveles = [1, 1, 1, 0.66, 0.36];
  var actoActual = -1;
  function actualizarCopaPie() {
    var t = T[lang];
    var txt = esc.dataset.fin === 'true' ? t.done : (actoActual >= 4 ? t.low : actoActual === 3 ? t.mid : t.full);
    pie.innerHTML = '<span lang="' + lang + '">' + txt + '</span>';
  }
  function setActo(i) {
    if (i === actoActual) return;
    var antes = actoActual; actoActual = i;
    actos.forEach(function (a, k) { a.classList.toggle('activo', k === i); });
    if (esc.dataset.fin !== 'true') {
      esc.style.setProperty('--nivel', niveles[i]);
      if (antes !== -1 && niveles[i] < (niveles[antes] || 1)) { esc.classList.remove('sorbo'); void esc.offsetWidth; if (!reduce) esc.classList.add('sorbo'); }
    }
    if (i === 2) brujulaCorre();
    actualizarCopaPie();
  }
  function escena() {
    var c = window.innerHeight * 0.5, mejor = 0, dmin = 1e9;
    actos.forEach(function (a, k) { var r = a.getBoundingClientRect(); var dd = Math.abs((r.top + r.bottom) / 2 - c); if (dd < dmin) { dmin = dd; mejor = k; } });
    var r = esc.getBoundingClientRect();
    if (r.top > window.innerHeight * 0.6 || r.bottom < 0) return;
    setActo(mejor);
  }
  setActo(0);

  /* Frase: aceptar o no */
  var movil = $('#movil'), ok = $('.movil__ok'), no = $('.movil__no'), reset = $('#movilReset');
  function estadoMovil(s) {
    movil.dataset.estado = s;
    $('.movil__acciones').hidden = s !== 'pendiente';
    ok.hidden = s !== 'aceptado'; no.hidden = s !== 'rechazado'; reset.hidden = s === 'pendiente';
  }
  $('#aceptar').addEventListener('click', function () { estadoMovil('aceptado'); });
  $('#rechazar').addEventListener('click', function () { estadoMovil('rechazado'); });
  reset.addEventListener('click', function () { estadoMovil('pendiente'); $('#aceptar').focus(); });

  /* Brújula */
  var dist = $('#dist'), flecha = $('#flecha'), distTxt = $('#distTxt'), dTimer = null, dPaso = 0;
  var pasos = [[24, 0], [14, -35], [9, 18], [4, 8]];
  function brujulaPaso(k) {
    dPaso = k;
    dist.textContent = pasos[k][0];
    flecha.style.transform = 'rotate(' + pasos[k][1] + 'deg)';
    brujulaTexto();
  }
  function brujulaTexto() { distTxt.textContent = T[lang].d[dPaso]; }
  function brujulaCorre() {
    clearInterval(dTimer); brujulaPaso(0);
    if (reduce) { brujulaPaso(3); return; }
    var k = 0;
    dTimer = setInterval(function () { k++; brujulaPaso(k); if (k >= 3) clearInterval(dTimer); }, 1300);
  }
  $('#brujulaOtra').addEventListener('click', brujulaCorre);
  brujulaPaso(0);

  /* Fin del café */
  var ficha = $('#ficha');
  $('#fin').addEventListener('click', function () {
    esc.dataset.fin = 'true';
    esc.style.setProperty('--nivel', 0);
    ficha.hidden = false;
    actualizarCopaPie();
    ficha.scrollIntoView({ block: 'nearest', behavior: reduce ? 'auto' : 'smooth' });
  });
  $('#otro').addEventListener('click', function () {
    esc.dataset.fin = 'false';
    esc.style.setProperty('--nivel', 1);
    ficha.hidden = true;
    actoActual = -1; setActo(4);
    $('#fin').focus();
  });

  /* ── Acordeón ── */
  $$('.faq__item button').forEach(function (b) {
    b.addEventListener('click', function () {
      var abierto = b.getAttribute('aria-expanded') === 'true';
      $$('.faq__item button').forEach(function (o) { o.setAttribute('aria-expanded', 'false'); $('#' + o.getAttribute('aria-controls')).hidden = true; });
      if (!abierto) { b.setAttribute('aria-expanded', 'true'); $('#' + b.getAttribute('aria-controls')).hidden = false; }
    });
  });

  /* ── Lista de espera ── */
  var KEY = 'kith-kit3-b-espera';
  var form = $('#form'), correo = $('#correo'), nombre = $('#nombre'), err = $('#err'), exito = $('#exito'), errClave = null;
  function leer() { try { return JSON.parse(localStorage.getItem(KEY)) || []; } catch (e) { return []; } }
  function mostrarExito(mail) {
    form.hidden = true; exito.hidden = false; $('#exitoCorreo').textContent = mail;
  }
  function errorActual() { if (errClave) err.innerHTML = '<span lang="' + lang + '">' + T[lang][errClave] + '</span>'; }
  function ponerError(clave) {
    errClave = clave; err.hidden = !clave; correo.setAttribute('aria-invalid', clave ? 'true' : 'false');
    if (clave) errorActual();
  }
  var rxMail = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
  correo.addEventListener('input', function () { if (errClave) ponerError(null); });
  form.addEventListener('submit', function (e) {
    e.preventDefault();
    var v = correo.value.trim();
    if (!v) { ponerError('eVacio'); correo.focus(); return; }
    if (!rxMail.test(v)) { ponerError('eMal'); correo.focus(); return; }
    ponerError(null);
    var lista = leer().filter(function (x) { return x.correo !== v.toLowerCase(); });
    lista.push({ correo: v.toLowerCase(), nombre: nombre.value.trim(), idioma: lang, fecha: new Date().toISOString() });
    try { localStorage.setItem(KEY, JSON.stringify(lista)); } catch (x) {}
    mostrarExito(v);
    exito.focus();
  });
  $('#otroCorreo').addEventListener('click', function () {
    exito.hidden = true; form.hidden = false; form.reset(); correo.focus();
  });
  var guardada = leer();
  if (guardada.length) mostrarExito(guardada[guardada.length - 1].correo);

  /* ── Bucle de scroll ── */
  var tick = false;
  function alScroll() {
    if (tick) return; tick = true;
    requestAnimationFrame(function () { tick = false; cabecera(); palabras(); escena(); });
  }
  window.addEventListener('scroll', alScroll, { passive: true });
  window.addEventListener('resize', alScroll);

  setLang(lang, false);
  cabecera(); palabras(); escena();
})();
