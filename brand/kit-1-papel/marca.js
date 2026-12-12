/* Kith, kit 1 "Papel": interacción de la guía de marca. Sin dependencias. */
(function () {
  'use strict';

  var doc = document.documentElement;
  var CLAVE_IDIOMA = 'kith-idioma';
  var menosMovimiento = window.matchMedia('(prefers-reduced-motion: reduce)');
  var titulos = {
    es: 'Kith, guía de marca (kit 1, Papel)',
    en: 'Kith, brand guide (kit 1, Paper)'
  };

  function leerIdioma() {
    try { return localStorage.getItem(CLAVE_IDIOMA); } catch (e) { return null; }
  }
  function guardarIdioma(valor) {
    try { localStorage.setItem(CLAVE_IDIOMA, valor); } catch (e) { /* almacenamiento bloqueado: seguimos sin guardar */ }
  }
  function idiomaActual() { return doc.lang === 'en' ? 'en' : 'es'; }

  /* ---------- Idioma ---------- */
  function ponerIdioma(lang) {
    var valor = lang === 'en' ? 'en' : 'es';
    doc.lang = valor;
    document.title = titulos[valor];
    document.querySelectorAll('[data-idioma]').forEach(function (b) {
      b.setAttribute('aria-pressed', String(b.getAttribute('data-idioma') === valor));
    });
    document.querySelectorAll('[data-ph-es]').forEach(function (el) {
      el.setAttribute('placeholder', el.getAttribute('data-ph-' + valor));
    });
    document.querySelectorAll('[data-aria-en]').forEach(function (el) {
      if (!el.hasAttribute('data-aria-es')) el.setAttribute('data-aria-es', el.getAttribute('aria-label'));
      el.setAttribute('aria-label', el.getAttribute('data-aria-' + valor));
    });
    guardarIdioma(valor);
    refrescarErrorCampo();
  }
  document.querySelectorAll('[data-idioma]').forEach(function (b) {
    b.addEventListener('click', function () { ponerIdioma(b.getAttribute('data-idioma')); });
  });

  /* ---------- Barra: línea al hacer scroll ---------- */
  var barra = document.querySelector('.barra');
  function marcarBarra() { barra.classList.toggle('con-sombra', window.scrollY > 8); }
  window.addEventListener('scroll', marcarBarra, { passive: true });
  marcarBarra();

  /* ---------- La mesa viva ---------- */
  var mesa = document.querySelector('.mesa-viva');
  var fase = document.querySelector('.mesa-viva__fase');
  var fases = [
    { t: 0, es: 'Os sirven.', en: 'Coffee is served.' },
    { t: 1000, es: 'En el cartel, el porqué.', en: 'On the sign, the reason.' },
    { t: 1700, es: 'Una hora de café.', en: 'An hour of coffee.' },
    { t: 4700, es: 'Fin del café. Ahora sí: sabéis quiénes sois.', en: "Coffee's done. Now you know who." }
  ];
  var temporizadores = [];

  function escribirFase(f) {
    fase.innerHTML = '<span data-l="es">' + f.es + '</span><span data-l="en">' + f.en + '</span>';
  }
  function servir() {
    temporizadores.forEach(clearTimeout);
    temporizadores = [];
    if (menosMovimiento.matches) {
      mesa.classList.toggle('terminada');
      escribirFase(mesa.classList.contains('terminada') ? fases[3] : { es: 'Dos tazas y un porqué.', en: 'Two cups and a reason.' });
      return;
    }
    mesa.classList.remove('sirviendo', 'terminada');
    void mesa.offsetWidth; /* reinicia las animaciones */
    mesa.classList.add('sirviendo');
    fases.forEach(function (f) {
      temporizadores.push(setTimeout(function () { escribirFase(f); }, f.t));
    });
  }
  document.querySelector('[data-mesa-reproducir]').addEventListener('click', servir);
  if (!menosMovimiento.matches) servir();

  /* ---------- Muestras de color: copiar ---------- */
  var copiado = document.querySelector('.copiado');
  function copiarTexto(texto) {
    if (navigator.clipboard && window.isSecureContext) return navigator.clipboard.writeText(texto);
    return new Promise(function (ok, mal) {
      var area = document.createElement('textarea');
      area.value = texto;
      area.setAttribute('readonly', '');
      area.style.position = 'fixed';
      area.style.opacity = '0';
      document.body.appendChild(area);
      area.select();
      var hecho = false;
      try { hecho = document.execCommand('copy'); } catch (e) { hecho = false; }
      document.body.removeChild(area);
      if (hecho) { ok(); } else { mal(new Error('copia no disponible')); }
    });
  }
  document.querySelectorAll('.muestra').forEach(function (b) {
    b.addEventListener('click', function () {
      var hex = b.getAttribute('data-hex');
      copiarTexto(hex).then(function () {
        copiado.textContent = (idiomaActual() === 'en' ? 'Copied ' : 'Copiado ') + hex;
      }).catch(function () {
        copiado.textContent = (idiomaActual() === 'en' ? 'Could not copy. The code is ' : 'No se ha podido copiar. El código es ') + hex;
      });
    });
  });

  /* ---------- Campo con validación ---------- */
  var form = document.querySelector('[data-demo-campo]');
  var input = form.querySelector('input');
  var error = form.querySelector('.campo__error');
  var ok = form.querySelector('.campo__ok');
  var errorActual = null;
  var mensajes = {
    vacio: { es: 'Escribe tu correo para apuntarte.', en: 'Type your email to join.' },
    formato: { es: 'Ese correo no está completo. Revisa lo que va después de la @.', en: "That email isn't complete. Check what comes after the @." }
  };
  function refrescarErrorCampo() {
    if (!errorActual) return;
    error.textContent = mensajes[errorActual][idiomaActual()];
  }
  function validar(valor) {
    if (!valor) return 'vacio';
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(valor)) return 'formato';
    return null;
  }
  form.addEventListener('submit', function (e) {
    e.preventDefault();
    errorActual = validar(input.value.trim());
    if (errorActual) {
      input.setAttribute('aria-invalid', 'true');
      error.hidden = false;
      ok.hidden = true;
      refrescarErrorCampo();
      input.focus();
      return;
    }
    input.removeAttribute('aria-invalid');
    error.hidden = true;
    ok.hidden = false;
  });
  input.addEventListener('input', function () {
    if (errorActual && !validar(input.value.trim())) {
      errorActual = null;
      error.hidden = true;
      input.removeAttribute('aria-invalid');
    }
  });

  /* ---------- Chips ---------- */
  document.querySelectorAll('.chip').forEach(function (c) {
    c.addEventListener('click', function () {
      c.setAttribute('aria-pressed', String(c.getAttribute('aria-pressed') !== 'true'));
    });
  });

  /* ---------- Tarjeta a ciegas: pestañas y revelado ---------- */
  var tarjeta = document.querySelector('.ciega');
  var pestanas = Array.prototype.slice.call(document.querySelectorAll('.ciega-demo__control [role="tab"]'));
  var botonRevelar = tarjeta.querySelector('[data-revelar]');
  var botonOcultar = tarjeta.querySelector('[data-ocultar]');

  function tapar() {
    tarjeta.classList.remove('revelada');
    botonRevelar.hidden = false;
    botonOcultar.hidden = true;
  }
  function elegirPestana(p, enfocar) {
    pestanas.forEach(function (x) {
      var activa = x === p;
      x.setAttribute('aria-selected', String(activa));
      x.tabIndex = activa ? 0 : -1;
    });
    tarjeta.setAttribute('data-fase', p.getAttribute('data-fase'));
    tarjeta.setAttribute('aria-labelledby', p.id);
    tapar();
    if (enfocar) p.focus();
  }
  pestanas.forEach(function (p, i) {
    p.addEventListener('click', function () { elegirPestana(p, false); });
    p.addEventListener('keydown', function (e) {
      var destino = null;
      if (e.key === 'ArrowRight') destino = pestanas[(i + 1) % pestanas.length];
      if (e.key === 'ArrowLeft') destino = pestanas[(i - 1 + pestanas.length) % pestanas.length];
      if (e.key === 'Home') destino = pestanas[0];
      if (e.key === 'End') destino = pestanas[pestanas.length - 1];
      if (destino) { e.preventDefault(); elegirPestana(destino, true); }
    });
  });
  botonRevelar.addEventListener('click', function () {
    tarjeta.classList.add('revelada');
    botonRevelar.hidden = true;
    botonOcultar.hidden = false;
    botonOcultar.focus();
  });
  botonOcultar.addEventListener('click', function () {
    tapar();
    botonRevelar.focus();
  });

  /* ---------- Movimiento: reproducir tiempos ---------- */
  var tiempos = document.querySelector('[data-tiempos]');
  var escalon = document.querySelector('[data-escalon]');
  document.querySelector('[data-mov-reproducir]').addEventListener('click', function () {
    [tiempos, escalon].forEach(function (el) {
      el.classList.remove('jugando');
      void el.offsetWidth;
      el.classList.add('jugando');
    });
  });

  /* Idioma inicial: el guardado o, si no hay, español */
  ponerIdioma(leerIdioma() || 'es');
})();
