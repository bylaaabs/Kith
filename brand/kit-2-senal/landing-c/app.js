/* Kith, landing C (tablero de salidas). Sin dependencias. */
(function () {
  'use strict';
  var $ = function (s, r) { return (r || document).querySelector(s); };
  var $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };
  var reduceMq = window.matchMedia('(prefers-reduced-motion: reduce)');
  var store = {
    get: function (k) { try { return window.localStorage.getItem(k); } catch (e) { return null; } },
    set: function (k, v) { try { window.localStorage.setItem(k, v); } catch (e) {} }
  };

  /* ---------------- Textos EN ---------------- */
  var EN = {
    salto: 'Skip to content',
    n_como: 'How it is built', n_datos: 'Nova data', n_negocio: 'Business', n_equipo: 'Crew', n_lista: 'Waitlist',
    h_t: 'Kith, status at the end of the hackathon.',
    h_lead: 'Kith is an iOS app for blind professional coffees. We built it at the Claude Community × Nova hackathon in Madrid, 11 to 13 December 2026, team laaabs.',
    t_aria: 'Kith deliverables', t_c1: 'piece', t_c2: 'status', t_c3: 'where',
    t1: 'Brand guide', t2: 'Repo', t3: 'Demo', t4: 'Video', t5: 'Deck', t6: 'Waitlist',
    s_disp: 'Available', s_priv: 'Private during the hackathon', s_pronto: 'Coming soon', s_abierta: 'Open', s_hecho: 'Signed up',
    w_lab: 'Your email', w_btn: 'Board', w_ok: 'Signed up. Saved only in this browser.', w_otro: 'Add another email',
    t_nota: 'There is no server yet: the waitlist is saved in your browser and no email is sent.',
    c_t: 'How it is built', c_p: 'Seven parts in a line, from sign-in to coffee. Tap one to see what it does, or run the whole diagram.', c_rec: 'Run the diagram',
    n1: 'Questionnaire', n3: 'Match', n4: 'Meeting at a featured bar', n5: 'Find', n6: 'End of coffee',
    da_t: 'Nova data', da_p: 'The only figures we use. They come from the Nova dataset (200 professionals, 415 relationships) and from their talk.', da_aria: 'Nova data',
    da_c1: 'figure', da_c2: 'what it measures', da_c3: 'base', da_c4: 'source',
    x1: 'often or almost always get messages that look written with AI', x2: 'say former colleagues are their most useful channel; for 20 it is LinkedIn', x3: 'relationships are weak',
    x4: 'relationships where the person would not dare ask for help', x5: 'ask for something face to face when describing their ideal tool', x6: 'feel uncomfortable networking',
    x7: 'more likely to be hired are people who were recommended, roughly', x8: 'of the people hired by Nova clients do not come from published job ads',
    b200: 'of 200 professionals', b415: 'of 415 relationships', b_rec: 'recommended vs the rest', b_cli: 'hired by Nova clients', f_ds: 'Nova dataset', f_ch: 'Nova talk',
    ne_t: 'Business', ne_p: 'Bars and restaurants pay to be featured as the meeting place. If a venue in an area pays, the meeting goes there.',
    ne_aria: 'Who pays', ne_c1: 'who pays', ne_c2: 'what they pay for', ne_c3: 'what they do not pay for',
    ne_a: 'The bar or restaurant that wants to be featured', ne_b: 'Being featured as the meeting place, as advertising', ne_c: 'Per visit',
    eq_t: 'Crew',
    p_1: 'Made by laaabs. at the Claude Community × Nova hackathon, Madrid, 11-13 Dec 2026.', p_2: 'Figures from the Nova dataset (200 professionals, 415 relationships) and their talk. The bars, people and whys shown are examples.',
    d0t: 'You sign in with Apple', d0p: 'One tap with your Apple account and you are in. No new password and no long forms.',
    d1t: 'Seven short questions', d1p: 'Based on the Nova questionnaire: what you are after now, where you can help, sector, level, your challenge, who you would like to meet and what makes you answer a stranger.',
    d2t: 'Claude reads both sides', d2p: 'It looks for two people who both gain: each can help with what the other is after. They also have to be free at the same time.',
    d3t: 'The match, and its why', d3p: 'If they match on availability, it sets up the meeting by itself: day, time and bar. Before the meeting, the why is all you see.',
    d3pq: 'You: you want to hire your first designer. Them: they know design and want to learn to sell to companies, which is what you do.', d3pie: 'Example why. No name, photo, company or title.',
    d4t: 'The meeting goes to a featured bar', d4p: 'If a venue that pays to be featured exists in the area, the meeting goes there. If not, a regular venue is chosen.',
    d5t: 'Finding each other', d5p: 'At the bar you find each other by bringing your phones close: arrow and distance, like Apple Find My. A little awkwardness in looking for each other is part of the coffee.',
    d6t: 'End of coffee', d6p: 'After at least one hour, and only if both showed up, the End of coffee button reveals name, photo, company and title. The connection only exists if you met in person.',
    d6pie: 'Example why, now with the person revealed.'
  };
  var ES = {}, lang = 'es';
  $$('[data-i18n]').forEach(function (el) { ES[el.getAttribute('data-i18n')] = el.innerHTML; });
  $$('[data-i18n-aria]').forEach(function (el) { ES['aria:' + el.getAttribute('data-i18n-aria')] = el.getAttribute('aria-label'); });
  ES.s_hecho = 'Apuntado';
  ES.d1t = 'Siete preguntas cortas'; ES.d1p = 'Basadas en el cuestionario de Nova: qué buscas ahora, en qué puedes ayudar, sector, nivel, tu reto, a quién te gustaría conocer y qué te hace contestar a un desconocido.';
  ES.d2t = 'Claude lee las dos partes'; ES.d2p = 'Busca a dos personas que ganan las dos: cada una puede ayudar en lo que busca la otra. Además tienen que coincidir en disponibilidad.';
  ES.d3t = 'El match y su porqué'; ES.d3p = 'Si coinciden en disponibilidad, crea la cita sola: día, hora y bar. Antes de la cita, el porqué es lo único que ves.';
  ES.d3pq = 'Tú: quieres contratar a tu primer diseñador. La otra persona: sabe de diseño y quiere aprender a vender a empresas, que es lo tuyo.'; ES.d3pie = 'Porqué de ejemplo. Sin nombre, foto, empresa ni cargo.';
  ES.d4t = 'La cita va a un bar destacado'; ES.d4p = 'Si en la zona hay un local que paga por salir destacado, la cita va a ese. Si no, se elige un local normal.';
  ES.d5t = 'Encontraros'; ES.d5p = 'En el bar os encontráis acercando los móviles: flecha y distancia, como Buscar de Apple. Esa pequeña incomodidad de buscarse es parte del café.';
  ES.d6t = 'Fin del café'; ES.d6p = 'Pasada mínimo una hora y solo si los dos fuisteis, el botón Fin del café revela nombre, foto, empresa y cargo. La conexión solo existe si os habéis visto en persona.';
  ES.d6pie = 'Porqué de ejemplo, ya con la persona revelada.';
  ES.n1 = 'Cuestionario';
  var T = function (k) { return lang === 'en' && EN[k] != null ? EN[k] : ES[k]; };

  /* ---------------- Paletas (split-flap) ---------------- */
  /* El texto real de cada estado queda en .est__txt (solo para lectores de pantalla) y las copias
     decorativas con aria-hidden son las que giran. Solo transform sobre las copias. */
  function palas(cell, fila, animar) {
    var txt = $('.est__txt', cell), old = $('.est__fl', cell);
    if (old) cell.removeChild(old);
    var box = document.createElement('span');
    box.className = 'est__fl';
    box.setAttribute('aria-hidden', 'true');
    var texto = txt.textContent, n = 0;
    texto.split(' ').forEach(function (palabra) {
      var w = document.createElement('span');
      w.className = 'pal';
      palabra.split('').forEach(function (ch) {
        var f = document.createElement('span');
        f.className = 'fl';
        f.style.setProperty('--d', (fila * 30 + n * 22) + 'ms');
        f.innerHTML = '<span class="fl__t"><i></i></span><span class="fl__b"><i></i></span>';
        $$('i', f).forEach(function (i) { i.textContent = ch; });
        w.appendChild(f); n++;
      });
      box.appendChild(w);
    });
    if (!animar) $$('.fl__t,.fl__b', box).forEach(function (h) { h.style.animation = 'none'; });
    txt.classList.add('sr');
    cell.appendChild(box);
  }
  function todasLasPalas() {
    $$('.tablero .fila:not(.fila--cab) .est').forEach(function (c, i) { palas(c, i, !reduceMq.matches); });
  }

  /* ---------------- Idioma ---------------- */
  function setLang(l) {
    lang = l;
    document.documentElement.lang = l;
    $$('[data-i18n]').forEach(function (el) {
      var k = el.getAttribute('data-i18n');
      if (el.id === 'estLista') k = enLista ? 's_hecho' : 's_abierta';
      var v = T(k); if (v != null) el.innerHTML = v;
    });
    $$('[data-i18n-aria]').forEach(function (el) {
      var k = el.getAttribute('data-i18n-aria'); var v = l === 'en' ? EN[k] : ES['aria:' + k];
      if (v != null) el.setAttribute('aria-label', v);
    });
    $$('[data-al-en]').forEach(function (el) {
      if (!el.hasAttribute('data-al-es')) el.setAttribute('data-al-es', el.getAttribute('aria-label'));
      el.setAttribute('aria-label', l === 'en' ? el.getAttribute('data-al-en') : el.getAttribute('data-al-es'));
    });
    $$('[data-l]').forEach(function (el, i) { el.setAttribute('data-l', (l === 'en' ? ['who pays', 'what they pay for', 'what they do not pay for'] : ['quién paga', 'qué paga', 'qué no paga'])[i % 3]); });
    $$('[data-ph]').forEach(function (el) { el.setAttribute('placeholder', T(el.getAttribute('data-ph'))); });
    $$('.idioma button').forEach(function (b) { b.setAttribute('aria-pressed', String(b.dataset.lang === l)); });
    var nom = ['Sign in with Apple', T('n1'), 'Claude', T('n3'), T('n4'), T('n5'), T('n6')];
    $$('.nodo__t').forEach(function (e, i) { e.textContent = nom[i]; });
    document.title = l === 'en' ? 'Kith, status at the end of the hackathon' : 'Kith, estado al cierre del hackathon';
    mostrarPaso(paso, false);
    if (emailErr) validar();
    todasLasPalas();
    store.set('kith-k2c-idioma', l);
  }
  $$('.idioma button').forEach(function (b) { b.addEventListener('click', function () { if (b.dataset.lang !== lang) setLang(b.dataset.lang); }); });

  /* ---------------- Esquema de cableado ---------------- */
  var paso = 0, cable = $('#cable'), nodos = $$('.nodo'), timer = null;
  function posicion(i) {
    var m = $('.nodo__m', nodos[i]).getBoundingClientRect(), c = cable.getBoundingClientRect();
    return window.matchMedia('(min-width: 900px)').matches ? m.left - c.left + m.width / 2 : m.top - c.top + m.height / 2;
  }
  function mover() {
    var h = window.matchMedia('(min-width: 900px)').matches, p0 = posicion(0), pN = posicion(nodos.length - 1), p = posicion(paso);
    var linea = $('.cable__linea'), cr = cable.getBoundingClientRect();
    cable.style.setProperty('--pos', p + 'px');
    cable.style.setProperty('--prog', pN > p0 ? ((p - p0) / (pN - p0)).toFixed(4) : 0);
    linea.style.left = h ? p0 + 'px' : ''; linea.style.right = h ? (cr.width - pN) + 'px' : '';
    linea.style.top = h ? '' : p0 + 'px'; linea.style.bottom = h ? '' : (cr.height - pN) + 'px';
  }
  function mostrarPaso(i, animar) {
    paso = i;
    nodos.forEach(function (n, k) { n.setAttribute('aria-pressed', String(k === i)); n.classList.toggle('is-hecho', k < i); });
    $('#detT').textContent = T('d' + i + 't');
    $('#detP').textContent = T('d' + i + 'p');
    var pq = $('#detPorque'), box = $('#porque');
    var conPorque = i === 3 || i === 6;
    pq.hidden = !conPorque;
    if (conPorque) {
      $('#porqueTxt').textContent = T('d3pq');
      $('#porquePie').textContent = i === 3 ? T('d3pie') : T('d6pie');
      box.classList.toggle('is-revelado', i === 6);
      box.classList.remove('kt-porque--traza'); void box.offsetWidth;
      if (animar && !reduceMq.matches) box.classList.add('kt-porque--traza');
    }
    mover();
  }
  nodos.forEach(function (n, i) { n.addEventListener('click', function () { parar(); mostrarPaso(i, true); }); });
  function parar() { if (timer) { clearInterval(timer); timer = null; } }
  $('#recorrer').addEventListener('click', function () {
    parar(); var i = 0; mostrarPaso(0, true);
    if (reduceMq.matches) { mostrarPaso(nodos.length - 1, true); return; }
    timer = setInterval(function () {
      i++; if (i >= nodos.length) { parar(); return; }
      mostrarPaso(i, true);
    }, 1500);
  });
  window.addEventListener('resize', mover);
  if (document.fonts && document.fonts.ready) document.fonts.ready.then(mover);

  /* ---------------- Lista de espera ---------------- */
  var form = $('#form'), email = $('#email'), err = $('#emailError'), okBox = $('#ok'), emailErr = false, enLista = false;
  var msgs = {
    es: { v: 'Escribe tu correo.', a: 'Falta la arroba. Ejemplo: nombre@empresa.com', f: 'Ese correo no parece completo. Ejemplo: nombre@empresa.com' },
    en: { v: 'Enter your email.', a: 'The @ is missing. Example: name@company.com', f: 'That email looks incomplete. Example: name@company.com' }
  };
  function lista() { try { var r = JSON.parse(store.get('kith-k2c-lista') || '[]'); return Array.isArray(r) ? r : []; } catch (e) { return []; } }
  function validar() {
    var v = email.value.trim(), m = '', d = msgs[lang];
    if (!v) m = d.v; else if (v.indexOf('@') < 0) m = d.a; else if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(v)) m = d.f;
    emailErr = !!m; err.hidden = !m; err.textContent = m;
    if (m) email.setAttribute('aria-invalid', 'true'); else email.removeAttribute('aria-invalid');
    return !m;
  }
  email.addEventListener('input', function () { if (emailErr) validar(); });
  function apuntado(foco) {
    enLista = true; form.hidden = true; okBox.hidden = false; err.hidden = true;
    var el = $('#estLista'); el.textContent = T('s_hecho');
    palas(el.parentNode, 5, !reduceMq.matches);
    if (foco) okBox.focus();
  }
  form.addEventListener('submit', function (e) {
    e.preventDefault();
    if (!validar()) { email.focus(); return; }
    var l = lista(), v = email.value.trim().toLowerCase();
    if (!l.some(function (x) { return x.email === v; })) {
      l.push({ email: v, fecha: new Date().toISOString() });
      store.set('kith-k2c-lista', JSON.stringify(l));
    }
    apuntado(true);
  });
  $('#otro').addEventListener('click', function () {
    enLista = false; okBox.hidden = true; form.hidden = false; form.reset(); emailErr = false; err.hidden = true;
    var el = $('#estLista'); el.textContent = T('s_abierta');
    palas(el.parentNode, 5, !reduceMq.matches);
    email.focus();
  });

  /* ---------------- Arranque ---------------- */
  if (store.get('kith-k2c-idioma') === 'en') { setLang('en'); }
  else { mostrarPaso(0, false); todasLasPalas(); }
  if (lista().length) apuntado(false);
  mover();
})();
