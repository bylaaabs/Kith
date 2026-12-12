/* Kith · landing C. Sin dependencias. */
(function () {
  'use strict';
  var $ = function (s, r) { return (r || document).querySelector(s); };
  var $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };
  var reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var store = {
    get: function (k) { try { return window.localStorage.getItem(k); } catch (e) { return null; } },
    set: function (k, v) { try { window.localStorage.setItem(k, v); } catch (e) {} }
  };

  /* ---------------- i18n ---------------- */
  var EN = {
    salto: 'Skip to content', menu: 'Menu', ficha_aria: 'Project sheet',
    n_enlaces: 'Links', n_como: 'How it works', n_datos: 'Data', n_negocio: 'Business', n_equipo: 'Team', n_lista: 'Waitlist',
    h_fechas: '11-13 Dec 2026',
    h_t1: "You won't know who.", h_t2: "You'll know why.",
    h_lead: "Kith is an iOS app for blind professional coffees: an AI pairs two people who both gain and gives them a day, a time and a bar. You learn who the other person is when the coffee ends.",
    h_cta1: 'See how it works inside', h_cta2: 'Repository',
    ficha_estado: 'under construction', f1k: 'What', f1v: 'Native iOS app', f2k: 'For whom', f2v: 'Professional use only', f3k: 'Length', f3v: 'One hour minimum', f4k: 'Where', f4v: 'Bars and restaurants', f5k: 'Before the coffee', f5v: 'Only the why', f6k: 'Team',
    vivo_etq: 'All you know before the coffee', vivo_pie: 'Example whys. No name, no title, no company.',
    e_etq: 'The whole project', e_t: 'Where to see what we built',
    l_disp: 'available', l_pronto: 'coming soon', l_sinurl: 'No link yet',
    l1t: 'Repository', l1d: 'The hackathon code on GitHub.', l2t: 'Demo', l2d: 'The app running from start to finish.', l3t: 'Video', l3d: 'One coffee, start to finish, on screen.', l4t: 'Deck', l4d: 'The slides from the presentation.',
    c_etq: 'Inside', c_t: 'Five steps between a questionnaire and a handshake', c_p: 'Hover each node, or tap it. The demos work.',
    p1t: 'Questionnaire', p1h: 'You sign in with Apple and answer seven questions', p1p: 'What you are after, where you can help, sector, level, your challenge, who you would like to meet, and what makes you answer a stranger. Based on the Nova questionnaire.',
    q_demo: 'Try it: tick yours', q_a: 'What you are after', q_a1: 'First round', q_a2: 'Sales team', q_a3: 'Technical partner', q_b: 'Where you can help', q_b1: 'Product', q_b2: 'Retail', q_b3: 'Hiring',
    q_mas: '+ sector, level, your challenge, who to meet, what makes you answer',
    p2t: 'Claude pairs', p2h: 'We pair the two who gain', p2p: "Claude looks for two people who can help with what the other is after and who share availability. If only one gains, there is no coffee. Then it creates the date: day, time and bar.",
    par_busca: 'Looking for', par_ayuda: 'Can help with', par_r: 'first round', par_p: 'product', par_av: 'Both free, both gain. The coffee is set.',
    p3t: 'Featured bar', p3h: 'You get the why and a place', p3p: "You see no name, photo, company or title. Just one line on why we paired you. If a venue in the area pays to be featured, the coffee goes there. You accept or not.",
    c_cuando: 'Thu 6:30 pm', c_dest: 'featured', c_porque: 'She already raised a round and wants to enter retail, where you come from.', c_ok: 'Accept the coffee', c_no: 'Not this time', c_nota: 'Example bar and person.',
    p4t: 'Find', p4h: 'At the bar you find each other by bringing your phones close', p4p: 'An arrow and a distance, like Apple Find My. That small awkwardness of looking for each other is part of the coffee.', b_paso: 'Take a step',
    p5t: "Coffee's done", p5h: 'When it ends, everything is revealed', p5p: "After an hour, and only if you both came, the button unlocks. The rings fill in and you see who it is. The connection only exists if you met in person.",
    f_porque: 'She is looking for a technical partner; you are one.', f_sim: 'Simulate: an hour has passed and we are both here', f_btn: "Coffee's done", f_bloq: "The reveal unlocks after an hour, and only if you're both here.", f_rol: 'Head of product · Example company', f_nota: 'Example person.',
    d_etq: 'Nova dataset', d_t: 'The problem, measured across 200 professionals and 415 relationships', d_p: 'Each dot is a person (or a relationship). The filled ones answered yes.',
    x1: 'feel uncomfortable networking.', x2: 'often or almost always get messages that look written with AI.', x3: 'say their most useful channel is former colleagues. LinkedIn, only 20.', x4: 'ask for something face to face when they describe their ideal tool.', x5: 'relationships are weak.', x6: 'relationships where the person would not dare ask for help.',
    ch_etq: 'From the Nova talk', ch1: 'higher chance of being hired for people who are recommended (approximate figure).', ch2: 'of the people hired by Nova clients do not come from published job ads.', ch_c: 'Kith puts a person in front of you: a real coffee, not another message.',
    m_etq: 'Business model', m_t: 'The bar pays, not you', m_p1: 'Bars and restaurants pay to be featured as the place for the coffee. It is advertising: they pay for showing up, not per visit.',
    m_p2: "If a venue in the area pays, the date goes there. For the two people, the coffee costs nothing to organise; for the bar, it is a table taken at coffee time.",
    m_r1: 'One featured venue per area wins the date.', m_r2: 'With no featured venue, the date goes to an unfeatured bar.', m_r3: 'Nobody pays per visit.',
    s_ej: 'Simulator with example bars', s_zona: 'Area',
    q_etq: 'Team', q_p: 'Three people, one hackathon weekend in Madrid.',
    w_etq: 'Waitlist', w_t: 'When we open in Madrid, be among the first', w_p: 'Leave your email. It is saved in this browser; there is no server and no mailing yet.',
    w_lab: 'Your email', w_soy: 'I am', w_pro: 'A professional', w_bar: 'I run a bar or restaurant', w_btn: 'Join the list',
    w_ok: "You're on the list. When we open in Madrid, you're near the front.", w_ok2: 'Saved only in this browser.', w_otro: 'Add another email',
    p_1: 'Made by laaabs. at the Claude Community × Nova hackathon, Madrid, 11-13 Dec 2026.', p_2: 'Figures from the Nova dataset (200 professionals, 415 relationships) and their talk. Bars and people are examples.'
  };
  var DYN = {
    es: {
      title: 'Kith · Cafés profesionales a ciegas',
      desc: 'Kith junta a dos profesionales que ganan los dos y les da un café de una hora en un bar de Madrid. Antes no sabes con quién. Sabes por qué. Proyecto de laaabs. en Claude Community × Nova.',
      ogt: 'Kith · No sabrás con quién. Sabrás por qué.', ogd: 'Cafés profesionales a ciegas. La IA junta a dos personas que ganan las dos; el porqué es lo único que sabes hasta el fin del café.',
      porques: [
        'Tú buscas tu primera ronda. Ella ya levantó una y quiere entrar en retail, de donde vienes tú.',
        'Tú quieres montar tu primer equipo de ventas; ella ya lo ha hecho. Ella busca a alguien que sepa de producto, como tú.',
        'Ella busca socio técnico; tú lo eres y quieres entender cómo se vende a empresas.'],
      aceptado: 'Aceptado. Os vemos el jueves. Mesa para dos.', ahora: 'Aún no hay café para ti. Buscamos a alguien que gane tanto como tú.', aceptar: 'Aceptar el café', aceptadoBtn: 'Aceptado',
      dist: ['4,2 m', '2,8 m', '1,4 m', 'Aquí'],
      avisos: ['Está a 4 metros. Gira un poco a la izquierda.', 'A 2,8 metros. Sigue recto.', 'A 1,4 metros. Casi: mira a tu alrededor.', 'Está aquí. Dile hola.'],
      pasos: ['Dar un paso', 'Dar un paso', 'Dar un paso', 'Volver a empezar'],
      finOk: 'Fin del café. Ya os conocéis.', finRev: 'Revelado', rolEj: 'Directora de producto · Empresa de ejemplo',
      destacado: 'destacado', sinDest: 'sin destacar',
      resDest: function (b) { return 'Cita en ' + b + '. Paga por salir destacado.'; },
      resLibre: function (b) { return 'Cita en ' + b + '. Ningún local paga en esta zona.'; },
      eVacio: 'Escribe tu correo para apuntarte.', eArroba: 'A ese correo le falta la arroba. Revísalo y vuelve a probar.', eForma: 'Ese correo no parece completo. Revísalo y vuelve a probar.'
    },
    en: {
      title: 'Kith · Blind professional coffees',
      desc: 'Kith pairs two professionals who both gain and gives them an hour-long coffee at a bar in Madrid. You will not know who. You will know why. A laaabs. project at Claude Community × Nova.',
      ogt: "Kith · You won't know who. You'll know why.", ogd: "Blind professional coffees. An AI pairs two people who both gain; the why is all you know until the coffee's done.",
      porques: [
        "You're after your first round. She already raised one and wants into retail, where you come from.",
        "You want to build your first sales team; she already has. She's looking for someone who knows product, like you.",
        "She's looking for a technical partner; you are one, and you want to understand how to sell to companies."],
      aceptado: "Accepted. See you Thursday. Table for two.", ahora: "No coffee yet. We're finding someone who gains as much as you do.", aceptar: 'Accept the coffee', aceptadoBtn: 'Accepted',
      dist: ['4.2 m', '2.8 m', '1.4 m', 'Here'],
      avisos: ["They're 4 metres away. Turn slightly left.", "2.8 metres. Keep going straight.", "1.4 metres. Almost: look around.", "They're here. Say hello."],
      pasos: ['Take a step', 'Take a step', 'Take a step', 'Start again'],
      finOk: "Coffee's done. You know each other now.", finRev: 'Revealed', rolEj: 'Head of product · Example company',
      destacado: 'featured', sinDest: 'not featured',
      resDest: function (b) { return 'Coffee at ' + b + '. It pays to be featured.'; },
      resLibre: function (b) { return 'Coffee at ' + b + '. No venue pays in this area.'; },
      eVacio: 'Enter your email to join the list.', eArroba: "That email is missing an @. Check it and try again.", eForma: "That email doesn't look complete. Check it and try again."
    }
  };
  var lang = 'es';
  var ES = {};
  $$('[data-i18n]').forEach(function (el) { ES[el.getAttribute('data-i18n')] = el.innerHTML; });
  $$('[data-i18n-aria]').forEach(function (el) { ES['aria:' + el.getAttribute('data-i18n-aria')] = el.getAttribute('aria-label'); });
  var EN_ARIA = { menu: 'Menu', ficha_aria: 'Project sheet', s_zona: 'Area' };
  function D() { return DYN[lang]; }
  function setMeta(sel, attr, v) { var m = $(sel); if (m) m.setAttribute(attr, v); }

  function setLang(l) {
    lang = l;
    document.documentElement.lang = l;
    $$('[data-i18n]').forEach(function (el) {
      var k = el.getAttribute('data-i18n');
      var v = l === 'en' ? EN[k] : ES[k];
      if (v !== undefined) el.innerHTML = v;
    });
    $$('[data-i18n-aria]').forEach(function (el) {
      var k = el.getAttribute('data-i18n-aria');
      el.setAttribute('aria-label', l === 'en' ? EN_ARIA[k] : ES['aria:' + k]);
    });
    $$('[data-al-en]').forEach(function (el) {
      if (!el.dataset.alEs) el.dataset.alEs = el.getAttribute('aria-label');
      el.setAttribute('aria-label', l === 'en' ? el.dataset.alEn : el.dataset.alEs);
    });
    $$('.idioma button').forEach(function (b) { b.setAttribute('aria-pressed', String(b.dataset.lang === l)); });
    document.title = D().title;
    setMeta('meta[name="description"]', 'content', D().desc);
    setMeta('meta[property="og:title"]', 'content', D().ogt);
    setMeta('meta[property="og:description"]', 'content', D().ogd);
    setMeta('meta[property="og:locale"]', 'content', l === 'en' ? 'en_GB' : 'es_ES');
    $('#email').placeholder = l === 'en' ? 'name@company.com' : 'nombre@empresa.com';
    store.set('kith-c-lang', l);
    refreshDemos();
    startHero();
    renderBares();
    if (emailErr) validate(true);
  }
  $$('.idioma button').forEach(function (b) { b.addEventListener('click', function () { setLang(b.dataset.lang); }); });

  /* ---------------- Cabecera ---------------- */
  var burger = $('.cab__burger'), menu = $('#menu');
  burger.addEventListener('click', function () {
    var abierto = menu.classList.toggle('is-abierto');
    burger.setAttribute('aria-expanded', String(abierto));
  });
  $$('#menu a').forEach(function (a) { a.addEventListener('click', function () { menu.classList.remove('is-abierto'); burger.setAttribute('aria-expanded', 'false'); }); });
  document.addEventListener('keydown', function (e) { if (e.key === 'Escape' && menu.classList.contains('is-abierto')) { menu.classList.remove('is-abierto'); burger.setAttribute('aria-expanded', 'false'); burger.focus(); } });

  /* ---------------- Entradas y scroll-spy ---------------- */
  var vistos = $$('.rv, #cifras, #equipo');
  function revela() {
    var vh = window.innerHeight || 800;
    vistos = vistos.filter(function (el) {
      var r = el.getBoundingClientRect();
      if (r.top < vh * 0.92 && r.bottom > 0) { el.classList.add('is-in', 'is-visto'); return false; }
      return true;
    });
    if (!vistos.length) { window.removeEventListener('scroll', revela); window.removeEventListener('resize', revela); }
  }
  window.addEventListener('scroll', revela, { passive: true });
  window.addEventListener('resize', revela);
  revela();
  var secs = ['enlaces', 'como', 'datos', 'negocio', 'equipo', 'lista'].map(function (id) { return document.getElementById(id); });
  if ('IntersectionObserver' in window) {
    var spy = new IntersectionObserver(function (es) {
      es.forEach(function (e) {
        if (!e.isIntersecting) return;
        $$('#menu a').forEach(function (a) { a.classList.toggle('is-actual', a.getAttribute('href') === '#' + e.target.id); });
      });
    }, { rootMargin: '-45% 0px -50% 0px' });
    secs.forEach(function (s) { spy.observe(s); });
  }

  /* ---------------- Hero: el porqué se escribe y se revela ---------------- */
  var heroTimer = null, heroIdx = 0;
  function startHero() {
    clearTimeout(heroTimer);
    var wrap = $('#heroPorque'), txt = $('#heroPorqueTxt');
    var frase = D().porques[heroIdx % 3];
    wrap.classList.remove('is-revelado');
    if (reduce) { txt.textContent = frase; wrap.classList.add('is-revelado'); return; }
    var i = 0; txt.textContent = '';
    (function tic() {
      i++; txt.textContent = frase.slice(0, i);
      if (i < frase.length) { heroTimer = setTimeout(tic, 22); }
      else { heroTimer = setTimeout(function () { wrap.classList.add('is-revelado'); heroTimer = setTimeout(function () { heroIdx++; startHero(); }, 4200); }, 700); }
    })();
  }

  /* ---------------- Flujo ---------------- */
  var flujo = $('#flujo'), pasos = $$('.paso', flujo), actual = 0;
  function activar(i) {
    actual = i;
    pasos.forEach(function (p, k) {
      p.classList.toggle('is-activo', k === i);
      p.classList.toggle('is-hecho', k < i);
      $('.paso__nodo', p).setAttribute('aria-expanded', String(k === i));
    });
    flujo.style.setProperty('--p', String(i / (pasos.length - 1)));
  }
  var hover = window.matchMedia('(hover: hover) and (min-width: 900px)').matches;
  pasos.forEach(function (p, i) {
    var b = $('.paso__nodo', p);
    b.addEventListener('click', function () { activar(i); });
    if (hover) b.addEventListener('mouseenter', function () { activar(i); });
    b.addEventListener('keydown', function (e) {
      var d = { ArrowRight: 1, ArrowDown: 1, ArrowLeft: -1, ArrowUp: -1 }[e.key];
      if (!d) return;
      var n = Math.max(0, Math.min(pasos.length - 1, i + d));
      e.preventDefault(); $('.paso__nodo', pasos[n]).focus(); activar(n);
    });
  });
  activar(0);

  /* Demo 1: chips */
  $$('.vis--q .kt-chip').forEach(function (c) { c.addEventListener('click', function () { c.setAttribute('aria-pressed', String(c.getAttribute('aria-pressed') !== 'true')); }); });

  /* Demo 3: aceptar */
  var aceptado = null;
  $('#aceptar').addEventListener('click', function () { aceptado = true; refreshDemos(); });
  $('#ahora').addEventListener('click', function () { aceptado = false; refreshDemos(); });

  /* Demo 4: buscar */
  var dpaso = 0, giros = [-28, -14, -6, 0];
  $('#paso').addEventListener('click', function () { dpaso = (dpaso + 1) % 4; refreshDemos(); });

  /* Demo 5: fin del café */
  var sim = $('#simula'), fin = $('#fin'), revelado = false;
  sim.addEventListener('change', function () { if (!sim.checked) revelado = false; refreshDemos(); });
  fin.addEventListener('click', function () { if (fin.getAttribute('aria-disabled') === 'true' || revelado) return; revelado = true; refreshDemos(); });

  function refreshDemos() {
    var d = D();
    var est = $('#citaEstado'), ok = $('#aceptar');
    est.textContent = aceptado === true ? d.aceptado : aceptado === false ? d.ahora : '';
    ok.textContent = aceptado === true ? d.aceptadoBtn : d.aceptar;
    ok.setAttribute('aria-pressed', String(aceptado === true));
    $('#dist').textContent = d.dist[dpaso];
    $('#distAviso').textContent = d.avisos[dpaso];
    $('#pasoTxt').textContent = d.pasos[dpaso];
    $('#flecha').style.transform = 'rotate(' + giros[dpaso] + 'deg)';
    var lock = !sim.checked;
    fin.setAttribute('aria-disabled', String(lock));
    fin.textContent = revelado ? d.finRev : (lang === 'en' ? EN.f_btn : ES.f_btn);
    $('#finPorque').classList.toggle('is-revelado', revelado);
    $('#reveal').hidden = !revelado;
    var av = $('#finAviso');
    av.classList.toggle('kt-aviso--ok', revelado);
    av.textContent = revelado ? d.finOk : (lang === 'en' ? EN.f_bloq : ES.f_bloq);
    if (!lock && !revelado) av.textContent = lang === 'en' ? 'Unlocked. Press the button.' : 'Abierto. Pulsa el botón.';
  }

  /* ---------------- Matrices de datos ---------------- */
  $$('.cifra-f').forEach(function (li) {
    var n = +li.dataset.n, t = +li.dataset.total, m = $('.matriz', li), f = document.createDocumentFragment();
    for (var i = 0; i < t; i++) { var d = document.createElement('i'); if (i < n) { d.className = 'on'; d.style.setProperty('--i', i); } f.appendChild(d); }
    m.appendChild(f);
    li.setAttribute('aria-label', n + ' / ' + t);
  });

  /* ---------------- Simulador de negocio ---------------- */
  var ZONAS = [
    { bares: ['Bar Faro', 'Café Hilo', 'Taberna Seis'], dest: 0 },
    { bares: ['Cervecería Norte', 'Café Alba', 'Bodega Tres'], dest: -1 },
    { bares: ['Taberna Nube', 'Bar Ocho', 'Café Patio'], dest: 0 }
  ];
  var zona = 0;
  function renderBares() {
    var z = ZONAS[zona], ul = $('#bares'), d = D();
    ul.innerHTML = '';
    z.bares.forEach(function (n, i) {
      var li = document.createElement('li');
      li.className = 'bar' + (i === z.dest ? ' es-destacado' : '');
      li.style.setProperty('--i', i);
      li.innerHTML = '<span class="bar__p" aria-hidden="true"></span><span class="bar__n"></span><span class="bar__e"></span>';
      $('.bar__n', li).textContent = n;
      $('.bar__e', li).textContent = i === z.dest ? d.destacado : d.sinDest;
      ul.appendChild(li);
    });
    var elegido = z.dest >= 0 ? z.bares[z.dest] : z.bares[1];
    $('#resultado').textContent = z.dest >= 0 ? d.resDest(elegido) : d.resLibre(elegido);
  }
  $$('#simNeg [data-z]').forEach(function (b) {
    b.addEventListener('click', function () {
      zona = +b.dataset.z;
      $$('#simNeg [data-z]').forEach(function (o) { o.setAttribute('aria-pressed', String(o === b)); });
      renderBares();
    });
  });

  /* ---------------- Lista de espera ---------------- */
  var form = $('#form'), email = $('#email'), err = $('#emailError'), okBox = $('#ok'), emailErr = false;
  function lista() { try { return JSON.parse(store.get('kith-lista-espera') || '[]'); } catch (e) { return []; } }
  function validate(quiet) {
    var v = email.value.trim(), msg = '';
    if (!v) msg = D().eVacio;
    else if (v.indexOf('@') < 0) msg = D().eArroba;
    else if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(v)) msg = D().eForma;
    emailErr = !!msg;
    err.hidden = !msg; err.textContent = msg;
    if (msg) email.setAttribute('aria-invalid', 'true'); else email.removeAttribute('aria-invalid');
    return !msg;
  }
  email.addEventListener('input', function () { if (emailErr) validate(); });
  form.addEventListener('submit', function (e) {
    e.preventDefault();
    if (!validate()) { email.focus(); return; }
    var l = lista(), v = email.value.trim().toLowerCase();
    if (!l.some(function (x) { return x.email === v; })) {
      l.push({ email: v, rol: form.elements.rol.value, fecha: new Date().toISOString() });
      store.set('kith-lista-espera', JSON.stringify(l));
    }
    mostrarOk(true);
  });
  function mostrarOk(foco) {
    form.hidden = true; okBox.hidden = false;
    if (foco) okBox.focus();
  }
  $('#otro').addEventListener('click', function () {
    okBox.hidden = true; form.hidden = false; form.reset(); emailErr = false; err.hidden = true; email.focus();
  });
  if (lista().length) mostrarOk(false);

  /* ---------------- Arranque ---------------- */
  var guardado = store.get('kith-c-lang');
  var inicial = guardado === 'en' ? 'en' : 'es';
  if (inicial === 'en') setLang('en'); else { renderBares(); refreshDemos(); startHero(); }
})();
