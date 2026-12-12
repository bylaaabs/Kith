/* Kith, landing B: manifiesto. Sin dependencias. */
(function () {
  "use strict";
  var doc = document.documentElement;
  doc.classList.add("js");
  var reducir = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  var $ = function (s, r) { return (r || document).querySelector(s); };
  var $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };

  function leer(k) { try { return window.localStorage.getItem(k); } catch (e) { return null; } }
  function guardar(k, v) { try { window.localStorage.setItem(k, v); return true; } catch (e) { return false; } }

  /* Textos dinámicos (los que escribe el JS) */
  var T = {
    aceptado: ["Café aceptado. Jueves, 18:30, Café Lumbre (bar de ejemplo).", "Coffee accepted. Thursday, 18:30, Café Lumbre (example bar)."],
    rechazo: ["Sin problema. No le diremos nada a la otra persona.", "No problem. We won't tell the other person anything."],
    demo: ["Demo: en la app se activa tras una hora juntos.", "Demo: in the app it unlocks after an hour together."],
    falta: ["Has pulsado. Falta la otra persona.", "You pressed it. Waiting for the other person."],
    ambos: ["Los dos habéis pulsado.", "You both pressed it."],
    vacio: ["Escribe tu correo para apuntarte.", "Enter your email to join."],
    malo: ["A ese correo le falta algo. Revisa la @ y el dominio.", "That email is missing something. Check the @ and the domain."],
    fallo: ["No hemos podido guardarlo en este navegador. Revisa que permita guardar datos y vuelve a intentarlo.", "We couldn't save it in this browser. Check that it allows storing data and try again."]
  };
  var idioma = "es";
  function t(clave) { return T[clave][idioma === "en" ? 1 : 0]; }

  /* ---------- Idioma ---------- */
  var meta = {
    title: ["Kith. No sabrás con quién. Sabrás por qué.", "Kith. You won't know who. You'll know why."],
    desc: ["Kith es una app de iOS de cafés profesionales a ciegas. La IA junta a dos personas que pueden ayudarse y elige día, hora y bar. Solo al acabar el café sabes quién era.", "Kith is an iOS app for blind professional coffees. AI pairs two people who can help each other and picks the day, time and bar. You only find out who it was once the coffee is over."],
    ogdesc: ["Cafés profesionales a ciegas. Día, hora y bar ya elegidos. Solo al acabar el café sabes quién era.", "Blind professional coffees. Day, time and bar already picked. You only find out who it was once the coffee is over."]
  };
  $$("[data-en]").forEach(function (el) { el.setAttribute("data-es", el.innerHTML); });
  var attrs = [["data-en-aria-label", "aria-label"], ["data-en-placeholder", "placeholder"]];
  attrs.forEach(function (p) {
    $$("[" + p[0] + "]").forEach(function (el) { el.setAttribute(p[0].replace("-en-", "-es-"), el.getAttribute(p[1]) || ""); });
  });

  function aplicarIdioma(i) {
    idioma = i;
    doc.lang = i;
    var n = i === "en" ? 1 : 0;
    $$("[data-en]").forEach(function (el) { el.innerHTML = el.getAttribute(i === "en" ? "data-en" : "data-es"); });
    attrs.forEach(function (p) {
      $$("[" + p[0] + "]").forEach(function (el) {
        el.setAttribute(p[1], el.getAttribute(i === "en" ? p[0] : p[0].replace("-en-", "-es-")));
      });
    });
    document.title = meta.title[n];
    $('meta[name="description"]').setAttribute("content", meta.desc[n]);
    $('meta[property="og:title"]').setAttribute("content", meta.title[n]);
    $('meta[property="og:description"]').setAttribute("content", meta.ogdesc[n]);
    $('meta[property="og:locale"]').setAttribute("content", i === "en" ? "en_GB" : "es_ES");
    $$(".idioma button").forEach(function (b) { b.setAttribute("aria-pressed", String(b.getAttribute("data-idioma") === i)); });
    construirManifiesto();
    refrescarDinamicos();
    guardar("kith-idioma", i);
    actualizar();
  }
  $$(".idioma button").forEach(function (b) {
    b.addEventListener("click", function () { aplicarIdioma(b.getAttribute("data-idioma")); });
  });

  /* ---------- Revelado (las cifras van fijas: sin contador) ---------- */
  if ("IntersectionObserver" in window) {
    var io = new IntersectionObserver(function (es) {
      es.forEach(function (e) {
        if (!e.isIntersecting) return;
        e.target.classList.add("visto");
        io.unobserve(e.target);
      });
    }, { threshold: 0.15, rootMargin: "0px 0px -6% 0px" });
    $$(".rev").forEach(function (el) { io.observe(el); });
  } else {
    $$(".rev").forEach(function (el) { el.classList.add("visto"); });
  }

  /* ---------- Manifiesto: palabras que se encienden ---------- */
  var man = $("#manifiesto"), palabras = [];
  function construirManifiesto() {
    var texto = man.getAttribute(idioma === "en" ? "data-en-t" : "data-es-t");
    man.setAttribute("aria-label", texto);
    man.innerHTML = "";
    palabras = texto.split(" ").map(function (w) {
      var s = document.createElement("span");
      s.className = "w"; s.setAttribute("aria-hidden", "true"); s.textContent = w;
      man.appendChild(s); man.appendChild(document.createTextNode(" "));
      return s;
    });
  }

  /* ---------- Scroll: barra, raíl, regla, escena ---------- */
  var barra = $("#barra"), rail = $("#rail-punto"), pista = $("#regla-pista");
  var flecha = $("#an-flecha"), persona = $("#an-persona"), cota = $("#an-cota");
  var anat = $$("#anat-lista li");
  var beats = $$(".beat"), activo = -1;
  var lect = { hora: $("#l-hora"), dist: $("#l-dist"), m: $("#l-m"), flecha: $("#l-flecha"), estado: $("#l-estado") };
  var distActual = null, tween = null;
  var navLinks = $$(".barra__nav a");

  function clamp(x) { return Math.max(0, Math.min(1, x)); }

  function fijarDistancia(valor) {
    if (tween) cancelAnimationFrame(tween);
    if (valor === "") { lect.dist.textContent = "--"; lect.m.textContent = ""; distActual = null; return; }
    var b = parseInt(valor, 10), a = distActual === null ? b + 8 : distActual;
    lect.m.textContent = "m";
    if (reducir) { lect.dist.textContent = b; distActual = b; return; }
    var ini = null;
    function paso(ts) {
      if (ini === null) ini = ts;
      var k = Math.min((ts - ini) / 600, 1), e = 1 - Math.pow(1 - k, 3);
      lect.dist.textContent = Math.round(a + (b - a) * e);
      if (k < 1) tween = requestAnimationFrame(paso); else distActual = b;
    }
    tween = requestAnimationFrame(paso);
  }

  function pintarBeat(i) {
    if (i === activo) return;
    activo = i;
    beats.forEach(function (b, k) { b.classList.toggle("activo", k === i); });
    var b = beats[i];
    lect.hora.textContent = b.getAttribute("data-hora");
    lect.flecha.style.setProperty("--ang", b.getAttribute("data-ang") + "deg");
    lect.flecha.parentNode.style.setProperty("--ang", b.getAttribute("data-ang") + "deg");
    fijarDistancia(b.getAttribute("data-dist"));
    refrescarDinamicos();
  }
  function refrescarDinamicos() {
    if (activo < 0) return;
    var par = beats[activo].getAttribute("data-estado").split("|");
    lect.estado.textContent = par[idioma === "en" ? 1 : 0];
  }

  var pendiente = false;
  function actualizar() {
    pendiente = false;
    var vh = window.innerHeight, sy = window.scrollY;
    barra.classList.toggle("con-borde", sy > 8);

    var total = doc.scrollHeight - vh;
    var rh = window.innerHeight - 240;
    rail.style.setProperty("--rail-y", (total > 0 ? clamp(sy / total) * rh : 0) + "px");

    /* La regla */
    var r = pista.getBoundingClientRect();
    var p = clamp(-r.top / (r.height - vh));
    var n = reducir ? palabras.length : Math.ceil(clamp(p / 0.62) * palabras.length);
    palabras.forEach(function (w, k) { w.classList.toggle("on", k < n); });
    anat.forEach(function (li) { li.classList.toggle("on", reducir || p >= parseFloat(li.getAttribute("data-umbral"))); });
    var c = reducir ? 1 : clamp((p - 0.6) / 0.3);
    flecha.style.setProperty("--cierre-x", (-10.5 * c) + "px");
    flecha.style.transform = "translateX(" + (-10.5 * c) + "px)";
    cota.setAttribute("x2", String(25 - 10.5 * c));
    cota.style.opacity = String(1 - c);
    persona.firstElementChild.style.transform = "scale(" + (1 + c * 1.4) + ")";
    persona.firstElementChild.style.opacity = String(0.18 * (1 - c * 0.5));

    /* La escena */
    var mejor = 0, dmin = Infinity, linea = vh * (window.innerWidth >= 900 ? 0.5 : 0.62);
    beats.forEach(function (b, k) {
      var br = b.getBoundingClientRect();
      var d = Math.abs(br.top + Math.min(br.height, vh * 0.5) / 2 - linea);
      if (d < dmin) { dmin = d; mejor = k; }
    });
    var cafe = $("#cafe").getBoundingClientRect();
    pintarBeat(cafe.top > vh * 0.7 ? 0 : mejor);

    /* Capítulo activo en el menú */
    var sec = null;
    ["ruido", "regla", "cafe"].forEach(function (id) { if ($("#" + id).getBoundingClientRect().top < vh * 0.4) sec = id; });
    navLinks.forEach(function (a) { a.classList.toggle("activo", a.getAttribute("href") === "#" + sec); });
  }
  function pedir() { if (!pendiente) { pendiente = true; requestAnimationFrame(actualizar); } }
  window.addEventListener("scroll", pedir, { passive: true });
  window.addEventListener("resize", pedir);

  /* ---------- Decisión: aceptar / ahora no ---------- */
  var resp = $("#decision-resp"), respClave = null;
  function decidir(clave) {
    respClave = clave;
    resp.textContent = t(clave);
    $("#b-aceptar").setAttribute("aria-pressed", String(clave === "aceptado"));
    $("#b-ahora-no").setAttribute("aria-pressed", String(clave === "rechazo"));
  }
  $("#b-aceptar").addEventListener("click", function () { decidir("aceptado"); });
  $("#b-ahora-no").addEventListener("click", function () { decidir("rechazo"); });

  /* ---------- Fin del café ---------- */
  var rev = $("#revelar"), revEstado = $("#rev-estado"), btnFin = $("#b-fin"), btnRei = $("#b-reiniciar"), perfil = $("#perfil"), temp = null;
  var revClave = "demo";
  function pintarRev() { revEstado.textContent = t(revClave); }
  function reiniciar() {
    clearTimeout(temp);
    rev.setAttribute("data-fase", "espera");
    perfil.setAttribute("aria-hidden", "true");
    btnFin.disabled = false; btnRei.hidden = true;
    revClave = "demo"; pintarRev();
  }
  btnFin.addEventListener("click", function () {
    btnFin.disabled = true;
    rev.setAttribute("data-fase", "esperando");
    revClave = "falta"; pintarRev();
    temp = setTimeout(function () {
      rev.setAttribute("data-fase", "hecho");
      perfil.setAttribute("aria-hidden", "false");
      revClave = "ambos"; pintarRev();
      btnRei.hidden = false;
    }, reducir ? 0 : 1600);
  });
  btnRei.addEventListener("click", reiniciar);

  var _ref = refrescarDinamicos;
  refrescarDinamicos = function () { _ref(); pintarRev(); if (respClave) resp.textContent = t(respClave); if (msgClave) msg.textContent = t(msgClave); };

  /* ---------- Lista de espera ---------- */
  var KEY = "kith-lista-espera";
  var form = $("#form-lista"), campo = $("#correo"), msg = $("#correo-msg"), msgClave = null;
  var exito = $("#exito");
  function lista() { try { return JSON.parse(leer(KEY) || "[]"); } catch (e) { return []; } }
  function error(clave) {
    msgClave = clave; msg.textContent = t(clave); msg.setAttribute("data-tipo", "error");
    campo.setAttribute("aria-invalid", "true"); campo.focus();
  }
  function limpiar() { msgClave = null; msg.textContent = ""; msg.removeAttribute("data-tipo"); campo.removeAttribute("aria-invalid"); }
  function verExito(si) { exito.hidden = !si; form.hidden = si; }
  campo.addEventListener("input", limpiar);
  form.addEventListener("submit", function (e) {
    e.preventDefault();
    var v = campo.value.trim();
    if (!v) { error("vacio"); return; }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(v)) { error("malo"); return; }
    var l = lista();
    if (!l.some(function (x) { return x.correo === v.toLowerCase(); })) {
      l.push({ correo: v.toLowerCase(), fecha: new Date().toISOString() });
      if (!guardar(KEY, JSON.stringify(l)) || lista().length !== l.length) { error("fallo"); return; }
    }
    limpiar(); campo.value = ""; verExito(true);
    $("#b-otro").focus();
  });
  $("#b-otro").addEventListener("click", function () { verExito(false); campo.focus(); });
  if (lista().length) verExito(true);

  /* ---------- Arranque ---------- */
  var ini = leer("kith-idioma");
  if (ini !== "en") ini = "es";
  construirManifiesto();
  pintarRev();
  aplicarIdioma(ini);
  window.addEventListener("load", pedir);
  actualizar();
})();
