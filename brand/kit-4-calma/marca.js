/* Kith - kit 4 "Calma" - interacción de la guía de marca. Sin dependencias. */
(function () {
  'use strict';
  var CLAVE_IDIOMA = 'kith-k4-idioma';
  var CLAVE_ESPERA = 'kith-k4-espera';
  var reducido = window.matchMedia('(prefers-reduced-motion: reduce)');
  var $ = function (sel, ctx) { return (ctx || document).querySelector(sel); };
  var $$ = function (sel, ctx) { return Array.prototype.slice.call((ctx || document).querySelectorAll(sel)); };

  function leer(clave) { try { return localStorage.getItem(clave); } catch (e) { return null; } }
  function guardar(clave, valor) { try { localStorage.setItem(clave, valor); return true; } catch (e) { return false; } }
  function idioma() { return document.documentElement.lang === 'en' ? 'en' : 'es'; }
  function t(es, en) { return idioma() === 'en' ? en : es; }

  /* Idioma */
  var TITULOS = { es: 'Kith · Guía de marca, kit Calma', en: 'Kith · Brand guide, Calm kit' };
  function ponerIdioma(lang) {
    document.documentElement.lang = lang;
    document.title = TITULOS[lang];
    $$('[data-idioma]').forEach(function (b) { b.setAttribute('aria-pressed', String(b.dataset.idioma === lang)); });
    $$('[data-ph-es]').forEach(function (el) { el.placeholder = el.dataset['ph' + (lang === 'en' ? 'En' : 'Es')]; });
    guardar(CLAVE_IDIOMA, lang);
    pintarDemo();
    pintarChipsAyuda();
  }
  $$('[data-idioma]').forEach(function (b) { b.addEventListener('click', function () { ponerIdioma(b.dataset.idioma); }); });

  /* Tostada */
  var tostada = $('#tostada');
  var temporizador;
  function avisar(texto) {
    tostada.textContent = texto;
    tostada.classList.add('visible');
    clearTimeout(temporizador);
    temporizador = setTimeout(function () { tostada.classList.remove('visible'); }, 2200);
  }
  $$('[data-tostada-es]').forEach(function (b) {
    b.addEventListener('click', function () { avisar(t(b.dataset.tostadaEs, b.dataset.tostadaEn)); });
  });

  /* Cabecera con borde al bajar e índice activo */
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

  /* Demo del símbolo: la distancia acerca las dos mitades */
  var rango = $('#demo-rango');
  var faro = $('#faro-demo');
  var izq = $('.faro__mitad--izq', faro);
  var der = $('.faro__mitad--der', faro);
  var ultimo = Number(rango.value);
  function estado(m) {
    if (m === 0) return t('Os habéis encontrado', 'You found each other');
    if (m <= 4) return t('A un paso', 'One step away');
    if (m <= 20) return t('Cerca', 'Close');
    return t('Esperando', 'Waiting');
  }
  function pintarDemo() {
    var m = Number(rango.value);
    var desplazamiento = m === 0 ? 0 : 2 + (m / 40) * 14;
    izq.style.transform = 'translateX(' + (-desplazamiento) + 'px)';
    der.style.transform = 'translateX(' + desplazamiento + 'px)';
    $('#demo-metros').innerHTML = m + '<span class="unidad">m</span>';
    $('#demo-estado').textContent = estado(m);
    rango.setAttribute('aria-valuetext', m + ' m, ' + estado(m));
    $$('[data-fase]').forEach(function (b) { b.setAttribute('aria-pressed', String(Number(b.dataset.fase) === m)); });
    if (m === 0 && ultimo !== 0) {
      faro.classList.remove('encontrados');
      void faro.getBoundingClientRect();
      faro.classList.add('encontrados');
    } else if (m !== 0) {
      faro.classList.remove('encontrados');
    }
    ultimo = m;
  }
  rango.addEventListener('input', pintarDemo);
  $$('[data-fase]').forEach(function (b) {
    b.addEventListener('click', function () { rango.value = b.dataset.fase; pintarDemo(); });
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

  /* Campo: lista de espera con validación. Se guarda en este navegador, no se envía nada */
  var form = $('#form-espera');
  var correo = $('#correo');
  var ayuda = $('#correo-ayuda');
  var patron = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
  function estadoCampo(tipo, texto) {
    form.dataset.estado = tipo;
    ayuda.textContent = texto;
    correo.setAttribute('aria-invalid', String(tipo === 'error'));
  }
  form.addEventListener('submit', function (ev) {
    ev.preventDefault();
    var valor = correo.value.trim();
    if (!valor) return estadoCampo('error', t('Escribe tu correo para apuntarte.', 'Type your email to join.'));
    if (!patron.test(valor)) return estadoCampo('error', t('A este correo le falta algo. Revisa la @ y el dominio.', 'This email is missing something. Check the @ and the domain.'));
    var guardado = guardar(CLAVE_ESPERA, JSON.stringify({ correo: valor, fecha: new Date().toISOString() }));
    estadoCampo('bien', guardado
      ? t('Apuntado. Lo hemos guardado en este navegador.', "You're on the list. Saved in this browser.")
      : t('Apuntado, pero este navegador no deja guardar datos.', "You're on the list, but this browser won't store data."));
  });
  correo.addEventListener('input', function () { if (form.dataset.estado === 'error') estadoCampo('', ''); });

  /* Chips: hasta tres */
  var MAX_CHIPS = 3;
  var chips = $$('#chips-ayuda .chip');
  function pintarChipsAyuda() {
    var n = chips.filter(function (c) { return c.getAttribute('aria-pressed') === 'true'; }).length;
    $('#chips-ayuda-texto').textContent = n >= MAX_CHIPS
      ? t('Ya tienes tres. Quita uno para elegir otro.', "That's three. Remove one to pick another.")
      : t('Llevas ' + n + ' de 3.', n + ' of 3 picked.');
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

  /* Pantalla del bar: cuenta atrás de distancia y las flechas se enderezan */
  var simulando = false;
  $('#bar-simular').addEventListener('click', function () {
    if (simulando) return;
    simulando = true;
    var pasos = [18, 12, 7, 3, 1, 0];
    var i = 0;
    var metros = $$('[data-metros]');
    var a = $('#flecha-a');
    var b = $('#flecha-b');
    (function paso() {
      var m = pasos[i];
      var angulo = Math.round(68 * (m / 18));
      metros.forEach(function (el) { el.innerHTML = m === 0 ? t('Aquí', 'Here') : m + '<span class="unidad">m</span>'; });
      a.style.transform = 'rotate(' + angulo + 'deg)';
      b.style.transform = 'rotate(' + (-angulo) + 'deg)';
      i += 1;
      if (i < pasos.length) { setTimeout(paso, reducido.matches ? 300 : 1200); return; }
      setTimeout(function () {
        metros.forEach(function (el) { el.innerHTML = '18<span class="unidad">m</span>'; });
        a.style.transform = 'rotate(68deg)';
        b.style.transform = 'rotate(-68deg)';
        simulando = false;
      }, 3200);
    })();
  });

  /* Movimiento: reproducir demos */
  $('#btn-acercar').addEventListener('click', function () { $('#mov-acercar').classList.toggle('junto'); });
  $('#btn-lista').addEventListener('click', function () {
    var l = $('#mov-lista');
    l.classList.remove('entra');
    void l.getBoundingClientRect();
    l.classList.add('entra');
  });

  /* Arranque */
  var deUrl = new URLSearchParams(location.search).get('lang');
  var guardado = deUrl || leer(CLAVE_IDIOMA);
  ponerIdioma(guardado === 'en' ? 'en' : 'es');
})();
