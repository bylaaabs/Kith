/* Kith - kit 4 Calma - landing B. Sin dependencias. */
(function () {
  'use strict';
  var doc = document, root = doc.documentElement;
  var reducido = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var $ = function (s, c) { return (c || doc).querySelector(s); };
  var $$ = function (s, c) { return Array.prototype.slice.call((c || doc).querySelectorAll(s)); };

  /* ---------- Idioma ---------- */
  var META = {
    es: { title: 'Kith. No sabrás con quién. Sabrás por qué.', desc: 'Kith organiza cafés profesionales a ciegas en bares y restaurantes. Sabes por qué os juntan, no con quién. Todo se revela al terminar el café.', og: 'Cafés profesionales a ciegas en bares y restaurantes. Los dos ganáis, y solo cuenta si os veis en persona.', loc: 'es_ES', menu: 'Menú', capitulos: 'Capítulos' },
    en: { title: "Kith. You won't know who. You'll know why.", desc: 'Kith sets up blind professional coffees in bars and restaurants. You know why you were paired, not with whom. Everything is revealed when the coffee ends.', og: 'Blind professional coffees in bars and restaurants. You both win, and it only counts if you meet in person.', loc: 'en_GB', menu: 'Menu', capitulos: 'Chapters' }
  };
  var idioma = 'es';
  try { idioma = localStorage.getItem('kith-idioma') || 'es'; } catch (e) {}
  if (!META[idioma]) idioma = 'es';

  function setMeta(sel, attr, val) { var el = $(sel); if (el) el.setAttribute(attr, val); }
  function aplicarIdioma(l, guardar) {
    idioma = l; root.lang = l;
    var m = META[l];
    doc.title = m.title;
    setMeta('meta[name="description"]', 'content', m.desc);
    setMeta('meta[property="og:title"]', 'content', m.title);
    setMeta('meta[property="og:description"]', 'content', m.og);
    setMeta('meta[property="og:locale"]', 'content', m.loc);
    $$('[data-idioma]').forEach(function (b) { b.setAttribute('aria-pressed', String(b.getAttribute('data-idioma') === l)); });
    $$('[data-ph-es]').forEach(function (i) { i.placeholder = i.getAttribute('data-ph-' + l); });
    $('#menu-btn').setAttribute('aria-label', m.menu);
    $('#indice').setAttribute('aria-label', m.capitulos);
    $('.cabecera__logo').setAttribute('aria-label', l === 'es' ? 'Kith, inicio' : 'Kith, home');
    actualizarNotaPuntos(); actualizarReloj(); repintarAyuda();
    if (guardar) { try { localStorage.setItem('kith-idioma', l); } catch (e) {} }
  }
  $$('[data-idioma]').forEach(function (b) { b.addEventListener('click', function () { aplicarIdioma(b.getAttribute('data-idioma'), true); }); });

  /* ---------- Cabecera, progreso, menú ---------- */
  var cabecera = $('#cabecera'), barra = $('#progreso'), indice = $('#indice'), menuBtn = $('#menu-btn');
  function cerrarMenu() { indice.classList.remove('abierto'); menuBtn.setAttribute('aria-expanded', 'false'); }
  menuBtn.addEventListener('click', function () {
    var ab = indice.classList.toggle('abierto'); menuBtn.setAttribute('aria-expanded', String(ab));
  });
  $$('a', indice).forEach(function (a) { a.addEventListener('click', cerrarMenu); });
  doc.addEventListener('keydown', function (e) { if (e.key === 'Escape') cerrarMenu(); });

  /* Capítulo activo en el índice */
  var capLinks = {}; $$('a', indice).forEach(function (a) { capLinks[a.getAttribute('href').slice(1)] = a; });
  var capObs = new IntersectionObserver(function (es) {
    es.forEach(function (e) {
      var a = capLinks[e.target.id]; if (!a) return;
      if (e.isIntersecting) { $$('a', indice).forEach(function (x) { x.removeAttribute('aria-current'); }); a.setAttribute('aria-current', 'true'); }
    });
  }, { rootMargin: '-45% 0px -50% 0px' });
  Object.keys(capLinks).forEach(function (id) { var s = doc.getElementById(id); if (s) capObs.observe(s); });

  /* ---------- Scroll: progreso, símbolo de la regla ---------- */
  var simReg = $('#simbolo-regla'), escenaReg = $('.regla-escena');
  var tick = false;
  function alScroll() {
    var h = root.scrollHeight - window.innerHeight;
    barra.style.transform = 'scaleX(' + (h > 0 ? Math.min(1, window.scrollY / h) : 0) + ')';
    cabecera.classList.toggle('con-borde', window.scrollY > 8);
    if (simReg && escenaReg) {
      var r = escenaReg.getBoundingClientRect(), vh = window.innerHeight;
      var p = reducido ? 1 : Math.max(0, Math.min(1, (vh * 0.85 - r.top) / (vh * 0.7)));
      simReg.style.setProperty('--p', p.toFixed(3));
    }
    tick = false;
  }
  window.addEventListener('scroll', function () { if (!tick) { tick = true; requestAnimationFrame(alScroll); } }, { passive: true });
  window.addEventListener('resize', alScroll);

  /* ---------- Revelado escalonado y barras ---------- */
  var revObs = new IntersectionObserver(function (es) {
    es.forEach(function (e) { if (e.isIntersecting) { e.target.classList.add('vis'); revObs.unobserve(e.target); if (e.target.matches('.cifra')) contar(e.target); } });
  }, { threshold: 0.18, rootMargin: '0px 0px -6% 0px' });
  $$('.rev').forEach(function (el) { revObs.observe(el); });

  function contar(li) {
    var n = $('[data-cuenta]', li); if (!n || reducido) return;
    var fin = +n.getAttribute('data-cuenta'), t0 = performance.now(), dur = 1100;
    (function paso(t) {
      var k = Math.min(1, (t - t0) / dur), e = 1 - Math.pow(1 - k, 3);
      n.textContent = String(Math.round(fin * e));
      if (k < 1) requestAnimationFrame(paso);
    })(t0);
  }
  $$('[data-cuenta]').forEach(function (n) { if (!reducido) n.textContent = '0'; });

  /* ---------- Símbolo del hero: se acercan las mitades ---------- */
  var hero = $('#simbolo-hero');
  window.addEventListener('load', function () { setTimeout(function () { hero.classList.remove('simbolo--hero-sep'); }, reducido ? 0 : 250); });
  setTimeout(function () { hero.classList.remove('simbolo--hero-sep'); }, 1200);

  /* ---------- 415 relaciones ---------- */
  var puntos = $('#puntos'), nota = $('#puntos-nota');
  (function () {
    var N = 415, idx = [], i, s = 7;
    for (i = 0; i < N; i++) idx.push(i);
    function rnd() { s = (s * 16807) % 2147483647; return s / 2147483647; }
    function mezcla(a) { a = a.slice(); for (var j = a.length - 1; j > 0; j--) { var k = Math.floor(rnd() * (j + 1)), t = a[j]; a[j] = a[k]; a[k] = t; } return a; }
    var debiles = {}, miedo = {};
    mezcla(idx).slice(0, 291).forEach(function (x) { debiles[x] = 1; });
    mezcla(idx).slice(0, 196).forEach(function (x) { miedo[x] = 1; });
    var frag = doc.createDocumentFragment();
    for (i = 0; i < N; i++) {
      var sp = doc.createElement('span');
      sp.style.setProperty('--n', i);
      if (debiles[i]) sp.className = 'd';
      if (miedo[i]) sp.className += ' m';
      frag.appendChild(sp);
    }
    puntos.appendChild(frag);
    puntos.setAttribute('data-debil', '0'); puntos.setAttribute('data-miedo', '0');
    new IntersectionObserver(function (es, o) { if (es[0].isIntersecting) { puntos.classList.add('vis'); o.disconnect(); } }, { threshold: 0.05 }).observe(puntos);
  })();
  var NOTAS = {
    '00': { es: 'Cada punto es una relación de las 415.', en: 'Each dot is one of the 415 relationships.' },
    '10': { es: '291 de 415 son relaciones débiles: casi 3 de cada 4.', en: '291 of 415 are weak relationships: nearly 3 in 4.' },
    '01': { es: 'En 196 de 415, la persona no se atrevería a pedir ayuda.', en: 'In 196 of 415, the person wouldn\'t dare ask for help.' },
    '11': { es: 'Débiles (relleno) y sin atreverse a pedir ayuda (anillo). Los dos grupos se solapan.', en: 'Weak (filled) and wouldn\'t dare ask for help (ring). The two groups overlap.' }
  };
  function actualizarNotaPuntos() { nota.innerHTML = '<span>' + NOTAS[puntos.getAttribute('data-debil') + puntos.getAttribute('data-miedo')][idioma] + '</span>'; }
  $$('[data-filtro]').forEach(function (b) {
    b.addEventListener('click', function () {
      var on = b.getAttribute('aria-pressed') !== 'true';
      b.setAttribute('aria-pressed', String(on));
      puntos.setAttribute('data-' + b.getAttribute('data-filtro'), on ? '1' : '0');
      actualizarNotaPuntos();
    });
  });

  /* ---------- Escena del café ---------- */
  var escena = $('#escena'), reloj = $('#reloj'), flecha = $('#flecha'), dist = $('#dist');
  var pasos = $$('.paso', escena), pasoActual = 0, distActual = 14;
  var DIST = { 2: 14, 3: 3 }, ROT = { 2: 52, 3: -6 };
  function actualizarReloj() { var p = pasos[pasoActual]; if (p) reloj.textContent = p.getAttribute('data-reloj-' + idioma); }
  function animarDist(a, b) {
    if (reducido) { dist.textContent = b; distActual = b; return; }
    var t0 = performance.now(), dur = 1400;
    (function f(t) { var k = Math.min(1, (t - t0) / dur), e = 1 - Math.pow(1 - k, 3); dist.textContent = Math.round(a + (b - a) * e); if (k < 1) requestAnimationFrame(f); else distActual = b; })(t0);
  }
  function irAPaso(n) {
    if (n === pasoActual && escena.getAttribute('data-paso') === String(n)) return;
    var prev = pasoActual; pasoActual = n;
    escena.setAttribute('data-paso', String(n));
    pasos.forEach(function (p, i) { p.classList.toggle('activo', i === n); });
    actualizarReloj();
    if (n === 2 || n === 3) {
      flecha.style.setProperty('--rot', ROT[n] + 'deg');
      animarDist(distActual, DIST[n]);
    } else if (n < 2 && prev >= 2) { distActual = 14; dist.textContent = 14; }
  }
  pasos[0].classList.add('activo');
  var pasoObs = new IntersectionObserver(function (es) {
    es.forEach(function (e) { if (e.isIntersecting) irAPaso(+e.target.getAttribute('data-paso')); });
  }, { rootMargin: '-50% 0px -50% 0px' });
  pasos.forEach(function (p) { pasoObs.observe(p); });
  flecha.style.setProperty('--rot', '52deg');

  /* ---------- Lista de espera ---------- */
  var CLAVE = 'kith-lista-espera';
  var form = $('#form-lista'), campo = $('#campo-correo'), input = $('#correo'), ayuda = $('#ayuda-correo');
  var exito = $('#exito'), exitoCorreo = $('#exito-correo'), rol = 'profesional', estadoAyuda = '';
  var TXT = {
    vacio: { es: 'Escribe tu correo para apuntarte.', en: 'Type your email to join.' },
    formato: { es: 'A este correo le falta algo. Revisa la @ y el dominio.', en: 'This email is missing something. Check the @ and the domain.' }
  };
  function leer() { try { return JSON.parse(localStorage.getItem(CLAVE)) || []; } catch (e) { return []; } }
  function guardar(lista) { try { localStorage.setItem(CLAVE, JSON.stringify(lista)); return true; } catch (e) { return false; } }
  function repintarAyuda() { ayuda.textContent = estadoAyuda ? TXT[estadoAyuda][idioma] : ''; }
  function error(k) { estadoAyuda = k; campo.setAttribute('data-estado', 'error'); input.setAttribute('aria-invalid', 'true'); repintarAyuda(); input.focus(); }
  function limpiar() { estadoAyuda = ''; campo.setAttribute('data-estado', ''); input.removeAttribute('aria-invalid'); repintarAyuda(); }
  function mostrarExito(correo) { exitoCorreo.textContent = correo; exito.hidden = false; form.hidden = true; }
  $$('[data-rol]').forEach(function (b) {
    b.addEventListener('click', function () { rol = b.getAttribute('data-rol'); $$('[data-rol]').forEach(function (x) { x.setAttribute('aria-pressed', String(x === b)); }); });
  });
  input.addEventListener('input', limpiar);
  form.addEventListener('submit', function (e) {
    e.preventDefault();
    var v = input.value.trim();
    if (!v) return error('vacio');
    if (!/^[^\s@]+@[^\s@.]+(\.[^\s@.]+)+$/.test(v)) return error('formato');
    var lista = leer().filter(function (x) { return x.correo !== v.toLowerCase(); });
    lista.push({ correo: v.toLowerCase(), rol: rol, fecha: new Date().toISOString() });
    guardar(lista); limpiar(); mostrarExito(v);
    exito.scrollIntoView({ block: 'nearest', behavior: reducido ? 'auto' : 'smooth' });
  });
  $('#otro-correo').addEventListener('click', function () {
    exito.hidden = true; form.hidden = false; input.value = ''; limpiar(); input.focus();
  });
  var previa = leer(); if (previa.length) mostrarExito(previa[previa.length - 1].correo);

  aplicarIdioma(idioma, false);
  alScroll();
})();
