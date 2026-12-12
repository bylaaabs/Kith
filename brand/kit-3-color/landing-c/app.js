/* Kith, landing c (hub del hackathon). Sin dependencias.
   Movimiento: goma con peso. Nada se oculta esperando al scroll. */
(function () {
  "use strict";

  var doc = document;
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
  function ms(v) {
    var x = getComputedStyle(doc.documentElement).getPropertyValue(v).trim();
    return x.slice(-2) === "ms" ? parseFloat(x) : parseFloat(x) * 1000;
  }
  function cae(el) {
    el.classList.remove("k-cae");
    void el.offsetWidth;
    el.classList.add("k-cae");
  }
  /* aplastar al pulsar y volver con muelle (90 ms + 420 ms) */
  function aplastar(el) {
    if (reducido.matches || !el.animate) return;
    var a = ms("--k-dur-aplastar"), b = ms("--k-dur-rebote"), tot = a + b;
    el.animate([
      { transform: "none", easing: "cubic-bezier(0.3, 0, 0.4, 1)" },
      { transform: "scale(0.94, 1.04)", offset: a / tot, easing: "cubic-bezier(0.34, 1.56, 0.64, 1)" },
      { transform: "none" }
    ], { duration: tot });
  }

  /* ── Textos que genera JS ── */
  var T = {
    titulo: { es: "Kith se hizo en Madrid: hub del hackathon", en: "Kith was made in Madrid: hackathon hub" },
    desc: {
      es: "Kith es una app de iPhone de cafés profesionales a ciegas. Hub del proyecto del equipo laaabs. en el hackathon Claude Community × Nova, Madrid, 11-13 de diciembre de 2026.",
      en: "Kith is an iPhone app for blind professional coffees. Hub for team laaabs.'s project at the Claude Community × Nova hackathon, Madrid, 11-13 December 2026."
    },
    ogt: { es: "Kith se hizo en Madrid, del 11 al 13 de diciembre", en: "Kith was made in Madrid, 11 to 13 December" },
    ogd: { es: "Cafés profesionales a ciegas. Proyecto del equipo laaabs. en el hackathon Claude Community × Nova.", en: "Blind professional coffees. A project by team laaabs. at the Claude Community × Nova hackathon." },
    sorbo: { es: "Dale un sorbo", en: "Take a sip" },
    otro: { es: "Otro café", en: "Another coffee" },
    est: [
      { es: "Café lleno: quedan 3 sorbos.", en: "Full cup: 3 sips left." },
      { es: "Quedan 2 sorbos.", en: "2 sips left." },
      { es: "Queda 1 sorbo.", en: "1 sip left." },
      { es: "Había alguien debajo. Hecho por laaabs.", en: "Someone was underneath. Made by laaabs." }
    ],
    rellenando: { es: "Rellenando.", en: "Refilling." },
    ind: { es: ["Alta", "Match a ciegas", "La cita", "Buscar", "Fin del café"], en: ["Sign-up", "Blind match", "The date", "Find", "Coffee's done"] },
    indDe: { es: "momento", en: "moment" },
    indDe2: { es: "de", en: "of" },
    indPista: { es: "Desliza para ver el siguiente.", en: "Swipe for the next one." },
    acercar: { es: "Acercarme", en: "Get closer" },
    otraVez: { es: "Otra vez", en: "Again" },
    aqui: { es: "Mesa para dos", en: "Table for two" },
    fin: { es: "Fin del café", en: "Coffee's done" },
    ocultar: { es: "Volver a ocultar", en: "Hide again" },
    ficha: { es: ["Marta G.", "Directora de logística, empresa de ejemplo. Persona de ejemplo."], en: ["Marta G.", "Head of logistics, sample company. Sample person."] },
    ninguno: { es: "Ninguno", en: "None" },
    resNinguno: { es: "Hoy no paga ninguno. La cita va al sitio más cómodo para los dos.", en: "Nobody pays today. The coffee goes to whatever's most convenient for both." },
    resPaga: { es: "Paga %s. La cita va ahí.", en: "%s pays. The coffee goes there." },
    sitioComodo: { es: "el sitio más cómodo para los dos.", en: "whatever suits you both best." },
    errVacio: { es: "Escribe tu correo para apuntarte.", en: "Type your email to sign up." },
    errFormato: { es: "Ese correo no está completo. Revisa lo que va después de la @.", en: "That email isn't complete. Check what comes after the @." },
    ok: { es: "Estás en la lista. Guardado en este navegador.", en: "You're on the list. Saved in this browser." }
  };
  var BARES = [
    { id: "alameda", n: { es: "Bar Alameda", en: "Bar Alameda" } },
    { id: "chamberi", n: { es: "Chamberí 9", en: "Chamberí 9" } },
    { id: "taberna", n: { es: "Taberna del Sur", en: "Taberna del Sur" } }
  ];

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
    var og = $('meta[property="og:title"]'); if (og) og.setAttribute("content", t(T.ogt));
    var od = $('meta[property="og:description"]'); if (od) od.setAttribute("content", t(T.ogd));
    var ol = $('meta[property="og:locale"]'); if (ol) ol.setAttribute("content", l === "en" ? "en_GB" : "es_ES");
    $$(".idioma button").forEach(function (b) { b.setAttribute("aria-pressed", String(b.dataset.lang === l)); });
    pintarSorbo(); pintarIndicador(); pintarBrujula(); pintarFin(); pintarNegocio(); mostrarEstadoForm();
    guardar(CLAVE_IDIOMA, l);
  }

  /* ── Poso: beberse en tres sorbos ── */
  var poso = $("#poso"), cafe = $("#cafe"), taza = $("#taza"), btnSorbo = $("#sorbo"), estado = $("#estado"), hecho = $("#hecho");
  var sorbos = 0, ocupado = false, textoRellenando = false;
  function pintarSorbo() {
    btnSorbo.textContent = t(sorbos === 3 ? T.otro : T.sorbo);
    estado.textContent = textoRellenando ? t(T.rellenando) : t(T.est[sorbos]);
  }
  function sorbo() {
    if (ocupado) return;
    sorbos += 1;
    aplastar(taza);
    cafe.style.transform = "scale(" + (1 - sorbos / 3).toFixed(4) + ")";
    if (sorbos === 3) {
      poso.setAttribute("data-estado", "vacio");
      cae(hecho);
    }
    pintarSorbo();
  }
  function rellenar() {
    ocupado = true; textoRellenando = true;
    sorbos = 0;
    cafe.style.transform = "";
    poso.setAttribute("data-estado", "rellenando");
    aplastar(taza);
    pintarSorbo();
    setTimeout(function () {
      poso.setAttribute("data-estado", "lleno");
      ocupado = false; textoRellenando = false;
      pintarSorbo();
    }, ms("--k-dur-rellenar") + 30);
  }
  btnSorbo.addEventListener("click", function () { if (sorbos === 3) rellenar(); else sorbo(); });

  /* ── Díptico ── */
  var tira = $("#tira"), paneles = $$(".pan"), indicador = $("#ind"), ant = $("#ant"), sig = $("#sig");
  var actual = 0;
  function pintarIndicador() {
    indicador.textContent = t(T.ind)[actual] + " (" + (actual + 1) + " " + t(T.indDe2) + " 5). " + t(T.indPista);
    ant.disabled = actual === 0; sig.disabled = actual === paneles.length - 1;
  }
  function activar(i) {
    paneles.forEach(function (p, j) { p.classList.toggle("activo", j === i); });
    if (i === 0) { var u = $(".pregs"); $$("li", u).forEach(function (li, k) { li.style.setProperty("--i", k); }); u.classList.remove("va"); void u.offsetWidth; u.classList.add("va"); }
    if (i === 2) cae($(".sello"));
  }
  function panelActual() {
    var x = tira.scrollLeft, mejor = 0, d = 1e9;
    paneles.forEach(function (p, i) {
      var dd = Math.abs(p.offsetLeft - parseFloat(getComputedStyle(tira).paddingLeft) - x);
      if (dd < d) { d = dd; mejor = i; }
    });
    return mejor;
  }
  var raf = 0;
  tira.addEventListener("scroll", function () {
    if (raf) return;
    raf = requestAnimationFrame(function () {
      raf = 0;
      var i = panelActual();
      if (i !== actual) { actual = i; pintarIndicador(); activar(i); }
    });
  }, { passive: true });
  function ir(i) {
    i = Math.max(0, Math.min(paneles.length - 1, i));
    var pad = parseFloat(getComputedStyle(tira).paddingLeft);
    tira.scrollTo({ left: paneles[i].offsetLeft - pad, behavior: reducido.matches ? "auto" : "smooth" });
  }
  ant.addEventListener("click", function () { ir(actual - 1); });
  sig.addEventListener("click", function () { ir(actual + 1); });
  if ("IntersectionObserver" in window) {
    var visto = false;
    new IntersectionObserver(function (es, o) {
      es.forEach(function (e) { if (e.isIntersecting && !visto) { visto = true; activar(actual); o.disconnect(); } });
    }, { threshold: 0.35 }).observe(tira);
  }

  /* brújula: acercarse por pasos */
  var PASOS = [{ m: 24, s: 1 }, { m: 12, s: 0.5 }, { m: 4, s: 0.17 }, { m: 0, s: 0 }];
  var paso = 0, otro = $("#otro"), dist = $("#dist"), btnAc = $("#acercar");
  function pintarBrujula() {
    var p = PASOS[paso];
    otro.style.setProperty("--s", p.s);
    dist.textContent = p.m === 0 ? t(T.aqui) : p.m + " m";
    btnAc.textContent = t(paso === 3 ? T.otraVez : T.acercar);
  }
  btnAc.addEventListener("click", function () {
    paso = paso === 3 ? 0 : paso + 1;
    pintarBrujula();
    if (paso === 3) cae(otro);
  });

  /* fin del café: revela la ficha (antes no existe para nadie, ni para lectores de pantalla) */
  var revelada = false, barras = $("#barras"), ficha = $("#ficha"), btnFin = $("#fin"), ocultoTxt = $("#ocultoTxt");
  function pintarFin() {
    btnFin.textContent = t(revelada ? T.ocultar : T.fin);
    if (revelada) { $("#fichaN").textContent = t(T.ficha)[0]; $("#fichaD").textContent = t(T.ficha)[1]; }
  }
  btnFin.addEventListener("click", function () {
    revelada = !revelada;
    barras.hidden = revelada; ficha.hidden = !revelada;
    ocultoTxt.hidden = revelada;
    if (revelada) { ficha.style.animation = "none"; void ficha.offsetWidth; ficha.style.animation = ""; }
    pintarFin();
  });

  /* ── Negocio: el nombre del sitio cae en la frase ── */
  var paga = "ninguno";
  var opc = $("#negOpc");
  var radios = [{ id: "ninguno", n: T.ninguno }].concat(BARES.map(function (b) { return { id: b.id, n: b.n }; }));
  opc.insertAdjacentHTML("beforeend", radios.map(function (r) {
    return '<label class="opc"><input type="radio" name="paga" value="' + r.id + '"' + (r.id === "ninguno" ? " checked" : "") + '><span data-r="' + r.id + '"></span></label>';
  }).join(""));
  $$("input[name=paga]", opc).forEach(function (i) {
    i.addEventListener("change", function () { paga = i.value; pintarNegocio(true); });
  });
  function pintarNegocio(animar) {
    $$("[data-r]", opc).forEach(function (s) { var r = radios.filter(function (x) { return x.id === s.dataset.r; })[0]; s.textContent = t(r.n); });
    var dest = BARES.filter(function (b) { return b.id === paga; })[0];
    var sitio = $("#negSitio");
    sitio.textContent = dest ? t(dest.n) + "." : t(T.sitioComodo);
    sitio.classList.toggle("es-bar", !!dest);
    $("#negRes").textContent = dest ? t(T.resPaga).replace("%s", t(dest.n)) : t(T.resNinguno);
    if (animar) cae(sitio);
  }

  /* ── Equipo: pegatinas que se vuelven a soltar ── */
  $$(".peg").forEach(function (p) {
    p.addEventListener("pointerdown", function () { cae(p); });
    p.addEventListener("animationend", function () { p.classList.remove("k-cae"); });
  });

  /* ── Lista de espera ── */
  var form = $("#form"), email = $("#email"), aviso = $("#aviso"), otra = $("#otra");
  var RX = /^[^\s@]+@[^\s@.]+(\.[^\s@.]+)+$/;
  var codAviso = null;
  function pintarAviso(tipo, cod) {
    codAviso = cod;
    aviso.innerHTML = "";
    if (!cod) return;
    var p = doc.createElement("p");
    p.className = "k-aviso k-aviso--" + tipo;
    p.textContent = t(T[cod]);
    p.setAttribute("role", tipo === "error" ? "alert" : "status");
    aviso.appendChild(p);
  }
  function mostrarEstadoForm() {
    if (leer(CLAVE_ESPERA)) { form.hidden = true; otra.hidden = false; pintarAviso("ok", "ok"); }
    else { form.hidden = false; otra.hidden = true; if (codAviso === "ok") pintarAviso("ok", null); else if (codAviso) pintarAviso("error", codAviso); }
  }
  function fallo(cod) { pintarAviso("error", cod); email.setAttribute("aria-invalid", "true"); email.focus(); }
  form.addEventListener("submit", function (e) {
    e.preventDefault();
    var v = email.value.trim();
    if (!v) { fallo("errVacio"); return; }
    if (!RX.test(v)) { fallo("errFormato"); return; }
    email.removeAttribute("aria-invalid");
    guardar(CLAVE_ESPERA, v);
    mostrarEstadoForm();
  });
  email.addEventListener("input", function () {
    if (email.getAttribute("aria-invalid")) { email.removeAttribute("aria-invalid"); pintarAviso("error", null); }
  });
  otra.addEventListener("click", function () { borrar(CLAVE_ESPERA); email.value = ""; pintarAviso("ok", null); mostrarEstadoForm(); email.focus(); });

  /* Teclado: .es-pulsado para el aplastado de .k-btn y .k-chip, como en la guía */
  doc.addEventListener("keydown", function (e) {
    if ((e.key === " " || e.key === "Enter") && e.target.classList && e.target.classList.contains("k-btn")) e.target.classList.add("es-pulsado");
  });
  doc.addEventListener("keyup", function (e) { if (e.target.classList) e.target.classList.remove("es-pulsado"); });

  /* ── Arranque ── */
  $$(".idioma button").forEach(function (b) { b.addEventListener("click", function () { aplicarIdioma(b.dataset.lang); }); });
  aplicarIdioma(leer(CLAVE_IDIOMA) === "en" ? "en" : "es");
})();
