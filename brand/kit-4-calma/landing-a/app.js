/* Kith - kit 4 Calma - landing A. Sin dependencias, rutas relativas.
   Los cambios de la tarjeta ocurren solo al pulsar botones. Nada espera al scroll. */
(function () {
  'use strict';
  var root = document.documentElement;
  var $ = function (s, c) { return (c || document).querySelector(s); };
  var $$ = function (s, c) { return Array.prototype.slice.call((c || document).querySelectorAll(s)); };
  var reducir = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  function guardar(k, v) { try { localStorage.setItem(k, v); } catch (e) { /* sin almacenamiento */ } }
  function leer(k) { try { return localStorage.getItem(k); } catch (e) { return null; } }
  function lang() { return root.lang === 'en' ? 'en' : 'es'; }

  var T = {
    es: {
      title: 'Kith: cafés profesionales a ciegas. No sabrás con quién. Sabrás por qué.',
      desc: 'Kith te junta con alguien que puede ayudarte y a quien tú puedes ayudar. No sabes quién es hasta el fin del café: solo sabes por qué. App de iOS, lista de espera abierta.',
      ogt: 'Kith: te invitan a un café y no sabes con quién',
      ogd: 'Cafés profesionales a ciegas en bares y restaurantes. Os juntamos porque los dos ganáis. Solo cuenta si os veis.',
      tres: 'Tres ondas en camino desde el bar.',
      juntos: 'Juntos. A 0 m.', fin: 'Revelado: Lucía, persona de ejemplo.', oculto: 'Identidad oculta otra vez.',
      vacio: 'Escribe tu correo para apuntarte.',
      formato: 'A este correo le falta algo. Revisa la @ y el dominio.',
      duplicado: 'Ese correo ya estaba apuntado.',
      ok: 'Apuntado. Lo hemos guardado en este navegador.',
      okLocal: 'Apuntado como local. Lo hemos guardado en este navegador.',
      base: 'Sin servidor todavía: tu correo se guarda solo en este navegador y no enviamos ningún mensaje.'
    },
    en: {
      title: 'Kith: blind professional coffees. You won\'t know who. You\'ll know why.',
      desc: 'Kith pairs you with someone who can help you and whom you can help back. You don\'t know who it is until the end of the coffee: only why. iOS app, waiting list open.',
      ogt: 'Kith: you\'re invited for coffee and you don\'t know who with',
      ogd: 'Blind professional coffees in bars and restaurants. We pair you because you both gain. It only counts if you meet.',
      tres: 'Three ripples on their way from the venue.',
      juntos: 'Together. At 0 m.', fin: 'Revealed: Lucía, example person.', oculto: 'Identity hidden again.',
      vacio: 'Type your email to join.',
      formato: 'This email is missing something. Check the @ and the domain.',
      duplicado: 'That email is already on the list.',
      ok: 'Added. Saved in this browser.',
      okLocal: 'Added as a venue. Saved in this browser.',
      base: 'No server yet: your email is saved only in this browser and we don\'t send any messages.'
    }
  };
  function t(k) { return T[lang()][k]; }

  /* ---------- Idioma ---------- */
  function aplicarIdioma(l, pref) {
    root.lang = l;
    document.title = T[l].title;
    $$('[data-idioma]').forEach(function (b) { b.setAttribute('aria-pressed', String(b.dataset.idioma === l)); });
    $$('[data-ph-es]').forEach(function (el) { el.placeholder = el.getAttribute('data-ph-' + l); });
    var set = function (sel, v) { var m = $(sel); if (m) m.content = v; };
    set('meta[name="description"]', T[l].desc);
    set('meta[property="og:title"]', T[l].ogt);
    set('meta[property="og:description"]', T[l].ogd);
    set('meta[property="og:locale"]', l === 'en' ? 'en_GB' : 'es_ES');
    set('meta[property="og:locale:alternate"]', l === 'en' ? 'es_ES' : 'en_GB');
    if (pref) guardar('kith.idioma', l);
    refrescarEstados();
  }
  $$('[data-idioma]').forEach(function (b) { b.addEventListener('click', function () { aplicarIdioma(b.dataset.idioma, true); }); });

  /* ---------- Ondas: salen de un punto, una cada vez, 3 como mucho y se paran ---------- */
  function ondas(contenedor, n, separacion) {
    if (reducir) return;
    var rings = $$('.onda, .bar__anillo', contenedor).slice(0, n);
    rings.forEach(function (r, i) {
      r.classList.remove('k-onda'); void r.offsetWidth;
      r.style.animationDelay = (i * separacion) + 'ms';
      r.classList.add('k-onda');
    });
  }

  /* ---------- 1. Invitación del hero ---------- */
  var inv = $('#inv-hero'), estado = $('#inv-estado');
  var bSi = $('#b-aceptar'), bNo = $('#b-no'), bOtra = $('#b-otra');
  var modo = '0';
  function textoEstado() {
    var l = lang();
    estado.innerHTML = '';
    var s = document.createElement('span'); s.textContent = estado.getAttribute('data-' + l + '-' + modo);
    estado.appendChild(s);
  }
  function decidir(m) {
    modo = m;
    textoEstado();
    bSi.hidden = bNo.hidden = true; bOtra.hidden = false;
    inv.classList.remove('is-asentando', 'is-atras');
    void inv.offsetWidth;
    if (m === 'si') {
      if (!reducir) inv.classList.add('is-asentando');
      ondas($('.inv__estado', inv), 3, 800);
    } else {
      inv.classList.add('is-atras');
    }
    bOtra.focus();
  }
  function volver() {
    modo = '0'; textoEstado();
    bSi.hidden = bNo.hidden = false; bOtra.hidden = true;
    inv.classList.remove('is-asentando', 'is-atras');
    bSi.focus();
  }
  bSi.addEventListener('click', function () { decidir('si'); });
  bNo.addEventListener('click', function () { decidir('no'); });
  bOtra.addEventListener('click', volver);
  inv.addEventListener('animationend', function (e) { if (e.target === inv) inv.classList.remove('is-asentando'); });
  $$('.onda, .bar__anillo').forEach(function (r) { r.addEventListener('animationend', function () { r.classList.remove('k-onda'); }); });

  /* ---------- 4. En el bar: de 12 m a 0 m ---------- */
  var bar = $('#inv-bar'), barM = $('#bar-m'), barSr = $('#bar-sr'), barTxt = $('#bar-txt');
  var bAc = $('#b-acercar'), bAl = $('#b-alejar'), mI = $('#mitad-i'), mD = $('#mitad-d');
  var barModo = '0', raf = 0;
  function sep(m) { return (m / 12) * 10 - 1.5; }
  function pintarSep(m) { var v = sep(m); mI.style.setProperty('--sep', v); mD.style.setProperty('--sep', v); }
  function textoBar() {
    barTxt.innerHTML = '';
    var s = document.createElement('span'); s.textContent = barTxt.getAttribute('data-' + lang() + '-' + barModo);
    barTxt.appendChild(s);
  }
  function acercar() {
    bAc.disabled = true;
    var dur = 1200;
    pintarSep(0); /* las mitades se acercan con su transición de 1200 ms, curva llegar */
    var ini = null;
    function paso(ts) {
      if (ini === null) ini = ts;
      var p = Math.min((ts - ini) / dur, 1);
      var e = 1 - Math.pow(1 - p, 4);
      barM.textContent = String(Math.round(12 * (1 - e)));
      if (p < 1) { raf = requestAnimationFrame(paso); } else { llegado(); }
    }
    if (reducir) { llegado(); } else { raf = requestAnimationFrame(paso); }
  }
  function llegado() {
    barM.textContent = '0'; barModo = '1'; textoBar();
    barSr.textContent = t('juntos');
    ondas(bar, 1, 0);
    bAc.hidden = true; bAl.hidden = false; bAl.focus();
  }
  function alejar() {
    cancelAnimationFrame(raf);
    pintarSep(12); barM.textContent = '12'; barModo = '0'; textoBar(); barSr.textContent = '';
    bAc.disabled = false; bAc.hidden = false; bAl.hidden = true; bAc.focus();
  }
  pintarSep(12);
  bAc.addEventListener('click', acercar);
  bAl.addEventListener('click', alejar);

  /* ---------- 5. Fin del café ---------- */
  var rev = $('#revela'), finTxt = $('#fin-txt'), bFin = $('#b-fin'), bOc = $('#b-ocultar'), finSr = $('#fin-sr');
  bFin.addEventListener('click', function () {
    rev.hidden = false; finTxt.hidden = true;
    void rev.offsetWidth; rev.classList.add('is-visible');
    bFin.hidden = true; bOc.hidden = false; finSr.textContent = t('fin'); bOc.focus();
  });
  bOc.addEventListener('click', function () {
    rev.classList.remove('is-visible'); rev.hidden = true; finTxt.hidden = false;
    bOc.hidden = true; bFin.hidden = false; finSr.textContent = t('oculto'); bFin.focus();
  });

  /* ---------- Enlace "Soy un local" ---------- */
  $$('[data-rol-ir]').forEach(function (a) {
    a.addEventListener('click', function () { var r = $('input[name="rol"][value="' + a.dataset.rolIr + '"]'); if (r) r.checked = true; });
  });

  /* ---------- Lista de espera ---------- */
  var form = $('#form'), correo = $('#correo'), ayuda = $('#ayuda'), ayudaTxt = $('#ayuda-txt');
  var ultimoMensaje = 'base';
  function setAyuda(clave, est) {
    ultimoMensaje = clave;
    ayuda.setAttribute('data-estado', est || '');
    var span = document.createElement('span'); span.textContent = t(clave);
    ayudaTxt.innerHTML = ''; ayudaTxt.appendChild(span);
    correo.setAttribute('aria-invalid', est === 'error' ? 'true' : 'false');
  }
  function refrescarEstados() {
    textoEstado(); textoBar();
    if (ultimoMensaje !== 'base') setAyuda(ultimoMensaje, ayuda.getAttribute('data-estado'));
  }
  function lista() { try { return JSON.parse(leer('kith.lista') || '[]'); } catch (e) { return []; } }
  form.addEventListener('submit', function (e) {
    e.preventDefault();
    var v = correo.value.trim().toLowerCase();
    if (!v) return setAyuda('vacio', 'error'), correo.focus();
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(v)) return setAyuda('formato', 'error'), correo.focus();
    var l = lista();
    if (l.some(function (x) { return x.correo === v; })) return setAyuda('duplicado', 'error');
    var rol = $('input[name="rol"]:checked').value;
    l.push({ correo: v, rol: rol, fecha: new Date().toISOString() });
    guardar('kith.lista', JSON.stringify(l));
    setAyuda(rol === 'local' ? 'okLocal' : 'ok', 'ok');
    form.reset();
  });
  correo.addEventListener('input', function () { if (ayuda.getAttribute('data-estado') === 'error') setAyuda('base', ''); });

  var inicial = leer('kith.idioma');
  aplicarIdioma(inicial === 'en' || inicial === 'es' ? inicial : (root.lang === 'en' ? 'en' : 'es'), false);
})();
