/* Kith - kit 4 Calma - landing A. Sin dependencias, rutas relativas. */
(function () {
  'use strict';

  var root = document.documentElement;
  var $ = function (s, c) { return (c || document).querySelector(s); };
  var $$ = function (s, c) { return Array.prototype.slice.call((c || document).querySelectorAll(s)); };
  var reducir = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  function guardar(k, v) { try { localStorage.setItem(k, v); } catch (e) { /* sin almacenamiento */ } }
  function leer(k) { try { return localStorage.getItem(k); } catch (e) { return null; } }

  /* ---------- Textos dinámicos ES/EN ---------- */
  var T = {
    es: {
      title: 'Kith · Cafés profesionales a ciegas. No sabrás con quién. Sabrás por qué.',
      pausar: 'Pausar la demostración', reanudar: 'Reanudar la demostración',
      cuesta: function (a, b) { return 'Has elegido ' + a + ' para buscar y ' + b + ' para ayudar. Con eso hacemos la mitad de tu flecha.'; },
      cuestaVacio: 'Elige al menos una opción en cada grupo y te hacemos tu mitad.',
      lejos: 'Cada pantalla apunta a la otra. Camina hacia ella.',
      cerca: 'Está cerca. Busca la otra pantalla salvia.',
      aqui: 'Ya estáis a un paso. Levanta la vista.',
      nadie: 'Nadie ha llegado todavía.',
      falta: 'Falta la otra persona. Si no llega, no pasa nada: no se revela nada.',
      faltaTu: 'La otra persona ya está. Falta que llegues tú.',
      juntos: function (n) { return 'Estáis juntos. Faltan ' + n + ' min para poder cerrar el café.'; },
      listo: 'Ya podéis cerrar el café.',
      min: function (n) { return n + ' min'; },
      localSi: 'Café Bruma', localNo: 'Bar Faro',
      vacio: 'Escribe tu correo para apuntarte.',
      formato: 'A este correo le falta algo. Revisa la @ y el dominio.',
      duplicado: 'Ese correo ya estaba apuntado.',
      guardado: function (e, r) { return e + ' · ' + (r === 'local' ? 'como bar o restaurante' : 'como profesional'); },
      ph: 'nombre@correo.com'
    },
    en: {
      title: 'Kith · Blind professional coffees. You won\'t know who. You\'ll know why.',
      pausar: 'Pause the demo', reanudar: 'Resume the demo',
      cuesta: function (a, b) { return 'You picked ' + a + ' to look for and ' + b + ' to help with. That\'s half of your arrow.'; },
      cuestaVacio: 'Pick at least one option in each group and we\'ll make your half.',
      lejos: 'Each screen points at the other. Walk towards it.',
      cerca: 'They\'re close. Look for the other sage screen.',
      aqui: 'You\'re a step apart. Look up.',
      nadie: 'Nobody has arrived yet.',
      falta: 'The other person isn\'t here. If they don\'t come, nothing is revealed.',
      faltaTu: 'The other person is here. Waiting for you.',
      juntos: function (n) { return 'You\'re together. ' + n + ' more min before you can end the coffee.'; },
      listo: 'You can end the coffee now.',
      min: function (n) { return n + ' min'; },
      localSi: 'Café Bruma', localNo: 'Bar Faro',
      vacio: 'Type your email to join.',
      formato: 'This email is missing something. Check the @ and the domain.',
      duplicado: 'That email is already on the list.',
      guardado: function (e, r) { return e + ' · ' + (r === 'local' ? 'as a bar or restaurant' : 'as a professional'); },
      ph: 'name@email.com'
    }
  };
  function lang() { return root.lang === 'en' ? 'en' : 'es'; }
  function t(k) { return T[lang()][k]; }

  var refrescadores = [];
  function alCambiarIdioma(fn) { refrescadores.push(fn); fn(); }

  function aplicarIdioma(l, guardarPref) {
    root.lang = l;
    document.title = T[l].title;
    $$('[data-idioma]').forEach(function (b) { b.setAttribute('aria-pressed', String(b.dataset.idioma === l)); });
    $$('[data-ph-es]').forEach(function (el) { el.placeholder = el.getAttribute('data-ph-' + l); });
    var meta = $('meta[name="description"]');
    if (meta) meta.content = l === 'en'
      ? 'Kith pairs you with someone who can help you and whom you can help back. You don\'t know who it is until the end of the coffee: only why. iOS app, waiting list open.'
      : 'Kith te junta con alguien que puede ayudarte y a quien tú puedes ayudar. No sabes quién es hasta el fin del café: solo sabes por qué. App de iOS, lista de espera abierta.';
    if (guardarPref) guardar('kith.idioma', l);
    refrescadores.forEach(function (fn) { fn(); });
  }
  $$('[data-idioma]').forEach(function (b) {
    b.addEventListener('click', function () { aplicarIdioma(b.dataset.idioma, true); });
  });

  /* ---------- Cabecera: borde, menú móvil, sección activa ---------- */
  var cab = $('#cab');
  function bordeCab() { cab.classList.toggle('con-borde', window.scrollY > 8); }
  window.addEventListener('scroll', bordeCab, { passive: true }); bordeCab();

  var burger = $('#burger'), menu = $('#menu');
  function cerrarMenu() { menu.classList.remove('abierto'); burger.setAttribute('aria-expanded', 'false'); }
  burger.addEventListener('click', function () {
    var abre = !menu.classList.contains('abierto');
    menu.classList.toggle('abierto', abre);
    burger.setAttribute('aria-expanded', String(abre));
  });
  $$('a', menu).forEach(function (a) { a.addEventListener('click', cerrarMenu); });
  document.addEventListener('keydown', function (e) { if (e.key === 'Escape') cerrarMenu(); });

  if ('IntersectionObserver' in window) {
    var enlaces = $$('a[href^="#"]', menu);
    var spy = new IntersectionObserver(function (es) {
      es.forEach(function (e) {
        if (!e.isIntersecting) return;
        enlaces.forEach(function (a) { a.removeAttribute('aria-current'); if (a.getAttribute('href') === '#' + e.target.id) a.setAttribute('aria-current', 'true'); });
      });
    }, { rootMargin: '-45% 0px -50% 0px' });
    ['como', 'regla', 'bares', 'dudas'].forEach(function (id) { var s = document.getElementById(id); if (s) spy.observe(s); });

    var rev = $$('.rev');
    rev.forEach(function (el) {
      var padre = el.parentElement, i = Array.prototype.indexOf.call(padre.children, el);
      el.style.setProperty('--i', Math.min(i, 5));
    });
    var obs = new IntersectionObserver(function (es) {
      es.forEach(function (e) { if (e.isIntersecting) { e.target.classList.add('visto'); obs.unobserve(e.target); } });
    }, { rootMargin: '0px 0px -8% 0px', threshold: 0.08 });
    rev.forEach(function (el) { obs.observe(el); });
  } else {
    $$('.rev').forEach(function (el) { el.classList.add('visto'); });
  }

  /* ---------- Demo del teléfono ---------- */
  var DUR = [5800, 4600, 5800, 6400];
  var pantalla = $('#pantalla');
  var escenas = $$('.escena', pantalla);
  var botonesPaso = $$('#demoPasos button');
  var pausaBtn = $('#demoPausa');
  var flechaDemo = $('#demoFlecha'), metrosDemo = $('#demoMetros');
  var acepta = $('[data-acepta]'), fin = $('[data-fin]'), escenaFin = escenas[3];
  var estado = { i: 0, t: 0, pausado: reducir, manual: false, visible: true };

  function ease(x) { return 1 - Math.pow(1 - x, 3); }

  function mostrar(i) {
    estado.i = i; estado.t = 0;
    escenas.forEach(function (e, k) { var on = k === i; e.hidden = !on; e.classList.toggle('on', on); });
    pantalla.setAttribute('data-escena', String(i));
    acepta.classList.remove('pulsa', 'hecho');
    fin.classList.remove('pulsa'); escenaFin.classList.remove('revelado');
    botonesPaso.forEach(function (b, k) { if (k === i) b.setAttribute('aria-current', 'true'); else b.removeAttribute('aria-current'); b.style.setProperty('--p', 0); });
    pintar();
  }

  function pintar() {
    var i = estado.i, tt = estado.t;
    if (i === 0) {
      acepta.classList.toggle('pulsa', tt >= 3700 && tt < 4100);
      acepta.classList.toggle('hecho', tt >= 4100);
    } else if (i === 2) {
      var p = ease(Math.min(1, tt / 4200));
      var metros = Math.round(18 - 16 * p);
      metrosDemo.textContent = metros;
      flechaDemo.style.transform = 'rotate(' + (68 * (1 - p) + Math.sin(tt / 380) * 4 * (1 - p)).toFixed(1) + 'deg)';
    } else if (i === 3) {
      fin.classList.toggle('pulsa', tt >= 1700 && tt < 2100);
      escenaFin.classList.toggle('revelado', tt >= 2100);
    }
    var b = botonesPaso[i];
    if (b) b.style.setProperty('--p', Math.min(1, tt / DUR[i]).toFixed(3));
  }

  function paso(ms) {
    if (estado.pausado || !estado.visible) return;
    estado.t += ms;
    if (estado.t >= DUR[estado.i]) { mostrar((estado.i + 1) % escenas.length); return; }
    pintar();
  }
  setInterval(function () { paso(80); }, 80);

  function ponerPausa(p) {
    estado.pausado = p;
    pausaBtn.setAttribute('aria-pressed', String(p));
    pantalla.closest('.telefono').classList.toggle('en-pausa', p);
    var txt = $$('.solo-lector span', pausaBtn);
    txt.forEach(function (s) { s.textContent = p ? t('reanudar') : t('pausar'); });
  }
  pausaBtn.addEventListener('click', function () { ponerPausa(!estado.pausado); });
  botonesPaso.forEach(function (b) {
    b.addEventListener('click', function () {
      mostrar(Number(b.dataset.ir));
      if (reducir) { estado.t = DUR[estado.i] - 300; pintar(); }
    });
  });
  alCambiarIdioma(function () { ponerPausa(estado.pausado); });
  if ('IntersectionObserver' in window) {
    new IntersectionObserver(function (es) { estado.visible = es[0].isIntersecting; }, { threshold: 0.15 }).observe($('#tel'));
  }
  mostrar(0);
  if (reducir) { estado.t = 4200; pintar(); }

  /* ---------- Paso 1: chips del cuestionario ---------- */
  var nota1 = $('#cuestionarioNota');
  function etiquetaChip(b) { var s = $('[data-l="' + lang() + '"]', b); return s ? s.textContent.toLowerCase() : ''; }
  function refrescaCuestionario() {
    var a = $$('[data-grupo="busco"] .chip[aria-pressed="true"]').map(etiquetaChip);
    var b = $$('[data-grupo="ayudo"] .chip[aria-pressed="true"]').map(etiquetaChip);
    nota1.textContent = (a.length && b.length) ? t('cuesta')(a.join(', '), b.join(', ')) : t('cuestaVacio');
  }
  $$('.vis--cuestionario .chip').forEach(function (c) {
    c.addEventListener('click', function () {
      c.setAttribute('aria-pressed', String(c.getAttribute('aria-pressed') !== 'true'));
      refrescaCuestionario();
    });
  });
  alCambiarIdioma(refrescaCuestionario);

  /* ---------- Paso 2: las dos mitades se juntan al verse ---------- */
  var gana = $('#visGana');
  if ('IntersectionObserver' in window) {
    var og = new IntersectionObserver(function (es) {
      es.forEach(function (e) { gana.classList.toggle('junto', e.isIntersecting); });
    }, { threshold: 0.6 });
    og.observe(gana);
  } else { gana.classList.add('junto'); }

  /* ---------- Paso 4: distancia ---------- */
  var dist = $('#distancia'), distSalida = $('#distSalida'), distEstado = $('#distEstado');
  var fIzq = $('#fIzq'), fDer = $('#fDer');
  function refrescaDist() {
    var d = Number(dist.value), p = d / 18;
    $$('[data-dist]').forEach(function (n) { n.textContent = d; });
    distSalida.textContent = d + ' m';
    fIzq.style.transform = 'rotate(' + (68 * p).toFixed(1) + 'deg)';
    fDer.style.transform = 'rotate(' + (-68 * p).toFixed(1) + 'deg)';
    distEstado.textContent = d <= 2 ? t('aqui') : d <= 8 ? t('cerca') : t('lejos');
  }
  dist.addEventListener('input', refrescaDist);
  alCambiarIdioma(refrescaDist);

  /* ---------- Paso 5: revelar ---------- */
  var revDemo = $('#revDemo'), revBoton = $('#revBoton'), revReset = $('#revReset');
  revBoton.addEventListener('click', function () {
    revDemo.setAttribute('data-abierto', 'true'); revBoton.disabled = true; revReset.hidden = false; revReset.focus();
  });
  revReset.addEventListener('click', function () {
    revDemo.setAttribute('data-abierto', 'false'); revBoton.disabled = false; revReset.hidden = true; revBoton.focus();
  });

  /* ---------- La regla: simulador ---------- */
  var interr = $$('#sim .interr'), minutos = $('#minutos'), minSalida = $('#minSalida');
  var simEstado = $('#simEstado'), simBoton = $('#simBoton'), simReset = $('#simReset'), simRev = $('#simRev');
  var quien = { yo: false, otra: false };
  function refrescaSim() {
    var m = Number(minutos.value), ambos = quien.yo && quien.otra, listoYa = ambos && m >= 60;
    minSalida.textContent = t('min')(m);
    var msg;
    if (!quien.yo && !quien.otra) msg = t('nadie');
    else if (!ambos) msg = quien.yo ? t('falta') : t('faltaTu');
    else if (!listoYa) msg = t('juntos')(60 - m);
    else msg = t('listo');
    simEstado.textContent = msg;
    simBoton.disabled = !listoYa;
    if (!listoYa) simRev.hidden = true;
  }
  interr.forEach(function (b) {
    b.addEventListener('click', function () {
      var v = b.getAttribute('aria-checked') !== 'true';
      b.setAttribute('aria-checked', String(v)); quien[b.dataset.quien] = v; refrescaSim();
    });
  });
  minutos.addEventListener('input', refrescaSim);
  simBoton.addEventListener('click', function () { simRev.hidden = false; });
  simReset.addEventListener('click', function () {
    quien.yo = quien.otra = false; minutos.value = 0; simRev.hidden = true;
    interr.forEach(function (b) { b.setAttribute('aria-checked', 'false'); });
    refrescaSim();
  });
  alCambiarIdioma(refrescaSim);

  /* ---------- Para locales: mapa de ejemplo ---------- */
  var zi = $('#zonaInterr'), zl = $('#zonaLocal'), zs = $('#zonaSello'), zm = $('#zonaMin');
  var rA = $('#rutaA'), rB = $('#rutaB');
  var ESC = {
    si: { id: 'bruma', a: 'M52 214 V196 H204 V134', b: 'M352 46 V90 H204 V134', min: '9 + 11 min' },
    no: { id: 'faro', a: 'M52 214 V196 H98 V92 H130', b: 'M352 46 V90 H130 V92', min: '7 + 8 min' }
  };
  function refrescaZona() {
    var on = zi.getAttribute('aria-checked') === 'true', e = on ? ESC.si : ESC.no;
    rA.setAttribute('d', e.a); rB.setAttribute('d', e.b);
    $$('.local').forEach(function (g) { g.classList.toggle('activo', g.dataset.local === e.id); });
    zl.textContent = on ? t('localSi') : t('localNo');
    zs.hidden = !on; zm.textContent = e.min;
  }
  zi.addEventListener('click', function () { zi.setAttribute('aria-checked', String(zi.getAttribute('aria-checked') !== 'true')); refrescaZona(); });
  alCambiarIdioma(refrescaZona);

  /* ---------- Acordeón: uno abierto a la vez ---------- */
  var detalles = $$('#acordeon details');
  detalles.forEach(function (d) {
    d.addEventListener('toggle', function () {
      if (d.open) detalles.forEach(function (o) { if (o !== d) o.open = false; });
    });
  });

  /* ---------- Lista de espera ---------- */
  var form = $('#form'), campo = $('#campoCorreo'), correo = $('#correo'), ayuda = $('#correoAyuda');
  var exito = $('#exito'), exitoCorreo = $('#exitoCorreo'), otro = $('#exitoOtro');
  var CLAVE = 'kith.espera';
  var EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;

  function lista() { try { return JSON.parse(leer(CLAVE) || '[]'); } catch (e) { return []; } }
  function rolActual() { var r = $('input[name="rol"]:checked', form); return r ? r.value : 'persona'; }
  function marcar(msg) { campo.dataset.estado = msg ? 'error' : ''; ayuda.textContent = msg || ''; correo.setAttribute('aria-invalid', msg ? 'true' : 'false'); }
  function validar(v) { if (!v) return t('vacio'); if (!EMAIL.test(v)) return t('formato'); return ''; }

  function mostrarExito(e, r, enfocar) {
    form.hidden = true; exito.hidden = false;
    exitoCorreo.dataset.e = e; exitoCorreo.dataset.r = r;
    pintarExito(); if (enfocar) exito.focus();
  }
  function pintarExito() { if (exitoCorreo.dataset.e) exitoCorreo.textContent = t('guardado')(exitoCorreo.dataset.e, exitoCorreo.dataset.r); }
  alCambiarIdioma(pintarExito);

  correo.addEventListener('input', function () { if (campo.dataset.estado === 'error') marcar(''); });
  correo.addEventListener('blur', function () { if (correo.value.trim()) marcar(validar(correo.value.trim())); });
  form.addEventListener('submit', function (ev) {
    ev.preventDefault();
    var v = correo.value.trim(), err = validar(v);
    if (err) { marcar(err); correo.focus(); return; }
    var items = lista(), existe = items.some(function (x) { return x.correo.toLowerCase() === v.toLowerCase(); });
    if (existe) { marcar(t('duplicado')); correo.focus(); return; }
    var r = rolActual();
    items.push({ correo: v, rol: r, fecha: new Date().toISOString() });
    guardar(CLAVE, JSON.stringify(items));
    guardar(CLAVE + '.ultimo', JSON.stringify({ correo: v, rol: r }));
    marcar(''); mostrarExito(v, r, true);
  });
  otro.addEventListener('click', function () {
    exito.hidden = true; form.hidden = false; correo.value = ''; marcar(''); correo.focus();
  });
  try {
    var ult = JSON.parse(leer(CLAVE + '.ultimo') || 'null');
    if (ult && ult.correo && lista().some(function (x) { return x.correo === ult.correo; })) mostrarExito(ult.correo, ult.rol);
  } catch (e) { /* nada guardado */ }

  $$('[data-rol-ir]').forEach(function (a) {
    a.addEventListener('click', function () {
      var r = $('input[name="rol"][value="' + a.dataset.rolIr + '"]'); if (r) r.checked = true;
    });
  });

  aplicarIdioma(lang(), false);
})();
