/* Guía de marca de Kith, kit 3. Sin dependencias. */
(function () {
  "use strict";

  var reducido = window.matchMedia("(prefers-reduced-motion: reduce)");
  var CLAVE_IDIOMA = "kith-kit3-idioma";
  var CLAVE_ESPERA = "kith-kit3-espera";

  /* Tiempos leídos de tokens.css: con "reducir movimiento" valen 0 y todo salta a su estado final */
  var raiz = document.documentElement;
  function ms(nombre) {
    var v = getComputedStyle(raiz).getPropertyValue(nombre).trim();
    var n = parseFloat(v);
    if (isNaN(n)) return 0;
    return /ms$/.test(v) ? n : n * 1000;
  }

  /* ── Caras de Poso (coordenadas en un fondo de taza de radio 10) ── */
  var CARAS = [
    { ojos: '<path d="M-3.6 -2.6v1.8M3.6 -2.6v1.8"/>', boca: '<path d="M-3.8 2.2q3.8 3.4 7.6 0"/>' },
    { ojos: '<path d="M-5 -1.7h2.8M3.6 -2.6v1.8"/>', boca: '<path d="M-3.2 2.4q3.2 2.8 6.4 0"/>' },
    { ojos: '<circle cx="-3.6" cy="-1.4" r="2.2"/><circle cx="3.6" cy="-1.4" r="2.2"/><path d="M-1.4 -1.4h2.8"/>', boca: '<path d="M-2.2 3.6h4.4"/>' },
    { ojos: '<path d="M-3.6 -2.6v1.8M3.6 -2.6v1.8"/>', boca: '<circle cx="0" cy="3.4" r="1.4"/>' },
    { ojos: '<path d="M-5.2 -4.8q1.6 -1.3 3.2 0M2 -4.8q1.6 -1.3 3.2 0M-3.6 -2v1.4M3.6 -2v1.4"/>', boca: '<path d="M-4.2 1.8q4.2 4 8.4 0"/>' }
  ];

  function pintarCara(el, i) {
    var c = CARAS[i % CARAS.length];
    el.innerHTML = '<g class="k-poso__ojos">' + c.ojos + "</g>" + c.boca;
  }

  /* ── Poso como máquina de estados (las animaciones viven en tokens.css) ──
     lleno, bebiendo (1700 ms), vacio (asoma y parpadea), rellenando (700 ms), lleno */
  function crearPoso(svg) {
    var reloj = null;
    function poner(estado) { svg.setAttribute("data-estado", estado); }
    function tras(dur, fn) { clearTimeout(reloj); reloj = setTimeout(fn, dur); }
    return {
      estado: function () { return svg.getAttribute("data-estado"); },
      beber: function (luego) {
        poner("bebiendo");
        tras(ms("--k-dur-beber"), function () { poner("vacio"); if (luego) luego(); });
      },
      rellenar: function (luego) {
        poner("rellenando");
        tras(ms("--k-dur-rellenar"), function () { poner("lleno"); if (luego) luego(); });
      },
      vaciar: function () { clearTimeout(reloj); poner("vacio"); }
    };
  }

  /* Pulsar con teclado: el aplastamiento de :active no salta con Intro, así que se pone a mano */
  document.addEventListener("click", function (ev) {
    if (ev.detail !== 0) return;
    var b = ev.target.closest && ev.target.closest(".k-btn, .k-chip");
    if (!b || reducido.matches) return;
    b.classList.add("es-pulsado");
    setTimeout(function () { b.classList.remove("es-pulsado"); }, ms("--k-dur-aplastar") + 30);
  });

  /* ── Portada: el punto de la i se bebe una vez al cargar ── */
  var heroCara = document.getElementById("heroCara");
  var heroPoso = crearPoso(document.getElementById("heroPoso"));
  var heroBoton = document.getElementById("heroBoton");
  var caraActual = 0;

  pintarCara(heroCara, caraActual);
  setTimeout(function () { heroPoso.beber(); }, reducido.matches ? 0 : 900);
  heroBoton.addEventListener("click", function () {
    var e = heroPoso.estado();
    if (e === "lleno") { heroPoso.beber(); return; }
    if (e !== "vacio") return;
    heroPoso.rellenar(function () {
      caraActual = (caraActual + 1) % CARAS.length;
      pintarCara(heroCara, caraActual);
      setTimeout(function () { heroPoso.beber(); }, reducido.matches ? 0 : 250);
    });
  });

  /* ── Poso: minutos de café y fin del café ── */
  var poso = crearPoso(document.getElementById("posoSvg"));
  var posoCafe = document.getElementById("posoCafe");
  var posoCara = document.getElementById("posoCara");
  var avatarCara = document.getElementById("avatarCara");
  var minutos = document.getElementById("minutos");
  var minutosVer = document.getElementById("minutosVer");
  var finCafe = document.getElementById("finCafe");
  var revelado = document.getElementById("revelado");
  var caraPoso = 2;
  var terminado = false;

  pintarCara(posoCara, caraPoso);

  function escalaPorMinutos(m) { return 1 - (m / 60) * 0.62; }

  function actualizarMinutos() {
    var m = Number(minutos.value);
    minutosVer.textContent = m + " min";
    posoCafe.style.transform = "scale(" + escalaPorMinutos(m) + ")";
    finCafe.setAttribute("aria-disabled", m < 60 ? "true" : "false");
  }

  function terminar() {
    terminado = true;
    minutos.disabled = true;
    pintarCara(avatarCara, caraPoso);
    /* último sorbo: lo que queda baja a 0 con la curva de sorbo y después asoma la cara */
    posoCafe.style.transform = "scale(0)";
    setTimeout(function () { poso.vaciar(); }, ms("--k-dur-sorbo"));
    revelado.hidden = false;
    revelado.classList.remove("k-llega");
    void revelado.offsetWidth;
    revelado.classList.add("k-llega");
    finCafe.innerHTML = '<span lang="es">Otro café</span><span lang="en">Another coffee</span>';
  }

  function otroCafe() {
    terminado = false;
    caraPoso = (caraPoso + 1) % CARAS.length;
    revelado.hidden = true;
    minutos.disabled = false;
    minutos.value = 0;
    minutosVer.textContent = "0 min";
    finCafe.setAttribute("aria-disabled", "true");
    finCafe.innerHTML = '<span lang="es">Fin del café</span><span lang="en">Coffee&rsquo;s done</span>';
    posoCafe.style.transform = "";
    poso.rellenar(function () { pintarCara(posoCara, caraPoso); actualizarMinutos(); });
  }

  minutos.addEventListener("input", actualizarMinutos);
  finCafe.addEventListener("click", function () {
    if (terminado) { otroCafe(); return; }
    if (finCafe.getAttribute("aria-disabled") === "true") {
      var faltan = 60 - Number(minutos.value);
      avisar("aviso", {
        es: "Faltan " + faltan + " minutos para poder terminar el café.",
        en: faltan + " more minutes before you can finish the coffee."
      });
      return;
    }
    terminar();
  });
  actualizarMinutos();

  /* ── Banco de movimiento ── */
  var bancoPoso = crearPoso(document.getElementById("bancoPoso"));
  var bancoBeber = document.getElementById("bancoBeber");
  function etiquetaBanco(es, en) {
    bancoBeber.innerHTML = '<span lang="es">' + es + '</span><span lang="en">' + en + "</span>";
  }
  bancoBeber.addEventListener("click", function () {
    var e = bancoPoso.estado();
    if (e === "lleno") { bancoPoso.beber(function () { etiquetaBanco("Rellenar", "Refill"); }); }
    else if (e === "vacio") { bancoPoso.rellenar(function () { etiquetaBanco("Beber", "Drink"); }); }
  });

  var pegatinaZona = document.getElementById("pegatinaZona");
  document.getElementById("soltar").addEventListener("click", function () {
    pegatinaZona.classList.remove("es-cayendo");
    void pegatinaZona.offsetWidth; /* reinicia la animación */
    pegatinaZona.classList.add("es-cayendo");
  });

  /* ── Avisos ── */
  var bandeja = document.getElementById("bandeja");
  var TEXTOS_AVISO = {
    info: { es: "Tu café es mañana a las 9:30 en Café Lumbre.", en: "Your coffee is tomorrow at 9:30 at Café Lumbre." },
    "info-no": { es: "Hecho. No volveremos a juntaros esta semana.", en: "Done. We won't pair you two again this week." },
    ok: { es: "Café confirmado. Te avisamos 1 hora antes.", en: "Coffee confirmed. We'll remind you 1 hour before." },
    aviso: { es: "Faltan 12 minutos para poder terminar el café.", en: "12 more minutes before you can finish the coffee." },
    error: { es: "Ese correo no está completo. Revisa lo que va después de la @.", en: "That email isn't complete. Check what comes after the @." }
  };

  function avisar(tipo, texto) {
    var t = texto || TEXTOS_AVISO[tipo];
    var el = document.createElement("div");
    var clase = tipo === "info" || tipo === "info-no" ? "" : " k-aviso--" + tipo;
    el.className = "k-aviso" + clase;
    el.setAttribute("role", tipo === "error" ? "alert" : "status");
    el.innerHTML = '<span><span lang="es"></span><span lang="en"></span></span>';
    el.querySelector('[lang="es"]').textContent = t.es;
    el.querySelector('[lang="en"]').textContent = t.en;
    bandeja.appendChild(el);
    while (bandeja.children.length > 3) bandeja.removeChild(bandeja.firstChild);
    setTimeout(function () { if (el.parentNode) el.parentNode.removeChild(el); }, 4000);
  }

  document.querySelectorAll("[data-aviso]").forEach(function (b) {
    b.addEventListener("click", function () { avisar(b.getAttribute("data-aviso")); });
  });

  /* ── Chips ── */
  document.querySelectorAll(".k-chip").forEach(function (chip) {
    chip.addEventListener("click", function () {
      chip.setAttribute("aria-pressed", chip.getAttribute("aria-pressed") === "true" ? "false" : "true");
    });
  });

  /* ── Campo: lista de espera guardada en este navegador ── */
  var form = document.getElementById("formEspera");
  var correo = document.getElementById("correo");
  var msg = document.getElementById("correoMsg");
  var MENSAJES = {
    vacio: { es: "Escribe tu correo para apuntarte.", en: "Type your email to sign up." },
    mal: { es: "Ese correo no está completo. Revisa lo que va después de la @.", en: "That email isn't complete. Check what comes after the @." },
    ok: { es: "Estás en la lista. Guardado en este navegador: es una demo sin servidor.", en: "You're on the list. Saved in this browser: it's a demo with no server." },
    ya: { es: "Ya estabas en la lista con este correo.", en: "You were already on the list with this email." }
  };
  var ultimoMensaje = null;

  function ponerMensaje(clave, estado) {
    ultimoMensaje = { clave: clave, estado: estado };
    var t = MENSAJES[clave];
    msg.className = "form__msg es-" + estado;
    msg.textContent = t[document.documentElement.lang] || t.es;
    void msg.offsetWidth; /* el mensaje llega con muelle cada vez que cambia */
    msg.classList.add("k-llega");
  }

  function leerLista() {
    try { return JSON.parse(localStorage.getItem(CLAVE_ESPERA)) || []; } catch (e) { return []; }
  }

  form.addEventListener("submit", function (ev) {
    ev.preventDefault();
    var valor = correo.value.trim().toLowerCase();
    if (!valor) { correo.setAttribute("aria-invalid", "true"); ponerMensaje("vacio", "error"); correo.focus(); return; }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(valor)) { correo.setAttribute("aria-invalid", "true"); ponerMensaje("mal", "error"); correo.focus(); return; }
    correo.removeAttribute("aria-invalid");
    var lista = leerLista();
    if (lista.indexOf(valor) !== -1) { ponerMensaje("ya", "ok"); return; }
    try {
      localStorage.setItem(CLAVE_ESPERA, JSON.stringify(lista.concat([valor])));
      ponerMensaje("ok", "ok");
      form.reset();
    } catch (e) {
      ponerMensaje("mal", "error");
    }
  });
  correo.addEventListener("input", function () {
    if (correo.getAttribute("aria-invalid")) { correo.removeAttribute("aria-invalid"); msg.textContent = ""; ultimoMensaje = null; }
  });

  /* ── Encontrarse: flecha y distancia ── */
  var PASOS_BRUJULA = [
    { m: "24 m", giro: -40, es: "Acércate, está a tu izquierda.", en: "Get closer, they're on your left." },
    { m: "12 m", giro: -12, es: "Sigue recto, al fondo de la barra.", en: "Keep going, at the end of the bar." },
    { m: "4 m", giro: 18, es: "Casi, un poco a la derecha.", en: "Almost there, a little to the right." },
    { m: "1 m", giro: 0, es: "Ya estáis, saluda.", en: "You're both here, say hi." }
  ];
  var pasoBrujula = 0;
  var flecha = document.getElementById("flecha");
  var distancia = document.getElementById("distancia");
  var pista = document.getElementById("pista");
  document.getElementById("acercarse").addEventListener("click", function () {
    pasoBrujula = (pasoBrujula + 1) % PASOS_BRUJULA.length;
    var p = PASOS_BRUJULA[pasoBrujula];
    flecha.style.transform = "rotate(" + p.giro + "deg)";
    distancia.textContent = p.m;
    distancia.classList.remove("k-llega");
    void distancia.offsetWidth;
    distancia.classList.add("k-llega");
    pista.innerHTML = '<span lang="es"></span><span lang="en"></span>';
    pista.querySelector('[lang="es"]').textContent = p.es;
    pista.querySelector('[lang="en"]').textContent = p.en;
  });

  /* ── Cabecera: blanca al salir de la portada ── */
  var cabecera = document.getElementById("cabecera");
  var portada = document.getElementById("portada");
  if ("IntersectionObserver" in window) {
    new IntersectionObserver(function (entradas) {
      cabecera.classList.toggle("es-fuera", !entradas[0].isIntersecting);
    }, { rootMargin: "-64px 0px 0px 0px" }).observe(portada);
  }

  /* ── Idioma ── */
  var botonesIdioma = document.querySelectorAll("[data-idioma]");
  function ponerIdioma(lang) {
    document.documentElement.lang = lang;
    botonesIdioma.forEach(function (b) { b.setAttribute("aria-pressed", b.getAttribute("data-idioma") === lang ? "true" : "false"); });
    document.querySelectorAll("[data-ph-" + lang + "]").forEach(function (el) { el.placeholder = el.getAttribute("data-ph-" + lang); });
    document.title = lang === "en" ? "Kith, brand guide: Butano" : "Kith, guía de marca: Butano";
    if (ultimoMensaje) ponerMensaje(ultimoMensaje.clave, ultimoMensaje.estado);
    try { localStorage.setItem(CLAVE_IDIOMA, lang); } catch (e) { /* sin almacenamiento: no pasa nada */ }
  }
  botonesIdioma.forEach(function (b) {
    b.addEventListener("click", function () { ponerIdioma(b.getAttribute("data-idioma")); });
  });
  var guardado = null;
  try { guardado = localStorage.getItem(CLAVE_IDIOMA); } catch (e) { guardado = null; }
  if (guardado === "en" || guardado === "es") ponerIdioma(guardado);
})();
