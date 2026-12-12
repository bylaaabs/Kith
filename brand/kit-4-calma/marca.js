/* Kith - kit 4 "Calma" - interacción de la guía de marca. Sin dependencias.
   Todo el texto está en el HTML desde el principio: aquí solo se cambian estados. */
(function () {
  'use strict';
  var CLAVE_IDIOMA = 'kith-k4-idioma';
  var CLAVE_ESPERA = 'kith-k4-espera';
  var MAX_ONDAS = 3;
  var reducido = window.matchMedia('(prefers-reduced-motion: reduce)');
  var $ = function (sel, ctx) { return (ctx || document).querySelector(sel); };
  var $$ = function (sel, ctx) { return Array.prototype.slice.call((ctx || document).querySelectorAll(sel)); };

  function leer(clave) { try { return localStorage.getItem(clave); } catch (e) { return null; } }
  function guardar(clave, valor) { try { localStorage.setItem(clave, valor); return true; } catch (e) { return false; } }
  function idioma() { return document.documentElement.lang === 'en' ? 'en' : 'es'; }
  function t(es, en) { return idioma() === 'en' ? en : es; }
  function bilingue(el, es, en) { el.innerHTML = '<span data-l="es"></span><span data-l="en"></span>'; el.children[0].textContent = es; el.children[1].textContent = en; }
  function reiniciar(el, clase) { el.classList.remove(clase); void el.getBoundingClientRect(); el.classList.add(clase); }

  /* Idioma */
  var TITULOS = { es: 'Kith, guía de marca del kit Calma', en: 'Kith, Calm kit brand guide' };
  var DESCRIPCIONES = {
    es: 'Guía viva de la marca Kith, kit 4 Calma: concepto, logo, símbolo, color, tipografía, componentes, voz y movimiento.',
    en: 'Living brand guide for Kith, kit 4 Calm: concept, logo, symbol, colour, type, components, voice and motion.'
  };
  var metaDescripcion = document.querySelector('meta[name="description"]');
  function ponerIdioma(lang) {
    document.documentElement.lang = lang;
    document.title = TITULOS[lang];
    if (metaDescripcion) metaDescripcion.setAttribute('content', DESCRIPCIONES[lang]);
    $$('[data-idioma]').forEach(function (b) { b.setAttribute('aria-pressed', String(b.dataset.idioma === lang)); });
    $$('[data-ph-es]').forEach(function (el) { el.placeholder = el.dataset['ph' + (lang === 'en' ? 'En' : 'Es')]; });
    guardar(CLAVE_IDIOMA, lang);
    pintarDistancia(false);
  }
  $$('[data-idioma]').forEach(function (b) { b.addEventListener('click', function () { ponerIdioma(b.dataset.idioma); }); });

  /* Tostada */
  var tostada = $('#tostada');
  var temporizador;
  function avisar(texto) {
    tostada.textContent = texto;
    tostada.classList.add('visible');
    clearTimeout(temporizador);
    temporizador = setTimeout(function () { tostada.classList.remove('visible'); }, 2400);
  }
  $$('[data-tostada-es]').forEach(function (b) {
    b.addEventListener('click', function () { avisar(t(b.dataset.tostadaEs, b.dataset.tostadaEn)); });
  });

  /* Cabecera con borde al bajar e índice activo (no oculta nada, solo marca dónde estás) */
  var cabecera = $('#cabecera');
  window.addEventListener('scroll', function () { cabecera.classList.toggle('con-borde', window.scrollY > 8); }, { passive: true });
  if ('IntersectionObserver' in window) {
    var enlaces = $$('.indice a');
    var obs = new IntersectionObserver(function (entradas) {
      entradas.forEach(function (e) {
        if (!e.isIntersecting) return;
        enlaces.forEach(function (a) { a.setAttribute('aria-current', String(a.getAttribute('href') === '#' + e.target.id)); });
      });
    }, { rootMargin: '-45% 0px -50% 0px' });
    $$('main .seccion').forEach(function (s) { obs.observe(s); });
  }

  /* Ondas: como mucho 3 por acción, una cada --k-onda-separacion, y después en reposo */
  function emitir(anillos, cuantas, alAcabar) {
    var usados = anillos.slice(0, Math.min(cuantas, MAX_ONDAS));
    if (reducido.matches || !usados.length) { if (alAcabar) alAcabar(); return; }
    var ultimo = usados[usados.length - 1];
    function fin(ev) {
      if (ev.target !== ultimo) return;
      ultimo.removeEventListener('animationend', fin);
      usados.forEach(function (a) { a.classList.remove('k-onda'); });
      if (alAcabar) alAcabar();
    }
    ultimo.addEventListener('animationend', fin);
    usados.forEach(function (a) { reiniciar(a, 'k-onda'); });
  }

  /* Portada: al pasar por encima del símbolo sale una sola onda */
  var portada = $('#portada-arte');
  var portadaOcupada = false;
  portada.addEventListener('pointerenter', function () {
    if (portadaOcupada) return;
    portadaOcupada = true;
    emitir($$('.sim__onda', portada), 1, function () { portadaOcupada = false; });
  });

  /* Escenario: fases de la respiración */
  var respira = $('#sim-respira');
  var fases = $$('#fases-respiro li');
  var faseActual = '';
  function marcarFase(nombre) {
    if (nombre === faseActual) return;
    faseActual = nombre;
    fases.forEach(function (li) {
      if (li.dataset.fase === nombre) li.setAttribute('aria-current', 'true');
      else li.removeAttribute('aria-current');
    });
  }
  function leerFase() {
    if (reducido.matches) { marcarFase('pausa'); return; }
    var anim = respira.getAnimations ? respira.getAnimations()[0] : null;
    if (!anim || anim.currentTime === null) return;
    var ms = anim.currentTime % 6000;
    marcarFase(ms < 2600 ? 'entra' : ms < 3400 ? 'pausa' : 'sale');
  }
  leerFase();
  setInterval(leerFase, 200);

  /* Escenario: botón de ondas */
  var escenario = $('#sim-escenario');
  var anillos = $$('.sim__onda', escenario);
  var btnOnda = $('#btn-onda');
  var ondaEstado = $('#onda-estado');
  var emitiendo = false;
  btnOnda.addEventListener('click', function () {
    if (emitiendo) return;
    if (reducido.matches) { bilingue(ondaEstado, 'Movimiento reducido: la onda no se dibuja.', 'Reduced motion: the ripple is not drawn.'); return; }
    emitiendo = true;
    btnOnda.setAttribute('aria-disabled', 'true');
    bilingue(ondaEstado, 'Tres ondas en camino.', 'Three ripples on their way.');
    emitir(anillos, MAX_ONDAS, function () {
      emitiendo = false;
      btnOnda.removeAttribute('aria-disabled');
      bilingue(ondaEstado, 'En reposo otra vez.', 'At rest again.');
    });
  });

  /* Escenario: distancia. A 24 m las mitades van 12 unidades hacia fuera; a 0 m se tocan */
  var rango = $('#rango-distancia');
  var ultimaDistancia = Number(rango.value);
  function estadoDistancia(m) {
    if (m === 0) return ['Juntas', 'Together'];
    if (m <= 4) return ['A un paso', 'One step away'];
    if (m <= 16) return ['Cerca', 'Close'];
    return ['Os buscáis', 'Looking for each other'];
  }
  function pintarDistancia(conOnda) {
    var m = Number(rango.value);
    var d = 1.5 - m * 0.5625;
    escenario.style.setProperty('--d', d.toFixed(2) + 'px');
    $('#distancia-metros').innerHTML = m + '<span class="unidad">m</span>';
    var e = estadoDistancia(m);
    bilingue($('#distancia-estado'), e[0], e[1]);
    rango.setAttribute('aria-valuetext', m + ' m, ' + t(e[0], e[1]));
    if (conOnda && m === 0 && ultimaDistancia !== 0 && !emitiendo) {
      emitiendo = true;
      emitir(anillos, 1, function () { emitiendo = false; });
    }
    ultimaDistancia = m;
  }
  rango.addEventListener('input', function () { pintarDistancia(true); });

  /* Curvas: un punto recorre la curva una vez */
  $$('.curva').forEach(function (fila) {
    var y = $('.curva__y', fila);
    $('.curva__prueba', fila).addEventListener('click', function () { reiniciar(fila, 'corre'); });
    y.addEventListener('animationend', function () { setTimeout(function () { fila.classList.remove('corre'); }, 900); });
  });

  /* Paleta: copiar hex */
  $$('.muestra').forEach(function (b) {
    b.setAttribute('aria-label', b.querySelector('.muestra__nombre').textContent + ' ' + b.dataset.hex);
    b.addEventListener('click', function () {
      var hex = b.dataset.hex;
      var hecho = function () { avisar(t('Copiado ', 'Copied ') + hex); };
      if (navigator.clipboard && window.isSecureContext) {
        navigator.clipboard.writeText(hex).then(hecho, function () { avisar(hex); });
      } else {
        avisar(hex);
      }
    });
  });

  /* Lista de espera: se guarda en este navegador, no se envía nada */
  var form = $('#form-espera');
  var correo = $('#correo');
  var ayuda = $('#correo-ayuda');
  var patron = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
  var TEXTOS = {
    reposo: ['Se guarda en este navegador. No enviamos nada todavía.', "It's saved in this browser. Nothing is sent yet."],
    vacio: ['Escribe tu correo para apuntarte.', 'Type your email to join.'],
    formato: ['A este correo le falta algo. Revisa la @ y el dominio.', 'This email is missing something. Check the @ and the domain.'],
    bien: ['Apuntado. Lo hemos guardado en este navegador.', "You're on the list. Saved in this browser."],
    sinGuardar: ['Apuntado, pero este navegador no deja guardar datos.', "You're on the list, but this browser won't store data."]
  };
  function estadoCampo(tipo, clave) {
    if (tipo) form.dataset.estado = tipo; else delete form.dataset.estado;
    bilingue(ayuda, TEXTOS[clave][0], TEXTOS[clave][1]);
    reiniciar(ayuda, 'entra');
    correo.setAttribute('aria-invalid', String(tipo === 'error'));
  }
  form.addEventListener('submit', function (ev) {
    ev.preventDefault();
    var valor = correo.value.trim();
    if (!valor) { estadoCampo('error', 'vacio'); correo.focus(); return; }
    if (!patron.test(valor)) { estadoCampo('error', 'formato'); correo.focus(); return; }
    var ok = guardar(CLAVE_ESPERA, JSON.stringify({ correo: valor, fecha: new Date().toISOString() }));
    estadoCampo('bien', ok ? 'bien' : 'sinGuardar');
  });
  correo.addEventListener('input', function () { if (form.dataset.estado === 'error') estadoCampo('', 'reposo'); });
  if (leer(CLAVE_ESPERA)) { form.dataset.estado = 'bien'; bilingue(ayuda, TEXTOS.bien[0], TEXTOS.bien[1]); }

  /* Chips: hasta tres */
  var MAX_CHIPS = 3;
  var chips = $$('#chips-ayuda .chip');
  function pintarChipsAyuda() {
    var n = chips.filter(function (c) { return c.getAttribute('aria-pressed') === 'true'; }).length;
    var el = $('#chips-ayuda-texto');
    if (n >= MAX_CHIPS) bilingue(el, 'Ya tienes tres. Quita uno para elegir otro.', "That's three. Remove one to pick another.");
    else bilingue(el, 'Llevas ' + n + ' de 3.', n + ' of 3 picked.');
  }
  chips.forEach(function (c) {
    c.addEventListener('click', function () {
      var activo = c.getAttribute('aria-pressed') === 'true';
      var n = chips.filter(function (x) { return x.getAttribute('aria-pressed') === 'true'; }).length;
      if (!activo && n >= MAX_CHIPS) { pintarChipsAyuda(); return; }
      c.setAttribute('aria-pressed', String(!activo));
      pintarChipsAyuda();
    });
  });

  /* Tarjeta a ciegas */
  var ciegas = $('#ciegas');
  $('#ciegas-si').addEventListener('click', function () { ciegas.dataset.estado = 'aceptada'; $('#ciegas-reset').focus(); });
  $('#ciegas-no').addEventListener('click', function () { avisar(t('Lo dejamos para otra vez. Sin explicaciones.', 'Maybe next time. No explanations needed.')); });
  $('#ciegas-reset').addEventListener('click', function () { delete ciegas.dataset.estado; $('#ciegas-si').focus(); });

  /* Pantalla del bar: en un solo gesto de 1200 ms (curva llegar) la distancia baja de 18 a 0 m sin saltos,
     las flechas se enderezan con la misma curva y, a 0 m, cada pantalla suelta una onda */
  var simulando = false;
  var barEstado = $('#bar-estado');
  var metrosBar = $$('[data-metros]');
  var flechaA = $('#flecha-a');
  var flechaB = $('#flecha-b');
  /* cubic-bezier(0.16, 1, 0.3, 1) resuelta por bisección: el número baja con la misma curva que las flechas */
  function llegar(x) {
    var lo = 0, hi = 1, t = x;
    for (var k = 0; k < 20; k++) {
      t = (lo + hi) / 2;
      var bx = 3 * 0.16 * t * (1 - t) * (1 - t) + 3 * 0.3 * t * t * (1 - t) + t * t * t;
      if (bx < x) lo = t; else hi = t;
    }
    return 3 * t * (1 - t) * (1 - t) + 3 * t * t * (1 - t) + t * t * t;
  }
  var moviles = $('.moviles');
  function pintarMetros(m) {
    moviles.classList.toggle('llegado', m === 0);
    metrosBar.forEach(function (el) {
      if (m === 0) bilingue(el, 'Aquí', 'Here');
      else el.innerHTML = m + '<span class="unidad">m</span>';
    });
  }
  function orientar(angulo) {
    flechaA.style.transform = 'rotate(' + angulo + 'deg)';
    flechaB.style.transform = 'rotate(' + (-angulo) + 'deg)';
  }
  $('#bar-simular').addEventListener('click', function () {
    if (simulando) return;
    simulando = true;
    var DESDE = 18;
    var DURACION = 1200;
    bilingue(barEstado, 'Os estáis acercando.', "You're getting closer.");
    orientar(0);
    function llegado() {
      pintarMetros(0);
      bilingue(barEstado, 'Os habéis encontrado.', 'You found each other.');
      emitir($$('.movil__onda'), 2, null);
      setTimeout(function () {
        pintarMetros(DESDE);
        orientar(68);
        simulando = false;
      }, 4200);
    }
    if (reducido.matches) { llegado(); return; }
    var inicio = null;
    requestAnimationFrame(function paso(ahora) {
      if (inicio === null) inicio = ahora;
      var p = Math.min(1, (ahora - inicio) / DURACION);
      if (p >= 1) { llegado(); return; }
      pintarMetros(Math.max(1, Math.round(DESDE * (1 - llegar(p)))));
      requestAnimationFrame(paso);
    });
  });

  /* Arranque */
  var deUrl = new URLSearchParams(location.search).get('lang');
  var guardado = deUrl || leer(CLAVE_IDIOMA);
  ponerIdioma(guardado === 'en' ? 'en' : 'es');
})();
