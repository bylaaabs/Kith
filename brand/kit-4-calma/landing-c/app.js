/* Kith - kit 4 Calma - landing C. Sin dependencias. */
(function () {
  'use strict';
  var doc = document.documentElement;
  doc.classList.add('js');
  var CLAVE_IDIOMA = 'kith-k4-idioma';
  var CLAVE_ESPERA = 'kith-k4-c-espera';
  var reducido = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var $ = function (s, c) { return (c || document).querySelector(s); };
  var $$ = function (s, c) { return Array.prototype.slice.call((c || document).querySelectorAll(s)); };
  function leer(k) { try { return localStorage.getItem(k); } catch (e) { return null; } }
  function guardar(k, v) { try { localStorage.setItem(k, v); return true; } catch (e) { return false; } }
  function idioma() { return doc.lang === 'en' ? 'en' : 'es'; }
  function t(es, en) { return idioma() === 'en' ? en : es; }
  var EASE = (getComputedStyle(doc).getPropertyValue('--k-ease-llegar') || '').trim() || 'cubic-bezier(0.16, 1, 0.3, 1)';
  var DUR_ACERCAR = 1200;
  var SEPARACION = 1000;

  /* Idioma */
  var META = {
    es: { titulo: 'Kith: cómo junta a dos personas, por dentro', desc: 'El sistema de Kith por dentro: cuestionario, Claude empareja, bar destacado, buscar y fin del café. Proyecto del hackathon Claude Community × Nova, Madrid, 11-13 dic 2026, equipo laaabs.', ogd: 'Cinco pasos desde el cuestionario hasta el fin del café. Hackathon Claude Community × Nova, Madrid, 11-13 dic 2026.', loc: 'es_ES', menu: 'Menú' },
    en: { titulo: 'Kith: how it brings two people together, from the inside', desc: 'Kith\'s system from the inside: questionnaire, Claude pairs, featured venue, find each other and end of the coffee. Claude Community × Nova hackathon project, Madrid, 11-13 Dec 2026, team laaabs.', ogd: 'Five steps from the questionnaire to the end of the coffee. Claude Community × Nova hackathon, Madrid, 11-13 Dec 2026.', loc: 'en_GB', menu: 'Menu' }
  };
  function meta(sel, attr, val) { var m = $(sel); if (m) m.setAttribute(attr, val); }
  function ponerIdioma(l) {
    doc.lang = l;
    var m = META[l];
    document.title = m.titulo;
    meta('meta[name="description"]', 'content', m.desc);
    meta('meta[property="og:title"]', 'content', m.titulo);
    meta('meta[name="twitter:title"]', 'content', m.titulo);
    meta('meta[property="og:description"]', 'content', m.ogd);
    meta('meta[name="twitter:description"]', 'content', m.ogd);
    meta('meta[property="og:locale"]', 'content', m.loc);
    $$('[data-idioma]').forEach(function (b) { b.setAttribute('aria-pressed', String(b.dataset.idioma === l)); });
    $$('[data-ph-es]').forEach(function (el) { el.placeholder = l === 'en' ? el.dataset.phEn : el.dataset.phEs; });
    $('#menu-boton').setAttribute('aria-label', m.menu);
    guardar(CLAVE_IDIOMA, l);
    pintarSitios();
    pintarDistancia();
    if (estadoCorreo) pintarAyuda(estadoCorreo);
    if (!recorrido.corriendo) estadoRecorrido(recorrido.hecho ? 'listo' : 'inicio');
  }
  $$('[data-idioma]').forEach(function (b) { b.addEventListener('click', function () { ponerIdioma(b.dataset.idioma); }); });

  /* Menú móvil y cabecera */
  var cab = $('#cab'), nav = $('#nav'), botonMenu = $('#menu-boton');
  function cerrarMenu() { nav.classList.remove('abierto'); botonMenu.setAttribute('aria-expanded', 'false'); }
  botonMenu.addEventListener('click', function () {
    var abre = !nav.classList.contains('abierto');
    nav.classList.toggle('abierto', abre);
    botonMenu.setAttribute('aria-expanded', String(abre));
  });
  $$('a', nav).forEach(function (a) { a.addEventListener('click', cerrarMenu); });
  document.addEventListener('keydown', function (e) { if (e.key === 'Escape') { cerrarMenu(); } });
  window.addEventListener('scroll', function () { cab.classList.toggle('con-borde', window.scrollY > 8); }, { passive: true });

  /* Onda: un anillo que sale una vez. Se reinicia quitando y poniendo la clase */
  function onda(el) {
    if (!el || reducido) return;
    el.classList.remove('k-onda');
    void el.getBoundingClientRect();
    el.classList.add('k-onda');
  }
  /* Un punto viaja por un trazo SVG con la curva "llegar" */
  function viajar(trazo, punto, ms) {
    if (reducido || !punto.animate) return Promise.resolve();
    var L = trazo.getTotalLength(), n = 28, kf = [], i, p;
    for (i = 0; i <= n; i++) {
      p = trazo.getPointAtLength(L * i / n);
      kf.push({ transform: 'translate(' + p.x + 'px,' + p.y + 'px)', offset: i / n });
    }
    punto.style.opacity = '1';
    var a = punto.animate(kf, { duration: ms, easing: EASE, fill: 'forwards' });
    return a.finished.then(function () { punto.style.opacity = '0'; a.cancel(); }, function () {});
  }

  /* Diagrama: nodos, aria-current y animación Recorrer */
  var nodos = $$('.nodo');
  var recorrido = { corriendo: false, hecho: false };
  var estado = $('#estado-recorrido'), botonRecorrer = $('#recorrer');
  var TXT = {
    inicio: ['Cada nodo lleva a su sección.', 'Each node leads to its section.'],
    corriendo: ['Una onda recorre el sistema.', 'A ripple runs through the system.'],
    listo: ['Recorrido completo. Pulsa un nodo para ir a su sección.', 'Run complete. Press a node to go to its section.']
  };
  function estadoRecorrido(c) {
    estado.innerHTML = '<span data-l="es">' + TXT[c][0] + '</span><span data-l="en">' + TXT[c][1] + '</span>';
  }
  function marcarActual(hash) {
    nodos.forEach(function (a) {
      if (a.getAttribute('href') === hash) a.setAttribute('aria-current', 'true');
      else a.removeAttribute('aria-current');
    });
  }
  function llegada() {
    var h = location.hash;
    if (!h) return;
    marcarActual(h);
    var sec = $(h);
    if (!sec || !sec.classList.contains('paso')) return;
    setTimeout(function () { onda($('.anillo', sec)); }, reducido ? 0 : 700);
  }
  nodos.forEach(function (a) {
    a.addEventListener('click', function () { marcarActual(a.getAttribute('href')); });
  });
  window.addEventListener('hashchange', llegada);

  var PASO = 1300;
  var PLAN = [['0a', '0b'], ['1'], ['2'], ['3'], []];
  function lineasVisibles() {
    var v = $$('.lineas').filter(function (s) { return s.getClientRects().length > 0; })[0];
    return v || $('.lineas');
  }
  botonRecorrer.addEventListener('click', function () {
    if (recorrido.corriendo) return;
    var svg = lineasVisibles();
    var trazos = $$('path', svg), puntos = $$('.punto', svg);
    trazos.forEach(function (p) { p.classList.remove('recorrido'); });
    recorrido.corriendo = true;
    botonRecorrer.disabled = true;
    estadoRecorrido('corriendo');
    PLAN.forEach(function (segs, i) {
      setTimeout(function () {
        var nodo = nodos[i];
        nodo.classList.add('activo');
        onda($('.anillo', nodo));
        setTimeout(function () { nodo.classList.remove('activo'); }, 1500);
        segs.forEach(function (s, k) {
          var tr = trazos.filter(function (p) { return p.dataset.seg === s; })[0];
          tr.classList.add('recorrido');
          viajar(tr, puntos[k], DUR_ACERCAR);
        });
      }, reducido ? 0 : i * PASO);
    });
    setTimeout(function () {
      recorrido.corriendo = false;
      recorrido.hecho = true;
      botonRecorrer.disabled = false;
      estadoRecorrido('listo');
    }, reducido ? 0 : (PLAN.length - 1) * PASO + 1500);
  });

  /* Paso Claude: dos puntos llegan al mismo sitio y sale una onda */
  var mini2 = $('.mini--porque');
  function emparejar() {
    var svg = $('.porque__lineas', mini2);
    var trazos = $$('path', svg), puntos = $$('.punto', svg);
    if (reducido) return;
    var llegan = trazos.map(function (p, i) { return viajar(p, puntos[i], DUR_ACERCAR); });
    Promise.all(llegan).then(function () { onda($('.porque__onda', svg)); });
  }
  $('#emparejar').addEventListener('click', emparejar);

  /* Paso bar: si un local paga, la cita va ahí */
  var sitios = $$('#sitios .sitio');
  var NOMBRES = [['Café Ejemplo Plaza', 'Example Plaza Café'], ['Bar Ejemplo Norte', 'Example North Bar'], ['Restaurante Ejemplo Mercado', 'Example Market Restaurant']];
  var paga = $('#paga');
  function pintarSitios() {
    var pagado = paga.getAttribute('aria-checked') === 'true';
    var elegido = pagado ? 2 : 0;
    sitios.forEach(function (s, i) { s.classList.toggle('elegido', i === elegido); });
    $('#res-sitio').textContent = idioma() === 'en' ? NOMBRES[elegido][1] : NOMBRES[elegido][0];
    $('#res-motivo').textContent = pagado
      ? t('Es el local que paga en la zona, a 12 minutos andando.', 'It\'s the venue that pays in the area, a 12-minute walk.')
      : t('Ninguno paga: va al más cercano, a 4 minutos andando.', 'None pays: it goes to the nearest, a 4-minute walk.');
    $('#sello').hidden = !pagado;
  }
  paga.addEventListener('click', function () {
    paga.setAttribute('aria-checked', String(paga.getAttribute('aria-checked') !== 'true'));
    pintarSitios();
  });

  /* Paso buscar: la distancia acerca las dos mitades */
  var brujula = $('#brujula'), deslizador = $('#distancia'), cifra = $('#dist'), distEstado = $('#dist-estado');
  var distAnterior = 12;
  function pintarDistancia() {
    var d = Number(deslizador.value);
    brujula.style.setProperty('--d', String(d));
    cifra.textContent = String(d);
    deslizador.setAttribute('aria-valuetext', d + (idioma() === 'en' ? ' metres' : ' metros'));
    distEstado.textContent = d === 0
      ? t('Juntas. Os habéis encontrado.', 'Together. You found each other.')
      : t('Os faltan ' + d + ' metros.', d + ' metres to go.');
    if (d === 0 && distAnterior !== 0) onda($('.brujula__onda', brujula));
    distAnterior = d;
  }
  deslizador.addEventListener('input', pintarDistancia);

  /* Paso fin del café: revela */
  var ciega = $('#ciega'), oculta = $('#ciega-oculta'), revelada = $('#ciega-revelada');
  var finBoton = $('#fin-boton'), finVolver = $('#fin-volver');
  function entrar(el) {
    if (!reducido && el.animate) el.animate([{ opacity: 0, transform: 'translateY(8px)' }, { opacity: 1, transform: 'none' }], { duration: 480, easing: EASE });
  }
  function revelar(si) {
    oculta.hidden = si;
    revelada.hidden = !si;
    finBoton.hidden = si;
    finVolver.hidden = !si;
    ciega.dataset.estado = si ? 'visto' : 'oculto';
    entrar(si ? revelada : oculta);
    if (si) { onda($('.ciega__onda', ciega)); finVolver.focus(); } else { finBoton.focus(); }
  }
  finBoton.addEventListener('click', function () { revelar(true); });
  finVolver.addEventListener('click', function () { revelar(false); });

  /* Lista de espera */
  var forma = $('#forma-espera'), campo = $('#campo-correo'), entrada = $('#correo'), ayuda = $('#ayuda-correo');
  var exito = $('#exito'), simboloEspera = $('#simbolo-espera');
  var estadoCorreo = null;
  var FORMATO = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
  var TEXTOS = {
    vacio: ['Escribe tu correo para apuntarte.', 'Type your email to join.'],
    formato: ['A este correo le falta algo. Revisa la @ y el dominio.', 'This email is missing something. Check the @ and the domain.']
  };
  function pintarAyuda(clave) { ayuda.textContent = clave ? t(TEXTOS[clave][0], TEXTOS[clave][1]) : ''; }
  function marcarError(clave) {
    estadoCorreo = clave;
    campo.dataset.estado = clave ? 'error' : '';
    entrada.setAttribute('aria-invalid', clave ? 'true' : 'false');
    pintarAyuda(clave);
  }
  function lista() { try { return JSON.parse(leer(CLAVE_ESPERA) || '[]'); } catch (e) { return []; } }
  function unir(si, conOnda) {
    if (si) simboloEspera.setAttribute('data-unido', ''); else simboloEspera.removeAttribute('data-unido');
    if (si && conOnda) setTimeout(function () { onda($('.espera__onda', simboloEspera)); }, reducido ? 0 : DUR_ACERCAR);
  }
  function mostrarExito(correo, conOnda) {
    $('#exito-correo').textContent = correo;
    forma.hidden = true;
    exito.hidden = false;
    unir(true, conOnda);
  }
  forma.addEventListener('submit', function (e) {
    e.preventDefault();
    var v = entrada.value.trim();
    if (!v) { marcarError('vacio'); entrada.focus(); return; }
    if (!FORMATO.test(v)) { marcarError('formato'); entrada.focus(); return; }
    marcarError(null);
    var l = lista();
    if (l.indexOf(v) === -1) l.push(v);
    guardar(CLAVE_ESPERA, JSON.stringify(l));
    mostrarExito(v, true);
  });
  entrada.addEventListener('input', function () { if (estadoCorreo) marcarError(null); });
  $('#otro-correo').addEventListener('click', function () {
    exito.hidden = true; forma.hidden = false; entrada.value = ''; entrada.focus(); unir(false);
  });
  var guardados = lista();
  if (guardados.length) mostrarExito(guardados[guardados.length - 1], false);

  /* Arranque */
  var inicial = leer(CLAVE_IDIOMA);
  if (inicial !== 'es' && inicial !== 'en') inicial = 'es';
  ponerIdioma(inicial);
  pintarSitios();
  pintarDistancia();
  llegada();
})();
