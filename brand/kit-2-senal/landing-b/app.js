/* Kith · landing b "Manifiesto". Sin dependencias. */
(function () {
  "use strict";

  var CLAVE_IDIOMA = "kith-k2b-idioma";
  var CLAVE_LISTA = "kith-k2b-lista";
  var reducir = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  var params = new URLSearchParams(location.search);
  var estatico = params.has("estatico");
  if (estatico) document.documentElement.classList.add("estatico");

  var $ = function (s, r) { return (r || document).querySelector(s); };
  var $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };
  function leer(k) { try { return localStorage.getItem(k); } catch (e) { return null; } }
  function guardar(k, v) { try { localStorage.setItem(k, v); return true; } catch (e) { return false; } }
  function borrar(k) { try { localStorage.removeItem(k); } catch (e) {} }

  var TEXTOS = {
    es: {
      title: "Kith · No sabrás con quién. Sabrás por qué.",
      desc: "Cafés profesionales a ciegas en bares de Madrid. No sabes nada de la otra persona hasta el fin del café, solo por qué os hemos juntado. Apúntate a la lista de espera.",
      porqueA: "Tú buscas tu primera ronda. Ella ya levantó una y quiere entrar en retail, de donde vienes tú.",
      porqueB: "Ella busca socio técnico; tú lo eres y quieres entender cómo se vende a empresas.",
      errorVacio: "Escribe tu correo para apuntarte.",
      errorArroba: "A ese correo le falta la arroba. Revísalo y vuelve a probar.",
      errorFormato: "Ese correo no parece completo. Revisa lo que va después de la arroba.",
      maxChips: "Elige dos como mucho. Quita uno para cambiarlo.",
      listaOk: "Apuntado con {correo}. Cuando abramos en Madrid, eres de los primeros.",
      hora: ["jueves · 08:12", "jueves · 12:40", "jueves · 18:24", "jueves · 18:26", "jueves · 19:31"],
      avisos: [
        "Ya tienes el porqué. Decide antes de las 21:00.",
        "Aceptado. Cuando llegues al bar, te guiamos hasta su mesa.",
        "Los dos estáis en el bar. Buscaos con el móvil.",
        "Está a 4 metros. Gira un poco a la izquierda.",
        "Fin del café. Ya os conocéis: la conexión queda guardada."
      ],
      botones: ["Aceptar el café", "Ya estoy en el bar", "Buscar con el móvil", "Una hora después", "Volver a empezar"],
      placeholder: "nombre@empresa.com"
    },
    en: {
      title: "Kith · You won't know who. You'll know why.",
      desc: "Blind professional coffees in Madrid bars. You know nothing about the other person until the coffee's done, only why we paired you. Join the waitlist.",
      porqueA: "You want your first funding round. She's raised one and wants to get into retail, where you come from.",
      porqueB: "She needs a technical co-founder; you are one and want to understand how to sell to companies.",
      errorVacio: "Type your email to join.",
      errorArroba: "That email is missing an @. Check it and try again.",
      errorFormato: "That email looks incomplete. Check what comes after the @.",
      maxChips: "Pick two at most. Remove one to swap it.",
      listaOk: "You're on the list with {correo}. When we open in Madrid, you're near the front.",
      hora: ["Thursday · 8:12 am", "Thursday · 12:40 pm", "Thursday · 6:24 pm", "Thursday · 6:26 pm", "Thursday · 7:31 pm"],
      avisos: [
        "The why is in. Decide before 9 pm.",
        "Accepted. When you get to the bar, we'll guide you to their table.",
        "You're both at the bar. Use your phone to find each other.",
        "They're 4 metres away. Turn slightly left.",
        "Coffee's done. Now you know each other: the connection is saved."
      ],
      botones: ["Accept the coffee", "I'm at the bar", "Find them with my phone", "An hour later", "Start over"],
      placeholder: "name@company.com"
    }
  };

  var idioma = leer(CLAVE_IDIOMA) === "en" ? "en" : "es";
  var t = function (k) { return TEXTOS[idioma][k]; };

  /* ---------- El porqué: se escribe en mono la primera vez que se ve ---------- */
  var tecleados = {};
  function textoPorque(el) { return el.dataset.porque === "b" ? t("porqueB") : t("porqueA"); }
  function idDe(el) { if (!el.dataset.id) el.dataset.id = String(Math.random()); return el.dataset.id; }
  function teclear(el) {
    var texto = textoPorque(el), id = idDe(el);
    clearInterval(el._tic);
    if (reducir || estatico || tecleados[id]) { el.textContent = texto; tecleados[id] = true; return; }
    tecleados[id] = true;
    var i = 0;
    el.style.minHeight = el.offsetHeight + "px";
    el.textContent = "";
    el._tic = setInterval(function () {
      i += 1;
      el.textContent = texto.slice(0, i);
      if (i >= texto.length) { clearInterval(el._tic); el.style.minHeight = ""; }
    }, 22);
  }
  function refrescarPorques() {
    $$("[data-porque]").forEach(function (el) {
      /* también los que aún no se han tecleado: si no, se queda el texto del HTML en español */
      clearInterval(el._tic); el.style.minHeight = ""; el.textContent = textoPorque(el);
    });
  }

  /* ---------- Idioma ---------- */
  var errorActivo = "";
  function aplicarIdioma(l, inicial) {
    idioma = l;
    document.documentElement.lang = l;
    document.title = t("title");
    $('meta[name="description"]').setAttribute("content", t("desc"));
    $('meta[property="og:locale"]').setAttribute("content", l === "en" ? "en_GB" : "es_ES");
    $('meta[property="og:title"]').setAttribute("content", t("title"));
    $('meta[name="twitter:title"]').setAttribute("content", t("title"));
    $("#correo").setAttribute("placeholder", t("placeholder"));
    $$("[data-idioma]").forEach(function (b) { b.setAttribute("aria-pressed", String(b.dataset.idioma === l)); });
    $$("[data-al-en]").forEach(function (el) {
      if (!el.dataset.alEs) el.dataset.alEs = el.getAttribute("aria-label");
      el.setAttribute("aria-label", l === "en" ? el.dataset.alEn : el.dataset.alEs);
    });
    if (!inicial) guardar(CLAVE_IDIOMA, l);
    refrescarPorques();
    pintarEscenario(pasoActual, true);
    if (!$("#lista-ok").hidden) pintarOk();
    if (errorActivo) mostrarError(errorActivo);
    var aviso = $("#busca-aviso"); if (aviso.textContent) aviso.textContent = t("maxChips");
  }
  $$("[data-idioma]").forEach(function (b) { b.addEventListener("click", function () { aplicarIdioma(b.dataset.idioma); }); });

  /* ---------- Cabecera y menú móvil ---------- */
  var cab = $("#cab"), menu = $("#menu"), burger = $("#burger");
  function cerrarMenu() { menu.classList.remove("is-abierto"); burger.setAttribute("aria-expanded", "false"); }
  burger.addEventListener("click", function () {
    var abierto = menu.classList.toggle("is-abierto");
    burger.setAttribute("aria-expanded", String(abierto));
  });
  $$("#menu a, .cab__cta, .cab__logo").forEach(function (a) { a.addEventListener("click", cerrarMenu); });
  document.addEventListener("keydown", function (e) { if (e.key === "Escape") cerrarMenu(); });
  document.addEventListener("click", function (e) { if (!cab.contains(e.target)) cerrarMenu(); });

  var capitulos = $$("section[data-cap]");
  var railRelleno = $("#rail-relleno"), railFin = $("#rail-fin"), barra = $("#progreso-barra");
  var lineasRegla = $$("[data-linea]");
  var escenas = $$(".escena");

  /* ---------- Escenario del café ---------- */
  var escenario = $("#escenario"), pasoActual = 0, distanciaVista = 18;
  var DISTANCIAS = [0, 0, 18, 4, 0];
  var GIROS = [0, 0, 0, -34, 0];
  var btnEsc = $("#esc-btn"), porqueEsc = $("#porque-escenario");
  function tweenDistancia(a, b) {
    var el = $("#distancia");
    if (reducir || a === b) { el.textContent = b; distanciaVista = b; return; }
    var ini = performance.now(), dur = 700;
    (function paso(ahora) {
      var k = Math.min(1, (ahora - ini) / dur), e = 1 - Math.pow(1 - k, 3);
      el.textContent = Math.round(a + (b - a) * e);
      if (k < 1) requestAnimationFrame(paso); else distanciaVista = b;
    })(ini);
  }
  function pintarEscenario(n, sinAnimar) {
    if (!n) return;
    var i = n - 1;
    escenario.dataset.paso = n;
    $("#esc-hora").textContent = t("hora")[i];
    $("#esc-aviso").textContent = t("avisos")[i];
    btnEsc.textContent = t("botones")[i];
    btnEsc.classList.toggle("kt-btn--senal", i === 0);
    btnEsc.classList.toggle("kt-btn--linea", i !== 0);
    $$(".pa", escenario).forEach(function (p) { p.classList.toggle("is-vista", p.dataset.pa.split(" ").indexOf(String(n)) > -1); });
    porqueEsc.classList.toggle("is-revelado", n === 5);
    $("#flecha").style.setProperty("--giro", GIROS[i] + "deg");
    if (DISTANCIAS[i]) {
      if (sinAnimar) { $("#distancia").textContent = DISTANCIAS[i]; distanciaVista = DISTANCIAS[i]; }
      else tweenDistancia(n === 3 ? 30 : distanciaVista, DISTANCIAS[i]);
    }
    $$(".pasos button").forEach(function (b, k) {
      b.classList.toggle("is-actual", k === i);
      b.classList.toggle("is-hecho", k < i);
      b.setAttribute("aria-current", k === i ? "step" : "false");
    });
  }
  function establecerPaso(n) {
    if (n === pasoActual) return;
    pasoActual = n;
    pintarEscenario(n, false);
    escenas.forEach(function (e, k) { e.classList.toggle("is-activa", k === n - 1); });
  }
  function irAPaso(n) {
    var el = $("#paso-" + n);
    if (el) {
      var ancho = window.matchMedia("(min-width: 960px)").matches;
      var r = el.getBoundingClientRect();
      var y = r.top + r.height / 2 + window.scrollY - (ancho ? window.innerHeight * 0.5 : window.innerHeight * 0.62);
      soltarEn = performance.now() + (reducir ? 0 : 1100);
      window.scrollTo({ top: y, behavior: reducir ? "auto" : "smooth" });
    }
    establecerPaso(n);
  }
  btnEsc.addEventListener("click", function () { irAPaso(pasoActual === 5 ? 1 : pasoActual + 1); });
  $$(".pasos button").forEach(function (b) { b.addEventListener("click", function () { irAPaso(Number(b.dataset.ir)); }); });

  /* ---------- Scroll: una sola lectura por fotograma ---------- */
  var pendiente = false, soltarEn = 0;
  var fijoPaso = params.has("paso");
  function alScroll() {
    pendiente = false;
    var doc = document.documentElement, vh = window.innerHeight;
    var max = doc.scrollHeight - vh, p = max > 0 ? Math.min(1, Math.max(0, window.scrollY / max)) : 0;
    railRelleno.style.setProperty("--p", p.toFixed(4));
    barra.style.setProperty("--p", p.toFixed(4));
    railFin.classList.toggle("is-lleno", p > 0.985);
    cab.classList.toggle("is-scroll", window.scrollY > 8);

    var actual = "", ref = vh * 0.45;
    capitulos.forEach(function (s) { var r = s.getBoundingClientRect(); if (r.top <= ref && r.bottom > ref) actual = s.dataset.cap; });
    if (max > 0 && window.scrollY >= max - 4) actual = "lista";
    $$(".rail a, #menu a").forEach(function (a) {
      var k = a.dataset.cap || a.getAttribute("href").slice(1);
      a.setAttribute("aria-current", String(k === actual));
    });

    var activa = null, mejor = 1e9;
    lineasRegla.forEach(function (l) {
      var r = l.getBoundingClientRect(), d = Math.abs(r.top + r.height / 2 - vh * 0.5);
      if (d < mejor) { mejor = d; activa = l; }
    });
    lineasRegla.forEach(function (l) { l.classList.toggle("is-activa", l === activa); });

    if (fijoPaso || performance.now() < soltarEn) return;
    var cuento = $("#cuento").getBoundingClientRect();
    if (cuento.top < vh * 0.75 && cuento.bottom > vh * 0.1) {
      var ancho = window.innerWidth >= 960, esc = escenario.getBoundingClientRect();
      var refEsc = ancho ? vh * 0.5 : esc.bottom + (vh - esc.bottom) * 0.3;
      var mejorN = 1, mejorD = 1e9;
      escenas.forEach(function (e, k) {
        var r = e.getBoundingClientRect(), d = Math.abs(r.top + r.height / 2 - refEsc);
        if (d < mejorD) { mejorD = d; mejorN = k + 1; }
      });
      establecerPaso(mejorN);
    } else if (!pasoActual) { establecerPaso(1); }
  }
  function pedir() { if (!pendiente) { pendiente = true; requestAnimationFrame(alScroll); } }
  window.addEventListener("scroll", pedir, { passive: true });
  window.addEventListener("resize", pedir);

  /* ---------- Matrices de anillos ---------- */
  $$(".matriz").forEach(function (m) {
    var n = +m.dataset.n, total = +m.dataset.total;
    m.style.setProperty("--cols", m.dataset.cols);
    var f = document.createDocumentFragment();
    for (var i = 0; i < total; i++) {
      var s = document.createElement("span");
      if (i < n) { s.className = "on"; s.style.setProperty("--d", Math.min(900, i * 5) + "ms"); }
      f.appendChild(s);
    }
    m.appendChild(f);
  });

  /* ---------- Entradas al verse ---------- */
  function observar() {
    if (!("IntersectionObserver" in window) || estatico) {
      $$(".rev, .matriz").forEach(function (e) { e.classList.add("is-in"); });
      $$("[data-porque]").forEach(teclear);
      return;
    }
    var io = new IntersectionObserver(function (es) {
      es.forEach(function (e) {
        if (!e.isIntersecting) return;
        e.target.classList.add("is-in");
        io.unobserve(e.target);
      });
    }, { threshold: 0.12, rootMargin: "0px 0px -6% 0px" });
    $$(".rev, .matriz").forEach(function (e) { io.observe(e); });
    var io2 = new IntersectionObserver(function (es) {
      es.forEach(function (e) { if (e.isIntersecting) { teclear(e.target); io2.unobserve(e.target); } });
    }, { threshold: 0.6 });
    $$("[data-porque]").forEach(function (e) { io2.observe(e); });
  }

  /* ---------- Acordeón ---------- */
  $$(".acc__btn").forEach(function (b) {
    b.addEventListener("click", function () {
      var abre = b.getAttribute("aria-expanded") !== "true";
      b.setAttribute("aria-expanded", String(abre));
      b.closest(".acc").classList.toggle("is-abierto", abre);
    });
  });

  /* ---------- Lista de espera ---------- */
  var form = $("#lista-form"), inputC = $("#correo"), errC = $("#correo-error"), okBox = $("#lista-ok"), okTxt = $("#ok-texto");
  var chips = $$(".busca__chips .kt-chip"), avisoChips = $("#busca-aviso");
  function seleccion() { return chips.filter(function (c) { return c.getAttribute("aria-pressed") === "true"; }); }
  chips.forEach(function (c) {
    c.addEventListener("click", function () {
      var on = c.getAttribute("aria-pressed") === "true";
      if (!on && seleccion().length >= 2) { avisoChips.textContent = t("maxChips"); return; }
      avisoChips.textContent = "";
      c.setAttribute("aria-pressed", String(!on));
    });
  });
  function validar(v) {
    if (!v) return "errorVacio";
    if (v.indexOf("@") < 0) return "errorArroba";
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(v)) return "errorFormato";
    return "";
  }
  function mostrarError(k) { errorActivo = k; errC.textContent = t(k); errC.hidden = false; inputC.setAttribute("aria-invalid", "true"); }
  function limpiarError() { errorActivo = ""; errC.hidden = true; errC.textContent = ""; inputC.removeAttribute("aria-invalid"); }
  inputC.addEventListener("input", function () { if (errorActivo) limpiarError(); });
  function pintarOk() {
    var datos = null;
    try { datos = JSON.parse(leer(CLAVE_LISTA) || "null"); } catch (e) {}
    okTxt.textContent = t("listaOk").replace("{correo}", datos ? datos.correo : "");
  }
  function verOk(animar) {
    form.hidden = true; okBox.hidden = false; pintarOk();
    var p = $("#porque-ok"); p.classList.remove("is-revelado");
    setTimeout(function () { p.classList.add("is-revelado"); }, animar ? 120 : 0);
    if (animar) okBox.focus();
  }
  form.addEventListener("submit", function (e) {
    e.preventDefault();
    var v = inputC.value.trim(), k = validar(v);
    if (k) { mostrarError(k); inputC.focus(); return; }
    limpiarError();
    guardar(CLAVE_LISTA, JSON.stringify({ correo: v, busca: seleccion().map(function (c) { return c.dataset.v; }), fecha: new Date().toISOString() }));
    verOk(true);
  });
  $("#lista-otro").addEventListener("click", function () {
    borrar(CLAVE_LISTA); form.reset();
    chips.forEach(function (c) { c.setAttribute("aria-pressed", "false"); });
    okBox.hidden = true; form.hidden = false; inputC.focus();
  });

  /* ---------- Arranque ---------- */
  aplicarIdioma(idioma, true);
  if (leer(CLAVE_LISTA)) verOk(false);
  observar();
  if (fijoPaso) establecerPaso(Math.min(5, Math.max(1, +params.get("paso") || 1)));
  alScroll();
})();
