(function () {
  var root = document.documentElement;
  root.classList.add('js');
  var CLAVE = 'kith-b-lista', CLAVE_LANG = 'kith-lang';
  var reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  /* ---------- Idioma ES/EN: el texto en español vive en el HTML, el inglés en data-en ---------- */
  var T = {
    es: {
      title: 'Kith. Cafés profesionales a ciegas',
      desc: 'No sabrás con quién. Sabrás por qué. Un café a ciegas con alguien que puede ayudarte, y a quien tú puedes ayudar. Lista de espera en Madrid.',
      vacio: 'Escribe tu correo para apuntarte.',
      malo: 'Ese correo no está completo. Revisa lo que va después de la @.',
      ok: 'Apuntado. Guardamos tu correo en este navegador hasta que abramos Madrid.',
      menu: 'Abrir menú', menuC: 'Cerrar menú',
      fin: 'Fin del café', otra: 'Volver a empezar',
      revelado: 'Ahora sí. Ya sabes quién era, y queda un hilo entre los dos.',
      ph: 'nombre@empresa.com'
    },
    en: {
      title: 'Kith. Blind professional coffees',
      desc: "You won't know who. You'll know why. A blind coffee with someone who can help you, and whom you can help back. Waiting list in Madrid.",
      vacio: 'Type your email to join.',
      malo: "That email isn't complete. Check what comes after the @.",
      ok: "You're on the list. We've kept your email in this browser until Madrid opens.",
      menu: 'Open menu', menuC: 'Close menu',
      fin: "Coffee's done", otra: 'Start again',
      revelado: 'Now you know who it was, and there is a thread between the two of you.',
      ph: 'name@company.com'
    }
  };
  var lang = 'es', nodos = [];
  document.querySelectorAll('[data-en]').forEach(function (el) {
    nodos.push({ el: el, es: el.innerHTML, en: el.getAttribute('data-en') });
  });
  function aplicar(l) {
    lang = l;
    root.lang = l;
    nodos.forEach(function (n) { n.el.innerHTML = n[l]; });
    document.title = T[l].title;
    document.querySelector('meta[name="description"]').content = T[l].desc;
    document.querySelectorAll('[data-aria-en]').forEach(function (el) {
      if (!el.hasAttribute('data-aria-es')) el.setAttribute('data-aria-es', el.getAttribute('aria-label'));
      el.setAttribute('aria-label', el.getAttribute('data-aria-' + l));
    });
    document.querySelectorAll('.idioma button').forEach(function (b) { b.setAttribute('aria-pressed', String(b.dataset.lang === l)); });
    document.getElementById('correo').placeholder = T[l].ph;
    var m = document.getElementById('menu');
    m.setAttribute('aria-label', m.getAttribute('aria-expanded') === 'true' ? T[l].menuC : T[l].menu);
    if (!document.getElementById('exito').hidden) mostrarExito();
    else if (!document.getElementById('correo-msg').hidden) validar(true);
    var fin = document.getElementById('fin');
    fin.textContent = escena.classList.contains('hecho') ? T[l].otra : T[l].fin;
    var nota = document.getElementById('fin-nota');
    if (escena.classList.contains('hecho')) nota.textContent = T[l].revelado;
    try { localStorage.setItem(CLAVE_LANG, l); } catch (e) {}
  }
  document.querySelectorAll('.idioma button').forEach(function (b) {
    b.addEventListener('click', function () { aplicar(b.dataset.lang); });
  });

  /* ---------- Menú móvil ---------- */
  var menu = document.getElementById('menu'), nav = document.getElementById('nav');
  function cerrarMenu() { nav.classList.remove('abierto'); menu.setAttribute('aria-expanded', 'false'); menu.setAttribute('aria-label', T[lang].menu); }
  menu.addEventListener('click', function () {
    var abre = menu.getAttribute('aria-expanded') !== 'true';
    nav.classList.toggle('abierto', abre);
    menu.setAttribute('aria-expanded', String(abre));
    menu.setAttribute('aria-label', abre ? T[lang].menuC : T[lang].menu);
  });
  nav.addEventListener('click', function (e) { if (e.target.closest('a')) cerrarMenu(); });
  document.addEventListener('keydown', function (e) { if (e.key === 'Escape') cerrarMenu(); });

  /* ---------- Cabecera y capítulo actual ---------- */
  var cab = document.getElementById('cab');
  function scrollCab() { cab.classList.toggle('es-scroll', window.scrollY > 8); }
  window.addEventListener('scroll', scrollCab, { passive: true }); scrollCab();
  var enlaces = [].slice.call(nav.querySelectorAll('a'));
  var secciones = enlaces.map(function (a) { return document.querySelector(a.getAttribute('href')); });
  function actual() {
    var y = window.scrollY + window.innerHeight * 0.35, idx = -1;
    secciones.forEach(function (s, i) { if (s.offsetTop <= y) idx = i; });
    var fin = document.getElementById('lista');
    if (fin.offsetTop <= y) idx = -1;
    enlaces.forEach(function (a, i) { if (i === idx) a.setAttribute('aria-current', 'true'); else a.removeAttribute('aria-current'); });
  }
  window.addEventListener('scroll', actual, { passive: true }); actual();

  /* ---------- Puntos de los datos ---------- */
  document.querySelectorAll('.puntos').forEach(function (p) {
    var n = +p.dataset.n, on = +p.dataset.on, f = document.createDocumentFragment();
    for (var i = 0; i < n; i++) {
      var d = document.createElement('i');
      if (i < on) d.className = 'on';
      d.style.setProperty('--i', i);
      f.appendChild(d);
    }
    p.appendChild(f);
  });

  /* ---------- Revelado al hacer scroll ---------- */
  var rvs = document.querySelectorAll('.rv, .dato');
  if ('IntersectionObserver' in window) {
    var io = new IntersectionObserver(function (es) {
      es.forEach(function (e) { if (e.isIntersecting) { e.target.classList.add('en'); io.unobserve(e.target); } });
    }, { rootMargin: '0px 0px -8% 0px', threshold: 0.05 });
    rvs.forEach(function (el) { io.observe(el); });
  } else { rvs.forEach(function (el) { el.classList.add('en'); }); }

  /* ---------- Escena del café ---------- */
  var escena = document.getElementById('escena'), hora = document.getElementById('hora');
  var pasos = [].slice.call(escena.querySelectorAll('.paso'));
  function ir(i) {
    if (escena.dataset.paso === String(i)) return;
    escena.dataset.paso = i;
    pasos.forEach(function (p, k) { p.classList.toggle('activo', k === i); });
    hora.textContent = pasos[i].dataset.hora;
    if (i < 4) { escena.classList.remove('hecho'); estadoFin(); }
  }
  function elegirPaso() {
    /* El paso activo es el último cuyo arranque ya ha cruzado la línea: así no vuelve a las 8:12 entre pasos ni al pasar el último. */
    var linea = window.innerHeight * (window.innerWidth < 900 ? 0.62 : 0.5), mejor = 0;
    pasos.forEach(function (p, k) { if (p.getBoundingClientRect().top < linea) mejor = k; });
    var er = escena.getBoundingClientRect();
    if (er.top > window.innerHeight * 0.6) mejor = 0;
    ir(mejor);
  }
  pasos[0].classList.add('activo');
  window.addEventListener('scroll', elegirPaso, { passive: true });
  window.addEventListener('resize', elegirPaso);
  function estadoFin() {
    var hecho = escena.classList.contains('hecho');
    document.getElementById('fin').textContent = hecho ? T[lang].otra : T[lang].fin;
    document.getElementById('fin-nota').textContent = hecho ? T[lang].revelado : '';
  }
  document.getElementById('fin').addEventListener('click', function () {
    escena.classList.toggle('hecho');
    estadoFin();
  });

  /* ---------- Lista de espera ---------- */
  var form = document.getElementById('form'), correo = document.getElementById('correo'), msg = document.getElementById('correo-msg');
  var exito = document.getElementById('exito');
  var RE = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
  function validar(mostrar) {
    var v = correo.value.trim(), t = !v ? T[lang].vacio : !RE.test(v) ? T[lang].malo : '';
    if (mostrar) { msg.textContent = t; msg.hidden = !t; correo.setAttribute('aria-invalid', String(!!t)); }
    return !t;
  }
  function leer() { try { return JSON.parse(localStorage.getItem(CLAVE)); } catch (e) { return null; } }
  function mostrarExito(nuevo) {
    form.hidden = true; exito.hidden = false;
    var t = document.getElementById('exito-t'); t.textContent = T[lang].ok;
    if (nuevo) { exito.classList.add('nuevo'); t.focus(); }
  }
  form.addEventListener('submit', function (e) {
    e.preventDefault();
    if (!validar(true)) { correo.focus(); return; }
    try { localStorage.setItem(CLAVE, JSON.stringify({ correo: correo.value.trim(), fecha: new Date().toISOString() })); } catch (x) {}
    mostrarExito(true);
  });
  correo.addEventListener('input', function () { if (correo.getAttribute('aria-invalid') === 'true') validar(true); });
  document.getElementById('otro').addEventListener('click', function () {
    try { localStorage.removeItem(CLAVE); } catch (e) {}
    exito.hidden = true; exito.classList.remove('nuevo'); form.hidden = false; correo.value = ''; msg.hidden = true; correo.removeAttribute('aria-invalid'); correo.focus();
  });
  if (leer()) mostrarExito();

  /* ---------- Idioma inicial ---------- */
  var g = null; try { g = localStorage.getItem(CLAVE_LANG); } catch (e) {}
  var param = /[?&]lang=(es|en)/.exec(location.search);
  var ini = param ? param[1] : g || 'es';
  if (ini === 'en') aplicar('en');
  elegirPaso();
})();
