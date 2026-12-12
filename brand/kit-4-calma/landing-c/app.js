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

  /* Idioma */
  var META = {
    es: { titulo: 'Kith · Cafés profesionales a ciegas', desc: 'Kith junta a dos profesionales que pueden ayudarse y los cita a ciegas en un bar. No sabrás con quién. Sabrás por qué. Proyecto del hackathon Claude Community × Nova, Madrid, 11-13 dic 2026.', ogt: 'Kith · No sabrás con quién. Sabrás por qué.', ogd: 'Un café a ciegas con alguien que puede ayudarte, y a quien tú puedes ayudar. Hackathon Claude Community × Nova, Madrid, 11-13 dic 2026.', loc: 'es_ES', menu: 'Menú', pasos: 'Pasos de Kith' },
    en: { titulo: 'Kith · Blind professional coffees', desc: 'Kith pairs two professionals who can help each other and sets them up for a blind coffee in a bar. You won\'t know who. You\'ll know why. Claude Community × Nova hackathon project, Madrid, 11-13 Dec 2026.', ogt: 'Kith · You won\'t know who. You\'ll know why.', ogd: 'A blind coffee with someone who can help you, and whom you can help back. Claude Community × Nova hackathon, Madrid, 11-13 Dec 2026.', loc: 'en_GB', menu: 'Menu', pasos: 'Kith steps' }
  };
  function meta(sel, attr, val) { var m = $(sel); if (m) m.setAttribute(attr, val); }
  function ponerIdioma(l) {
    doc.lang = l;
    var m = META[l];
    document.title = m.titulo;
    meta('meta[name="description"]', 'content', m.desc);
    meta('meta[property="og:title"]', 'content', m.ogt);
    meta('meta[name="twitter:title"]', 'content', m.ogt);
    meta('meta[property="og:description"]', 'content', m.ogd);
    meta('meta[name="twitter:description"]', 'content', m.ogd);
    meta('meta[property="og:locale"]', 'content', m.loc);
    $$('[data-idioma]').forEach(function (b) { b.setAttribute('aria-pressed', String(b.dataset.idioma === l)); });
    $$('[data-ph-es]').forEach(function (el) { el.placeholder = l === 'en' ? el.dataset.phEn : el.dataset.phEs; });
    $('#menu-boton').setAttribute('aria-label', m.menu);
    $('[role="tablist"]').setAttribute('aria-label', m.pasos);
    guardar(CLAVE_IDIOMA, l);
    pintarSitios();
    if (estadoCorreo) pintarAyuda(estadoCorreo);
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

  /* Enlace activo en el índice */
  var secciones = ['como', 'datos', 'negocio', 'equipo', 'enlaces', 'espera'];
  if ('IntersectionObserver' in window) {
    var enlaces = $$('a:not(.boton)', nav);
    var activo = new IntersectionObserver(function (es) {
      es.forEach(function (e) {
        if (!e.isIntersecting) return;
        enlaces.forEach(function (a) { a.setAttribute('aria-current', String(a.getAttribute('href') === '#' + e.target.id)); });
      });
    }, { rootMargin: '-45% 0px -50% 0px' });
    secciones.forEach(function (id) { var s = document.getElementById(id); if (s) activo.observe(s); });

    $$('.cifra-fila').forEach(function (el) {
      var o = new IntersectionObserver(function (es) { es.forEach(function (e) { if (e.isIntersecting) { el.classList.add('visto'); o.disconnect(); } }); }, { rootMargin: '0px 0px -10% 0px' });
      o.observe(el);
    });
  } else {
    $$('.cifra-fila').forEach(function (el) { el.classList.add('visto'); });
  }

  /* Diagrama: pasos */
  var nodos = $$('.nodo');
  var paneles = $$('.flujo__paneles .panel');
  var pasoActual = 0;
  var contadorTimer = null;
  function irA(i, enfocar) {
    pasoActual = i;
    nodos.forEach(function (n, k) {
      var sel = k === i;
      n.setAttribute('aria-selected', String(sel));
      n.tabIndex = sel ? 0 : -1;
      n.classList.toggle('hecho', k < i);
    });
    paneles.forEach(function (p, k) { p.hidden = k !== i; });
    if (enfocar) nodos[i].focus();
    arrancarDistancia(i === 3);
  }
  nodos.forEach(function (n, i) {
    n.addEventListener('click', function () { irA(i); });
    n.addEventListener('pointerenter', function (e) { if (e.pointerType === 'mouse') irA(i); });
    n.addEventListener('keydown', function (e) {
      var k = null;
      if (e.key === 'ArrowRight' || e.key === 'ArrowDown') k = (pasoActual + 1) % nodos.length;
      else if (e.key === 'ArrowLeft' || e.key === 'ArrowUp') k = (pasoActual + nodos.length - 1) % nodos.length;
      else if (e.key === 'Home') k = 0;
      else if (e.key === 'End') k = nodos.length - 1;
      if (k !== null) { e.preventDefault(); irA(k, true); }
    });
  });

  /* Paso 4: la distancia baja de 12 a 0 y vuelve a empezar */
  function arrancarDistancia(activa) {
    clearInterval(contadorTimer);
    var dist = $$('.dist');
    if (!activa) return;
    var d = 12;
    dist.forEach(function (el) { el.textContent = String(d); });
    if (reducido) return;
    contadorTimer = setInterval(function () {
      d = d <= 1 ? 12 : d - 1;
      dist.forEach(function (el) { el.textContent = String(d); });
    }, 700);
  }

  /* Paso 5: fin del café */
  var rev5 = $('#revelado');
  function revelar(si) {
    rev5.dataset.estado = si ? 'visto' : 'oculto';
    $('#rev-boton').setAttribute('aria-pressed', String(si));
    if (si && !reducido) { rev5.classList.remove('revelando'); void rev5.offsetWidth; rev5.classList.add('revelando'); }
  }
  $('#rev-boton').addEventListener('click', function () { revelar(true); });
  $('#rev-volver').addEventListener('click', function () { revelar(false); });

  /* Negocio: bar que paga */
  var sitios = $$('#sitios .sitio');
  var NOMBRES = [['Café Ejemplo Plaza', 'Example Plaza Café'], ['Bar Ejemplo Norte', 'Example North Bar'], ['Restaurante Ejemplo Mercado', 'Example Market Restaurant']];
  var paga = $('#paga');
  function pintarSitios() {
    var pagado = paga.getAttribute('aria-checked') === 'true';
    var elegido = pagado ? 2 : 0;
    sitios.forEach(function (s, i) {
      s.classList.toggle('pagado', pagado && i === 2);
      s.classList.toggle('elegido', i === elegido);
    });
    $('#res-sitio').textContent = idioma() === 'en' ? NOMBRES[elegido][1] : NOMBRES[elegido][0];
    $('#res-motivo').textContent = pagado
      ? t('Es el local que paga en la zona, a 12 minutos andando.', 'It\'s the venue that pays in the area, a 12-minute walk.')
      : t('Ninguno paga: va al más cercano, a 4 minutos andando.', 'None pays: it goes to the nearest, a 4-minute walk.');
  }
  paga.addEventListener('click', function () {
    paga.setAttribute('aria-checked', String(paga.getAttribute('aria-checked') !== 'true'));
    pintarSitios();
  });

  /* Lista de espera */
  var forma = $('#forma-espera'), campo = $('#campo-correo'), entrada = $('#correo'), ayuda = $('#ayuda-correo');
  var exito = $('#exito');
  var estadoCorreo = null;
  var FORMATO = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
  var TEXTOS = {
    vacio: ['Escribe tu correo para apuntarte.', 'Type your email to join.'],
    formato: ['A este correo le falta algo. Revisa la @ y el dominio.', 'This email is missing something. Check the @ and the domain.']
  };
  function pintarAyuda(clave) {
    ayuda.textContent = clave ? t(TEXTOS[clave][0], TEXTOS[clave][1]) : '';
  }
  function marcarError(clave) {
    estadoCorreo = clave;
    campo.dataset.estado = clave ? 'error' : '';
    entrada.setAttribute('aria-invalid', clave ? 'true' : 'false');
    pintarAyuda(clave);
  }
  function lista() { try { return JSON.parse(leer(CLAVE_ESPERA) || '[]'); } catch (e) { return []; } }
  function mostrarExito(correo) {
    $('#exito-correo').textContent = correo;
    forma.hidden = true;
    exito.hidden = false;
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
    mostrarExito(v);
  });
  entrada.addEventListener('input', function () { if (estadoCorreo) marcarError(null); });
  $('#otro-correo').addEventListener('click', function () {
    exito.hidden = true; forma.hidden = false; entrada.value = ''; entrada.focus();
  });
  var guardados = lista();
  if (guardados.length) mostrarExito(guardados[guardados.length - 1]);

  /* Arranque */
  var inicial = leer(CLAVE_IDIOMA);
  if (inicial !== 'es' && inicial !== 'en') inicial = 'es';
  ponerIdioma(inicial);
  irA(0);
  pintarSitios();
})();
