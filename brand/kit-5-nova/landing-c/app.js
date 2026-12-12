/* Kith, landing C. JS sin dependencias, rutas relativas, funciona con file:// */
(function () {
  'use strict';

  var reducido = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var $ = function (s, r) { return (r || document).querySelector(s); };
  var $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };

  /* Almacén tolerante a fallos (file:// o modo privado) */
  var memoria = {};
  var almacen = {
    get: function (k) { try { return window.localStorage.getItem(k); } catch (e) { return memoria[k] || null; } },
    set: function (k, v) { try { window.localStorage.setItem(k, v); } catch (e) { memoria[k] = v; } }
  };

  /* ---------- Textos dinámicos ---------- */
  var T = {
    es: {
      nodos: [
        { t: 'Cuestionario', d: 'Entras con Apple y respondes siete preguntas: qué buscas ahora, en qué puedes ayudar, sector, nivel, tu reto, a quién te gustaría conocer y qué te hace contestar a un desconocido.', v: 'tus propias respuestas' },
        { t: 'Claude empareja', d: 'Claude junta a dos personas que ganan las dos: cada una puede ayudar en lo que busca la otra, y coinciden en disponibilidad. Crea la cita solo.', v: 'una frase con el porqué. Ni nombre, ni foto, ni empresa, ni cargo' },
        { t: 'Bar destacado', d: 'La cita sale con día, hora y bar. Si en la zona hay un local que paga por salir destacado, la cita va a ese. Tú aceptas o no.', v: 'día, hora y bar, y los botones Aceptar café y Ahora no' },
        { t: 'Buscar', d: 'En el bar os encontráis acercando los móviles, como Buscar de Apple: flecha y distancia. Esa pequeña incomodidad de buscarse es parte de la experiencia.', v: 'una flecha y los metros que faltan' },
        { t: 'Fin del café', d: 'Pasada como mínimo una hora, y solo si los dos fuisteis, aparece el botón Fin del café. Hasta entonces, nadie sabe nada de nadie.', v: 'el botón activo solo tras 1 h juntos' },
        { t: 'Revelado', d: 'Al pulsar Fin del café, se revela todo de la otra persona. La conexión solo existe si os habéis visto en persona.', v: 'todo de la otra persona: nombre, foto, empresa y cargo' }
      ],
      cifras: [
        { id: 'ia', chip: '91 / 200', a: 91, total: 200, txt: 'A 91 de 200 les llegan «a menudo» o «casi siempre» mensajes que parecen escritos con IA.' },
        { id: 'canal', chip: '63 · 20', a: 63, b: 20, total: 200, txt: 'Para 63 de 200 el canal más útil son los antiguos compañeros. LinkedIn, para 20.', ley: ['Antiguos compañeros: 63', 'LinkedIn: 20'] },
        { id: 'inc', chip: '63 / 200', a: 63, total: 200, txt: 'Se sienten incómodos haciendo networking: 63 de 200.' },
        { id: 'cara', chip: '40 / 200', a: 40, total: 200, txt: 'Piden algo cara a cara cuando describen su herramienta ideal: 40 de 200.' },
        { id: 'deb', chip: '291 / 415', a: 291, total: 415, txt: '291 de las 415 relaciones son débiles.' },
        { id: 'atr', chip: '196 / 415', a: 196, total: 415, txt: 'En 196 de las 415 relaciones, la persona no se atrevería a pedir ayuda.' }
      ],
      cita: {
        pendiente: 'Aceptas o no. La otra persona no sabrá nada si dices que no.',
        aceptado: 'Café aceptado. Faltan 15 minutos. Activa la ubicación para encontraros.',
        rechazado: 'Sin problema. No le diremos nada a la otra persona.',
        revelado: 'Ya sabes quién era. Guarda el contacto si os vais a volver a ver.',
        fin: 'Fin del café'
      },
      mapa: {
        on: 'Hay un local destacado en la zona: la cita va a Café Lumbre.',
        off: 'Ningún local de la zona paga: la cita va al sitio que mejor os venga a los dos (aquí, Bar Esquina).'
      },
      ley: 'Cada punto: ',
      puntoP: 'una persona', puntoR: 'una relación',
      lista: {
        vacio: 'Escribe tu correo para apuntarte.',
        malo: 'A ese correo le falta algo. Revisa la @ y el dominio.',
        ok: 'Apuntado. Guardado en este navegador; todavía no enviamos correos.'
      },
      recorrer: ['Recorrer', 'Parar'],
      title: 'Kith. Cafés profesionales a ciegas, por laaabs.',
      desc: 'Kith es una app de iOS de cafés profesionales a ciegas: Claude junta a dos personas que pueden ayudarse y elige día, hora y bar. Proyecto de laaabs. en el hackathon Claude Community × Nova, Madrid, 11-13 dic 2026.',
      ogt: 'Kith. No sabrás con quién. Sabrás por qué.',
      ogd: 'Cafés profesionales a ciegas con alguien que puede ayudarte y a quien puedes ayudar. Hackathon Claude Community × Nova, Madrid, 11-13 dic 2026.'
    },
    en: {
      nodos: [
        { t: 'Questionnaire', d: 'You sign in with Apple and answer seven questions: what you need now, where you can help, sector, level, your challenge, who you would like to meet and what makes you answer a stranger.', v: 'your own answers' },
        { t: 'Claude pairs you', d: 'Claude puts together two people who both gain: each can help with what the other is looking for, and they are free at the same time. It sets up the coffee on its own.', v: 'one sentence with the why. No name, photo, company or title' },
        { t: 'Featured bar', d: 'The coffee comes with a day, a time and a bar. If a venue in the area pays to be featured, the coffee goes there. You accept or you don’t.', v: 'day, time and bar, plus the buttons Accept coffee and Not now' },
        { t: 'Find each other', d: 'At the bar you find each other by bringing your phones closer, like Apple’s Find My: an arrow and a distance. That small awkwardness of looking for each other is part of it.', v: 'an arrow and the metres left' },
        { t: 'Coffee’s over', d: 'After at least an hour, and only if you both turned up, the Coffee’s over button appears. Until then, nobody knows anything about anybody.', v: 'the button, active only after 1 h together' },
        { t: 'Reveal', d: 'When you tap Coffee’s over, everything about the other person opens up. The connection only exists if you have met in person.', v: 'everything about them: name, photo, company and title' }
      ],
      cifras: [
        { id: 'ia', chip: '91 / 200', a: 91, total: 200, txt: '91 out of 200 often or almost always get messages that read as written by AI.' },
        { id: 'canal', chip: '63 · 20', a: 63, b: 20, total: 200, txt: 'For 63 out of 200 the most useful channel is former colleagues. LinkedIn, for 20.', ley: ['Former colleagues: 63', 'LinkedIn: 20'] },
        { id: 'inc', chip: '63 / 200', a: 63, total: 200, txt: 'Feel uncomfortable networking: 63 out of 200.' },
        { id: 'cara', chip: '40 / 200', a: 40, total: 200, txt: 'Ask for something face to face when describing their ideal tool: 40 out of 200.' },
        { id: 'deb', chip: '291 / 415', a: 291, total: 415, txt: '291 of the 415 relationships are weak.' },
        { id: 'atr', chip: '196 / 415', a: 196, total: 415, txt: 'In 196 of the 415 relationships, the person wouldn’t dare ask for help.' }
      ],
      cita: {
        pendiente: 'You accept or you don’t. The other person won’t know anything if you say no.',
        aceptado: 'Coffee accepted. 15 minutes to go. Turn on location so you can find each other.',
        rechazado: 'No problem. We won’t tell the other person anything.',
        revelado: 'Now you know who it was. Save the contact if you’ll meet again.',
        fin: 'Coffee’s over'
      },
      mapa: {
        on: 'There’s a featured venue in the area: the coffee goes to Café Lumbre.',
        off: 'No venue in the area pays: the coffee goes wherever suits you both best (here, Bar Esquina).'
      },
      ley: 'Each dot: ',
      puntoP: 'one person', puntoR: 'one relationship',
      lista: {
        vacio: 'Type your email to join.',
        malo: 'That email is missing something. Check the @ and the domain.',
        ok: 'You’re on the list. Saved in this browser; we don’t send emails yet.'
      },
      recorrer: ['Walk through', 'Stop'],
      title: 'Kith. Blind professional coffees, by laaabs.',
      desc: 'Kith is an iOS app for blind professional coffees: Claude pairs two people who can help each other and picks the day, time and bar. A laaabs. project at the Claude Community × Nova hackathon, Madrid, 11-13 Dec 2026.',
      ogt: 'Kith. You won’t know who. You’ll know why.',
      ogd: 'Blind professional coffees with someone who can help you and whom you can help. Claude Community × Nova hackathon, Madrid, 11-13 Dec 2026.'
    }
  };
  var lang = 'es';
  var L = function () { return T[lang]; };

  /* ---------- Idioma ---------- */
  function atributosEn() {
    return $$('*').filter(function (el) {
      return Array.prototype.some.call(el.attributes, function (a) { return /^data-en-/.test(a.name); });
    });
  }
  function aplicarIdioma(l, guardar) {
    lang = l;
    document.documentElement.lang = l;
    $$('[data-en]').forEach(function (el) {
      if (el.dataset.es === undefined) el.dataset.es = el.innerHTML;
      el.innerHTML = l === 'en' ? el.getAttribute('data-en') : el.dataset.es;
    });
    atributosEn().forEach(function (el) {
      Array.prototype.slice.call(el.attributes).forEach(function (a) {
        var m = /^data-en-(.+)$/.exec(a.name);
        if (!m) return;
        var base = m[1], clave = 'es' + base.replace(/(^|-)(\w)/g, function (_, x, y) { return y.toUpperCase(); });
        if (el.dataset[clave] === undefined) el.dataset[clave] = el.getAttribute(base) || '';
        el.setAttribute(base, l === 'en' ? a.value : el.dataset[clave]);
      });
    });
    $$('.idioma button').forEach(function (b) { b.setAttribute('aria-pressed', String(b.dataset.idioma === l)); });
    var t = L();
    document.title = t.title;
    $('meta[name="description"]').setAttribute('content', t.desc);
    $('meta[property="og:title"]').setAttribute('content', t.ogt);
    $('meta[name="twitter:title"]').setAttribute('content', t.ogt);
    $('meta[property="og:description"]').setAttribute('content', t.ogd);
    $('meta[name="twitter:description"]').setAttribute('content', t.ogd);
    $('meta[property="og:locale"]').setAttribute('content', l === 'en' ? 'en_GB' : 'es_ES');
    renderDetalle(); renderCifrasChips(); renderCifra(); renderCita(); renderMapa(); renderRecorrer(); renderExito();
    if (guardar) almacen.set('kith-idioma', l);
  }
  $$('.idioma button').forEach(function (b) {
    b.addEventListener('click', function () { aplicarIdioma(b.dataset.idioma, true); });
  });

  /* ---------- Diagrama ---------- */
  var nodos = $$('.nodo');
  var flujo = $('#flujo'), svgL = $('#flujo-lineas');
  var activo = 0, auto = null;
  var NS = 'http://www.w3.org/2000/svg';

  function renderDetalle() {
    var n = L().nodos[activo];
    $('#det-n').textContent = '0' + (activo + 1) + ' / 06';
    $('#det-t').textContent = n.t;
    $('#det-d').textContent = n.d;
    $('#det-v').textContent = n.v;
  }
  function marcarActivo(i) {
    activo = i;
    nodos.forEach(function (n, k) {
      if (k === i) n.setAttribute('aria-current', 'step'); else n.removeAttribute('aria-current');
    });
    $$('line, path', svgL).forEach(function (el) { el.classList.toggle('on', Number(el.dataset.i) < i); });
    renderDetalle();
  }
  function dibujarLineas() {
    var base = flujo.getBoundingClientRect();
    svgL.setAttribute('viewBox', '0 0 ' + base.width + ' ' + base.height);
    while (svgL.firstChild) svgL.removeChild(svgL.firstChild);
    var rs = nodos.map(function (n) {
      var r = n.getBoundingClientRect();
      return { x: r.left - base.left, y: r.top - base.top, w: r.width, h: r.height };
    });
    for (var i = 0; i < rs.length - 1; i++) {
      var a = rs[i], b = rs[i + 1];
      var dx = (b.x + b.w / 2) - (a.x + a.w / 2), dy = (b.y + b.h / 2) - (a.y + a.h / 2);
      var x1, y1, x2, y2, p;
      if (Math.abs(dy) > Math.abs(dx)) {
        x1 = a.x + a.w / 2; x2 = b.x + b.w / 2;
        y1 = dy > 0 ? a.y + a.h : a.y; y2 = dy > 0 ? b.y : b.y + b.h;
        p = dy > 0 ? 'M' + (x2 - 5) + ' ' + (y2 - 7) + 'L' + x2 + ' ' + y2 + 'L' + (x2 + 5) + ' ' + (y2 - 7)
                   : 'M' + (x2 - 5) + ' ' + (y2 + 7) + 'L' + x2 + ' ' + y2 + 'L' + (x2 + 5) + ' ' + (y2 + 7);
      } else {
        y1 = a.y + a.h / 2; y2 = b.y + b.h / 2;
        x1 = dx > 0 ? a.x + a.w : a.x; x2 = dx > 0 ? b.x : b.x + b.w;
        p = dx > 0 ? 'M' + (x2 - 7) + ' ' + (y2 - 5) + 'L' + x2 + ' ' + y2 + 'L' + (x2 - 7) + ' ' + (y2 + 5)
                   : 'M' + (x2 + 7) + ' ' + (y2 - 5) + 'L' + x2 + ' ' + y2 + 'L' + (x2 + 7) + ' ' + (y2 + 5);
      }
      var ln = document.createElementNS(NS, 'line');
      ln.setAttribute('x1', x1); ln.setAttribute('y1', y1); ln.setAttribute('x2', x2); ln.setAttribute('y2', y2);
      ln.dataset.i = i;
      var pt = document.createElementNS(NS, 'path');
      pt.setAttribute('d', p); pt.dataset.i = i;
      svgL.appendChild(ln); svgL.appendChild(pt);
    }
    marcarActivo(activo);
  }
  function parar() {
    if (auto) { clearInterval(auto); auto = null; }
    renderRecorrer();
  }
  function renderRecorrer() {
    var b = $('.js-recorrer');
    b.setAttribute('aria-pressed', String(!!auto));
    b.textContent = L().recorrer[auto ? 1 : 0];
  }
  nodos.forEach(function (n, i) {
    n.addEventListener('click', function () { parar(); marcarActivo(i); });
    n.addEventListener('focus', function () { if (!auto) marcarActivo(i); });
    n.addEventListener('pointerenter', function (e) { if (e.pointerType === 'mouse' && !auto) marcarActivo(i); });
  });
  $('.js-recorrer').addEventListener('click', function () {
    if (auto) { parar(); return; }
    marcarActivo(0);
    auto = setInterval(function () {
      if (activo >= nodos.length - 1) { parar(); return; }
      marcarActivo(activo + 1);
    }, 2600);
    renderRecorrer();
  });
  if ('ResizeObserver' in window) new ResizeObserver(dibujarLineas).observe(flujo); else window.addEventListener('resize', dibujarLineas);
  if (document.fonts && document.fonts.ready) document.fonts.ready.then(dibujarLineas);

  /* ---------- Cifras ---------- */
  var cifraActual = 0;
  var cifrasChips = $('#cifras-chips'), puntos = $('#puntos');
  function renderCifrasChips() {
    cifrasChips.innerHTML = '';
    L().cifras.forEach(function (c, i) {
      var b = document.createElement('button');
      b.type = 'button'; b.className = 'chip'; b.textContent = c.chip;
      b.setAttribute('aria-pressed', String(i === cifraActual));
      b.addEventListener('click', function () {
        cifraActual = i;
        $$('.chip', cifrasChips).forEach(function (x, k) { x.setAttribute('aria-pressed', String(k === i)); });
        renderCifra();
      });
      cifrasChips.appendChild(b);
    });
  }
  function renderCifra() {
    var c = L().cifras[cifraActual];
    $('#cif-a').textContent = c.a;
    $('#cif-de').textContent = '/ ' + c.total;
    $('#cif-txt').textContent = c.txt;
    var ley = $('#cif-ley');
    ley.innerHTML = '';
    if (c.ley) {
      c.ley.forEach(function (t, k) {
        var s = document.createElement('span');
        var i = document.createElement('i'); if (k) i.className = 'b';
        s.appendChild(i); s.appendChild(document.createTextNode(t)); ley.appendChild(s);
      });
    } else {
      ley.textContent = L().ley + (c.total === 415 ? L().puntoR : L().puntoP);
    }
    if (puntos.children.length !== c.total) {
      puntos.innerHTML = '';
      puntos.style.setProperty('--cols', c.total === 415 ? 25 : 20);
      for (var i = 0; i < c.total; i++) puntos.appendChild(document.createElement('span')).className = 'punto';
    }
    var b = c.b || 0;
    $$('.punto', puntos).forEach(function (p, i) {
      p.style.setProperty('--d', reducido ? '0ms' : Math.min(i * 2, 360) + 'ms');
      p.classList.toggle('on', i < c.a);
      p.classList.toggle('on2', i >= c.a && i < c.a + b);
    });
  }

  /* ---------- Tarjeta de cita ---------- */
  var cita = $('#cita'), citaEstado = 'pendiente';
  function renderCita() {
    cita.dataset.estado = citaEstado;
    $('#cita-estado').textContent = L().cita[citaEstado];
    $('[data-accion="aceptar"]', cita).hidden = citaEstado !== 'pendiente';
    $('[data-accion="rechazar"]', cita).hidden = citaEstado !== 'pendiente';
    $('[data-accion="fin"]', cita).hidden = citaEstado !== 'aceptado';
  }
  cita.addEventListener('click', function (e) {
    var b = e.target.closest('[data-accion]');
    if (!b) return;
    var a = b.dataset.accion;
    if (a === 'aceptar') citaEstado = 'aceptado';
    else if (a === 'rechazar') citaEstado = 'rechazado';
    else if (a === 'fin') citaEstado = 'revelado';
    else if (a === 'reiniciar') citaEstado = 'pendiente';
    renderCita();
    var foco = citaEstado === 'aceptado' ? $('[data-accion="fin"]', cita) : (citaEstado === 'pendiente' ? $('[data-accion="aceptar"]', cita) : $('.cita__reiniciar', cita));
    if (foco && !foco.hidden) foco.focus();
  });

  /* ---------- Mapa de negocio ---------- */
  var sw = $('#sw-bar');
  var CENTROS = { lumbre: [180, 130], esquina: [70, 62] };
  function renderMapa() {
    var on = sw.getAttribute('aria-checked') === 'true';
    var destino = on ? 'lumbre' : 'esquina', c = CENTROS[destino];
    $$('.bar').forEach(function (g) {
      g.classList.toggle('elegido', g.dataset.bar === destino);
      g.classList.toggle('pagado', g.dataset.bar === 'lumbre' && on);
    });
    $('#ruta-a').setAttribute('d', 'M44 200L' + c[0] + ' ' + c[1]);
    $('#ruta-b').setAttribute('d', 'M316 200L' + c[0] + ' ' + c[1]);
    $('#mapa-res').textContent = on ? L().mapa.on : L().mapa.off;
  }
  sw.addEventListener('click', function () {
    sw.setAttribute('aria-checked', String(sw.getAttribute('aria-checked') !== 'true'));
    renderMapa();
  });

  /* ---------- Lista de espera ---------- */
  var KEY = 'kith-lista-espera';
  var form = $('#form-lista'), correo = $('#correo'), msg = $('#correo-msg'), exito = $('#exito');
  var EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
  function leerLista() { try { return JSON.parse(almacen.get(KEY)) || []; } catch (e) { return []; } }
  function renderExito() {
    var l = leerLista();
    var hay = l.length > 0;
    form.hidden = hay; exito.hidden = !hay;
    $('#exito-txt').textContent = L().lista.ok;
  }
  form.addEventListener('submit', function (e) {
    e.preventDefault();
    var v = correo.value.trim();
    var err = !v ? L().lista.vacio : (!EMAIL.test(v) ? L().lista.malo : '');
    if (err) {
      msg.textContent = err; correo.setAttribute('aria-invalid', 'true'); correo.focus();
      return;
    }
    var l = leerLista();
    if (l.map(function (x) { return x.correo; }).indexOf(v.toLowerCase()) === -1) {
      l = l.concat([{ correo: v.toLowerCase(), fecha: new Date().toISOString() }]);
      almacen.set(KEY, JSON.stringify(l));
    }
    msg.textContent = ''; correo.removeAttribute('aria-invalid'); correo.value = '';
    renderExito();
    $('#otro-correo').focus();
  });
  correo.addEventListener('input', function () { msg.textContent = ''; correo.removeAttribute('aria-invalid'); });
  $('#otro-correo').addEventListener('click', function () {
    form.hidden = false; exito.hidden = true; correo.focus();
  });

  /* ---------- Navegación: sección activa ---------- */
  var enlacesNav = $$('.barra__nav a');
  if ('IntersectionObserver' in window) {
    var visibles = {};
    var io = new IntersectionObserver(function (es) {
      es.forEach(function (e) { visibles[e.target.id] = e.isIntersecting; });
      var primero = null;
      enlacesNav.forEach(function (a) {
        var id = a.getAttribute('href').slice(1);
        if (!primero && visibles[id]) primero = a;
      });
      enlacesNav.forEach(function (a) { if (a === primero) a.setAttribute('aria-current', 'true'); else a.removeAttribute('aria-current'); });
    }, { rootMargin: '-96px 0px -55% 0px' });
    enlacesNav.forEach(function (a) { var s = document.getElementById(a.getAttribute('href').slice(1)); if (s) io.observe(s); });
  }

  /* ---------- Arranque ---------- */
  var guardado = almacen.get('kith-idioma');
  var inicial = guardado || 'es'; /* español por defecto (BRIEF) */
  if (location.hash === '#en') inicial = 'en';
  if (location.hash === '#es') inicial = 'es';
  aplicarIdioma(inicial === 'en' ? 'en' : 'es', false);
  marcarActivo(0);
  dibujarLineas();
})();
