/* Kith - kit 4 Calma - landing B. Sin dependencias. Nada espera al scroll: todo el texto está visible desde el HTML. */
(function () {
  'use strict';
  var doc = document, root = doc.documentElement;
  var reducido = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var $ = function (s, c) { return (c || doc).querySelector(s); };
  var $$ = function (s, c) { return Array.prototype.slice.call((c || doc).querySelectorAll(s)); };

  var META = {
    es: { title: 'Kith. Lo difícil no es encontrar gente. Es atreverse a pedir.', desc: 'Kith organiza cafés profesionales a ciegas en bares y restaurantes. Sabes por qué os juntan, no con quién. Todo se revela al terminar el café.', og: 'Cafés profesionales a ciegas en bares y restaurantes. Los dos ganáis, y solo cuenta si os veis en persona.', loc: 'es_ES', logo: 'Kith, inicio' },
    en: { title: "Kith. The hard part isn't finding people. It's daring to ask.", desc: 'Kith sets up blind professional coffees in bars and restaurants. You know why you were paired, not with whom. Everything is revealed when the coffee ends.', og: 'Blind professional coffees in bars and restaurants. You both win, and it only counts if you meet in person.', loc: 'en_GB', logo: 'Kith, home' }
  };
  var T = {
    es: { juntas: 'Las dos mitades se han unido.', aparte: 'Las dos mitades están separadas.', revelado: 'Todo revelado, con datos de ejemplo.', oculto: 'Nombre, foto, empresa y cargo ocultos.', juntos: 'Juntos. Una onda sale del punto de encuentro.', cerca: 'Cerca.', lejos: 'Lejos.', pedir: 'Escribe tu correo.', mal: 'Ese correo no parece válido. Revisa que tenga @ y un dominio.' },
    en: { juntas: 'The two halves have joined.', aparte: 'The two halves are apart.', revelado: 'Everything revealed, with example data.', oculto: 'Name, photo, company and role hidden.', juntos: 'Together. A ripple leaves the meeting point.', cerca: 'Close.', lejos: 'Far.', pedir: 'Enter your email.', mal: "That email doesn't look valid. Check it has an @ and a domain." }
  };
  var idioma = 'es';
  try { idioma = localStorage.getItem('kith-idioma') || 'es'; } catch (e) {}
  if (!META[idioma]) idioma = 'es';
  function meta(sel, v) { var el = $(sel); if (el) el.setAttribute('content', v); }

  function aplicarIdioma(l, guardarIdioma) {
    idioma = l; root.lang = l;
    var m = META[l];
    doc.title = m.title;
    meta('meta[name="description"]', m.desc); meta('meta[property="og:title"]', m.title);
    meta('meta[property="og:description"]', m.og); meta('meta[property="og:locale"]', m.loc);
    $$('[data-idioma]').forEach(function (b) { b.setAttribute('aria-pressed', String(b.getAttribute('data-idioma') === l)); });
    $$('[data-ph-es]').forEach(function (i) { i.placeholder = i.getAttribute('data-ph-' + l); });
    $('#logo-link').setAttribute('aria-label', m.logo);
    estadoHero(); estadoFin(); lecturaDist(); pintarAyuda();
    if (guardarIdioma) { try { localStorage.setItem('kith-idioma', l); } catch (e) {} }
  }
  $$('[data-idioma]').forEach(function (b) { b.addEventListener('click', function () { aplicarIdioma(b.getAttribute('data-idioma'), true); }); });

  /* Ondas: una sola vuelta, sale y se apaga */
  function onda(svg) {
    var o = $('.onda', svg); if (!o || reducido) return;
    o.classList.remove('k-onda'); void o.getBoundingClientRect(); o.classList.add('k-onda');
  }
  function durAcercar() { return parseFloat(getComputedStyle(root).getPropertyValue('--k-dur-acercar')) || 0; }

  /* Hero: Acercaros / Separaros */
  var hero = $('#inicio'), simHero = $('#sim-hero'), bA = $('#acercar'), bS = $('#separar'), eHero = $('#estado-hero');
  var juntas = false, tocadoHero = false, tOnda = null;
  function estadoHero() { eHero.textContent = juntas ? T[idioma].juntas : (tocadoHero ? T[idioma].aparte : ''); }
  function setJuntas(j) {
    if (j === juntas) return;
    juntas = j; tocadoHero = true;
    hero.classList.toggle('juntas', j);
    var activo = doc.activeElement;
    bA.disabled = j; bS.disabled = !j;
    if (activo === bA || activo === bS) (j ? bS : bA).focus();
    clearTimeout(tOnda);
    if (j) tOnda = setTimeout(function () { if (juntas) onda(simHero); }, durAcercar());
    estadoHero();
  }
  bA.addEventListener('click', function () { setJuntas(true); });
  bS.addEventListener('click', function () { setJuntas(false); });

  /* La regla: fin del café revela (datos de ejemplo) */
  var revela = $('#revela'), fin = $('#fin'), eFin = $('#estado-fin'), tocadoFin = false;
  function estadoFin() { if (tocadoFin) eFin.textContent = revela.classList.contains('abierta') ? T[idioma].revelado : T[idioma].oculto; }
  fin.addEventListener('click', function () {
    var ab = revela.classList.toggle('abierta');
    fin.setAttribute('aria-pressed', String(ab)); tocadoFin = true; estadoFin();
  });

  /* Proximidad: de 24 m a 0 m */
  var dist = $('#dist'), distV = $('#dist-valor'), distE = $('#dist-estado'), simProx = $('#sim-prox'), ultima = 24, tocadoDist = false;
  function lecturaDist() {
    var m = +dist.value;
    distV.textContent = m + ' m';
    distE.textContent = m === 0 ? T[idioma].juntos : (m <= 8 ? T[idioma].cerca : (tocadoDist ? T[idioma].lejos : ''));
  }
  dist.addEventListener('input', function () {
    var m = +dist.value, k = m / 24;
    tocadoDist = true;
    simProx.style.setProperty('--sep', (-1.5 + k * 41.5).toFixed(2));
    simProx.style.setProperty('--giro', (k * 16).toFixed(2));
    if (m === 0 && ultima !== 0) onda(simProx);
    ultima = m; lecturaDist();
  });

  /* Lista de espera */
  var form = $('#form-lista'), correo = $('#correo'), ayuda = $('#ayuda-correo'), exito = $('#exito'), exitoCorreo = $('#exito-correo');
  var claveAyuda = '';
  function pintarAyuda() { if (claveAyuda) ayuda.textContent = T[idioma][claveAyuda]; }
  function ponerAyuda(clave, error) {
    claveAyuda = clave;
    ayuda.classList.toggle('error', !!error); form.classList.toggle('error', !!error);
    ayuda.textContent = clave ? T[idioma][clave] : '';
    ayuda.classList.toggle('hay', !!clave);
  }
  function guardar(c) {
    var lista = [];
    try { lista = JSON.parse(localStorage.getItem('kith-lista') || '[]'); } catch (e) {}
    if (lista.indexOf(c) < 0) lista.push(c);
    try { localStorage.setItem('kith-lista', JSON.stringify(lista)); } catch (e) {}
  }
  form.addEventListener('submit', function (e) {
    e.preventDefault();
    var v = correo.value.trim();
    if (!v) { ponerAyuda('pedir', true); correo.setAttribute('aria-invalid', 'true'); correo.focus(); return; }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(v)) { ponerAyuda('mal', true); correo.setAttribute('aria-invalid', 'true'); correo.focus(); return; }
    guardar(v); ponerAyuda('', false); correo.removeAttribute('aria-invalid');
    exitoCorreo.textContent = v; form.hidden = true; exito.hidden = false;
    exito.classList.remove('hecho'); void exito.offsetWidth; exito.classList.add('hecho');
  });
  correo.addEventListener('input', function () { if (claveAyuda) { ponerAyuda('', false); correo.removeAttribute('aria-invalid'); } });
  $('#otro-correo').addEventListener('click', function () {
    exito.hidden = true; exito.classList.remove('hecho'); form.hidden = false; correo.value = ''; correo.focus();
  });

  aplicarIdioma(idioma, false);
})();
