/* Kith, landing A (producto). Sin dependencias. */
(function () {
  "use strict";

  var $ = function (s, r) { return (r || document).querySelector(s); };
  var $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };
  var bi = function (es, en) { return '<span lang="es">' + es + '</span><span lang="en">' + en + "</span>"; };
  var clamp = function (v) { return Math.max(0, Math.min(1, v)); };
  var reducido = window.matchMedia("(prefers-reduced-motion: reduce)");
  var escritorio = window.matchMedia("(min-width: 1000px)");
  var html = document.documentElement;

  var almacen = {
    leer: function (k) { try { return window.localStorage.getItem(k); } catch (e) { return null; } },
    guardar: function (k, v) { try { window.localStorage.setItem(k, v); return true; } catch (e) { return false; } }
  };
  var CLAVE_IDIOMA = "kith-kit3-idioma";
  var CLAVE_LISTA = "kith-kit3-a-espera";

  /* ── Piezas dibujadas ─────────────────────────────────── */
  function taza(extra) {
    return '<svg class="taza ' + (extra || "") + '" viewBox="0 0 120 120" aria-hidden="true" focusable="false">' +
      '<circle class="plato" cx="60" cy="60" r="53"/><path class="asa" d="M95 60H105"/>' +
      '<circle class="tz" cx="60" cy="60" r="36"/>' +
      '<g class="cara"><path class="ojo" pathLength="1" d="M52 55v2"/><path class="ojo" pathLength="1" d="M68 55v2"/><path pathLength="1" d="M52 65c4 4 12 4 16 0"/></g>' +
      '<g class="cafe"><circle cx="60" cy="60" r="27"/><path class="brillo" d="M43 52a18 18 0 0 1 12-11"/></g></svg>';
  }
  var BARRA_ESTADO = '<div class="estado"><span>9:41</span><span class="estado__der">' +
    '<svg viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1"/><rect x="5" y="5.5" width="3" height="6.5" rx="1"/><rect x="10" y="3" width="3" height="9" rx="1"/><rect x="15" y="0" width="3" height="12" rx="1"/></svg>' +
    '<svg viewBox="0 0 27 12"><rect x="0.5" y="0.5" width="23" height="11" rx="3.5" fill="none" stroke="currentColor" opacity=".45"/><rect x="2" y="2" width="20" height="8" rx="2"/><rect x="25" y="4" width="2" height="4" rx="1" opacity=".45"/></svg></span></div>';

  function montarPiezas() {
    $$("[data-taza]").forEach(function (el) {
      var v = el.getAttribute("data-taza");
      var extra = "";
      if (v === "lista" || v === "exito") extra = "cara-ok";
      el.innerHTML = taza(extra);
      var svg = el.firstChild;
      if (v === "lista" || v === "exito") svg.style.setProperty("--cafe", "0");
    });
    $$(".esc").forEach(function (e) { e.insertAdjacentHTML("afterbegin", BARRA_ESTADO); });
  }

  /* ── Idioma ───────────────────────────────────────────── */
  var TITULO = { es: "Kith: cafés profesionales a ciegas", en: "Kith: blind professional coffees" };
  var DESC = {
    es: "No sabrás con quién. Sabrás por qué. Kith junta a dos profesionales que pueden ayudarse y les reserva un café en un bar. Hasta el fin del café no sabes quién es.",
    en: "You won't know who. You'll know why. Kith pairs two professionals who can help each other and books them a coffee at a venue. You don't learn who it is until the coffee ends."
  };
  var idioma = "es";

  function setIdioma(l, guardarEleccion) {
    idioma = l === "en" ? "en" : "es";
    html.lang = idioma;
    var cap = idioma === "es" ? "Es" : "En";
    $$("[data-idioma]").forEach(function (b) { b.setAttribute("aria-pressed", String(b.getAttribute("data-idioma") === idioma)); });
    $$("[data-ph-es]").forEach(function (e) { e.setAttribute("placeholder", e.dataset["ph" + cap]); });
    $$("[data-al-es]").forEach(function (e) { e.setAttribute("aria-label", e.dataset["al" + cap]); });
    document.title = TITULO[idioma];
    var d = $('meta[name="description"]');
    if (d) d.setAttribute("content", DESC[idioma]);
    if (guardarEleccion) almacen.guardar(CLAVE_IDIOMA, idioma);
    etiquetaPausa();
  }

  /* ── Menú móvil ───────────────────────────────────────── */
  function iniciarMenu() {
    var btn = $("#menu-btn"), nav = $("#nav");
    function cerrar() { nav.classList.remove("abierto"); btn.setAttribute("aria-expanded", "false"); }
    btn.addEventListener("click", function () {
      var abierto = nav.classList.toggle("abierto");
      btn.setAttribute("aria-expanded", String(abierto));
    });
    $$("a", nav).forEach(function (a) { a.addEventListener("click", cerrar); });
    document.addEventListener("keydown", function (e) { if (e.key === "Escape") { cerrar(); } });
    window.addEventListener("resize", cerrar);
  }

  /* ── El móvil ─────────────────────────────────────────── */
  var zona = $("#zona"), movil = $("#movil"), escs = $$(".esc"), leyendaEl = $("#leyenda"), pausaBtn = $("#pausa");
  var DUR = [5600, 5400, 5200, 5400, 6400, 7400];
  var LEYENDAS = [
    ["1. Respondes siete preguntas.", "1. You answer seven questions."],
    ["2. Te llega un porqué. Nada más.", "2. You get a why. Nothing else."],
    ["3. La cita ya tiene día, hora y bar.", "3. The coffee already has a day, time and venue."],
    ["4. En el bar, os buscáis con el móvil.", "4. At the venue, you find each other with your phones."],
    ["5. Al acabar el café, pulsáis el botón.", "5. When the coffee ends, you press the button."],
    ["Ahora sí, se ve quién es.", "Now you can see who it is."]
  ];
  var escena = -1, modo = "auto", pausado = reducido.matches, visible = true, encadenar = false;
  var t = 0, ultimo = 0, ultMin = -1, congelado = false;
  var elDist = $(".js-dist"), elMin = $(".js-min"), elFrase = $(".js-frase");

  function faltan(m) {
    if (m <= 0) return bi("Ya puedes terminar el café.", "You can finish the coffee now.");
    if (m === 1) return bi("Falta 1 minuto para poder terminar el café.", "1 more minute before you can finish the coffee.");
    return bi("Faltan " + m + " minutos para poder terminar el café.", m + " more minutes before you can finish the coffee.");
  }

  function aplicarPausa() { zona.classList.toggle("pausado", pausado || !visible || document.hidden); }
  function etiquetaPausa() {
    if (!pausaBtn) return;
    var txt = pausado ? (idioma === "es" ? "Reanudar animación" : "Resume animation") : (idioma === "es" ? "Pausar animación" : "Pause animation");
    pausaBtn.setAttribute("aria-label", txt);
    pausaBtn.setAttribute("aria-pressed", String(pausado));
  }

  function irA(n, o) {
    o = o || {};
    var m = o.modo || "auto";
    if (n === escena && m === modo && !o.forzar) return;
    var anterior = escs[escena];
    escena = n; modo = m; encadenar = !!o.encadenar; t = 0; ultMin = -1;
    escs.forEach(function (e, i) { if (i !== n) e.classList.remove("on"); });
    var e = escs[n];
    if (o.forzar || (anterior === e)) { e.classList.remove("on"); void e.offsetWidth; }
    // estado inicial de los contadores
    if (n === 3) { e.dataset.fase = "lejos"; elDist.textContent = "24"; }
    if (n === 4) { e.dataset.lista = "0"; e.dataset.pulsado = "0"; elMin.textContent = "12"; elFrase.innerHTML = faltan(12); }
    e.classList.add("on");
    zona.dataset.escena = n;
    zona.dataset.modo = m;
    zona.style.setProperty("--dur", DUR[n] + "ms");
    leyendaEl.innerHTML = bi(LEYENDAS[n][0], LEYENDAS[n][1]);
    if (reducido.matches) { t = 99999; pintar(); }
  }

  function pintar() {
    if (escena === 3) {
      var p = clamp((t - 500) / 3100);
      elDist.textContent = Math.round(24 - 20 * (1 - Math.pow(1 - p, 2)));
      escs[3].dataset.fase = t > 3700 ? "cerca" : "lejos";
    } else if (escena === 4) {
      var q = clamp((t - 400) / 3000);
      var m = Math.ceil(12 * (1 - q));
      if (m !== ultMin) { ultMin = m; elMin.textContent = m; elFrase.innerHTML = faltan(m); }
      escs[4].dataset.lista = t > 3600 ? "1" : "0";
      escs[4].dataset.pulsado = t > 5000 ? "1" : "0";
    }
  }

  function avanzar() {
    if (t < DUR[escena]) return;
    if (modo === "auto") irA(escena >= 5 ? 1 : escena + 1);
    else if (encadenar && escena === 4) irA(5, { modo: "fijo" });
  }

  function bucle(ts) {
    window.requestAnimationFrame(bucle);
    var dt = Math.min(ts - ultimo, 100);
    ultimo = ts;
    if (pausado || !visible || document.hidden || reducido.matches) return;
    t += dt;
    pintar();
    avanzar();
  }

  function escalar() {
    var s;
    if (escritorio.matches) s = Math.min(1, (Math.min(window.innerHeight, 900) - 64 - 150) / 700);
    else s = Math.min(0.98, Math.min(window.innerWidth - 40, 380) / 340);
    movil.style.setProperty("--s", Math.max(0.55, s).toFixed(3));
  }

  function iniciarMovil() {
    escalar();
    window.addEventListener("resize", escalar);
    pausaBtn.addEventListener("click", function () {
      pausado = !pausado; aplicarPausa(); etiquetaPausa();
    });
    $$(".dot").forEach(function (d) {
      d.addEventListener("click", function () {
        pausado = false; aplicarPausa(); etiquetaPausa();
        irA(+d.getAttribute("data-ir"), { modo: "auto", forzar: true });
      });
    });
    $$(".ver-movil").forEach(function (b) {
      b.addEventListener("click", function () {
        var n = +b.getAttribute("data-ver");
        pausado = false; aplicarPausa(); etiquetaPausa();
        irA(n, { modo: "fijo", encadenar: n === 4, forzar: true });
        zona.scrollIntoView({ behavior: reducido.matches ? "auto" : "smooth", block: "center" });
      });
    });
    new IntersectionObserver(function (es) { visible = es[0].isIntersecting; aplicarPausa(); }, { threshold: 0.05 }).observe(zona);
    document.addEventListener("visibilitychange", aplicarPausa);

    // el móvil sigue a los pasos mientras se hace scroll (solo en escritorio)
    var io = new IntersectionObserver(function (es) {
      es.forEach(function (e) {
        if (!escritorio.matches || congelado) return;
        e.target.classList.toggle("activo", e.isIntersecting);
        if (e.isIntersecting) {
          var n = +e.target.getAttribute("data-escena");
          irA(n, { modo: "fijo", encadenar: n === 4 });
        }
      });
    }, { rootMargin: "-42% 0px -42% 0px" });
    $$(".paso").forEach(function (p) { io.observe(p); });
    new IntersectionObserver(function (es) {
      if (es[0].isIntersecting && modo === "fijo" && escritorio.matches && !congelado) irA(1, { modo: "auto" });
    }, { rootMargin: "-30% 0px -30% 0px" }).observe($("#portada"));

    var param = /[?&]escena=(\d)/.exec(window.location.search);
    congelado = !!param;
    if (param && +param[1] >= 0 && +param[1] <= 5) irA(+param[1], { modo: "fijo" });
    else irA(1, { modo: "auto" });
    aplicarPausa(); etiquetaPausa();
    window.requestAnimationFrame(function (ts) { ultimo = ts; bucle(ts); });
  }

  /* ── La regla ─────────────────────────────────────────── */
  function iniciarRegla() {
    var R = { yo: true, otra: false, min: 35, revelado: false };
    var panel = $("#panel-regla"), tazaEl = $("#regla-taza"), estado = $("#regla-estado");
    var fin = $("#regla-fin"), otra = $("#regla-otra"), rango = $("#min"), salida = $("#min-out");
    var swYo = $("#sw-yo"), swOtra = $("#sw-otra");
    var svg = tazaEl.firstChild;

    function pintarRegla() {
      var listo = R.yo && R.otra && R.min >= 60;
      var nivel = R.revelado ? 0 : 1 - 0.66 * clamp(R.min / 60);
      svg.style.setProperty("--cafe", nivel.toFixed(3));
      svg.classList.toggle("cara-ok", R.revelado);
      salida.textContent = R.min + " min";
      rango.setAttribute("aria-valuetext", R.min + " min");
      swYo.setAttribute("aria-checked", String(R.yo));
      swOtra.setAttribute("aria-checked", String(R.otra));
      panel.classList.toggle("revelado", R.revelado);
      fin.hidden = R.revelado;
      otra.hidden = !R.revelado;
      fin.setAttribute("aria-disabled", String(!listo));
      if (R.revelado) {
        estado.innerHTML = bi("Ahora sí: esta es Marta.", "Now you know: this is Marta.") +
          '<span class="panel__sub">' + bi("Perfil de ejemplo. Ya sois kith.", "Sample profile. You're kith now.") + "</span>";
      } else if (!R.yo && !R.otra) {
        estado.innerHTML = bi("Faltáis los dos. Sin los dos en la mesa, no hay revelado.", "Neither of you is here yet. Without both at the table, nothing is revealed.");
      } else if (!R.otra) {
        estado.innerHTML = bi("Falta la otra persona. Sin los dos en la mesa, no hay revelado.", "The other person isn't here yet. Without both at the table, nothing is revealed.");
      } else if (!R.yo) {
        estado.innerHTML = bi("Faltas tú. Sin los dos en la mesa, no hay revelado.", "You're not here yet. Without both at the table, nothing is revealed.");
      } else {
        estado.innerHTML = faltan(Math.max(0, 60 - R.min));
      }
    }
    swYo.addEventListener("click", function () { R.yo = !R.yo; pintarRegla(); });
    swOtra.addEventListener("click", function () { R.otra = !R.otra; pintarRegla(); });
    rango.addEventListener("input", function () { R.min = +rango.value; pintarRegla(); });
    fin.addEventListener("click", function () {
      if (fin.getAttribute("aria-disabled") === "true") {
        estado.classList.remove("flash"); void estado.offsetWidth; estado.classList.add("flash");
        return;
      }
      R.revelado = true; pintarRegla();
      svg.classList.add("parpadea");
      window.setTimeout(function () { svg.classList.remove("parpadea"); }, 1200);
      otra.focus();
    });
    otra.addEventListener("click", function () { R.revelado = false; R.otra = false; R.min = 35; rango.value = 35; pintarRegla(); swOtra.focus(); });
    pintarRegla();
  }

  /* ── Los datos ────────────────────────────────────────── */
  function iniciarDatos() {
    var DATOS = [
      { n: 63, t: 200, es: "profesionales se sienten incómodos haciendo networking.", en: "professionals say networking makes them uncomfortable." },
      { n: 40, t: 200, es: "piden algo cara a cara cuando describen su herramienta ideal.", en: "ask for something face to face when they describe their ideal tool." },
      { n: 291, t: 415, es: "relaciones son débiles.", en: "relationships are weak ties." },
      { n: 196, t: 415, es: "relaciones en las que la persona no se atrevería a pedir ayuda.", en: "relationships where the person wouldn't dare ask for help." },
      { n: 91, t: 200, es: "reciben a menudo mensajes que parecen escritos con IA.", en: "often get messages that look written by AI." }
    ];
    var caja = $("#puntos"), nEl = $("#datos-n"), deEl = $("#datos-de"), frase = $("#datos-frase");
    var chips = $$("#datos-chips .k-chip"), total = 0, cuenta = 0;

    function contar(a, b) {
      if (reducido.matches) { nEl.textContent = b; return; }
      var ini = window.performance.now(), id = ++cuenta;
      (function paso(ts) {
        if (id !== cuenta) return;
        var p = clamp((ts - ini) / 420);
        nEl.textContent = Math.round(a + (b - a) * (1 - Math.pow(1 - p, 3)));
        if (p < 1) window.requestAnimationFrame(paso);
      })(ini);
    }
    function mostrar(i) {
      var d = DATOS[i];
      chips.forEach(function (c, j) { c.setAttribute("aria-pressed", String(j === i)); });
      if (d.t !== total) {
        total = d.t;
        caja.style.setProperty("--cols", d.t === 200 ? 20 : 25);
        var s = "";
        for (var k = 0; k < d.t; k++) s += '<i class="punto"></i>';
        caja.innerHTML = s;
      }
      $$(".punto", caja).forEach(function (p, k) {
        p.style.setProperty("--d", (k < d.n ? Math.min(k * 6, 520) : 0) + "ms");
        p.classList.toggle("on", k < d.n);
      });
      contar(parseInt(nEl.textContent, 10) || 0, d.n);
      deEl.innerHTML = bi("de " + d.t, "of " + d.t);
      frase.innerHTML = '<span class="sr">' + bi(d.n + " de " + d.t + " ", d.n + " of " + d.t + " ") + "</span>" + bi(d.es, d.en);
    }
    chips.forEach(function (c, i) { c.addEventListener("click", function () { mostrar(i); }); });
    mostrar(0);
  }

  /* ── Bares ────────────────────────────────────────────── */
  function iniciarBares() {
    var LOC = [
      { nombre: "Café Lumbre", x: 140, y: 130 },
      { nombre: "Bar Tizón", x: 340, y: 100 },
      { nombre: "Casa Brasa", x: 360, y: 250 }
    ];
    var A = { x: 70, y: 270 }, B = { x: 205, y: 285 };
    var chips = $$("#bares-chips .k-chip"), pins = $$(".pin"), res = $("#bares-res");
    var rutaA = $("#ruta-a"), rutaB = $("#ruta-b");

    function mostrar(i) {
      chips.forEach(function (c) { c.setAttribute("aria-pressed", String(+c.getAttribute("data-b") === i)); });
      pins.forEach(function (p) { p.classList.toggle("on", +p.getAttribute("data-b") === i); });
      if (i < 0) {
        rutaA.classList.remove("on"); rutaB.classList.remove("on");
        res.innerHTML = bi("Ningún local paga en la zona. Kith elige un sitio de la zona.", "No venue pays in the area. Kith picks a spot in the area.");
        return;
      }
      var l = LOC[i];
      rutaA.setAttribute("d", "M" + A.x + " " + A.y + "V" + l.y + "H" + l.x);
      rutaB.setAttribute("d", "M" + B.x + " " + B.y + "H" + l.x + "V" + l.y);
      rutaA.classList.add("on"); rutaB.classList.add("on");
      res.innerHTML = bi("La cita va a " + l.nombre + ". Es el local destacado de la zona.", "The coffee goes to " + l.nombre + ". It's the featured venue in the area.");
    }
    chips.forEach(function (c) { c.addEventListener("click", function () { mostrar(+c.getAttribute("data-b")); }); });
    pins.forEach(function (p) { p.addEventListener("click", function () { mostrar(+p.getAttribute("data-b")); }); });
    mostrar(0);
  }

  /* ── Preguntas ────────────────────────────────────────── */
  function iniciarFaq() {
    var items = $$(".acordeon__item");
    items.forEach(function (it) {
      var b = $(".acordeon__btn", it);
      b.addEventListener("click", function () {
        var abrir = b.getAttribute("aria-expanded") !== "true";
        items.forEach(function (o) { o.classList.remove("abierto"); $(".acordeon__btn", o).setAttribute("aria-expanded", "false"); });
        if (abrir) { it.classList.add("abierto"); b.setAttribute("aria-expanded", "true"); }
      });
    });
  }

  /* ── Lista de espera ──────────────────────────────────── */
  function leerLista() {
    try { var v = JSON.parse(almacen.leer(CLAVE_LISTA) || "[]"); return Array.isArray(v) ? v : []; } catch (e) { return []; }
  }
  function iniciarLista() {
    var form = $("#form-lista"), correo = $("#correo"), ciudad = $("#ciudad"), err = $("#err-correo");
    var aviso = $("#aviso-form"), exito = $("#exito"), otro = $("#otro-correo");
    var chips = $$("#rol-chips .k-chip"), rol = "profesional";

    function setRol(r) {
      rol = r;
      chips.forEach(function (c) { c.setAttribute("aria-pressed", String(c.getAttribute("data-rol") === r)); });
    }
    chips.forEach(function (c) { c.addEventListener("click", function () { setRol(c.getAttribute("data-rol")); }); });
    $("#cta-bar").addEventListener("click", function () { setRol("bar"); });

    function mostrarError(es, en) {
      err.innerHTML = bi(es, en); err.hidden = false;
      correo.setAttribute("aria-invalid", "true"); correo.focus();
    }
    function limpiar() { err.hidden = true; aviso.hidden = true; correo.removeAttribute("aria-invalid"); }
    correo.addEventListener("input", limpiar);

    function verExito() { form.hidden = true; exito.hidden = false; }
    form.addEventListener("submit", function (ev) {
      ev.preventDefault();
      limpiar();
      var v = correo.value.trim();
      if (!v) { mostrarError("Escribe tu correo para apuntarte.", "Enter your email to sign up."); return; }
      if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(v)) {
        mostrarError("Ese correo no está completo. Revisa lo que va después de la @.", "That email isn't complete. Check what comes after the @.");
        return;
      }
      var lista = leerLista();
      var existe = lista.some(function (x) { return x.correo.toLowerCase() === v.toLowerCase(); });
      if (existe) { aviso.innerHTML = bi("Ese correo ya está en la lista.", "That email is already on the list."); aviso.hidden = false; return; }
      lista.push({ correo: v, rol: rol, ciudad: ciudad.value.trim(), fecha: new Date().toISOString(), origen: "landing-a" });
      if (!almacen.guardar(CLAVE_LISTA, JSON.stringify(lista))) {
        aviso.innerHTML = bi("Este navegador no deja guardar datos. Activa el almacenamiento local y vuelve a probar.", "This browser won't let us save data. Turn on local storage and try again.");
        aviso.hidden = false; return;
      }
      verExito(); exito.focus();
    });
    otro.addEventListener("click", function () {
      exito.hidden = true; form.hidden = false; form.reset(); setRol("profesional"); limpiar(); correo.focus();
    });
    if (leerLista().length) verExito();
  }

  /* ── Entrada al hacer scroll ──────────────────────────── */
  function iniciarRevelar() {
    var els = $$(".rev");
    if (!("IntersectionObserver" in window)) { els.forEach(function (e) { e.classList.add("visto"); }); return; }
    var io = new IntersectionObserver(function (es) {
      es.forEach(function (e) { if (e.isIntersecting) { e.target.classList.add("visto"); io.unobserve(e.target); } });
    }, { threshold: 0.08, rootMargin: "0px 0px -40px 0px" });
    els.forEach(function (e) { io.observe(e); });
  }

  /* ── Arranque ─────────────────────────────────────────── */
  montarPiezas();
  var pedido = /[?&]lang=(es|en)/.exec(window.location.search);
  setIdioma(pedido ? pedido[1] : (almacen.leer(CLAVE_IDIOMA) || "es"), false);
  $$("[data-idioma]").forEach(function (b) {
    b.addEventListener("click", function () { setIdioma(b.getAttribute("data-idioma"), true); });
  });
  iniciarMenu();
  iniciarMovil();
  iniciarRegla();
  iniciarDatos();
  iniciarBares();
  iniciarFaq();
  iniciarLista();
  iniciarRevelar();
})();
