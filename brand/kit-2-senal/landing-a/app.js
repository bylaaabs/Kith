/* Kith, kit 2 "Señal", landing A. Sin dependencias. Rutas relativas. */
(() => {
  'use strict';
  const RM = window.matchMedia('(prefers-reduced-motion: reduce)');
  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));
  const store = {
    get(k) { try { return window.localStorage.getItem(k); } catch (e) { return null; } },
    set(k, v) { try { window.localStorage.setItem(k, v); return true; } catch (e) { return false; } },
    del(k) { try { window.localStorage.removeItem(k); } catch (e) { /* sin almacenamiento */ } }
  };

  /* ================= Idioma ================= */
  const TEXTOS = {
    es: {
      title: 'Kith. Cafés profesionales a ciegas',
      desc: 'Kith junta a dos profesionales que ganan los dos, crea la cita sola y solo te cuenta el porqué. No sabrás con quién. Sabrás por qué.',
      pausar: 'Pausar la demo', reproducir: 'Reproducir la demo',
      escenas: 'Escenas de la demo', pasos: 'Pasos',
      sinAzar: 'un sitio de la zona', ejemplo: 'Sitio de ejemplo de la zona',
      hora: 'min', faltan: 'Faltan', de: 'de 60 min',
      ok: 'Ya podéis acabar el café.',
      noDos: 'Hace falta que los dos estéis en el bar. Si uno no va, no se revela nada.',
      noHora: 'El final se abre a la hora, y solo si los dos estáis aquí.',
      fin: '<strong>Conexión creada.</strong> Os habéis visto de verdad: ahora sí se revelan nombre, empresa y cargo.',
      errVacio: 'Escribe tu correo.',
      errArroba: 'A ese correo le falta la arroba. Revísalo y vuelve a probar.',
      errForma: 'Ese correo no parece completo. Revisa lo que va detrás de la arroba.',
      errRol: 'Elige una opción.',
      exito: 'Apuntado. Cuando abramos en Madrid, eres de los primeros.',
      yaEstaba: 'Ya estabas en la lista. Cuando abramos en Madrid, eres de los primeros.',
      guardado: 'Guardado en este navegador:'
    },
    en: {
      title: 'Kith. Blind professional coffees',
      desc: 'Kith pairs two professionals who both gain, sets up the date by itself and only tells you the why. You won\'t know who. You\'ll know why.',
      pausar: 'Pause the demo', reproducir: 'Play the demo',
      escenas: 'Demo scenes', pasos: 'Steps',
      sinAzar: 'a venue in the area', ejemplo: 'Example venue in the area',
      hora: 'min', faltan: 'Missing', de: 'of 60 min',
      ok: 'You can both finish the coffee now.',
      noDos: 'You both need to be at the venue. If one doesn\'t show, nothing is revealed.',
      noHora: 'The reveal unlocks after an hour, and only if you\'re both here.',
      fin: '<strong>Connection made.</strong> You met for real: now name, company and title are revealed.',
      errVacio: 'Enter your email.',
      errArroba: 'That email is missing an @. Check it and try again.',
      errForma: 'That email looks incomplete. Check what comes after the @.',
      errRol: 'Pick one.',
      exito: 'You\'re on the list. When we open in Madrid, you\'re near the front.',
      yaEstaba: 'You were already on the list. When we open in Madrid, you\'re near the front.',
      guardado: 'Saved in this browser:'
    }
  };
  let lang = 'es';
  const qLang = new URLSearchParams(location.search).get('lang');
  const guardado = store.get('kith-lang');
  if (qLang === 'en' || qLang === 'es') lang = qLang;
  else if (guardado === 'en' || guardado === 'es') lang = guardado;
  const T = () => TEXTOS[lang];

  function aplicarIdioma(nuevo, persistir) {
    lang = nuevo;
    if (persistir) store.set('kith-lang', lang);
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
    $$('.tel__dots').forEach(g => g.setAttribute('aria-label', g.closest('[data-tel="pasos"]') ? T().pasos : T().escenas));
    document.dispatchEvent(new CustomEvent('kith:lang'));
  }
  $$('[data-lang]').forEach(b => b.addEventListener('click', () => aplicarIdioma(b.dataset.lang, true)));

  /* ================= Cabecera y menú ================= */
  const cab = $('#cab');
  const onScroll = () => cab.classList.toggle('is-scroll', window.scrollY > 8);
  window.addEventListener('scroll', onScroll, { passive: true });
  onScroll();
  const menu = $('#menu'), nav = $('#nav');
  const cerrarMenu = () => { menu.setAttribute('aria-expanded', 'false'); nav.classList.remove('is-abierto'); };
  menu.addEventListener('click', () => {
    const abrir = menu.getAttribute('aria-expanded') !== 'true';
    menu.setAttribute('aria-expanded', String(abrir));
    nav.classList.toggle('is-abierto', abrir);
  });
  nav.addEventListener('click', e => { if (e.target.closest('a')) cerrarMenu(); });
  document.addEventListener('keydown', e => { if (e.key === 'Escape' && nav.classList.contains('is-abierto')) { cerrarMenu(); menu.focus(); } });

  /* ================= Entradas al hacer scroll ================= */
  const rv = $$('.rv');
  if ('IntersectionObserver' in window && !RM.matches) {
    const io = new IntersectionObserver(es => es.forEach(e => { if (e.isIntersecting) { e.target.classList.add('is-in'); io.unobserve(e.target); } }), { rootMargin: '0px 0px -8% 0px', threshold: 0.05 });
    rv.forEach(el => io.observe(el));
  } else rv.forEach(el => el.classList.add('is-in'));

  /* ================= Móvil de demostración ================= */
  const DUR = [5000, 5600, 5400, 5800, 6400];
  const tpl = $('#tpl-tel');

  function crearTelefono(raiz) {
    const orden = raiz.dataset.orden.split(',').map(Number);
    const auto = raiz.dataset.auto === 'true';
    const mount = $('[data-mount]', raiz);
    mount.appendChild(tpl.content.cloneNode(true));
    const escs = $$('.esc', mount);
    const dots = $$('[data-dot]', raiz);
    const grupo = $('.tel__dots', raiz);
    const play = $('[data-play]', raiz);
    const caps = $$('[data-cap]', raiz);
    let idx = -1, timers = [], raf = 0, adv = 0, jugando = auto && !RM.matches, visible = true;

    const limpiar = () => { timers.forEach(clearTimeout); timers = []; cancelAnimationFrame(raf); };
    const despues = (ms, fn) => timers.push(setTimeout(fn, RM.matches ? 0 : ms));
    const num = n => n.toFixed(1).replace('.', lang === 'es' ? ',' : '.');
    const escena = n => escs.find(e => +e.dataset.esc === n);

    function tween(a, b, ms, paso, fin) {
      if (RM.matches) { paso(b); if (fin) fin(); return; }
      const t0 = performance.now();
      const f = t => {
        const p = Math.min(1, (t - t0) / ms), e = 1 - Math.pow(1 - p, 3);
        paso(a + (b - a) * e);
        if (p < 1) raf = requestAnimationFrame(f); else if (fin) fin();
      };
      raf = requestAnimationFrame(f);
    }
    function textos() {
      $$('[data-tecleo]', mount).forEach(el => {
        const t = el.dataset[lang];
        $('.tecleo__f', el).textContent = t;
        $('.tecleo__v', el).textContent = el.hasAttribute('data-fijo') ? t : '';
      });
    }
    function teclear(el, fin) {
      const t = el.dataset[lang], v = $('.tecleo__v', el);
      v.textContent = '';
      if (RM.matches) { v.textContent = t; if (fin) fin(); return; }
      el.classList.add('is-tecleando');
      let i = 0;
      const paso = () => {
        i += 1; v.textContent = t.slice(0, i);
        if (i < t.length) timers.push(setTimeout(paso, 22));
        else { el.classList.remove('is-tecleando'); if (fin) fin(); }
      };
      timers.push(setTimeout(paso, 600));
    }
    const pulsar = (el, ms) => { el.classList.add('is-pulso'); setTimeout(() => el.classList.remove('is-pulso'), ms || 220); };

    const entrar = {
      0(e) {
        const chips = $$('.kt-chip', e);
        chips.forEach(c => c.setAttribute('aria-pressed', 'false'));
        $$('[data-auto]', e).forEach((c, i) => despues(700 + i * 650, () => c.setAttribute('aria-pressed', 'true')));
        $$('.alta__prog i', e).forEach((p, i) => p.classList.toggle('on', i < 2));
        despues(3000, () => { pulsar($('.alta__sig', e)); $$('.alta__prog i', e).forEach((p, i) => p.classList.toggle('on', i < 3)); });
      },
      1(e) {
        e.classList.remove('is-listo');
        teclear($('[data-tecleo]', e), () => despues(250, () => e.classList.add('is-listo')));
        if (RM.matches) e.classList.add('is-listo');
      },
      2(e) {
        e.classList.remove('is-aceptado');
        despues(3000, () => { pulsar($('.cita__si', e), 260); despues(160, () => e.classList.add('is-aceptado')); });
      },
      3(e) {
        const enc = $('.enc', e), svg = $('.enc__svg', e), n = $('.enc__n', e);
        enc.classList.remove('is-cerca');
        const pon = (m, ang) => { n.textContent = num(m); svg.style.setProperty('--ang', ang + 'deg'); };
        pon(12, 62);
        despues(600, () => tween(0, 1, 2300, p => pon(12 - 8 * p, 62 - 84 * p), () => {
          despues(500, () => tween(0, 1, 1900, p => pon(4 - 2.8 * p, -22 + 22 * p), () => enc.classList.add('is-cerca')));
        }));
        if (RM.matches) { pon(1.2, 0); enc.classList.add('is-cerca'); }
      },
      4(e) {
        e.classList.remove('is-revelado');
        $$('.pq', e).forEach(p => p.classList.remove('is-revelado'));
        despues(1500, () => {
          pulsar($('.fin__btn', e), 300);
          despues(240, () => { e.classList.add('is-revelado'); $$('.pq', e).forEach(p => p.classList.add('is-revelado')); });
        });
        if (RM.matches) { e.classList.add('is-revelado'); $$('.pq', e).forEach(p => p.classList.add('is-revelado')); }
      }
    };

    function programar() {
      clearTimeout(adv);
      if (!jugando || !visible || document.hidden || idx < 0) return;
      adv = setTimeout(() => mostrar(orden[(orden.indexOf(idx) + 1) % orden.length]), DUR[idx]);
    }
    function marcar() {
      dots.forEach(d => {
        const on = +d.dataset.dot === idx;
        d.classList.toggle('is-on', on);
        if (on) d.setAttribute('aria-current', 'step'); else d.removeAttribute('aria-current');
      });
      caps.forEach(c => c.classList.toggle('is-on', +c.dataset.cap === idx));
      if (grupo) {
        grupo.style.setProperty('--dur', DUR[idx] + 'ms');
        grupo.classList.remove('is-corriendo'); void grupo.offsetWidth;
        grupo.classList.toggle('is-corriendo', jugando && !RM.matches);
        grupo.classList.toggle('is-pausa', !jugando);
      }
      raiz.dispatchEvent(new CustomEvent('kith:escena', { detail: idx }));
    }
    function mostrar(n) {
      limpiar(); idx = n;
      escs.forEach(e => {
        const on = +e.dataset.esc === n;
        if (on && !e.classList.contains('is-activa')) { void e.offsetWidth; }
        e.classList.toggle('is-activa', on);
      });
      const e = escena(n);
      if (e) entrar[n](e);
      marcar(); programar();
    }
    function ajustarPlay() {
      if (!play) return;
      if (RM.matches) { play.hidden = true; return; }
      play.setAttribute('aria-pressed', String(jugando));
      $('.sr', play).innerHTML = '<span>' + (jugando ? T().pausar : T().reproducir) + '</span>';
    }
    if (play) play.addEventListener('click', () => {
      jugando = !jugando; ajustarPlay(); marcar(); programar();
    });
    dots.forEach(d => d.addEventListener('click', () => {
      if (raiz.dataset.tel === 'hero' || raiz.dataset.tel === 'pasos') { /* el usuario manda */ }
      mostrar(+d.dataset.dot);
    }));
    if ('IntersectionObserver' in window) {
      new IntersectionObserver(es => { visible = es[0].isIntersecting; programar(); }, { threshold: 0.25 }).observe(raiz);
    }
    document.addEventListener('visibilitychange', programar);
    document.addEventListener('kith:lang', () => { textos(); ajustarPlay(); if (idx >= 0) mostrar(idx); });

    textos(); ajustarPlay();
    mostrar(orden[0]);
    return { mostrar, get idx() { return idx; } };
  }

  const telefonos = {};
  $$('[data-tel]').forEach(r => { telefonos[r.dataset.tel] = crearTelefono(r); });

  /* ---- pasos: lista <-> móvil ---- */
  const pasos = $$('.paso');
  const pasosTel = telefonos.pasos;
  function activarPaso(n) {
    pasos.forEach(p => p.classList.toggle('is-activo', +p.dataset.paso === n));
  }
  $('[data-tel="pasos"]').addEventListener('kith:escena', e => activarPaso(e.detail));
  const ancho = window.matchMedia('(min-width: 961px)');
  if ('IntersectionObserver' in window) {
    const seguir = new IntersectionObserver(es => {
      if (!ancho.matches) return;
      es.forEach(e => { if (e.isIntersecting) { const n = +e.target.dataset.paso; if (n !== pasosTel.idx) pasosTel.mostrar(n); } });
    }, { rootMargin: '-42% 0px -42% 0px', threshold: 0 });
    pasos.forEach(p => seguir.observe(p));
  }

  /* ================= Simulador de la regla ================= */
  (function () {
    const sim = $('#sim'), min = $('#sim-min'), out = $('#sim-out'), yo = $('#sim-yo'), otra = $('#sim-otra');
    const btn = $('#sim-fin'), msg = $('#sim-msg'), reset = $('#sim-reset');
    const chkH = $('#chk-hora'), chkD = $('#chk-dos'), chkN = $('#chk-hora-n');
    let hecho = false;
    function pinta() {
      const m = +min.value;
      out.textContent = String(m).padStart(2, '0');
      min.style.setProperty('--p', (m / 90 * 100) + '%');
      const horaOk = m >= 60, dosOk = yo.checked && otra.checked;
      chkH.classList.toggle('is-ok', horaOk);
      chkD.classList.toggle('is-ok', dosOk);
      chkN.textContent = '(' + Math.min(m, 60) + ' ' + T().de + ')';
      const listo = horaOk && dosOk;
      sim.classList.toggle('is-ok', hecho);
      btn.setAttribute('aria-disabled', String(!listo || hecho));
      reset.hidden = !hecho;
      if (hecho) { msg.innerHTML = T().fin; return; }
      if (listo) msg.textContent = T().ok;
      else if (!horaOk) msg.textContent = T().noHora + ' (' + T().faltan.toLowerCase() + ' ' + (60 - m) + ' ' + T().hora + ')';
      else msg.textContent = T().noDos;
    }
    [min, yo, otra].forEach(el => el.addEventListener('input', () => { hecho = false; pinta(); }));
    yo.addEventListener('change', () => { hecho = false; pinta(); });
    otra.addEventListener('change', () => { hecho = false; pinta(); });
    btn.addEventListener('click', () => { if (btn.getAttribute('aria-disabled') === 'true') return; hecho = true; pinta(); });
    reset.addEventListener('click', () => { hecho = false; min.value = 0; yo.checked = true; otra.checked = false; pinta(); min.focus(); });
    document.addEventListener('kith:lang', pinta);
    pinta();
  })();

  /* ================= Reparto en la zona (bares) ================= */
  (function () {
    const ticket = $('#ticket'), sitio = $('#ticket-sitio');
    const radios = $$('input[name="zona"]');
    function pinta(animar) {
      const sel = radios.find(r => r.checked);
      const nombre = sel ? sel.value : '';
      sitio.textContent = nombre || T().ejemplo;
      ticket.classList.toggle('is-libre', !nombre);
      if (animar) { ticket.classList.remove('is-cambia'); void ticket.offsetWidth; ticket.classList.add('is-cambia'); }
    }
    radios.forEach(r => r.addEventListener('change', () => pinta(true)));
    document.addEventListener('kith:lang', () => pinta(false));
    pinta(false);
  })();

  /* ================= Acordeón ================= */
  $$('.acc__btn').forEach(b => b.addEventListener('click', () => {
    const abrir = b.getAttribute('aria-expanded') !== 'true';
    b.setAttribute('aria-expanded', String(abrir));
    b.closest('.acc').classList.toggle('is-abierto', abrir);
  }));

  /* ================= Lista de espera ================= */
  (function () {
    const KEY = 'kith-lista';
    const form = $('#form-lista'), exito = $('#exito'), emailEl = $('#email'), localEl = $('#local');
    const campoLocal = $('#campo-local'), errEmail = $('#err-email'), errRol = $('#err-rol');
    const leer = () => { try { const v = JSON.parse(store.get(KEY) || '[]'); return Array.isArray(v) ? v : []; } catch (e) { return []; } };
    const roles = $$('input[name="rol"]');
    const rolSel = () => { const r = roles.find(x => x.checked); return r ? r.value : ''; };
    const ultimo = { msg: 'exito' };

    function error(el, input, texto) {
      if (texto) { el.textContent = texto; el.hidden = false; if (input) input.setAttribute('aria-invalid', 'true'); }
      else { el.textContent = ''; el.hidden = true; if (input) input.removeAttribute('aria-invalid'); }
    }
    function validarEmail() {
      const v = emailEl.value.trim();
      if (!v) return T().errVacio;
      if (v.indexOf('@') === -1) return T().errArroba;
      if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(v)) return T().errForma;
      return '';
    }
    function mostrarExito(entrada) {
      form.hidden = true; exito.hidden = false;
      $('#exito-msg').textContent = T()[ultimo.msg];
      $('#exito-mail').textContent = T().guardado + ' ' + entrada.email;
    }
    function mostrarForm() { exito.hidden = true; form.hidden = false; }

    roles.forEach(r => r.addEventListener('change', () => {
      campoLocal.hidden = rolSel() !== 'local';
      error(errRol, null, '');
    }));
    emailEl.addEventListener('input', () => { if (emailEl.getAttribute('aria-invalid')) error(errEmail, emailEl, validarEmail()); });
    emailEl.addEventListener('blur', () => { if (emailEl.value.trim()) error(errEmail, emailEl, validarEmail()); });

    form.addEventListener('submit', e => {
      e.preventDefault();
      const eEmail = validarEmail(), eRol = rolSel() ? '' : T().errRol;
      error(errEmail, emailEl, eEmail); error(errRol, null, eRol);
      if (eRol) { roles[0].focus(); }
      if (eEmail) { emailEl.focus(); }
      else if (eRol) { return; }
      if (eEmail || eRol) return;
      const email = emailEl.value.trim().toLowerCase();
      const lista = leer();
      const existe = lista.some(x => x.email === email);
      const entrada = { email, rol: rolSel(), local: rolSel() === 'local' ? localEl.value.trim() : '', fecha: new Date().toISOString() };
      ultimo.msg = existe ? 'yaEstaba' : 'exito';
      if (!existe) store.set(KEY, JSON.stringify(lista.concat([entrada])));
      mostrarExito(entrada);
      exito.focus();
    });
    $('#otro').addEventListener('click', () => {
      form.reset(); campoLocal.hidden = true; error(errEmail, emailEl, ''); mostrarForm(); emailEl.focus();
    });
    $('#borrar').addEventListener('click', () => { store.del(KEY); form.reset(); campoLocal.hidden = true; mostrarForm(); emailEl.focus(); });
    document.addEventListener('kith:lang', () => {
      if (!exito.hidden) $('#exito-msg').textContent = T()[ultimo.msg];
      if (!exito.hidden) { const l = leer(); if (l.length) $('#exito-mail').textContent = T().guardado + ' ' + l[l.length - 1].email; }
      if (emailEl.getAttribute('aria-invalid')) error(errEmail, emailEl, validarEmail());
    });

    $('#cta-local').addEventListener('click', () => {
      const r = roles.find(x => x.value === 'local');
      r.checked = true; campoLocal.hidden = false;
      setTimeout(() => { if (!form.hidden) emailEl.focus({ preventScroll: true }); }, 500);
    });

    const previo = leer();
    if (previo.length) { ultimo.msg = 'exito'; mostrarExito(previo[previo.length - 1]); }
  })();

  aplicarIdioma(lang, false);
})();
