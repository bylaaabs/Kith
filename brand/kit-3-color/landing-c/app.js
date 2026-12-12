/* Kith, landing c. Sin dependencias. */
(function () {
  "use strict";

  var doc = document;
  doc.documentElement.classList.add("js");
  var reducido = window.matchMedia("(prefers-reduced-motion: reduce)");
  var CLAVE_IDIOMA = "kith-kit3-idioma";
  var CLAVE_ESPERA = "kith-kit3-c-espera";
  var lang = "es";

  function $(s, r) { return (r || doc).querySelector(s); }
  function $$(s, r) { return Array.prototype.slice.call((r || doc).querySelectorAll(s)); }
  function t(o) { return o[lang]; }
  function guardar(k, v) { try { localStorage.setItem(k, v); } catch (e) { /* sin almacenamiento */ } }
  function leer(k) { try { return localStorage.getItem(k); } catch (e) { return null; } }
  function borrar(k) { try { localStorage.removeItem(k); } catch (e) { /* sin almacenamiento */ } }

  /* ── Caras de Poso (coordenadas sobre un fondo de taza de radio 10) ── */
  var CARAS = [
    { ojos: '<path d="M-3.6 -2.6v1.8M3.6 -2.6v1.8"/>', boca: '<path d="M-3.8 2.2q3.8 3.4 7.6 0"/>' },
    { ojos: '<path d="M-5 -1.7h2.8M3.6 -2.6v1.8"/>', boca: '<path d="M-3.2 2.4q3.2 2.8 6.4 0"/>' },
    { ojos: '<circle cx="-3.6" cy="-1.4" r="2.2"/><circle cx="3.6" cy="-1.4" r="2.2"/><path d="M-1.4 -1.4h2.8"/>', boca: '<path d="M-2.2 3.6h4.4"/>' },
    { ojos: '<path d="M-3.6 -2.6v1.8M3.6 -2.6v1.8"/>', boca: '<circle cx="0" cy="3.4" r="1.4"/>' },
    { ojos: '<path d="M-5.2 -4.8q1.6 -1.3 3.2 0M2 -4.8q1.6 -1.3 3.2 0M-3.6 -2v1.4M3.6 -2v1.4"/>', boca: '<path d="M-4.2 1.8q4.2 4 8.4 0"/>' }
  ];
  function pintarCara(g, i) {
    var c = CARAS[i % CARAS.length];
    g.innerHTML = '<g class="ojos">' + c.ojos + "</g>" + c.boca;
  }
  function parpadear(g) {
    var o = $(".ojos", g);
    if (!o || reducido.matches || !o.animate) return;
    o.animate([{ transform: "scaleY(1)" }, { transform: "scaleY(0.1)", offset: 0.35 }, { transform: "scaleY(1)" }], { duration: 200, easing: "ease-in-out" });
  }
  /* Taza pequeña con cara visible (equipo y revelado) */
  function tazaMini(i) {
    return '<circle cx="60" cy="60" r="53" fill="none" stroke="#2A120A" stroke-width="4"/>' +
      '<path d="M95 60H105" stroke="#2A120A" stroke-width="11" stroke-linecap="round" fill="none"/>' +
      '<circle cx="60" cy="60" r="36" fill="#FFFFFF" stroke="#2A120A" stroke-width="6"/>' +
      '<g class="cara" transform="translate(60 61) scale(2.5)" fill="none" stroke="#FF5A1F" stroke-width="1.5" stroke-linecap="round">' +
      '<g class="ojos">' + CARAS[i].ojos + "</g>" + CARAS[i].boca + "</g>";
  }

  /* ── Textos: mapa de cada idioma ── */
  var T = {
    titulo: { es: "Kith: cafés profesionales a ciegas", en: "Kith: blind professional coffees" },
    desc: {
      es: "Kith junta a dos profesionales que pueden ayudarse y les reserva un café en un bar. No sabrás con quién. Sabrás por qué. Proyecto del equipo laaabs. en el hackathon Claude Community × Nova.",
      en: "Kith pairs two professionals who can help each other and books them a coffee at a bar. You won't know who. You'll know why. A project by team laaabs. at the Claude Community × Nova hackathon."
    },
    ogdesc: { es: "No sabrás con quién. Sabrás por qué. Un café de una hora con alguien que puede ayudarte, y al revés.", en: "You won't know who. You'll know why. An hour of coffee with someone who can help you, and the other way round." },
    heroFin: { es: "Fin del café", en: "Coffee's done" },
    heroOtro: { es: "Otro café", en: "Another coffee" },
    heroEspera: { es: "13:00 · 1 h 00 min", en: "13:00 · 1 h 00 min" },
    heroFinal: { es: "14:00 · ahora sí, esta es Marta (ejemplo)", en: "14:00 · now you know: this is Marta (sample)" },
    errVacio: { es: "Escribe tu correo para apuntarte.", en: "Type your email to sign up." },
    errFormato: { es: "Ese correo no está completo. Revisa lo que va después de la @.", en: "That email isn't complete. Check what comes after the @." },
    ok: { es: "Estás en la lista. Guardado en este navegador.", en: "You're on the list. Saved in this browser." },
    abrir: { es: "Abrir menú", en: "Open menu" },
    cerrar: { es: "Cerrar menú", en: "Close menu" }
  };

  /* ── Idioma ── */
  function aplicarIdioma(l) {
    lang = l;
    doc.documentElement.lang = l;
    $$("[data-en]").forEach(function (el) {
      if (el.dataset.es === undefined) el.dataset.es = el.innerHTML;
      el.innerHTML = l === "en" ? el.getAttribute("data-en") : el.dataset.es;
    });
    $$("[data-en-aria]").forEach(function (el) {
      if (el.dataset.esAria === undefined) el.dataset.esAria = el.getAttribute("aria-label") || "";
      el.setAttribute("aria-label", l === "en" ? el.getAttribute("data-en-aria") : el.dataset.esAria);
    });
    $$("[data-en-ph]").forEach(function (el) {
      if (el.dataset.esPh === undefined) el.dataset.esPh = el.getAttribute("placeholder") || "";
      el.setAttribute("placeholder", l === "en" ? el.getAttribute("data-en-ph") : el.dataset.esPh);
    });
    doc.title = t(T.titulo);
    var m = $('meta[name="description"]'); if (m) m.setAttribute("content", t(T.desc));
    var og = $('meta[property="og:title"]'); if (og) og.setAttribute("content", t(T.titulo));
    var od = $('meta[property="og:description"]'); if (od) od.setAttribute("content", t(T.ogdesc));
    var ol = $('meta[property="og:locale"]'); if (ol) ol.setAttribute("content", l === "en" ? "en_GB" : "es_ES");
    $$(".idioma button").forEach(function (b) { b.setAttribute("aria-pressed", String(b.dataset.lang === l)); });
    var bg = $("#burger"); if (bg) bg.setAttribute("aria-label", t(bg.getAttribute("aria-expanded") === "true" ? T.cerrar : T.abrir));
    pintarHeroTextos();
    pintarFlujo();
    pintarDatos();
    pintarNegocio();
    mostrarEstadoForm();
    guardar(CLAVE_IDIOMA, l);
  }

  /* ── Menú móvil y scroll-spy ── */
  var burger = $("#burger"), menu = $("#menu");
  function cerrarMenu() { menu.classList.remove("abierto"); burger.setAttribute("aria-expanded", "false"); burger.setAttribute("aria-label", t(T.abrir)); }
  burger.addEventListener("click", function () {
    var abierto = menu.classList.toggle("abierto");
    burger.setAttribute("aria-expanded", String(abierto));
    burger.setAttribute("aria-label", t(abierto ? T.cerrar : T.abrir));
  });
  $$("#menu a").forEach(function (a) { a.addEventListener("click", cerrarMenu); });
  doc.addEventListener("keydown", function (e) { if (e.key === "Escape" && menu.classList.contains("abierto")) { cerrarMenu(); burger.focus(); } });

  var enlacesNav = $$("#menu a:not(.cab__cta)");
  var secciones = enlacesNav.map(function (a) { return doc.getElementById(a.getAttribute("href").slice(1)); });
  function spy() {
    var y = window.scrollY + 140, actual = -1;
    secciones.forEach(function (s, i) { if (s && s.offsetTop <= y) actual = i; });
    var fin = window.innerHeight + window.scrollY >= doc.body.scrollHeight - 4;
    if (fin) actual = enlacesNav.length - 1;
    var lista = doc.getElementById("lista");
    if (lista && lista.offsetTop <= y && !fin) actual = -1;
    enlacesNav.forEach(function (a, i) { if (i === actual) a.classList.add("activo"); else a.classList.remove("activo"); });
  }
  window.addEventListener("scroll", spy, { passive: true });

  /* ── Revelar al hacer scroll ── */
  var rv = $$(".rv");
  if ("IntersectionObserver" in window) {
    var io = new IntersectionObserver(function (es) {
      es.forEach(function (e) { if (e.isIntersecting) { e.target.classList.add("in"); io.unobserve(e.target); } });
    }, { threshold: 0.08 });
    rv.forEach(function (el) { io.observe(el); });
  } else { rv.forEach(function (el) { el.classList.add("in"); }); }

  /* ── Portada: Poso se bebe el café ── */
  var cafe = $("#heroCafe"), cara = $("#heroCara"), heroBtn = $("#heroBtn"), heroNota = $("#heroNota");
  var estado = "lleno", caraIdx = 0, animCafe = null, ocupado = false;
  var SORBOS = [
    { transform: "scale(1)", easing: "cubic-bezier(0.55, 0, 0.35, 1)" },
    { transform: "scale(0.74)", offset: 0.22 },
    { transform: "scale(0.74)", offset: 0.4, easing: "cubic-bezier(0.55, 0, 0.35, 1)" },
    { transform: "scale(0.42)", offset: 0.62 },
    { transform: "scale(0.42)", offset: 0.78, easing: "cubic-bezier(0.55, 0, 0.35, 1)" },
    { transform: "scale(0)" }
  ];
  function pintarHeroTextos() {
    heroBtn.textContent = t(estado === "lleno" ? T.heroFin : T.heroOtro);
    heroNota.textContent = t(estado === "lleno" ? T.heroEspera : T.heroFinal);
    heroBtn.setAttribute("aria-label", heroBtn.textContent);
  }
  function beber() {
    if (ocupado || estado !== "lleno") return;
    ocupado = true;
    var fin = function () {
      cafe.style.transform = "scale(0)";
      pintarCara(cara, caraIdx);
      cara.classList.add("visible");
      if (!reducido.matches && cara.animate) {
        cara.animate([{ opacity: 0, transform: "translate(60px, 61px) scale(1.5)" }, { opacity: 1, transform: "translate(60px, 61px) scale(2.2)" }], { duration: 600, easing: "cubic-bezier(0.34, 1.56, 0.64, 1)" });
        setTimeout(function () { parpadear(cara); }, 900);
        setTimeout(function () { parpadear(cara); }, 1160);
      }
      estado = "vacio"; ocupado = false; pintarHeroTextos();
    };
    if (reducido.matches || !cafe.animate) { fin(); return; }
    animCafe = cafe.animate(SORBOS, { duration: 3000, fill: "forwards" });
    animCafe.onfinish = fin;
  }
  function rellenar() {
    if (ocupado || estado !== "vacio") return;
    ocupado = true;
    cara.classList.remove("visible");
    caraIdx = (caraIdx + 1) % CARAS.length;
    var fin = function () {
      if (animCafe) animCafe.cancel();
      cafe.style.transform = "scale(1)";
      estado = "lleno"; ocupado = false; pintarHeroTextos();
    };
    if (reducido.matches || !cafe.animate) { fin(); return; }
    var a = cafe.animate([{ transform: "scale(0)" }, { transform: "scale(1)" }], { duration: 700, easing: "cubic-bezier(0.34, 1.56, 0.64, 1)", fill: "forwards" });
    a.onfinish = fin;
  }
  heroBtn.addEventListener("click", function () { if (estado === "lleno") beber(); else rellenar(); });
  setTimeout(function () { if (!reducido.matches) beber(); }, 900);

  /* ── Diagrama de pasos ── */
  var PREGUNTAS = [
    { es: "Qué buscas ahora", en: "What you're looking for now" },
    { es: "En qué puedes ayudar", en: "What you can help with" },
    { es: "Sector", en: "Sector" },
    { es: "Nivel", en: "Level" },
    { es: "Tu reto", en: "Your challenge" },
    { es: "A quién te gustaría conocer", en: "Who you'd like to meet" },
    { es: "Qué te hace contestar a un desconocido", en: "What makes you answer a stranger" }
  ];
  var PASOS = [
    {
      t: { es: "Cuestionario", en: "Questionnaire" },
      p: {
        es: ["Entras con Apple y respondes siete preguntas cortas, basadas en el cuestionario de Nova.", "Es lo único que Kith necesita de ti para saber a quién juntarte."],
        en: ["You sign in with Apple and answer seven short questions, based on Nova's questionnaire.", "It's the only thing Kith needs from you to know who to pair you with."]
      },
      v: function () {
        return '<ul class="preg">' + PREGUNTAS.map(function (q, i) { return '<li style="--n:' + i + '"><span>' + (i + 1) + "</span>" + t(q) + "</li>"; }).join("") + "</ul>";
      }
    },
    {
      t: { es: "Claude empareja", en: "Claude pairs" },
      p: {
        es: ["Claude junta a dos personas que ganan las dos: cada una puede ayudar en lo que busca la otra, y las dos coinciden en disponibilidad.", "Crea la cita solo: día, hora y bar."],
        en: ["Claude pairs two people who both win: each can help with what the other is looking for, and their availability overlaps.", "It sets up the coffee by itself: day, time and bar."]
      },
      v: function () {
        return '<div class="lente"><svg viewBox="0 0 300 160" role="img" aria-label="' + t({ es: "Dos círculos que se solapan: ganáis las dos", en: "Two overlapping circles: you both win" }) + '">' +
          '<defs><clipPath id="cl"><circle cx="108" cy="80" r="62"/></clipPath></defs>' +
          '<circle cx="108" cy="80" r="62" fill="#fff" stroke="#2A120A" stroke-width="3"/>' +
          '<circle cx="192" cy="80" r="62" fill="#fff" stroke="#2A120A" stroke-width="3"/>' +
          '<circle cx="192" cy="80" r="62" fill="#FF5A1F" clip-path="url(#cl)"/>' +
          '<circle cx="192" cy="80" r="62" fill="none" stroke="#2A120A" stroke-width="3"/>' +
          '<text x="68" y="84" font-family="Onest,sans-serif" font-size="13" font-weight="600" fill="#2A120A" text-anchor="middle">' + t({ es: "Tú", en: "You" }) + "</text>" +
          '<text x="232" y="84" font-family="Onest,sans-serif" font-size="13" font-weight="600" fill="#2A120A" text-anchor="middle">' + t({ es: "Otra", en: "Them" }) + "</text>" +
          '<text x="150" y="84" font-family="Onest,sans-serif" font-size="12" font-weight="700" fill="#2A120A" text-anchor="middle">' + t({ es: "ganáis", en: "both" }) + "</text>" +
          "</svg><p class=\"cita\">" + t({ es: "Jue 9:30 · Café Lumbre (ejemplo)", en: "Thu 9:30 · Café Lumbre (sample)" }) + "</p></div>";
      }
    },
    {
      t: { es: "Bar destacado", en: "Featured bar" },
      p: {
        es: ["Antes de la cita no sabes nada de la otra persona: ni nombre, ni foto, ni empresa, ni cargo. Solo una frase breve de por qué os ha juntado.", "Aceptas o no. Si en la zona hay un local que paga por destacar, la cita va a ese."],
        en: ["Before the coffee you know nothing about the other person: no name, no photo, no company, no title. Just one short line on why you were paired.", "You accept or you don't. If a bar in the area pays to be featured, the coffee goes there."]
      },
      v: function () {
        return '<div class="lente"><svg viewBox="0 0 300 170" role="img" aria-label="' + t({ es: "Tres bares de ejemplo, uno destacado", en: "Three sample bars, one featured" }) + '">' +
          '<path d="M0 110C60 90 110 140 170 118S260 80 300 100" fill="none" stroke="#F0D6C8" stroke-width="12" stroke-linecap="round"/>' +
          '<circle cx="64" cy="58" r="14" fill="#fff" stroke="#2A120A" stroke-width="3"/>' +
          '<circle cx="236" cy="132" r="14" fill="#fff" stroke="#2A120A" stroke-width="3"/>' +
          '<circle cx="150" cy="76" r="22" fill="none" stroke="#FF5A1F" stroke-width="3" stroke-dasharray="4 5"/>' +
          '<circle cx="150" cy="76" r="14" fill="#FF5A1F" stroke="#2A120A" stroke-width="3"/>' +
          '<text x="150" y="116" font-family="Martian Mono,monospace" font-size="10" fill="#2A120A" text-anchor="middle">Café Lumbre</text></svg>' +
          "<p class=\"cita\">" + t({ es: "Bar destacado, de ejemplo", en: "Featured bar, sample" }) + "</p></div>";
      }
    },
    {
      t: { es: "Buscar", en: "Find" },
      p: {
        es: ["En el bar os encontráis acercando los móviles: flecha y distancia, como Buscar de Apple.", "Esa pequeña incomodidad de buscaros forma parte del café."],
        en: ["At the bar you find each other by bringing your phones close: an arrow and a distance, like Apple's Find My.", "That small awkwardness of looking for each other is part of the coffee."]
      },
      v: function () {
        return '<div class="brujula"><svg viewBox="0 0 120 120" aria-hidden="true"><circle cx="60" cy="60" r="54" fill="#fff" stroke="#2A120A" stroke-width="4"/>' +
          '<g class="brujula__flecha"><path d="M60 22 80 70 60 60 40 70Z" fill="#FF5A1F" stroke="#2A120A" stroke-width="4" stroke-linejoin="round"/></g></svg>' +
          '<p class="brujula__d" id="dist">24 m</p><p class="brujula__t">' + t({ es: "Un poco a tu derecha", en: "Slightly to your right" }) + "</p></div>";
      },
      after: function () {
        var d = $("#dist"), n = 24;
        if (!d || reducido.matches) return;
        var iv = setInterval(function () {
          if (!doc.body.contains(d)) { clearInterval(iv); return; }
          n = n <= 4 ? 24 : n - 4;
          d.textContent = n + " m";
        }, 900);
      }
    },
    {
      t: { es: "Fin del café", en: "Coffee's done" },
      p: {
        es: ["Al acabar el café, mínimo una hora y solo si los dos fuisteis, pulsas Fin del café.", "Ahí se revela todo de la otra persona. La conexión solo existe si os habéis visto en persona."],
        en: ["When the coffee is over, after at least an hour and only if you both showed up, you tap Coffee's done.", "That's when everything about the other person is revealed. The connection only exists if you met in person."]
      },
      v: function () {
        return '<div class="rev"><svg class="rev__cara" viewBox="0 0 120 120" aria-hidden="true">' + tazaMini(0) + '</svg>' +
          '<div class="rev__ficha"><p class="rev__quien"><span class="rev__tapa">' + t({ es: "Ahora sí: esta es Marta.", en: "Now you know: this is Marta." }) + '</span><small class="rev__tapa">' + t({ es: "Perfil de ejemplo, inventado.", en: "Sample profile, invented." }) + "</small></p></div></div>";
      }
    }
  ];
  var pasoActual = 0, autoFlujo = true, timerFlujo = null;
  var flujo = $("#flujo"), panel = $("#panel");
  function pintarFlujo() {
    var p = PASOS[pasoActual];
    panel.innerHTML = '<div class="panel__anim"><p class="panel__paso">' + t({ es: "Paso ", en: "Step " }) + (pasoActual + 1) + t({ es: " de 5", en: " of 5" }) +
      '</p><h3 class="panel__t">' + t(p.t) + "</h3>" + p.p[lang].map(function (x) { return '<p class="panel__txt">' + x + "</p>"; }).join("") +
      '</div><div class="vis">' + p.v() + "</div>";
    panel.setAttribute("aria-labelledby", "n" + pasoActual);
    $$(".nodo", flujo).forEach(function (n, i) {
      n.setAttribute("aria-selected", String(i === pasoActual));
      n.tabIndex = i === pasoActual ? 0 : -1;
      n.classList.toggle("hecho", i <= pasoActual);
      n.setAttribute("aria-label", (i + 1) + ". " + t(PASOS[i].t));
    });
    if (p.after) p.after();
  }
  function irPaso(i, manual) {
    if (manual) { autoFlujo = false; clearInterval(timerFlujo); }
    pasoActual = i;
    pintarFlujo();
  }
  $$(".nodo", flujo).forEach(function (n) {
    var i = Number(n.dataset.i);
    n.addEventListener("click", function () { irPaso(i, true); });
    n.addEventListener("mouseenter", function () { if (window.matchMedia("(hover: hover)").matches && pasoActual !== i) irPaso(i, true); });
    n.addEventListener("keydown", function (e) {
      var d = e.key === "ArrowRight" || e.key === "ArrowDown" ? 1 : e.key === "ArrowLeft" || e.key === "ArrowUp" ? -1 : 0;
      if (e.key === "Home") d = -99; if (e.key === "End") d = 99;
      if (!d) return;
      e.preventDefault();
      var j = Math.max(0, Math.min(4, d === -99 ? 0 : d === 99 ? 4 : pasoActual + d));
      irPaso(j, true);
      $("#n" + j).focus();
    });
  });
  function arrancarAuto() {
    if (reducido.matches) return;
    timerFlujo = setInterval(function () { if (autoFlujo) irPaso((pasoActual + 1) % 5, false); }, 5200);
  }
  if ("IntersectionObserver" in window) {
    var visto = false;
    new IntersectionObserver(function (es, o) {
      if (es[0].isIntersecting && !visto) { visto = true; arrancarAuto(); o.disconnect(); }
    }, { threshold: 0.5 }).observe(flujo);
  }

  /* ── Datos del dataset de Nova ── */
  var CIFRAS = [
    { n: 63, base: 200, f: { es: "se sienten incómodos haciendo networking.", en: "feel uncomfortable networking." }, c: { es: "Incómodos con el networking", en: "Uncomfortable networking" } },
    { n: 291, base: 415, f: { es: "de las relaciones son débiles.", en: "of the relationships are weak." }, c: { es: "Relaciones débiles", en: "Weak relationships" } },
    { n: 196, base: 415, f: { es: "relaciones en las que la persona no se atrevería a pedir ayuda.", en: "relationships where the person wouldn't dare ask for help." }, c: { es: "No se atreven a pedir ayuda", en: "Wouldn't dare ask for help" } },
    { n: 40, base: 200, f: { es: "piden algo cara a cara cuando describen su herramienta ideal.", en: "ask for something face to face when they describe their ideal tool." }, c: { es: "Piden algo cara a cara", en: "Want something face to face" } },
    { n: 91, base: 200, f: { es: "reciben a menudo o casi siempre mensajes que parecen escritos con IA.", en: "often or almost always get messages that look written by AI." }, c: { es: "Mensajes que parecen de IA", en: "Messages that look like AI" } },
    { n: 63, base: 200, extra: 20, f: { es: "dicen que el canal más útil son los antiguos compañeros.", en: "say the most useful channel is former colleagues." }, c: { es: "Canal más útil", en: "Most useful channel" } }
  ];
  var cifraActual = 0;
  var lista = $("#datosLista"), puntos = $("#puntos");
  function pintarDatos() {
    lista.innerHTML = CIFRAS.map(function (c, i) {
      return '<button type="button" class="k-chip" data-i="' + i + '" aria-pressed="' + (i === cifraActual) + '"><b>' + c.n + "/" + c.base + "</b> " + t(c.c) + "</button>";
    }).join("");
    $$("button", lista).forEach(function (b) { b.addEventListener("click", function () { cifraActual = Number(b.dataset.i); pintarDatos(); }); });
    var c = CIFRAS[cifraActual];
    $("#datosCifra").innerHTML = c.n + "<small>" + t({ es: "de ", en: "of " }) + c.base + "</small>";
    $("#datosFrase").textContent = t(c.f);
    $("#datosLeyenda").textContent = (c.base === 200 ? t({ es: "Cada punto es un profesional (200).", en: "Each dot is one professional (200)." }) : t({ es: "Cada punto es una relación (415).", en: "Each dot is one relationship (415)." })) +
      (c.extra ? t({ es: " En negro: LinkedIn es el canal más útil para 20.", en: " In black: LinkedIn is the most useful channel for 20." }) : "");
    var cols = c.base === 200 ? 20 : 25;
    var prev = puntos.children.length === c.base;
    if (!prev) {
      puntos.style.setProperty("--c", cols);
      puntos.style.setProperty("--g", c.base === 200 ? "5px" : "3px");
      var h = "";
      for (var i = 0; i < c.base; i++) h += '<i style="--d:' + Math.min(i * 3, 500) + 'ms"></i>';
      puntos.innerHTML = h;
    }
    var pts = puntos.children;
    var go = function () {
      for (var i = 0; i < pts.length; i++) {
        pts[i].className = i < c.n ? "on" : (c.extra && i < c.n + c.extra ? "on2" : "");
      }
    };
    if (prev) go(); else requestAnimationFrame(function () { requestAnimationFrame(go); });
  }

  /* ── Modelo de negocio ── */
  var BARES = [
    { id: "lumbre", n: "Café Lumbre", x: 170, y: 54 },
    { id: "norte", n: "Taberna del Norte", x: 196, y: 134 },
    { id: "alameda", n: "Bar Alameda", x: 120, y: 216 }
  ];
  var A = { x: 36, y: 70 }, B = { x: 324, y: 196 };
  var paga = "ninguno";
  var opc = $("#negOpc");
  function pintarNegocio() {
    var ops = [{ id: "ninguno", n: t({ es: "Ninguno", en: "None" }) }].concat(BARES);
    opc.innerHTML = ops.map(function (o) {
      return '<button type="button" class="k-chip" role="radio" aria-checked="' + (o.id === paga) + '" aria-pressed="' + (o.id === paga) + '" data-id="' + o.id + '">' + o.n + "</button>";
    }).join("");
    $$("button", opc).forEach(function (b) { b.removeAttribute("aria-pressed"); b.addEventListener("click", function () { paga = b.dataset.id; pintarNegocio(); }); });
    var res = $("#negRes");
    var bar = BARES.filter(function (b) { return b.id === paga; })[0];
    res.innerHTML = bar
      ? "<strong>" + t({ es: "Mesa reservada en ", en: "Table booked at " }) + bar.n + "</strong>" + t({ es: "Es el local que paga en esta zona, así que la cita va a ese.", en: "It's the bar that pays in this area, so the coffee goes there." })
      : "<strong>" + t({ es: "Un bar cualquiera de la zona", en: "Any bar in the area" }) + "</strong>" + t({ es: "Nadie paga por destacar aquí: la cita se pone en un bar de la zona.", en: "Nobody pays to be featured here: the coffee is set at a bar in the area." });
    $("#mapaBares").innerHTML = BARES.map(function (b) {
      var p = b.id === paga;
      return '<g class="bar' + (p ? " paga" : "") + '" transform="translate(' + b.x + " " + b.y + ')"><circle r="' + (p ? 16 : 11) + '"/><text y="' + (p ? 34 : 29) + '" text-anchor="middle">' + b.n + "</text></g>";
    }).join("");
    $("#mapaRutas").innerHTML = bar
      ? '<path class="ruta" d="M' + A.x + " " + A.y + "Q" + ((A.x + bar.x) / 2) + " " + (A.y + 40) + " " + bar.x + " " + bar.y + '"/><path class="ruta" d="M' + B.x + " " + B.y + "Q" + ((B.x + bar.x) / 2) + " " + (B.y - 40) + " " + bar.x + " " + bar.y + '"/>'
      : "";
  }
  opc.addEventListener("keydown", function (e) {
    var ids = ["ninguno"].concat(BARES.map(function (b) { return b.id; }));
    var i = ids.indexOf(paga), d = e.key === "ArrowRight" || e.key === "ArrowDown" ? 1 : e.key === "ArrowLeft" || e.key === "ArrowUp" ? -1 : 0;
    if (!d) return;
    e.preventDefault();
    paga = ids[(i + d + ids.length) % ids.length];
    pintarNegocio();
    $('button[data-id="' + paga + '"]', opc).focus();
  });

  /* ── Equipo ── */
  $$(".mini").forEach(function (s) { s.innerHTML = tazaMini(Number(s.dataset.cara)); });

  /* ── Lista de espera ── */
  var form = $("#form"), email = $("#email"), aviso = $("#emailAviso"), exito = $("#exito");
  var RX = /^[^\s@]+@[^\s@.]+(\.[^\s@.]+)+$/;
  function mostrarEstadoForm() {
    var g = leer(CLAVE_ESPERA);
    if (g) {
      form.hidden = true; exito.hidden = false;
      $("#exitoTxt").textContent = t(T.ok);
    } else { form.hidden = false; exito.hidden = true; }
    if (aviso.dataset.cod) aviso.textContent = t(T[aviso.dataset.cod]);
  }
  function fallo(cod) {
    aviso.dataset.cod = cod; aviso.textContent = t(T[cod]);
    email.setAttribute("aria-invalid", "true"); email.focus();
  }
  form.addEventListener("submit", function (e) {
    e.preventDefault();
    var v = email.value.trim();
    if (!v) { fallo("errVacio"); return; }
    if (!RX.test(v)) { fallo("errFormato"); return; }
    delete aviso.dataset.cod; aviso.textContent = ""; email.removeAttribute("aria-invalid");
    guardar(CLAVE_ESPERA, v);
    mostrarEstadoForm();
    $("#exitoTxt").focus && $("#exitoTxt").setAttribute("tabindex", "-1");
    $("#exitoTxt").focus();
  });
  email.addEventListener("input", function () {
    if (email.getAttribute("aria-invalid")) { email.removeAttribute("aria-invalid"); delete aviso.dataset.cod; aviso.textContent = ""; }
  });
  $("#otra").addEventListener("click", function () { borrar(CLAVE_ESPERA); email.value = ""; mostrarEstadoForm(); email.focus(); });

  /* ── Arranque ── */
  $$(".idioma button").forEach(function (b) { b.addEventListener("click", function () { aplicarIdioma(b.dataset.lang); }); });
  var guardado = leer(CLAVE_IDIOMA);
  var inicial = guardado === "en" ? "en" : "es";
  aplicarIdioma(inicial);
  spy();
})();
