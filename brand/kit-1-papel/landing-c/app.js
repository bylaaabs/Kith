/* Kith, landing C (hub). Sin dependencias. */
(function () {
  "use strict";
  var doc = document, root = doc.documentElement;
  root.classList.add("js");
  var reduce = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  var $ = function (s, c) { return (c || doc).querySelector(s); };
  var $$ = function (s, c) { return Array.prototype.slice.call((c || doc).querySelectorAll(s)); };
  var lang = "es";
  try { lang = localStorage.getItem("kith-lang") === "en" ? "en" : "es"; } catch (e) {}

  /* ---------- Textos dinámicos ---------- */
  var T = {
    es: {
      etq: "paso", abrir: "Abrir menú", cerrar: "Cerrar menú",
      pasos: [
        { t: "Cuestionario", d: "Entras con Apple y respondes siete preguntas. Es el cuestionario de Nova, adaptado: nada de CV, nada de foto.",
          l: ["Qué buscas ahora", "En qué puedes ayudar", "Sector y nivel", "Tu reto", "A quién te gustaría conocer", "Qué te hace contestar a un desconocido"] },
        { t: "Claude junta a dos", d: "Claude busca a dos personas que ganan las dos: cada una puede ayudar en lo que busca la otra, y coinciden en disponibilidad. Crea la cita solo: día, hora y bar.",
          l: ["Antes de la cita no sabes nada de la otra persona", "Solo recibes una frase: el porqué", "Aceptas o dices ahora no, sin culpa"] },
        { t: "Bar destacado", d: "Los bares y restaurantes pagan por salir destacados como sitio de la cita. Si en tu zona hay un local que paga, el café va a ese.",
          l: ["Publicidad, no comisión por visita", "Bares de ejemplo en esta demo: inventados"] },
        { t: "Buscar", d: "En el bar os encontráis acercando los móviles: una flecha y una distancia, como Buscar de Apple. Esa pequeña incomodidad de buscarse forma parte del café.",
          l: ["Flecha y distancia en tiempo real", "Sin nombre ni foto hasta el final"] },
        { t: "Fin del café", d: "Cuando termináis, mínimo una hora y solo si fuisteis los dos, tocáis fin del café. Ahí se revela todo de la otra persona. La conexión solo existe si os habéis visto.",
          l: ["Mínimo una hora de café", "Los dos tenéis que haber ido", "Si uno no va, no se revela nada"] }
      ],
      q: ["Hacer crecer mi equipo", "Abrir mercado", "Financiación", "Producto", "Ventas", "Contratar"],
      qTit: "Qué buscas ahora", qBtn: "Guardar respuestas", qOk: "Guardadas. Ahora buscamos con quién.", qEtq: "Pregunta 1 de 7",
      porque: "Tú buscas abrir mercado en Alemania. Esta persona lo ha hecho y ahora necesita contratar a su primer comercial.",
      acepta: "Aceptar el café", ahoraNo: "Ahora no", okAcepta: "Café aceptado. Os vemos el martes.", okNo: "Sin problema. Buscamos otro día.",
      cita: "Martes 15 · 9:30", ejemplo: "ejemplo",
      barDest: "Bar A", barOtro: "Bar B", sello: "destacado",
      buscarEtq: "En el bar", buscarDist: "Está a", buscarMsg: "Acerca el móvil.", buscarEnc: "Estáis aquí. Buen café.", m: "m", mueve: "Mueve la distancia",
      finEtq: "Han pasado 62 minutos", finBtn: "Fin del café", finDesc: "Persona de ejemplo, inventada", finRol: "Fundadora · Madrid", finTit: "Quién era",
      negCon: "Hay un bar que paga en la zona. La cita va al Bar A, el destacado. Los dos llegáis andando en menos de diez minutos.",
      negSin: "Ningún local paga en esta zona. Kith propone el bar más cercano para los dos. Nadie paga por visita."
    },
    en: {
      etq: "step", abrir: "Open menu", cerrar: "Close menu",
      pasos: [
        { t: "Questionnaire", d: "You sign in with Apple and answer seven questions. It is Nova's questionnaire, adapted: no CV, no photo.",
          l: ["What you're looking for now", "What you can help with", "Sector and level", "Your challenge", "Who you'd like to meet", "What makes you answer a stranger"] },
        { t: "Claude pairs two", d: "Claude looks for two people who both win: each can help with what the other is after, and their availability overlaps. It books the coffee by itself: day, time and bar.",
          l: ["Before the coffee you know nothing about them", "All you get is one sentence: the why", "You accept, or say not now, no guilt"] },
        { t: "Featured bar", d: "Bars and restaurants pay to be featured as the venue. If there is a paying venue in your area, the coffee goes there.",
          l: ["Advertising, not a commission per visit", "Bars in this demo are invented examples"] },
        { t: "Find", d: "At the bar you find each other by holding your phones out: an arrow and a distance, like Apple's Find My. That small awkwardness of looking for each other is part of the coffee.",
          l: ["Live arrow and distance", "No name or photo until the end"] },
        { t: "Coffee's done", d: "When you finish, at least an hour and only if you both came, you tap coffee's done. That's when everything about the other person is revealed. The connection exists only if you met.",
          l: ["At least one hour of coffee", "Both of you must have shown up", "If one doesn't, nothing is revealed"] }
      ],
      q: ["Grow my team", "Open a market", "Funding", "Product", "Sales", "Hiring"],
      qTit: "What you're looking for now", qBtn: "Save answers", qOk: "Saved. Now we find who with.", qEtq: "Question 1 of 7",
      porque: "You want to open the German market. This person has done it and now needs to hire their first salesperson.",
      acepta: "Accept the coffee", ahoraNo: "Not now", okAcepta: "Coffee accepted. See you on Tuesday.", okNo: "No problem. We'll find another day.",
      cita: "Tuesday 15 · 9:30", ejemplo: "example",
      barDest: "Bar A", barOtro: "Bar B", sello: "featured",
      buscarEtq: "At the bar", buscarDist: "They're", buscarMsg: "Hold your phone out.", buscarEnc: "You're here. Enjoy the coffee.", m: "m", mueve: "Change the distance",
      finEtq: "62 minutes have passed", finBtn: "Coffee's done", finDesc: "Invented example person", finRol: "Founder · Madrid", finTit: "Who it was",
      negCon: "A paying bar is in the area. The coffee goes to Bar A, the featured one. You both get there on foot in under ten minutes.",
      negSin: "No venue pays in this area. Kith suggests the closest bar for both. Nobody pays per visit."
    }
  };
  var ERR = {
    es: { vacio: "Escribe tu correo para apuntarte.", mal: "Ese correo no está completo. Revisa lo que va después de la @.", ko: "No hemos podido guardar el correo en este navegador. Prueba a permitir el almacenamiento." },
    en: { vacio: "Type your email to join.", mal: "That email isn't complete. Check what comes after the @.", ko: "We couldn't save the email in this browser. Try allowing storage." }
  };

  /* ---------- Idioma ---------- */
  function guardarOriginales() {
    $$("[data-en]").forEach(function (el) { if (el.dataset.es === undefined) el.dataset.es = el.innerHTML; });
    $$("[data-en-placeholder]").forEach(function (el) { el.dataset.esPlaceholder = el.getAttribute("placeholder"); });
    $$("[data-en-label]").forEach(function (el) { el.dataset.esLabel = el.getAttribute("aria-label"); });
  }
  function aplicarIdioma(l) {
    lang = l;
    root.lang = l;
    $$("[data-en]").forEach(function (el) { el.innerHTML = l === "en" ? el.dataset.en : el.dataset.es; });
    $$("[data-en-placeholder]").forEach(function (el) { el.setAttribute("placeholder", l === "en" ? el.dataset.enPlaceholder : el.dataset.esPlaceholder); });
    $$("[data-en-label]").forEach(function (el) { el.setAttribute("aria-label", l === "en" ? el.dataset.enLabel : el.dataset.esLabel); });
    $$(".idioma button").forEach(function (b) { b.setAttribute("aria-pressed", String(b.dataset.lang === l)); });
    doc.title = l === "en" ? "Kith. Project hub · Claude Community × Nova" : "Kith. Hub del proyecto · Claude Community × Nova";
    try { localStorage.setItem("kith-lang", l); } catch (e) {}
    menuEstado(menu.getAttribute("aria-expanded") === "true");
    pintarPanel(false); pintarNegocio(); pintarExito();
    if (!msgEl.hidden && msgEl.dataset.k) msgEl.textContent = ERR[l][msgEl.dataset.k];
  }
  $$(".idioma button").forEach(function (b) { b.addEventListener("click", function () { aplicarIdioma(b.dataset.lang); }); });

  /* ---------- Menú móvil ---------- */
  var menu = $("#menu"), nav = $("#nav");
  function menuEstado(abierto) {
    menu.setAttribute("aria-expanded", String(abierto));
    nav.classList.toggle("abierto", abierto);
    menu.setAttribute("aria-label", abierto ? T[lang].cerrar : T[lang].abrir);
  }
  menu.addEventListener("click", function () { menuEstado(menu.getAttribute("aria-expanded") !== "true"); });
  $$("a", nav).forEach(function (a) { a.addEventListener("click", function () { menuEstado(false); }); });
  doc.addEventListener("keydown", function (e) { if (e.key === "Escape") menuEstado(false); });

  /* ---------- Cabecera, scrollspy, entradas ---------- */
  var cab = $("#cab"), riel = $("#riel");
  function sombra() { cab.classList.toggle("sombra", window.scrollY > 8); }
  window.addEventListener("scroll", sombra, { passive: true }); sombra();

  var secciones = $$("main section[id]");
  function espiar() {
    var y = window.scrollY + window.innerHeight * 0.35, actual = secciones[0];
    secciones.forEach(function (s) { if (s.offsetTop <= y) actual = s; });
    $$("a", nav).forEach(function (a) { a.classList.toggle("activo", a.getAttribute("href") === "#" + actual.id); });
    $$("a", riel).forEach(function (a) { a.classList.toggle("activo", a.getAttribute("href") === "#" + actual.id); });
    riel.classList.toggle("noche", actual.dataset.tema === "noche");
  }
  window.addEventListener("scroll", espiar, { passive: true }); window.addEventListener("resize", espiar); espiar();

  function visto(el) {
    el.classList.add("visto");
    var n = $("[data-contar]", el);
    if (n && !el.dataset.contado) { el.dataset.contado = "1"; contar(n); }
  }
  function contar(n) {
    var fin = parseInt(n.dataset.contar, 10);
    if (reduce) { n.textContent = fin; return; }
    var t0 = null;
    (function paso(t) {
      if (t0 === null) t0 = t;
      var p = Math.min((t - t0) / 1000, 1), e = 1 - Math.pow(1 - p, 3);
      n.textContent = Math.round(fin * e);
      if (p < 1) requestAnimationFrame(paso);
    })(performance.now());
  }
  $$(".dato").forEach(function (d) {
    d.style.setProperty("--w", (parseInt(d.dataset.valor, 10) / parseInt(d.dataset.total, 10) * 100).toFixed(1) + "%");
  });
  if ("IntersectionObserver" in window) {
    var io = new IntersectionObserver(function (es) {
      es.forEach(function (e) { if (e.isIntersecting) { visto(e.target); io.unobserve(e.target); } });
    }, { threshold: 0.12, rootMargin: "0px 0px -6% 0px" });
    $$(".rv").forEach(function (el) { io.observe(el); });
  } else { $$(".rv").forEach(visto); }

  /* ---------- Diagrama ---------- */
  var tabs = $$("#diag [role=tab]"), panel = $("#panel"), vista = $("#p-vista"), hilo = $("#hilo");
  var actual = 0, auto = null, usuario = false;

  function el(tag, cls, txt) { var e = doc.createElement(tag); if (cls) e.className = cls; if (txt !== undefined) e.textContent = txt; return e; }

  function vistaCuestionario(t) {
    var p = el("div", "pantalla");
    p.appendChild(el("p", "kith-etiqueta", t.qEtq));
    p.appendChild(el("h4", "", t.qTit));
    var chips = el("div", "chips");
    t.q.forEach(function (x, i) {
      var c = el("button", "chip", x); c.type = "button"; c.setAttribute("aria-pressed", i === 1 ? "true" : "false");
      c.addEventListener("click", function () { c.setAttribute("aria-pressed", String(c.getAttribute("aria-pressed") !== "true")); st.textContent = ""; st.className = "estado"; });
      chips.appendChild(c);
    });
    p.appendChild(chips);
    var b = el("button", "btn btn--principal", t.qBtn); b.type = "button";
    var st = el("p", "estado"); st.setAttribute("aria-live", "polite");
    b.addEventListener("click", function () { st.textContent = t.qOk; st.className = "estado ok"; });
    p.appendChild(b); p.appendChild(st);
    return p;
  }
  function vistaPorque(t) {
    var p = el("div", "pantalla");
    p.appendChild(el("p", "kith-etiqueta", t.cita + " · " + t.ejemplo));
    var i = el("div", "incog"); i.appendChild(el("span", "", lang === "en" ? "Who:" : "Quién:")); i.appendChild(el("i")); p.appendChild(i);
    p.appendChild(el("p", "porque", t.porque));
    var a = el("button", "btn btn--principal", t.acepta); a.type = "button";
    var n = el("button", "btn btn--sec", t.ahoraNo); n.type = "button";
    var st = el("p", "estado"); st.setAttribute("aria-live", "polite");
    a.addEventListener("click", function () { st.textContent = t.okAcepta; st.className = "estado ok"; });
    n.addEventListener("click", function () { st.textContent = t.okNo; st.className = "estado"; });
    p.appendChild(a); p.appendChild(n); p.appendChild(st);
    return p;
  }
  function vistaBar(t) {
    var p = el("div", "pantalla");
    p.appendChild(el("p", "kith-etiqueta", t.cita + " · " + t.ejemplo));
    p.appendChild(el("h4", "", lang === "en" ? "Where the table is" : "Dónde está la mesa"));
    var a = el("div", "barra-ej barra-ej--dest"); a.appendChild(el("b", "", t.barDest)); a.appendChild(el("span", "sello", t.sello)); p.appendChild(a);
    var b = el("div", "barra-ej"); b.appendChild(el("b", "", t.barOtro)); p.appendChild(b);
    p.appendChild(el("p", "estado", lang === "en" ? "Booked at Bar A." : "Reservado en el Bar A."));
    return p;
  }
  function vistaBuscar(t) {
    var p = el("div", "pantalla");
    p.appendChild(el("p", "kith-etiqueta", t.buscarEtq + " · " + t.ejemplo));
    var f = el("div", "flecha-ctr");
    f.innerHTML = '<svg viewBox="0 0 110 110" aria-hidden="true"><circle cx="55" cy="55" r="50" fill="none" stroke="#D9CDB8" stroke-width="1.5"/><circle cx="55" cy="55" r="34" fill="none" stroke="#D9CDB8" stroke-width="1.5" stroke-dasharray="2 6"/><g id="flecha" style="transform-origin:55px 55px;transform:rotate(40deg);transition:transform 900ms cubic-bezier(.32,1.25,.55,1)"><path d="M55 14L72 66L55 56L38 66Z" fill="#23396E"/></g></svg>';
    p.appendChild(f);
    var d = el("p", "dist"); p.appendChild(d);
    var r = el("input", "rango"); r.type = "range"; r.min = 0; r.max = 40; r.value = 12; r.setAttribute("aria-label", t.mueve);
    p.appendChild(r);
    var msg = el("p", "estado"); msg.setAttribute("aria-live", "polite"); p.appendChild(msg);
    function pinta() {
      var v = +r.value;
      d.innerHTML = '<small>' + t.buscarDist + '</small> ' + v + '<small> ' + t.m + '</small>';
      var fl = $("#flecha", p); if (fl) fl.style.transform = "rotate(" + (v === 0 ? 0 : 40 - v * 2) + "deg)";
      msg.textContent = v === 0 ? t.buscarEnc : t.buscarMsg;
      msg.className = "estado" + (v === 0 ? " ok" : "");
    }
    r.addEventListener("input", pinta); setTimeout(pinta, 0);
    return p;
  }
  function vistaFin(t) {
    var p = el("div", "pantalla");
    p.appendChild(el("p", "kith-etiqueta", t.finEtq + " · " + t.ejemplo));
    /* Antes del fin del café no hay nada que desenfocar: solo huecos. El nombre entra en el DOM al pulsar. */
    var rv = el("div", "revelado oculto"); rv.setAttribute("aria-live", "polite");
    var cara = el("div", "cara"); cara.setAttribute("aria-hidden", "true"); rv.appendChild(cara);
    var dr = el("div", "dato-r"); var h = el("div", "huecos"); h.setAttribute("aria-hidden", "true");
    h.appendChild(el("i")); h.appendChild(el("i")); dr.appendChild(h);
    rv.appendChild(dr); p.appendChild(rv);
    var b = el("button", "btn btn--principal", t.finBtn); b.type = "button";
    b.addEventListener("click", function () {
      cara.textContent = "M";
      dr.textContent = ""; dr.appendChild(el("b", "", t.finDesc)); dr.appendChild(el("span", "", t.finRol));
      rv.classList.remove("oculto"); b.disabled = true; b.style.opacity = ".55";
    });
    p.appendChild(b);
    return p;
  }
  var VISTAS = [vistaCuestionario, vistaPorque, vistaBar, vistaBuscar, vistaFin];

  function pintarPanel(anima) {
    var t = T[lang], s = t.pasos[actual];
    $("#p-etq").textContent = ("0" + (actual + 1)).slice(-2) + " / 05";
    $("#p-tit").textContent = s.t;
    $("#p-desc").textContent = s.d;
    var ul = $("#p-lista"); ul.innerHTML = "";
    s.l.forEach(function (x) { ul.appendChild(el("li", "", x)); });
    vista.innerHTML = ""; vista.appendChild(VISTAS[actual](t));
    panel.setAttribute("aria-labelledby", "n" + (actual + 1));
    if (anima) { panel.classList.remove("cambia"); void panel.offsetWidth; panel.classList.add("cambia"); }
  }
  function ir(i, desdeUsuario, foco) {
    actual = (i + tabs.length) % tabs.length;
    if (desdeUsuario) { usuario = true; clearInterval(auto); }
    tabs.forEach(function (b, k) {
      b.setAttribute("aria-selected", String(k === actual));
      b.tabIndex = k === actual ? 0 : -1;
      b.classList.toggle("hecho", k < actual);
    });
    hilo.style.width = (actual / (tabs.length - 1) * 100) + "%";
    if (foco) tabs[actual].focus();
    pintarPanel(true);
  }
  tabs.forEach(function (b, i) {
    b.addEventListener("click", function () { ir(i, true); });
    b.addEventListener("mouseenter", function () { if (window.matchMedia("(hover: hover)").matches && actual !== i) ir(i, true); });
    b.addEventListener("keydown", function (e) {
      var k = e.key;
      if (k === "ArrowRight" || k === "ArrowDown") { e.preventDefault(); ir(i + 1, true, true); }
      else if (k === "ArrowLeft" || k === "ArrowUp") { e.preventDefault(); ir(i - 1, true, true); }
      else if (k === "Home") { e.preventDefault(); ir(0, true, true); }
      else if (k === "End") { e.preventDefault(); ir(tabs.length - 1, true, true); }
    });
  });
  // Recorrido automático suave hasta que el visitante toque algo
  if (!reduce && "IntersectionObserver" in window) {
    var visible = false;
    new IntersectionObserver(function (es) { visible = es[0].isIntersecting; }, { threshold: 0.5 }).observe($("#diag"));
    auto = setInterval(function () { if (visible && !usuario && !panel.contains(doc.activeElement)) ir(actual + 1, false); }, 5200);
  }

  /* ---------- Negocio ---------- */
  var conBar = true;
  function pintarNegocio() {
    var t = T[lang], svg = $("#plano");
    $("#neg-res").textContent = conBar ? t.negCon : t.negSin;
    svg.classList.toggle("sin", !conBar);
    $("#bar-1").classList.toggle("elegido", conBar);
    $("#bar-2").classList.toggle("elegido", !conBar);
    // la ruta termina en el bar elegido
    $("#ruta").setAttribute("d", conBar
      ? "M70 70C120 70 150 150 210 185C250 205 290 185 340 160"
      : "M70 70C100 90 140 140 210 185");
    $("#z-con").setAttribute("aria-pressed", String(conBar));
    $("#z-sin").setAttribute("aria-pressed", String(!conBar));
  }
  $("#z-con").addEventListener("click", function () { conBar = true; pintarNegocio(); });
  $("#z-sin").addEventListener("click", function () { conBar = false; pintarNegocio(); });

  /* ---------- Lista de espera ---------- */
  var form = $("#form"), correo = $("#correo"), msgEl = $("#form-msg"), exito = $("#exito"), KEY = "kith-lista-c";
  msgEl.hidden = false;
  function error(k) {
    msgEl.dataset.k = k; msgEl.textContent = ERR[lang][k];
    correo.setAttribute("aria-invalid", "true"); correo.focus();
  }
  function limpiar() { msgEl.dataset.k = ""; msgEl.textContent = ""; correo.removeAttribute("aria-invalid"); }
  function guardado() { try { return localStorage.getItem(KEY); } catch (e) { return null; } }
  function pintarExito() {
    var g = guardado();
    form.hidden = !!g; exito.hidden = !g;
    $("#exito-mail").textContent = g || "";
  }
  form.addEventListener("submit", function (e) {
    e.preventDefault();
    var v = correo.value.trim();
    if (!v) return error("vacio");
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(v)) return error("mal");
    try { localStorage.setItem(KEY, v); } catch (x) { return error("ko"); }
    limpiar(); pintarExito();
  });
  correo.addEventListener("input", limpiar);
  $("#otro").addEventListener("click", function () {
    try { localStorage.removeItem(KEY); } catch (e) {}
    correo.value = ""; pintarExito(); correo.focus();
  });

  /* ---------- Arranque ---------- */
  guardarOriginales();
  ir(0, false);
  pintarNegocio();
  aplicarIdioma(lang);
})();
