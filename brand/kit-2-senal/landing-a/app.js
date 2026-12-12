/* Kith, kit 2 "Señal", landing A: ficha técnica. Sin dependencias. Rutas relativas. */
(() => {
  'use strict';
  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));
  const RM = window.matchMedia('(prefers-reduced-motion: reduce)');
  const store = {
    get(k) { try { return window.localStorage.getItem(k); } catch (e) { return null; } },
    set(k, v) { try { window.localStorage.setItem(k, v); return true; } catch (e) { return false; } }
  };

  /* ================= Idioma ================= */
  const TXT = {
    es: {
      title: 'Kith. Del aviso al apretón de manos',
      desc: 'Kith es una app de iPhone de cafés profesionales a ciegas. Una hora, un bar y un porqué. Nombre, foto, empresa y cargo se ven al acabar el café.',
      paradas: ['Te llega el porqué', 'Llegas', 'Buscar', 'Mesa para dos', 'Fin del café'],
      nombre: 'Nora, persona de ejemplo',
      play: 'Reproducir el café', playing: 'Reproduciendo', again: 'Volver a reproducir',
      errVacio: 'Escribe tu correo.',
      errArroba: 'A ese correo le falta la arroba. Revísalo y vuelve a probar.',
      errForma: 'Ese correo no parece completo. Revisa lo que va detrás de la arroba.',
      guardar: 'Apuntarme', guardado: 'Guardado',
      estado: 'Guardado en este navegador.', yaEstaba: 'Ya estabas en la lista. Guardado en este navegador.'
    },
    en: {
      title: 'Kith. From the nudge to the handshake',
      desc: 'Kith is an iPhone app for blind professional coffees. One hour, one venue and one why. Name, photo, company and title show up when the coffee ends.',
      paradas: ['The why arrives', 'You arrive', 'Find', 'A table for two', 'End of the coffee'],
      nombre: 'Nora, example person',
      play: 'Play the coffee', playing: 'Playing', again: 'Play again',
      errVacio: 'Enter your email.',
      errArroba: 'That email is missing an @. Check it and try again.',
      errForma: 'That email looks incomplete. Check what comes after the @.',
      guardar: 'Sign me up', guardado: 'Saved',
      estado: 'Saved in this browser.', yaEstaba: 'You were already on the list. Saved in this browser.'
    }
  };
  let lang = 'es';
  const qLang = new URLSearchParams(location.search).get('lang');
  const guardada = store.get('kith-k2a-idioma');
  if (qLang === 'en' || qLang === 'es') lang = qLang;
  else if (guardada === 'en' || guardada === 'es') lang = guardada;
  const T = () => TXT[lang];

  /* ================= La regla ================= */
  const MIN_TOTAL = 160;                 // 8:00 a 10:40
  const PARADAS = [12, 80, 88, 91, 154]; // 8:12, 9:20, 9:28, 9:31, 10:34
  const DWELL = [2600, 1800, 1800, 1800];
  const pista = $('#regla'), cursor = $('#cursor'), reloj = $('#reloj'), visor = $('.visor');
  const lecs = $$('.lec'), chips = $$('.parada'), play = $('#play');
  const num = $('#num'), nombre = $('#nombre'), anuncio = $('#anuncio');
  const vertical = () => window.matchMedia('(max-width: 899px)').matches;
  const fmt = m => { const t = 8 * 60 + m; return Math.floor(t / 60) + ':' + String(t % 60).padStart(2, '0'); };

  // cubic-bezier(0.5, 0, 0.1, 1): la misma curva que --kt-ease-ajuste, para que el reloj y el cursor lleguen a la vez
  const ajuste = (() => {
    const x1 = 0.5, y1 = 0, x2 = 0.1, y2 = 1;
    const c = (a, b, t) => 3 * a * (1 - t) * (1 - t) * t + 3 * b * (1 - t) * t * t + t * t * t;
    return x => {
      let lo = 0, hi = 1, t = x;
      for (let i = 0; i < 24; i++) { t = (lo + hi) / 2; c(x1, x2, t) < x ? (lo = t) : (hi = t); }
      return c(y1, y2, t);
    };
  })();

  let idx = 0, minuto = PARADAS[0], token = 0, rafReloj = 0, rafNum = 0, timerLlegada = 0, timerPlay = 0, estadoPlay = 'idle';

  function px(m) {
    const largo = vertical() ? pista.clientHeight : pista.clientWidth;
    return (m / MIN_TOTAL) * largo;
  }
  function colocar(m, sinViaje) {
    if (sinViaje) pista.classList.add('is-sin-viaje');
    cursor.style.setProperty('--pos', px(m).toFixed(1) + 'px');
    if (sinViaje) { void cursor.offsetWidth; pista.classList.remove('is-sin-viaje'); }
  }
  function etiquetaPlay() {
    const t = estadoPlay === 'playing' ? T().playing : estadoPlay === 'done' ? T().again : T().play;
    $$('[data-play]', play).forEach(s => { s.textContent = t; });
    play.setAttribute('aria-disabled', String(estadoPlay === 'playing'));
  }
  function parar() {
    token++; clearTimeout(timerPlay);
    if (estadoPlay === 'playing') { estadoPlay = 'idle'; etiquetaPlay(); }
  }
  function textoParada(i) {
    return fmt(PARADAS[i]) + ', ' + T().paradas[i] + (i === 4 && !nombre.hidden ? ': ' + T().nombre : '');
  }
  function actualizarEstado() {
    pista.setAttribute('aria-valuenow', String(idx));
    pista.setAttribute('aria-valuetext', textoParada(idx));
    chips.forEach(c => c.setAttribute('aria-pressed', String(Number(c.dataset.i) === idx)));
  }
  function contar() {
    cancelAnimationFrame(rafNum);
    if (RM.matches) { num.textContent = '0'; return; }
    const t0 = performance.now();
    const paso = now => {
      const t = Math.max(0, Math.min(now - t0, 1200));
      num.textContent = String(24 - Math.floor((24 * t) / 1200));     // steps(24) en 1200 ms: de 24 m a 0 m, de metro en metro
      if (t < 1200) rafNum = requestAnimationFrame(paso);
    };
    num.textContent = '24';
    rafNum = requestAnimationFrame(paso);
  }
  function mostrar(i) {
    cancelAnimationFrame(rafReloj);
    lecs.forEach(l => { l.hidden = Number(l.dataset.i) !== i; });
    nombre.hidden = i !== 4;
    visor.classList.remove('is-viaja');
    reloj.textContent = fmt(PARADAS[i]);
    if (i === 2) contar();
    else { cancelAnimationFrame(rafNum); num.textContent = '24'; }
    actualizarEstado();
    const l = lecs[i];
    anuncio.textContent = l.dataset['anuncio' + (lang === 'es' ? 'Es' : 'En')] || '';
  }
  function ir(i, opciones) {
    const o = opciones || {};
    cancelAnimationFrame(rafReloj); clearTimeout(timerLlegada);
    const m0 = minuto, m1 = PARADAS[i];
    idx = i; minuto = m1;
    chips.forEach(c => c.setAttribute('aria-pressed', String(Number(c.dataset.i) === i)));
    pista.setAttribute('aria-valuenow', String(i));
    if (o.instantaneo || RM.matches || m0 === m1) {
      colocar(m1, true);
      mostrar(i);
      return;
    }
    visor.classList.add('is-viaja');
    colocar(m1, false);
    const t0 = performance.now(), dur = 600;
    const paso = now => {
      const t = Math.max(0, Math.min((now - t0) / dur, 1));
      reloj.textContent = fmt(Math.round(m0 + (m1 - m0) * ajuste(t)));   // dígitos por pasos de un minuto
      if (t < 1) rafReloj = requestAnimationFrame(paso);
    };
    rafReloj = requestAnimationFrame(paso);
    timerLlegada = setTimeout(() => mostrar(i), dur);
  }
  function reproducir() {
    if (estadoPlay === 'playing') return;
    token++;
    const mio = token;
    estadoPlay = 'playing'; etiquetaPlay();
    ir(0);
    const siguiente = i => {
      timerPlay = setTimeout(() => {
        if (mio !== token) return;
        ir(i + 1);
        if (i + 1 < PARADAS.length - 1) siguiente(i + 1);
        else timerPlay = setTimeout(() => { if (mio === token) { estadoPlay = 'done'; etiquetaPlay(); } }, 700);
      }, (idx === 0 && i === 0 ? 600 : 0) + DWELL[i]);
    };
    siguiente(0);
  }

  play.addEventListener('click', reproducir);
  chips.forEach(c => c.addEventListener('click', () => { parar(); ir(Number(c.dataset.i)); }));
  pista.addEventListener('keydown', e => {
    const k = e.key;
    let n = null;
    if (k === 'ArrowRight' || k === 'ArrowDown') n = Math.min(idx + 1, PARADAS.length - 1);
    else if (k === 'ArrowLeft' || k === 'ArrowUp') n = Math.max(idx - 1, 0);
    else if (k === 'Home') n = 0;
    else if (k === 'End') n = PARADAS.length - 1;
    if (n === null) return;
    e.preventDefault();
    parar();
    if (n !== idx) ir(n);
  });
  pista.addEventListener('pointerdown', e => {
    const r = pista.getBoundingClientRect();
    const f = vertical() ? (e.clientY - r.top) / r.height : (e.clientX - r.left) / r.width;
    const m = Math.max(0, Math.min(1, f)) * MIN_TOTAL;
    let mejor = 0;
    PARADAS.forEach((p, i) => { if (Math.abs(p - m) < Math.abs(PARADAS[mejor] - m)) mejor = i; });
    parar();
    if (mejor !== idx) ir(mejor);
  });
  let anchoPrevio = 0;
  window.addEventListener('resize', () => {
    const a = window.innerWidth;
    if (a === anchoPrevio) return;
    anchoPrevio = a;
    colocar(minuto, true);
  });

  /* ================= Idioma (aplicar) ================= */
  function aplicarIdioma(nuevo, persistir) {
    lang = nuevo;
    if (persistir) store.set('kith-k2a-idioma', lang);
    document.documentElement.lang = lang;
    document.title = T().title;
    const meta = $('meta[name="description"]');
    if (meta) meta.setAttribute('content', T().desc);
    $$('[data-lang]').forEach(b => b.setAttribute('aria-pressed', String(b.dataset.lang === lang)));
    $$('[data-ph-es]').forEach(el => el.setAttribute('placeholder', el.dataset['ph' + (lang === 'es' ? 'Es' : 'En')]));
    $$('[data-al-en]').forEach(el => {
      if (!el.dataset.alEs) el.dataset.alEs = el.getAttribute('aria-label');
      el.setAttribute('aria-label', lang === 'en' ? el.dataset.alEn : el.dataset.alEs);
    });
    etiquetaPlay();
    actualizarEstado();
    if (btnGuardado) textoBoton();
    if (errActual) pintarError();
    if (estadoActual) $('#estado').textContent = T()[estadoActual];
  }
  $$('[data-lang]').forEach(b => b.addEventListener('click', () => aplicarIdioma(b.dataset.lang, true)));

  /* ================= Lista de espera ================= */
  const form = $('#form-lista'), correo = $('#correo'), err = $('#err-correo'), estado = $('#estado'), btn = $('#enviar');
  let errActual = null, btnGuardado = false, estadoActual = null;
  const textoBoton = () => {
    $$('.pedido__txt', btn).forEach(s => { s.textContent = btnGuardado ? T().guardado : (s.dataset.l === 'es' ? TXT.es.guardar : TXT.en.guardar); });
  };
  function pintarError() {
    err.textContent = errActual ? T()[errActual] : '';
    if (errActual) correo.setAttribute('aria-invalid', 'true'); else correo.removeAttribute('aria-invalid');
  }
  function validar(v) {
    if (!v) return 'errVacio';
    if (v.indexOf('@') === -1) return 'errArroba';
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(v)) return 'errForma';
    return null;
  }
  correo.addEventListener('input', () => {
    if (errActual) { errActual = null; pintarError(); }
    if (btnGuardado) { btnGuardado = false; btn.classList.remove('is-guardado'); textoBoton(); estadoActual = null; estado.textContent = ''; }
  });
  form.addEventListener('submit', e => {
    e.preventDefault();
    const v = correo.value.trim();
    const problema = validar(v);
    estadoActual = null; estado.textContent = '';
    if (problema) { errActual = problema; pintarError(); correo.focus(); return; }
    errActual = null; pintarError();
    let lista = [];
    try { lista = JSON.parse(store.get('kith-k2a-lista') || '[]'); } catch (x) { lista = []; }
    if (!Array.isArray(lista)) lista = [];
    const ya = lista.some(x => x && x.email === v.toLowerCase());
    if (!ya) { lista = lista.concat([{ email: v.toLowerCase(), t: new Date().toISOString() }]); store.set('kith-k2a-lista', JSON.stringify(lista)); }
    btnGuardado = true; btn.classList.remove('is-guardado'); void btn.offsetWidth; btn.classList.add('is-guardado'); textoBoton();
    estadoActual = ya ? 'yaEstaba' : 'estado';
    estado.textContent = T()[estadoActual];
  });

  /* ================= Arranque ================= */
  aplicarIdioma(lang, false);
  anchoPrevio = window.innerWidth;
  colocar(PARADAS[0], true);
  window.addEventListener('load', () => colocar(minuto, true));
  if (document.fonts && document.fonts.ready) document.fonts.ready.then(() => colocar(minuto, true));
  etiquetaPlay();
})();
