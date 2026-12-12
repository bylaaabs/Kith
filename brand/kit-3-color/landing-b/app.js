(function () {
  'use strict';
  var d = document, root = d.documentElement;
  var $ = function (s, c) { return (c || d).querySelector(s); };
  var $$ = function (s, c) { return Array.prototype.slice.call((c || d).querySelectorAll(s)); };

  /* ── Idioma ── */
  var T = {
    es: { title: 'Kith: No sabrás con quién. Sabrás por qué.', desc: 'Kith junta a dos profesionales a ciegas para un café de una hora en un bar. Antes de la cita solo sabes por qué. Al terminar el café, lo sabes todo.',
      eVacio: 'Escribe tu correo.', eMal: 'Ese correo no está completo. Revisa lo que va después de la @.' },
    en: { title: "Kith: You won't know who. You'll know why.", desc: 'Kith pairs two professionals blind for an hour of coffee in a bar. Before the meeting you only know why. When the coffee ends, you know everything.',
      eVacio: 'Enter your email.', eMal: "That email isn't complete. Check what comes after the @." }
  };
  var lang = 'es';
  try { lang = localStorage.getItem('kith-kit3-idioma') || 'es'; } catch (e) {}
  if (lang !== 'en') lang = 'es';

  function setLang(l, persist) {
    lang = l; root.lang = l;
    $$('.idioma button').forEach(function (b) { b.setAttribute('aria-pressed', String(b.dataset.lang === l)); });
    d.title = T[l].title;
    var m = $('meta[name="description"]'); if (m) m.content = T[l].desc;
    $$('[data-ph-es]').forEach(function (i) { i.placeholder = i.getAttribute('data-ph-' + l); });
    if (persist) { try { localStorage.setItem('kith-kit3-idioma', l); } catch (e) {} }
    errorActual();
  }
  $$('.idioma button').forEach(function (b) { b.addEventListener('click', function () { setLang(b.dataset.lang, true); }); });

  /* ── Caída de las frases: al pulsar un póster, sus líneas vuelven a caer ── */
  function caer(poster) {
    $$('.frase, .l, .exito__t', poster).forEach(function (el) {
      el.style.animation = 'none';
      void el.offsetWidth;
      el.style.animation = '';
    });
  }
  $$('.poster').forEach(function (p) {
    p.addEventListener('click', function (e) {
      if (e.target.closest('a, button, input, label, .form, .exito')) return;
      caer(p);
    });
  });

  /* ── Aplastar con teclado (el ratón y el dedo lo hacen con :active) ── */
  d.addEventListener('keydown', function (e) {
    if (e.key !== 'Enter' && e.key !== ' ') return;
    var b = e.target.closest && e.target.closest('.k-btn, .k-chip, .idioma button');
    if (b) b.classList.add('es-pulsado');
  });
  d.addEventListener('keyup', function (e) {
    var b = e.target.closest && e.target.closest('.k-btn, .k-chip, .idioma button');
    if (b) b.classList.remove('es-pulsado');
  });

  /* ── Lista de espera ── */
  var KEY = 'kith-kit3-b-espera';
  var form = $('#form'), correo = $('#correo'), err = $('#err'), exito = $('#exito'), errClave = null;
  function leer() { try { return JSON.parse(localStorage.getItem(KEY)) || []; } catch (e) { return []; } }
  function mostrarExito(mail, repetir) {
    form.hidden = true; exito.hidden = false; $('#exitoCorreo').textContent = mail;
    if (repetir) caer($('#lista'));
  }
  function errorActual() {
    if (!errClave) return;
    err.innerHTML = '<span lang="' + lang + '">' + T[lang][errClave] + '</span>';
  }
  function ponerError(clave) {
    var nuevo = clave && clave !== errClave;
    errClave = clave; err.hidden = !clave; correo.setAttribute('aria-invalid', clave ? 'true' : 'false');
    if (clave) {
      errorActual();
      err.classList.remove('k-llega'); void err.offsetWidth; err.classList.add('k-llega');
    }
  }
  var rxMail = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
  correo.addEventListener('input', function () { if (errClave) ponerError(null); });
  form.addEventListener('submit', function (e) {
    e.preventDefault();
    var v = correo.value.trim();
    if (!v) { ponerError('eVacio'); correo.focus(); return; }
    if (!rxMail.test(v)) { ponerError('eMal'); correo.focus(); return; }
    ponerError(null);
    var lista = leer().filter(function (x) { return x.correo !== v.toLowerCase(); });
    lista.push({ correo: v.toLowerCase(), idioma: lang, fecha: new Date().toISOString() });
    try { localStorage.setItem(KEY, JSON.stringify(lista)); } catch (x) {}
    mostrarExito(v, true);
    exito.focus();
  });
  $('#otroCorreo').addEventListener('click', function () {
    exito.hidden = true; form.hidden = false; form.reset(); correo.focus();
  });
  var guardada = leer();
  if (guardada.length) mostrarExito(guardada[guardada.length - 1].correo, false);

  setLang(lang, false);
})();
