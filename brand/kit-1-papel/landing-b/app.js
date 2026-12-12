(function () {
  var root = document.documentElement;
  root.classList.add('js');
  var CLAVE = 'kith-b-lista', CLAVE_LANG = 'kith-lang';

  /* ---------- Idioma ES/EN: el español vive en el HTML, el inglés en data-en ---------- */
  var T = {
    es: {
      title: 'Kith. Conocer gente es sentarse a una mesa',
      desc: 'Por qué el networking falla y qué propone Kith: cafés profesionales a ciegas en Madrid. No sabrás con quién. Sabrás por qué.',
      vacio: 'Escribe tu correo para apuntarte.',
      malo: 'Ese correo no está completo. Revisa lo que va después de la @.',
      ok: 'Apuntado. Guardamos tu correo en este navegador hasta que abramos Madrid.',
      ph: 'nombre@empresa.com',
      fin: 'Fin del café', otra: 'Volver a ocultar',
      nota0: 'Ejemplo inventado. Prueba el botón: es el único momento en que aparece el nombre.',
      nota1: 'Ahora sí. Ya sabes quién era (persona de ejemplo, inventada).'
    },
    en: {
      title: 'Kith. Meeting people is sitting down at a table',
      desc: "Why networking fails and what Kith proposes: blind professional coffees in Madrid. You won't know who. You'll know why.",
      vacio: 'Type your email to join.',
      malo: "That email isn't complete. Check what comes after the @.",
      ok: "You're on the list. We've kept your email in this browser until Madrid opens.",
      ph: 'name@company.com',
      fin: "Coffee's done", otra: 'Hide it again',
      nota0: 'Made-up example. Try the button: that is the only moment the name appears.',
      nota1: 'Now you know who it was (an example person, made up).'
    }
  };
  var lang = 'es', nodos = [];
  document.querySelectorAll('[data-en]').forEach(function (el) {
    nodos.push({ el: el, es: el.innerHTML, en: el.getAttribute('data-en') });
  });
  var hoja = document.getElementById('hoja'), fin = document.getElementById('fin'), finNota = document.getElementById('fin-nota');
  function estadoFin() {
    var a = hoja.classList.contains('abierta');
    fin.textContent = a ? T[lang].otra : T[lang].fin;
    finNota.textContent = a ? T[lang].nota1 : T[lang].nota0;
  }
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
    estadoFin();
    if (!document.getElementById('exito').hidden) mostrarExito();
    else if (!document.getElementById('correo-msg').hidden) validar(true);
    try { localStorage.setItem(CLAVE_LANG, l); } catch (e) {}
    colocarNotas();
  }
  document.querySelectorAll('.idioma button').forEach(function (b) {
    b.addEventListener('click', function () { aplicar(b.dataset.lang); });
  });

  /* ---------- Notas al margen (escritorio): cada nota baja hasta la línea de su frase ---------- */
  var ancho = window.matchMedia('(min-width: 1100px)');
  function colocarNotas() {
    document.querySelectorAll('.bloque').forEach(function (b) {
      var notas = [].slice.call(b.querySelectorAll('.nota'));
      if (!notas.length) return;
      var cont = b.querySelector('.notas');
      if (!ancho.matches) { notas.forEach(function (n) { n.style.top = ''; }); cont.style.minHeight = ''; return; }
      var base = cont.getBoundingClientRect().top, libre = 0;
      notas.forEach(function (n) {
        var ref = b.querySelector('.ref[data-n="' + n.id + '"]'), y = 0;
        if (ref) {
          var r = ref.getClientRects(); r = r[0];
          y = r.top - base + r.height / 2 - 11;
        }
        var top = Math.max(y, libre);
        n.style.top = top + 'px';
        libre = top + n.offsetHeight + 12;
      });
      cont.style.minHeight = libre + 'px';
    });
  }
  ancho.addEventListener('change', colocarNotas);
  window.addEventListener('resize', colocarNotas);
  if (document.fonts && document.fonts.ready) document.fonts.ready.then(colocarNotas);

  /* La línea de tinta de cada nota se dibuja una vez, al pasar el ratón o enfocar su frase */
  function vista(e) {
    var r = e.target.closest && e.target.closest('.ref');
    if (!r) return;
    var n = document.getElementById(r.getAttribute('data-n'));
    if (n) n.classList.add('vista');
  }
  document.addEventListener('mouseover', vista);
  document.addEventListener('focusin', vista);

  /* ---------- Fin del café: la hoja que tapaba el nombre se desliza ---------- */
  var quien = document.getElementById('quien'), tapa = document.getElementById('tapa');
  fin.addEventListener('click', function () {
    var abre = !hoja.classList.contains('abierta');
    hoja.classList.toggle('abierta', abre);
    if (abre) { quien.hidden = false; tapa.setAttribute('aria-hidden', 'true'); }
    else { quien.hidden = true; tapa.removeAttribute('aria-hidden'); }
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
  if (ini === 'en') aplicar('en'); else colocarNotas();
})();
