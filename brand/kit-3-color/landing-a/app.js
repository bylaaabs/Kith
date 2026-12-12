/* Kith, landing A (recorrido con móvil fijo). Sin dependencias. */
(function () {
  "use strict";

  var $ = function (s, r) { return (r || document).querySelector(s); };
  var $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };
  var bi = function (es, en) { return '<span lang="es">' + es + '</span><span lang="en">' + en + "</span>"; };
  var html = document.documentElement;
  var escritorio = window.matchMedia("(min-width: 1000px)");
  var reducido = window.matchMedia("(prefers-reduced-motion: reduce)");

  var almacen = {
    leer: function (k) { try { return window.localStorage.getItem(k); } catch (e) { return null; } },
    guardar: function (k, v) { try { window.localStorage.setItem(k, v); return true; } catch (e) { return false; } }
  };
  var CLAVE_IDIOMA = "kith-kit3-idioma";
  var CLAVE_LISTA = "kith-kit3-a-espera";

  /* Lee un tiempo de tokens.css (con reducir movimiento valen 0) */
  function ms(token) {
    var v = parseFloat(getComputedStyle(html).getPropertyValue(token));
    return isNaN(v) ? 0 : v;
  }
  function reinicia(el, clase) { el.classList.remove(clase); void el.offsetWidth; el.classList.add(clase); }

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
  }

  /* ── Aplastar con teclado (el ratón y el dedo ya lo hacen con :active) ── */
  function iniciarAplastar() {
    var SEL = ".k-btn, .k-chip, .momento, .interr, .p-btn";
    document.addEventListener("keydown", function (e) {
      if (e.key !== " " && e.key !== "Enter") return;
      var b = e.target.closest && e.target.closest(SEL);
      if (b) b.classList.add("es-pulsado");
    });
    document.addEventListener("keyup", function (e) {
      var b = e.target.closest && e.target.closest(SEL);
      if (b) window.setTimeout(function () { b.classList.remove("es-pulsado"); }, ms("--k-dur-aplastar"));
    });
    document.addEventListener("focusout", function (e) {
      var b = e.target.closest && e.target.closest(SEL);
      if (b) b.classList.remove("es-pulsado");
    });
  }

  /* ── Poso: máquina de estados (ver tokens.css) ────────── */
  function poso(el, estado) { el.setAttribute("data-estado", estado); }
  function beber(el) {
    window.clearTimeout(el._t);
    poso(el, "bebiendo");
    el._t = window.setTimeout(function () { poso(el, "vacio"); }, ms("--k-dur-beber"));
  }
  function rellenar(el) {
    window.clearTimeout(el._t);
    poso(el, "rellenando");
    el._t = window.setTimeout(function () { poso(el, "lleno"); }, ms("--k-dur-rellenar"));
  }

  /* ── Recorrido: el móvil cambia de pantalla ───────────── */
  function iniciarRecorrido() {
    var movil = $("#movil");
    var pants = $$(".pant", movil);
    var botones = $$(".momento");
    var detalles = $$(".detalle > div");
    var ficha = $("#ficha"), fin = $("#fin-movil"), repetir = $("#repetir"), nota = $("#fin-nota");
    var actual = 0, timers = [], pausaIO = 0;

    function limpiarTimers() { timers.forEach(window.clearTimeout); timers = []; }

    /* Buscar: 24 m, 12 m, 4 m. La flecha y el punto se acomodan con muelle */
    function fase(p, nombre, dist) {
      p.setAttribute("data-fase", nombre);
      $(".js-dist", p).textContent = dist;
    }
    function correrBuscar() {
      var p = pants[3];
      limpiarTimers();
      fase(p, "lejos", 24);
      if (reducido.matches) { fase(p, "cerca", 4); return; }
      timers.push(window.setTimeout(function () { fase(p, "medio", 12); }, 1100));
      timers.push(window.setTimeout(function () { fase(p, "cerca", 4); }, 2200));
    }

    function reiniciarFin() {
      ficha.hidden = true; ficha.classList.remove("cae");
      fin.hidden = false; repetir.hidden = true; nota.hidden = false;
    }

    function activar(n) {
      if (n === actual) return;
      var vieja = pants[actual], nueva = pants[n];
      pants.forEach(function (p) { p.removeAttribute("data-saliente"); });
      vieja.removeAttribute("data-activa");
      vieja.setAttribute("data-saliente", "");
      nueva.setAttribute("data-activa", "");
      nueva.classList.remove("entra"); void nueva.offsetWidth; nueva.classList.add("entra");
      window.setTimeout(function () { vieja.removeAttribute("data-saliente"); }, ms("--k-dur-rebote"));
      actual = n;
      botones.forEach(function (b, i) { b.setAttribute("aria-pressed", String(i === n)); });
      detalles.forEach(function (d, i) { d.hidden = i !== n; });
      limpiarTimers();
      if (n === 3) correrBuscar(); else if (pants[3].getAttribute("data-fase") !== "lejos") { fase(pants[3], "lejos", 24); }
      if (n === 4) reiniciarFin();
    }

    botones.forEach(function (b) {
      b.addEventListener("click", function () {
        var n = +b.getAttribute("data-n");
        activar(n);
        if (escritorio.matches) {
          /* mientras baja hasta el botón, el observador no salta por las pantallas de en medio */
          pausaIO = Date.now() + 1000;
          b.scrollIntoView({ block: "center", behavior: reducido.matches ? "auto" : "smooth" });
        }
      });
    });

    /* En escritorio, cada momento que llega al centro de la vista activa su pantalla.
       El estado inicial (momento 1) ya está pintado: esto solo cambia de pantalla. */
    if ("IntersectionObserver" in window) {
      var io = new IntersectionObserver(function (es) {
        if (!escritorio.matches || Date.now() < pausaIO) return;
        es.forEach(function (e) { if (e.isIntersecting) activar(+e.target.getAttribute("data-n")); });
      }, { rootMargin: "-45% 0px -45% 0px", threshold: 0 });
      botones.forEach(function (b) { io.observe(b); });
    }

    /* Fin del café con peso: se aplasta, y la ficha cae y rebota una vez */
    fin.addEventListener("click", function () {
      ficha.hidden = false;
      reinicia(ficha, "cae");
      fin.hidden = true; nota.hidden = true; repetir.hidden = false;
    });
    repetir.addEventListener("click", function () { reiniciarFin(); fin.focus(); });
  }

  /* ── La regla: el interruptor gigante ─────────────────── */
  function iniciarRegla() {
    var sw = $("#sw"), fin = $("#regla-fin"), estado = $("#regla-estado"), p = $("#poso-regla");
    function decir(es, en) { estado.innerHTML = bi(es, en); reinicia(estado, "nuevo"); }
    function pintar(si, anunciar) {
      sw.setAttribute("aria-checked", String(si));
      fin.setAttribute("aria-disabled", String(!si));
      if (si) { beber(p); } else { rellenar(p); }
      if (anunciar) {
        if (si) decir("Con los dos en la mesa y una hora de café, el botón se abre.", "With both of you at the table and an hour of coffee, the button opens.");
        else decir("Sin los dos en la mesa, Fin del café sigue bloqueado y nadie ve nada.", "Without both of you at the table, Coffee's done stays locked and nobody sees anything.");
      }
    }
    sw.addEventListener("click", function () { pintar(sw.getAttribute("aria-checked") !== "true", true); });
    fin.addEventListener("click", function () {
      if (fin.getAttribute("aria-disabled") === "true") {
        decir("Bloqueado: falta que los dos hayáis ido. Sin eso, no hay nombre.", "Locked: you both need to have shown up. Without that, there's no name.");
        return;
      }
      decir("Hecho. Ahora los dos veis nombre, foto, empresa y cargo.", "Done. Now you both see name, photo, company and role.");
    });
    decir("Sin los dos en la mesa, Fin del café sigue bloqueado y nadie ve nada.", "Without both of you at the table, Coffee's done stays locked and nobody sees anything.");
    estado.classList.remove("nuevo");
  }

  /* ── Locales ──────────────────────────────────────────── */
  function iniciarBares() {
    var chips = $$("#bares-chips .k-chip"), pins = $$("#mapa .pin"), res = $("#bares-res");
    var nombres = ["Café Lumbre", "Bar Tizón", "Casa Brasa"];
    function mostrar(i) {
      chips.forEach(function (c) { c.setAttribute("aria-pressed", String(+c.getAttribute("data-b") === i)); });
      pins.forEach(function (p) {
        var on = +p.getAttribute("data-b") === i;
        p.classList.toggle("on", on);
        p.classList.remove("k-cae");
        if (on) reinicia(p, "k-cae");
      });
      if (i < 0) res.innerHTML = bi("Ningún local paga en esta zona, así que no hay sitio destacado.", "No venue pays in this area, so there's no featured spot.");
      else res.innerHTML = bi("La cita va a " + nombres[i] + ", el local destacado de la zona.", "The coffee goes to " + nombres[i] + ", the featured venue in the area.");
    }
    chips.forEach(function (c) { c.addEventListener("click", function () { mostrar(+c.getAttribute("data-b")); }); });
    pins.forEach(function (p) { p.addEventListener("click", function () { mostrar(+p.getAttribute("data-b")); }); });
    mostrar(0);
    pins.forEach(function (p) { p.classList.remove("k-cae"); });
  }

  /* ── Lista de espera ──────────────────────────────────── */
  function leerLista() {
    try { var v = JSON.parse(almacen.leer(CLAVE_LISTA) || "[]"); return Array.isArray(v) ? v : []; } catch (e) { return []; }
  }
  function iniciarLista() {
    var form = $("#form-lista"), correo = $("#correo"), err = $("#err-correo");
    var aviso = $("#aviso-form"), exito = $("#exito"), otro = $("#otro-correo"), p = $("#poso-exito");
    var chips = $$("#rol-chips .k-chip"), rol = "profesional";

    function setRol(r) {
      rol = r;
      chips.forEach(function (c) { c.setAttribute("aria-pressed", String(c.getAttribute("data-rol") === r)); });
    }
    chips.forEach(function (c) { c.addEventListener("click", function () { setRol(c.getAttribute("data-rol")); }); });
    $("#cta-bar").addEventListener("click", function () { setRol("bar"); });

    function mostrarError(es, en) {
      err.innerHTML = bi(es, en); err.hidden = false;
      reinicia(err, "k-llega");
      correo.setAttribute("aria-invalid", "true"); correo.focus();
    }
    function limpiar() { err.hidden = true; aviso.hidden = true; correo.removeAttribute("aria-invalid"); }
    correo.addEventListener("input", limpiar);

    function verExito(animar) {
      form.hidden = true; exito.hidden = false;
      poso(p, "lleno");
      if (animar) window.requestAnimationFrame(function () { beber(p); }); else poso(p, "vacio");
    }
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
      if (existe) { aviso.innerHTML = bi("Ese correo ya está en la lista.", "That email is already on the list."); aviso.hidden = false; reinicia(aviso, "k-llega"); return; }
      lista.push({ correo: v, rol: rol, fecha: new Date().toISOString(), origen: "landing-a" });
      if (!almacen.guardar(CLAVE_LISTA, JSON.stringify(lista))) {
        aviso.innerHTML = bi("Este navegador no deja guardar datos. Activa el almacenamiento local y vuelve a probar.", "This browser won't let us save data. Turn on local storage and try again.");
        aviso.hidden = false; return;
      }
      verExito(true); exito.focus();
    });
    otro.addEventListener("click", function () {
      exito.hidden = true; form.hidden = false; form.reset(); setRol("profesional"); limpiar(); correo.focus();
    });
    if (leerLista().length) verExito(false);
  }

  /* ── Arranque ─────────────────────────────────────────── */
  var pedido = /[?&]lang=(es|en)/.exec(window.location.search);
  setIdioma(pedido ? pedido[1] : (almacen.leer(CLAVE_IDIOMA) || "es"), false);
  $$("[data-idioma]").forEach(function (b) {
    b.addEventListener("click", function () { setIdioma(b.getAttribute("data-idioma"), true); });
  });
  iniciarAplastar();
  iniciarRecorrido();
  iniciarRegla();
  iniciarBares();
  iniciarLista();
})();
