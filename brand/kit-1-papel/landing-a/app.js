/* Kith, landing A (producto). Sin dependencias. El texto en español vive en el HTML; aquí solo el inglés. */
(function () {
  "use strict";

  var reducido = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  var $ = function (s, r) { return (r || document).querySelector(s); };
  var $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };
  var guardar = function (k, v) { try { localStorage.setItem(k, v); } catch (e) { /* sin almacenamiento */ } };
  var leer = function (k) { try { return localStorage.getItem(k); } catch (e) { return null; } };
  var reflow = function (el) { return el.offsetWidth; };

  /* ---------------- i18n ---------------- */
  var EN = {
    saltar: "Skip to content",
    nav_como: "How it works", nav_bares: "For venues", nav_datos: "Data", nav_faq: "Questions", nav_lista: "Join the list",
    menu: "Open menu", a_inicio: "Kith, home", a_nav: "Main",
    hero_h1: "Coffee with someone you don't know, and a reason to go.",
    hero_sub: "Kith pairs two professionals who can help each other and books them a table in a bar. You won't know who. You'll know why.",
    hero_nota: "iOS app. Starting in Madrid, no date yet.",
    f_label: "Email", f_ph: "you@email.com", f_btn: "Join the list",
    f_ok: "You're on the list. We've kept your email in this browser until Madrid opens.",
    f_otro: "Use another email", f_anotado: "Noted",
    f_vacio: "Type your email to join.",
    f_mal: "That email isn't complete. Check what comes after the @.",
    f_rol: "I am", f_persona: "A professional", f_bar: "I run a bar or restaurant",
    sobre_ej: "Example envelope, written by us.",
    porque_ej: "You want to get into retail. They sold to big chains and need someone in logistics. We paired you because you both win.",
    porque_marca: "Example why",
    sello_t: "Opens after the coffee", sello_t2: "Opens after the coffee",
    c_dia: "Day", c_dia_v: "Thursday", c_hora: "Time", c_sitio: "Place", c_sitio_v: "Example bar", c_con: "With",
    c_nombre: "Elena, example person",
    b_abrir: "Open the envelope", b_cerrar: "Close the envelope", b_fin: "Coffee's done", b_otra: "Start again",
    est_cerrado: "Envelope closed. You can read the why on the window.",
    est_abierto: "Envelope open: Thursday, 18:30, example bar. The name is still covered by the stamp.",
    est_revelado: "Coffee's done. The stamp has split. It was Elena, example person.",
    fi_h: "Seven questions and you're in.",
    fi_p1: "You sign in with Apple and fill in a short form, based on Nova's. No profile to build, no photo to upload.",
    fi_p2: "With your answers, Claude knows what you're after, where you can help and what would make you answer a stranger.",
    fi_titulo: "Sign-up form",
    q1: "What you're after now", r1: "Getting into retail",
    q2: "Where you can help", r2: "Sales to big chains",
    q3: "Your sector", r3: "Food and drink",
    q4: "Your level", r4: "Director",
    q5: "Your challenge", r5: "Closing my first big client",
    q6: "Who you'd like to meet", r6: "Someone in logistics",
    q7: "What makes you answer a stranger", r7: "That it's specific and short",
    fi_nota: "Example answers, written by us.",
    ti_h: "Claude pairs you and the coffee books itself.",
    ti_p1: "It pairs you when you both win: each can help with what the other is after, and your schedules match. Then it creates the coffee: day, time and bar.",
    ti_p2: "Bars and restaurants pay to be featured as the meeting place, not per visit. If a venue in your area pays, the coffee goes there.",
    ti_cta: "I want my venue featured",
    ti_titulo: "Coffee for two", ti_dest: "Example featured bar", ti_con: "Who with: you'll know when the coffee's over.",
    ti_otra: "Another example coffee",
    t_dia0: "Thursday", t_dia1: "Tuesday", t_dia2: "Friday",
    br_h: "At the bar you find each other by holding your phones out.",
    br_p1: "An arrow and a distance, like Apple's Find My. The small awkwardness of looking for each other is part of the coffee.",
    br_p2: "Before the coffee you know nothing about the other person. At the bar, only how far away they are.",
    br_aria: "Pocket compass with an arrow and a dot: the other person",
    br_av: "They're 12 metres away. Hold your phone out.", br_av2: "That's them. Look up.",
    br_btn: "Bring the phones together", br_aqui: "Here", br_otra: "Start again",
    sv_h: "When the coffee's over, the napkin says who it was.",
    sv_p1: "Once at least an hour has passed, and only if you both went, the Coffee's done button appears.",
    sv_p2: "Then everything about the other person is revealed: name, photo, company and title. The connection only exists if you've met in person.",
    sv_p3: "If one of you doesn't come, nothing is revealed. No thread, no list of contacts, no guilt.",
    sv_antes: "Name, photo, company and title: covered until the coffee's done.",
    sv_cargo: "Head of logistics at an example company.",
    sv_hilo: "You've met, so you can write to each other now.",
    sv_otra: "Fold the napkin",
    est_serv: "Coffee's done. It was Elena, example person, head of logistics at an example company.",
    est_serv0: "Napkin folded again. Name, photo, company and title are covered.",
    da_h: "Why a coffee and not another message.",
    da1: "91 of 200 professionals often get messages that look written by AI.",
    da2: "291 of the 415 relationships are weak, and in 196 the person wouldn't dare ask for help.",
    da3: "Someone who is recommended is about 13 times more likely to be hired.",
    na: "Nova dataset: 200 professionals and 415 relationships. They said it happens “often” or “almost always”.",
    nb: "Nova dataset, the same 200 professionals and 415 relationships.",
    nc: "Nova talk. In it they add that 95% of the people Nova's clients hire don't come from published job ads.",
    fq_h: "What we'd ask too.",
    q_1: "Why can't I see who it is beforehand?", a_1: "Because with no title or company in front of you, you show up to talk, not to size someone up. You know why we paired you and that's enough to sit down.",
    q_2: "What if I say not now?", a_2: "Nothing happens. The other person isn't told, and there's no guilt or “are you sure?”. We look for another coffee.",
    q_3: "What does Claude actually do?", a_3: "It reads the forms, pairs two people who both win and checks that your schedules match. Then it creates the coffee: day, time and bar. You see people and tables, not models.",
    q_4: "How long is a coffee, and what if one of us doesn't go?", a_4: "At least an hour. It only counts if you both went: if one doesn't show, nothing is revealed and no thread opens.",
    q_5: "Where and when can I use it?", a_5: "It's a native iOS app for professional use. We're starting in Madrid and there's no date yet: the waiting list is how you'll find out.",
    q_6: "What do you do with my email?", a_6: "For now, nothing: this page keeps it in your own browser and doesn't send it anywhere.",
    li_h: "Book your first coffee.",
    li_p: "We'll write when Madrid opens. If you run a bar or restaurant, tell us too.",
    li_titulo: "Booking sheet",
    pie_1: "Prototype from the Claude Community × Nova hackathon, Madrid, 11 to 13 December 2026. Team laaabs.",
    pie_2: "The people, bars and answers shown on this page are examples. Private repo during the hackathon.",
    pie_marca: "Brand guide", pie_mesa: "Serve another coffee",
    meta_title: "Kith: coffee with someone you don't know, and a reason to go",
    meta_desc: "Kith pairs two professionals who can help each other and books them a table in a bar. You won't know who. You'll know why. iOS app, waiting list open."
  };
  var ES = {};
  var lang = "es";
  var t = function (k) { return lang === "en" && EN[k] != null ? EN[k] : (ES[k] != null ? ES[k] : k); };

  function capturarES() {
    $$("[data-i]").forEach(function (el) { if (ES[el.dataset.i] == null) ES[el.dataset.i] = el.innerHTML; });
    $$("[data-i-attr]").forEach(function (el) {
      el.dataset.iAttr.split(";").forEach(function (p) { var par = p.split(":"); if (ES[par[1]] == null) ES[par[1]] = el.getAttribute(par[0]); });
    });
    ES.meta_title = document.title;
    ES.meta_desc = $('meta[name="description"]').content;
    ES.f_vacio = "Escribe tu correo para apuntarte.";
    ES.f_mal = "Ese correo no está completo. Revisa lo que va después de la @.";
    ES.b_cerrar = "Cerrar el sobre"; ES.b_otra = "Empezar de nuevo";
    ES.est_cerrado = "Sobre cerrado. El porqué se lee en la ventanilla.";
    ES.est_abierto = "Sobre abierto: jueves, 18:30, bar de ejemplo. El nombre sigue tapado por el sello.";
    ES.est_revelado = "Fin del café. El sello se ha partido. Era Elena, persona de ejemplo.";
    ES.t_dia1 = "Martes"; ES.t_dia2 = "Viernes";
    ES.br_av2 = "Es esa persona. Levanta la vista."; ES.br_aqui = "Aquí"; ES.br_otra = "Empezar de nuevo";
    ES.est_serv = "Fin del café. Era Elena, persona de ejemplo, directora de logística de una empresa de ejemplo.";
    ES.est_serv0 = "Servilleta doblada otra vez. Nombre, foto, empresa y cargo siguen tapados.";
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
    $('meta[property="og:title"]').content = t("meta_title");
    var og = $('meta[property="og:locale"]'); if (og) og.content = lang === "en" ? "en_GB" : "es_ES";
    $$(".idioma__op").forEach(function (b) { b.setAttribute("aria-pressed", String(b.dataset.lang === lang)); });
    $$(".js-espera .espera__msg").forEach(function (m) { if (m.dataset.k) m.textContent = t(m.dataset.k); });
    ["a", "b", "c"].forEach(function (x) { $("#ref-" + x).setAttribute("aria-label", (lang === "en" ? "Note " : "Nota ") + x); });
    ticketTexto(); sobreBotones(); brujulaTexto();
    guardar("kith.lang", lang);
  }

  /* ---------------- Cabecera ---------------- */
  var menuBtn = $("#menuBtn"), nav = $("#nav");
  function cerrarMenu() { nav.classList.remove("is-abierto"); menuBtn.setAttribute("aria-expanded", "false"); }
  menuBtn.addEventListener("click", function () {
    var abierto = nav.classList.toggle("is-abierto"); menuBtn.setAttribute("aria-expanded", String(abierto));
  });
  nav.addEventListener("click", function (e) { if (e.target.closest("a")) cerrarMenu(); });
  document.addEventListener("keydown", function (e) { if (e.key === "Escape") cerrarMenu(); });
  $$(".idioma__op").forEach(function (b) { b.addEventListener("click", function () { aplicarLang(b.dataset.lang); }); });

  /* ---------------- 1. El sobre ---------------- */
  var sobre = $("#sobre"), carta = $("#carta"), nombre = $("#nombre");
  var btnAbrir = $("#btnAbrir"), btnFin = $("#btnFin"), estado = $("#sobreEstado");
  var selloB = $(".sello__mitad--b");

  function sobreBotones() {
    var e = sobre.dataset.estado;
    btnAbrir.textContent = t(e === "cerrado" ? "b_abrir" : e === "abierto" ? "b_cerrar" : "b_otra");
    btnFin.disabled = e !== "abierto";
  }
  function sobreIr(e) {
    sobre.dataset.estado = e;
    carta.setAttribute("aria-hidden", String(e === "cerrado"));
    if (e === "revelado") { selloB.setAttribute("aria-hidden", "true"); }
    sobreBotones();
    estado.textContent = t("est_" + e);
  }
  btnAbrir.addEventListener("click", function () {
    var e = sobre.dataset.estado;
    if (e === "cerrado") { sobreIr("abierto"); return; }
    nombre.hidden = true; nombre.classList.remove("is-fin");
    sobreIr("cerrado");
  });
  btnFin.addEventListener("click", function () {
    nombre.hidden = false; reflow(nombre);
    sobreIr("revelado");
  });

  /* ---------------- 3. Ticket ---------------- */
  var CITAS = [["t_dia0", "18:30"], ["t_dia1", "09:00"], ["t_dia2", "13:30"]];
  var citaN = 0, ticket = $("#ticket");
  function ticketTexto() { $("#tDia").textContent = t(CITAS[citaN][0]); $("#tHora").textContent = CITAS[citaN][1]; $("#tDia").dataset.i = CITAS[citaN][0]; }
  $("#btnTicket").addEventListener("click", function () {
    citaN = (citaN + 1) % CITAS.length; ticketTexto();
    ticket.classList.remove("is-nuevo"); reflow(ticket); ticket.classList.add("is-nuevo");
  });

  /* ---------------- 4. Brújula ---------------- */
  var bF = $("#bFlecha"), bP = $("#bPunto"), bD = $("#bDist"), bU = $("#bUni"), bA = $("#bAviso"), bBtn = $("#btnBrujula");
  var PASOS = [[12, -52, 96], [9, -36, 72], [6, -20, 48], [4, -9, 32], [2, -3, 16], [0, 0, 0]];
  var bTemps = [], bFin = false;
  function brujulaPon(i) {
    var p = PASOS[i];
    bF.style.transform = "rotate(" + p[1] + "deg)";
    bP.style.transform = "rotate(" + p[1] + "deg) translateY(" + (-p[2]) + "px)";
    var aqui = p[0] === 0;
    bD.textContent = aqui ? t("br_aqui") : p[0]; bU.hidden = aqui;
    bA.dataset.i = aqui ? "br_av2" : "br_av"; bA.textContent = aqui ? t("br_av2") : t("br_av");
    bFin = aqui;
  }
  function brujulaTexto() { brujulaPon(bFin ? PASOS.length - 1 : 0); bBtn.textContent = t(bFin ? "br_otra" : "br_btn"); bBtn.dataset.i = bFin ? "br_otra" : "br_btn"; }
  bBtn.addEventListener("click", function () {
    bTemps.forEach(clearTimeout); bTemps = [];
    if (bFin) { brujulaPon(0); bBtn.textContent = t("br_btn"); bBtn.dataset.i = "br_btn"; return; }
    if (reducido) { brujulaPon(PASOS.length - 1); bBtn.textContent = t("br_otra"); bBtn.dataset.i = "br_otra"; return; }
    bBtn.disabled = true;
    PASOS.forEach(function (_, i) {
      bTemps.push(setTimeout(function () {
        brujulaPon(i);
        if (i === PASOS.length - 1) { bBtn.disabled = false; bBtn.textContent = t("br_otra"); bBtn.dataset.i = "br_otra"; }
      }, i * 640));
    });
  });

  /* ---------------- 5. Servilleta ---------------- */
  var serv = $("#servilleta-obj"), svD = $("#svDespues"), svA = $(".servilleta__antes"), btnServ = $("#btnServ"), btnServR = $("#btnServReset"), svE = $("#servEstado");
  btnServ.addEventListener("click", function () {
    svA.hidden = true; svD.hidden = false; reflow(svD);
    serv.classList.add("is-fin"); serv.dataset.estado = "firmada";
    btnServ.hidden = true; btnServR.hidden = false; svE.textContent = t("est_serv");
    btnServR.focus();
  });
  btnServR.addEventListener("click", function () {
    serv.classList.remove("is-fin"); serv.dataset.estado = "doblada";
    svD.hidden = true; svA.hidden = false; btnServR.hidden = true; btnServ.hidden = false; svE.textContent = t("est_serv0");
    btnServ.focus();
  });

  /* ---------------- Pie: servir otro café (el vapor sube de nuevo) ---------------- */
  $("#mesa").addEventListener("click", function () {
    $$(".vapor").forEach(function (v) { v.style.animation = "none"; reflow(v.parentNode.parentNode); v.style.animation = ""; });
  });

  /* ---------------- Rol desde "Quiero que mi local salga" ---------------- */
  $$("[data-rol]").forEach(function (a) {
    a.addEventListener("click", function () { var r = $('input[name="rol"][value="' + a.dataset.rol + '"]'); if (r) r.checked = true; });
  });

  /* ---------------- Lista de espera ---------------- */
  var CLAVE = "kith.lista-espera";
  var forms = $$(".js-espera");
  var reCorreo = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
  function lista() { try { return JSON.parse(leer(CLAVE) || "[]"); } catch (e) { return []; } }
  function hecho(on) { forms.forEach(function (f) { f.classList.toggle("is-hecho", on); $(".espera__ok", f).hidden = !on; }); }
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
      l.push({ correo: v.toLowerCase(), rol: rolEl ? rolEl.value : "persona", fecha: new Date().toISOString() });
      guardar(CLAVE, JSON.stringify(l));
      hecho(true);
      var ok = $(".espera__ok", f); ok.setAttribute("tabindex", "-1"); ok.focus({ preventScroll: true });
    });
  });
  $$(".js-espera-reset").forEach(function (b) {
    b.addEventListener("click", function () {
      var f = b.closest("form");
      hecho(false); forms.forEach(function (x) { $(".campo", x).value = ""; error(x, ""); });
      $(".campo", f).focus();
    });
  });

  /* ---------------- Arranque ---------------- */
  capturarES();
  var guardado = leer("kith.lang"), param = /[?&]lang=(en|es)/.exec(location.search);
  aplicarLang(param ? param[1] : (guardado === "en" ? "en" : "es"));
  sobreBotones();
  if (lista().length) hecho(true);
})();
