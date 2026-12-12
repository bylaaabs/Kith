/* Kith · landing A. Sin dependencias. El texto en español vive en el HTML; aquí solo el inglés. */
(function () {
  "use strict";

  var reducido = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  var $ = function (s, r) { return (r || document).querySelector(s); };
  var $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };
  var guardar = function (k, v) { try { localStorage.setItem(k, v); } catch (e) { /* sin almacenamiento */ } };
  var leer = function (k) { try { return localStorage.getItem(k); } catch (e) { return null; } };

  /* ---------------- i18n ---------------- */
  var EN = {
    saltar: "Skip to content",
    nav_como: "How it works", nav_regla: "The rule", nav_bares: "For venues", nav_faq: "Questions", nav_lista: "Join the list",
    menu: "Open menu",
    hero_eyebrow: "Blind professional coffees · iOS app",
    hero_h1: "You won't know who.<br><em>You'll know why.</em>",
    hero_sub: "A blind coffee with someone who can help you, and whom you can help back. We book you a table in a bar. When it's over, and only if you both showed up, you find out who it was.",
    hero_nota: "iPhone only. Starting in Madrid. No date yet.",
    f_label: "Email", f_ph: "you@email.com", f_btn: "Join the list",
    f_ok: "You're on the list. We've kept your email in this browser until Madrid opens.",
    f_otro: "Use another email",
    f_vacio: "Type your email to join.",
    f_mal: "That email isn't complete. Check what comes after the @.",
    f_rol: "I am", f_persona: "A professional", f_bar: "I run a bar or restaurant",
    ctl_aria: "App scenes", ctl_pausa: "Pause or play the demo",
    ctl_1: "The why", ctl_2: "The coffee", ctl_3: "Find", ctl_4: "Coffee's done",
    pr_h: "Why a coffee and not another message",
    pr_1: "get messages that look written by AI, often or almost always.",
    pr_2: "feel uncomfortable networking.",
    pr_3: "ask for something face to face when they describe their ideal tool.",
    pr_fuente: "Nova dataset: 200 professionals and 415 relationships.",
    co_eyebrow: "How it works",
    co_h: "Five steps, and you do the first one in two minutes.",
    p1_t: "You sign in with Apple and answer seven questions.",
    p1_d: "What you're after now, where you can help, your sector, your level, your challenge, who you'd like to meet and what would make you answer a stranger.",
    p2_t: "Claude pairs two people who both win. You only get the why.",
    p2_d: "Each can help with what the other is after, and your schedules match. No name, no photo, no company, no title: one sentence, the way someone who knows you both would say it. You accept, or you say not now.",
    p3_t: "The coffee books itself: day, time and bar.",
    p3_d: "If there's a featured venue in your area, we book you there. The day before we remind you of the time and, if you can't make it, we look for another day.",
    p4_t: "At the bar, you find each other by holding your phones out.",
    p4_d: "An arrow and a distance, like Apple's Find My. The small awkwardness of finding someone you don't know is part of the coffee.",
    p5_t: "When you're done, “coffee's done”. That's when you find out who it was.",
    p5_d: "At least an hour after you start and only if you both showed up. Then name, photo, company and title appear, and a thread stays between you.",
    rg_eyebrow: "The rule",
    rg_h: "The connection only exists if you've met.",
    rg_p: "No collecting contacts. If one of you doesn't show, there's no reveal and no thread, and nobody owes anybody anything. If you both turn up, there's one more person you could actually write to.",
    rg_r1: "At least one hour before you can press “coffee's done”.",
    rg_r2: "Nothing is revealed unless you both went.",
    rg_r3: "Saying not now costs the same as saying yes.",
    rg_dato: "of the relationships in Nova's dataset are weak, and in 196 the person wouldn't dare ask for help. A coffee is the shortest way to fix that.",
    rg_aria: "What happens if", rg_si: "You both showed up", rg_no: "One didn't come",
    mesa_t: "Two cups facing each other with a thread between them",
    mesa_si: "Thread open", mesa_no: "No reveal, no thread",
    mesa_pie_si: "Coffee's done: name, photo, company and title appear. You can write to each other.",
    mesa_pie_no: "If one of you doesn't come, nothing is revealed. No thread, no list of contacts, no guilt.",
    ba_eyebrow: "For bars and restaurants",
    ba_h: "Make it happen at your place.",
    ba_p: "Two people who want to talk for an hour, unhurried, at your table. You pay to be featured as the meeting place, not per visit.",
    ba_l1: "If a venue in your area pays, the coffee goes there.",
    ba_l2: "You pay to be featured, not per visit.",
    ba_l3: "We're starting in Madrid. Tell us where you are and we'll write when your area opens.",
    ba_cta: "Add my venue",
    ba_aria: "Area", ba_con: "Featured venue", ba_sin: "No featured venue",
    mapa_t: "Example map with two people and three bars, one of them featured",
    ma_tag: "Featured", ma_con: "Example bar. The coffee goes here.",
    ma_tag2: "Halfway", ma_sin: "With no paying venue, we pick a place halfway.",
    ma_aviso: "Example map and bars, not real venues.",
    ge_h: "Someone who is recommended is hired about 13 times more often.",
    ge_p: "And 95% of the people Nova's clients hire don't come from a published job ad. They come from people you actually know. Kith is a table for meeting the next one.",
    fq_h: "What we'd ask too.",
    q1: "Why can't I see who it is beforehand?", a1: "Because with no title or company in front of you, you show up to talk, not to size someone up. You know why we paired you and that's enough to sit down.",
    q2: "What if I say not now?", a2: "Nothing happens. The other person isn't told, there's no guilt and no “are you sure?”. We look for another coffee.",
    q3: "What does Claude actually do?", a3: "It reads the questionnaires, pairs two people who both win and checks that your schedules match. Then it books the coffee: day, time and bar. The product talks about people and tables, not models.",
    q4: "How long is a coffee, and what if one of us doesn't go?", a4: "At least an hour. It only counts if you both went; if one doesn't show, nothing is revealed and no thread opens.",
    q5: "Where and when can I use it?", a5: "It's a native iOS app for professional use. We're starting in Madrid and there's no date yet: the waiting list is how you'll find out.",
    q6: "What do you do with my email?", a6: "For now, nothing: this page keeps it in your own browser and doesn't send anything anywhere.",
    li_eyebrow: "Waiting list", li_h: "Book the first coffee.",
    li_p: "We'll write when Madrid opens. You, or your venue.",
    pie_1: "Prototype from the Claude Community × Nova hackathon, Madrid, 11 to 13 December 2026. Team laaabs.",
    pie_2: "The people, bars and data shown on the screens are examples.",
    s_alta_tag: "Question 3 of 7", s_alta_q: "What are you after now?",
    s_alta_c1: "A first round", s_alta_c2: "A technical partner", s_alta_c3: "B2B clients", s_alta_c4: "A mentor", s_alta_c5: "Hiring",
    s_alta_ap: "Signed in with Apple", s_alta_btn: "Next",
    s_p_tag: "Coffee for Tuesday 15",
    s_p_q: "You're after someone who has raised a first round. This person has, and now needs someone who knows how to sell to companies.",
    s_p_o1: "Name", s_p_o2: "Photo", s_p_o3: "Company", s_p_o4: "Title",
    s_p_ok: "Accept the coffee", s_p_no: "Not now",
    s_c_ok: "Coffee accepted. See you on Tuesday.",
    s_c_dest: "Featured", s_c_bar: "Example Alameda Café", s_c_dir: "Example bar · example street, 12",
    s_c_d1: "Day", s_c_v1: "Tuesday 15", s_c_d2: "Time",
    s_c_nota: "We've booked you a table. If you can't make it, tell us before 9 pm on Monday and we'll find another day.",
    s_b_tag: "At the bar", s_b_av: "They're 12 metres away. Hold your phone out.", s_b_av2: "That's them. Look up.", s_b_aqui: "Here",
    s_r_tag: "1 h 04 min have passed",
    s_r_nom: "Marta (example)", s_r_car: "Example title and company",
    s_r_q: "You're after someone who has raised a first round. This person has.",
    s_r_fin: "Coffee's done",
    s_r_hilo: "You've met, so you can write to each other now.",
    a_inicio: "Kith, home", a_nav: "Main", a_e1: "Questionnaire", a_e2: "Proposal", a_e3: "The coffee", a_e4: "Find", a_e5: "Coffee's done",
    meta_title: "Kith · A blind coffee with someone you both win with",
    meta_desc: "Kith pairs two professionals who can help each other and books them a table in a bar. You won't know who. You'll know why. iOS app, waiting list open."
  };
  var ES = {};
  var lang = "es";

  function t(k) { return lang === "en" && EN[k] != null ? EN[k] : (ES[k] != null ? ES[k] : k); }

  function capturarES() {
    $$("[data-i]").forEach(function (el) { if (ES[el.dataset.i] == null) ES[el.dataset.i] = el.innerHTML; });
    $$("[data-i-attr]").forEach(function (el) {
      el.dataset.iAttr.split(";").forEach(function (p) {
        var par = p.split(":"); if (ES[par[1]] == null) ES[par[1]] = el.getAttribute(par[0]);
      });
    });
    ES.meta_title = document.title;
    ES.meta_desc = $('meta[name="description"]').content;
    ES.f_vacio = "Escribe tu correo para apuntarte.";
    ES.f_mal = "Ese correo no está completo. Revisa lo que va después de la @.";
    ES.mesa_pie_no = "Si uno de los dos no viene, no se revela nada. Ni hilo, ni lista de contactos, ni culpa.";
    ES.s_b_av2 = "Es esa persona. Levanta la vista."; ES.s_b_aqui = "Aquí";
    ES.menu = ES.menu || "Abrir menú";
    ES.ctl_aria = "Escenas de la app"; ES.ctl_pausa = "Pausar o reanudar la demo";
  }

  function aplicarLang(l) {
    lang = l === "en" ? "en" : "es";
    document.documentElement.lang = lang;
    $$("[data-i]").forEach(function (el) { el.innerHTML = t(el.dataset.i); });
    $$("[data-i-attr]").forEach(function (el) {
      el.dataset.iAttr.split(";").forEach(function (p) { var par = p.split(":"); el.setAttribute(par[0], t(par[1])); });
    });
    document.title = t("meta_title");
    $('meta[name="description"]').content = t("meta_desc");
    var og = $('meta[property="og:locale"]'); if (og) og.content = lang === "en" ? "en_GB" : "es_ES";
    $$(".idioma__op").forEach(function (b) { b.setAttribute("aria-pressed", String(b.dataset.lang === lang)); });
    actualizarPieMesa();
    $$(".js-espera .espera__msg").forEach(function (m) { if (m.dataset.k) m.textContent = t(m.dataset.k); });
    guardar("kith.lang", lang);
  }

  /* ---------------- Cabecera ---------------- */
  var cab = $("#cabecera");
  function enScroll() { cab.classList.toggle("is-scroll", window.scrollY > 8); }
  window.addEventListener("scroll", enScroll, { passive: true }); enScroll();

  var menuBtn = $("#menuBtn"), nav = $("#nav");
  function cerrarMenu() { nav.classList.remove("is-abierto"); menuBtn.setAttribute("aria-expanded", "false"); }
  menuBtn.addEventListener("click", function () {
    var abierto = nav.classList.toggle("is-abierto"); menuBtn.setAttribute("aria-expanded", String(abierto));
  });
  nav.addEventListener("click", function (e) { if (e.target.closest("a")) cerrarMenu(); });
  document.addEventListener("keydown", function (e) { if (e.key === "Escape") cerrarMenu(); });
  $$(".idioma__op").forEach(function (b) { b.addEventListener("click", function () { aplicarLang(b.dataset.lang); }); });

  /* ---------------- Teléfono ---------------- */
  var DURACION = { alta: 5200, porque: 5200, cita: 4600, buscar: 5200, revelado: 7400 };
  var tpl = $("#tpl-telefono");

  function montarTelefono(host, opts) {
    host.appendChild(tpl.content.cloneNode(true));
    var escenas = {};
    $$(".esc", host).forEach(function (s) {
      escenas[s.dataset.escena] = s;
      Array.prototype.forEach.call(s.children, function (c, i) { c.style.setProperty("--i", i); });
    });
    var temporizadores = [];
    var actual = null;
    function limpiar() { temporizadores.forEach(clearTimeout); temporizadores = []; }
    function en(ms, fn) { temporizadores.push(setTimeout(fn, ms)); }

    function efectos(nombre, el) {
      if (nombre === "buscar") {
        var dist = $(".js-dist", el), uni = $(".js-uni", el), av = $(".js-aviso", el), rad = $(".radar__flecha", el);
        var sec = [[12, -52], [9, -36], [6, -20], [4, -9], [2, -3], [0, 0]];
        el.classList.remove("is-cerca");
        dist.textContent = "12"; uni.hidden = false; rad.style.setProperty("--ang", "-52deg");
        av.dataset.i = "s_b_av"; av.innerHTML = t("s_b_av");
        if (reducido) return;
        sec.forEach(function (p, i) {
          en(900 + i * 620, function () {
            rad.style.setProperty("--ang", p[1] + "deg");
            if (p[0] === 0) {
              dist.textContent = t("s_b_aqui"); dist.dataset.aqui = "1"; uni.hidden = true;
              av.dataset.i = "s_b_av2"; av.innerHTML = t("s_b_av2"); el.classList.add("is-cerca");
            } else { dist.textContent = p[0]; delete dist.dataset.aqui; }
          });
        });
      }
      if (nombre === "revelado") {
        el.classList.remove("is-fin");
        if (reducido) { el.classList.add("is-fin"); return; }
        en(2600, function () { el.classList.add("is-fin"); });
      }
    }

    function mostrar(nombre) {
      if (!escenas[nombre]) return;
      limpiar();
      Object.keys(escenas).forEach(function (k) { escenas[k].classList.toggle("is-on", k === nombre); escenas[k].setAttribute("aria-hidden", String(k !== nombre)); });
      actual = nombre;
      efectos(nombre, escenas[nombre]);
      host.dataset.escena = nombre;
    }
    return { mostrar: mostrar, actual: function () { return actual; } };
  }

  /* Hero: bucle automático, pausable */
  var heroEl = $("#telefonoHero"), hero = montarTelefono(heroEl);
  var ORDEN = ["porque", "cita", "buscar", "revelado"];
  var zona = heroEl.parentNode, pausaBtn = $("#pausaHero");
  var tabs = $$(".control__pasos button", zona);
  var timer = null, inicioEscena = 0, restante = 0, pausado = reducido, visible = true, manual = false;

  function marcarTab(nombre) {
    tabs.forEach(function (b) { b.setAttribute("aria-selected", String(b.dataset.escena === nombre)); b.tabIndex = b.dataset.escena === nombre ? 0 : -1; });
  }
  function programar(ms) {
    clearTimeout(timer); restante = ms; inicioEscena = Date.now();
    timer = setTimeout(siguiente, ms);
  }
  function irA(nombre, auto) {
    hero.mostrar(nombre); marcarTab(nombre);
    zona.style.setProperty("--dur", DURACION[nombre] + "ms");
    if (auto) programar(DURACION[nombre]);
  }
  function siguiente() {
    var i = ORDEN.indexOf(hero.actual());
    irA(ORDEN[(i + 1) % ORDEN.length], true);
  }
  function estado() {
    var corre = !pausado && visible && !document.hidden;
    heroEl.dataset.corriendo = corre ? "1" : "0";
    if (corre && !timer) programar(restante || DURACION[hero.actual()]);
    if (!corre && timer) { clearTimeout(timer); timer = null; restante = Math.max(300, restante - (Date.now() - inicioEscena)); }
  }

  pausaBtn.setAttribute("aria-pressed", String(pausado));
  pausaBtn.addEventListener("click", function () {
    pausado = !pausado; pausaBtn.setAttribute("aria-pressed", String(pausado));
    if (!pausado) { restante = restante || DURACION[hero.actual()]; }
    estado();
  });
  tabs.forEach(function (b) {
    b.addEventListener("click", function () {
      irA(b.dataset.escena, false);
      clearTimeout(timer); timer = null; restante = DURACION[b.dataset.escena];
      /* al elegir a mano se queda en esa escena; el botón de play sigue el bucle desde ahí */
      pausado = true; pausaBtn.setAttribute("aria-pressed", "true"); estado();
    });
    b.addEventListener("keydown", function (e) {
      var i = tabs.indexOf(b), n = e.key === "ArrowRight" ? i + 1 : e.key === "ArrowLeft" ? i - 1 : null;
      if (n === null) return; e.preventDefault(); var d = tabs[(n + tabs.length) % tabs.length]; d.focus(); d.click();
    });
  });
  if ("IntersectionObserver" in window) {
    new IntersectionObserver(function (es) { visible = es[0].isIntersecting; estado(); }, { threshold: 0.2 }).observe(heroEl);
  }
  document.addEventListener("visibilitychange", estado);
  irA("porque", false); restante = DURACION.porque; estado();

  /* Pasos: teléfono manual, guiado por scroll en escritorio */
  var pasosTel = montarTelefono($("#telefonoPasos"));
  var pasos = $$(".paso");
  function activarPaso(li) {
    pasos.forEach(function (p) { var on = p === li; p.classList.toggle("is-activo", on); $(".paso__btn", p).setAttribute("aria-pressed", String(on)); });
    pasosTel.mostrar(li.dataset.escena);
  }
  pasos.forEach(function (li) { $(".paso__btn", li).addEventListener("click", function () { activarPaso(li); }); });
  activarPaso(pasos[0]);
  if ("IntersectionObserver" in window) {
    var io = new IntersectionObserver(function (es) {
      if (!window.matchMedia("(min-width: 1020px)").matches) return;
      es.forEach(function (e) { if (e.isIntersecting && !li_igual(e.target)) activarPaso(e.target); });
    }, { rootMargin: "-42% 0px -50% 0px" });
    pasos.forEach(function (p) { io.observe(p); });
  }
  function li_igual(li) { return li.classList.contains("is-activo"); }

  /* ---------------- La regla ---------------- */
  var mesa = $("#mesaRegla");
  function actualizarPieMesa() { $("#mesaPie").textContent = t(mesa.dataset.estado === "si" ? "mesa_pie_si" : "mesa_pie_no"); }
  $$("[data-vistos]").forEach(function (b) {
    b.addEventListener("click", function () {
      mesa.dataset.estado = b.dataset.vistos;
      $$("[data-vistos]").forEach(function (x) { x.setAttribute("aria-pressed", String(x === b)); });
      actualizarPieMesa();
    });
  });

  /* ---------------- Bares ---------------- */
  var mapa = $("#mapa");
  $$("[data-zona]").forEach(function (b) {
    b.addEventListener("click", function () {
      mapa.dataset.zona = b.dataset.zona;
      $$("[data-zona]", b.parentNode).forEach(function (x) { x.setAttribute("aria-pressed", String(x === b)); });
    });
  });
  $$("[data-rol]").forEach(function (a) {
    a.addEventListener("click", function () { var r = $('input[name="rol"][value="' + a.dataset.rol + '"]'); if (r) r.checked = true; });
  });

  /* ---------------- Lista de espera ---------------- */
  var CLAVE = "kith.lista-espera";
  var forms = $$(".js-espera");
  var reCorreo = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
  function lista() { try { return JSON.parse(leer(CLAVE) || "[]"); } catch (e) { return []; } }
  function hecho(on) {
    forms.forEach(function (f) {
      f.classList.toggle("is-hecho", on); $(".espera__ok", f).hidden = !on;
    });
  }
  function error(f, clave) {
    var m = $(".espera__msg", f), c = $(".campo", f);
    m.dataset.k = clave || ""; m.textContent = clave ? t(clave) : "";
    if (clave) { c.setAttribute("aria-invalid", "true"); c.focus(); } else { c.removeAttribute("aria-invalid"); }
  }
  forms.forEach(function (f) {
    var campo = $(".campo", f);
    campo.addEventListener("input", function () { if (campo.getAttribute("aria-invalid")) error(f, ""); });
    f.addEventListener("submit", function (e) {
      e.preventDefault();
      var v = campo.value.trim();
      if (!v) return error(f, "f_vacio");
      if (!reCorreo.test(v)) return error(f, "f_mal");
      error(f, "");
      var rolEl = $('input[name="rol"]:checked');
      var l = lista().filter(function (x) { return x.correo !== v.toLowerCase(); });
      l.push({ correo: v.toLowerCase(), rol: rolEl && f.classList.contains("espera--lista") ? rolEl.value : (rolEl ? rolEl.value : "persona"), fecha: new Date().toISOString() });
      guardar(CLAVE, JSON.stringify(l));
      hecho(true);
      var ok = $(".espera__ok", f); if (ok) { ok.setAttribute("tabindex", "-1"); ok.focus({ preventScroll: true }); }
    });
  });
  $$(".js-espera-reset").forEach(function (b) {
    b.addEventListener("click", function () {
      hecho(false); forms.forEach(function (f) { $(".campo", f).value = ""; error(f, ""); });
      var c = $(".campo", b.closest("form")); if (c) c.focus();
    });
  });

  /* ---------------- Entradas al hacer scroll ---------------- */
  var objetivos = $$(".hero__texto > *, .problema__rejilla > *, .como__cabecera, .regla__texto > *, .regla__demo, .bares__mapa, .bares__texto > *, .gente__fila > *, .faq h2, .faq details, .lista__texto > *, .lista .espera");
  objetivos.forEach(function (el, i) { el.classList.add("rv"); });
  if ("IntersectionObserver" in window && !reducido) {
    var ro = new IntersectionObserver(function (es) {
      es.forEach(function (e) {
        if (!e.isIntersecting) return;
        var sib = Array.prototype.indexOf.call(e.target.parentNode.children, e.target);
        e.target.style.setProperty("--i", Math.min(sib, 8));
        e.target.classList.add("is-visto"); ro.unobserve(e.target);
      });
    }, { threshold: 0.12 });
    objetivos.forEach(function (el) { ro.observe(el); });
  } else { objetivos.forEach(function (el) { el.classList.add("is-visto"); }); }

  /* ---------------- Arranque ---------------- */
  capturarES();
  var guardado = leer("kith.lang"), param = /[?&]lang=(en|es)/.exec(location.search);
  aplicarLang(param ? param[1] : (guardado === "en" ? "en" : "es"));
  if (lista().length) hecho(true);
})();
