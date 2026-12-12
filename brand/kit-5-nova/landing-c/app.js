/* Kith, landing C. JS sin dependencias. El texto está en el HTML desde el inicio. */
(function () {
  'use strict';
  var reducido = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var $ = function (s) { return document.querySelector(s); };
  var $$ = function (s) { return Array.prototype.slice.call(document.querySelectorAll(s)); };
  var lang = 'es';
  var timers = [];

  var T = {
    es: {
      vacio: 'Escribe tu correo para apuntarte.',
      malo: 'A ese correo le falta algo. Revisa la @ y el dominio.',
      fallo: 'No hemos podido guardarlo en este navegador. Revisa que permita guardar datos y vuelve a intentarlo.',
      ok: 'Apuntado. Guardado en este navegador; todavía no enviamos correos.',
      title: 'Kith por dentro: lo que construimos en el hackathon',
      desc: 'Kith es una app de iOS de cafés profesionales a ciegas. Aquí está lo que construimos en el hackathon Claude Community × Nova, Madrid, 11-13 dic 2026: el producto, los datos de Nova y el equipo laaabs.'
    },
    en: {
      vacio: 'Type your email to join.',
      malo: 'That email is missing something. Check the @ and the domain.',
      fallo: 'We could not save it in this browser. Check that it allows storing data and try again.',
      ok: 'You are on the list. Saved in this browser; we do not send emails yet.',
      title: 'Inside Kith: what we built at the hackathon',
      desc: 'Kith is an iOS app for blind professional coffees. Here is what we built at the Claude Community × Nova hackathon, Madrid, 11-13 Dec 2026: the product, Nova’s data and the laaabs. team.'
    }
  };

  /* ---------- Terminal ---------- */
  var term = $('#term'), cmd = $('#cmd');
  function limpiar() { timers.forEach(clearTimeout); timers = []; }
  function textoCmd() { return lang === 'en' ? cmd.getAttribute('data-en') : cmd.dataset.es; }
  function final() {
    limpiar();
    term.classList.remove('corriendo', 'tecleando', 'revela', 'luz-on');
    cmd.textContent = textoCmd();
  }
  function ejecutar() {
    limpiar();
    if (reducido) { final(); return; }
    var full = textoCmd(), i = 0;
    term.classList.remove('revela', 'luz-on');
    term.classList.add('corriendo', 'tecleando');
    cmd.textContent = '';
    (function paso() {
      i += 1;
      cmd.textContent = full.slice(0, i);
      if (i < full.length) { timers.push(setTimeout(paso, 22)); return; }
      timers.push(setTimeout(function () {
        term.classList.remove('tecleando');
        term.classList.add('revela');
        /* 3 escalones de 120 ms + 520 ms de barrido, y después la luz recorre el borde */
        timers.push(setTimeout(function () { term.classList.add('luz-on'); }, 3 * 120 + 520));
      }, 120));
    })();
  }

  /* ---------- Idioma ---------- */
  function aplicarIdioma(l) {
    lang = l;
    document.documentElement.lang = l;
    $$('[data-en]').forEach(function (el) {
      if (el.dataset.es === undefined) el.dataset.es = el.innerHTML;
      el.innerHTML = l === 'en' ? el.getAttribute('data-en') : el.dataset.es;
    });
    $$('*').forEach(function (el) {
      Array.prototype.slice.call(el.attributes).forEach(function (a) {
        var m = /^data-en-(.+)$/.exec(a.name);
        if (!m) return;
        /* dataset no admite guion seguido de minúscula: aria-label pasa a origAriaLabel */
        var key = 'orig' + m[1].replace(/(^|-)([a-z])/g, function (_, g, c) { return c.toUpperCase(); });
        if (el.dataset[key] === undefined) el.dataset[key] = el.getAttribute(m[1]) || '';
        el.setAttribute(m[1], l === 'en' ? a.value : el.dataset[key]);
      });
    });
    $$('.idioma button').forEach(function (b) { b.setAttribute('aria-pressed', String(b.dataset.idioma === l)); });
    document.title = T[l].title;
    var d = $('meta[name="description"]'); if (d) d.setAttribute('content', T[l].desc);
    var ot = $('meta[property="og:title"]'); if (ot) ot.setAttribute('content', T[l].title);
    if (!term.classList.contains('corriendo')) cmd.textContent = textoCmd();
    var f = $('#form-lista');
    if (f.dataset.estado) $('#lista-msg').textContent = T[l][f.dataset.estado];
    try { localStorage.setItem('kith-idioma', l); } catch (e) {}
  }
  $$('.idioma button').forEach(function (b) {
    b.addEventListener('click', function () { aplicarIdioma(b.dataset.idioma); });
  });

  /* ---------- Lista de espera ---------- */
  var form = $('#form-lista'), msg = $('#lista-msg'), input = $('#correo');
  function mostrar(estado, clase) {
    form.classList.remove('ok', 'error');
    void form.offsetWidth;
    form.classList.add(clase);
    form.dataset.estado = estado;
    msg.textContent = T[lang][estado];
    msg.classList.remove('descubre'); msg.classList.add('vela');
    void msg.offsetWidth;
    msg.classList.remove('vela'); msg.classList.add('descubre');
    if (clase === 'error') input.setAttribute('aria-invalid', 'true'); else input.removeAttribute('aria-invalid');
  }
  form.addEventListener('submit', function (e) {
    e.preventDefault();
    var v = input.value.trim();
    if (!v) { mostrar('vacio', 'error'); return; }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(v)) { mostrar('malo', 'error'); return; }
    var lista = [];
    try { lista = JSON.parse(localStorage.getItem('kith-lista') || '[]'); } catch (x) { lista = []; }
    if (lista.indexOf(v) === -1) lista.push(v);
    try { localStorage.setItem('kith-lista', JSON.stringify(lista)); } catch (x) { mostrar('fallo', 'error'); return; }
    input.value = '';
    mostrar('ok', 'ok');
  });

  /* ---------- Arranque ---------- */
  $('#repetir').addEventListener('click', ejecutar);
  cmd.dataset.es = cmd.textContent;
  var guardado = null;
  try { guardado = localStorage.getItem('kith-idioma'); } catch (e) {}
  aplicarIdioma(guardado === 'en' ? 'en' : 'es');
  ejecutar();
})();
