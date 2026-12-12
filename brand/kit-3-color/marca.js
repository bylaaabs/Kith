/* Guía de marca de Kith, kit 3. Sin dependencias. */
(function () {
  "use strict";

  var reducido = window.matchMedia("(prefers-reduced-motion: reduce)");
  var CLAVE_IDIOMA = "kith-kit3-idioma";
  var CLAVE_ESPERA = "kith-kit3-espera";

  /* ── Caras de Poso (coordenadas en un fondo de taza de radio 10) ── */
  var CARAS = [
    { ojos: '<path d="M-3.6 -2.6v1.8M3.6 -2.6v1.8"/>', boca: '<path d="M-3.8 2.2q3.8 3.4 7.6 0"/>' },
    { ojos: '<path d="M-5 -1.7h2.8M3.6 -2.6v1.8"/>', boca: '<path d="M-3.2 2.4q3.2 2.8 6.4 0"/>' },
    { ojos: '<circle cx="-3.6" cy="-1.4" r="2.2"/><circle cx="3.6" cy="-1.4" r="2.2"/><path d="M-1.4 -1.4h2.8"/>', boca: '<path d="M-2.2 3.6h4.4"/>' },
    { ojos: '<path d="M-3.6 -2.6v1.8M3.6 -2.6v1.8"/>', boca: '<circle cx="0" cy="3.4" r="1.4"/>' },
    { ojos: '<path d="M-5.2 -4.8q1.6 -1.3 3.2 0M2 -4.8q1.6 -1.3 3.2 0M-3.6 -2v1.4M3.6 -2v1.4"/>', boca: '<path d="M-4.2 1.8q4.2 4 8.4 0"/>' }
  ];
  var caraActual = 0;

  function pintarCara(el, i) {
    var c = CARAS[i % CARAS.length];
    el.innerHTML = '<g class="ojos">' + c.ojos + "</g>" + c.boca;
  }

  function parpadear(cara) {
    var ojos = cara.querySelector(".ojos");
    if (!ojos || reducido.matches || !ojos.animate) return;
    ojos.animate(
      [{ transform: "scaleY(1)" }, { transform: "scaleY(0.1)", offset: 0.35 }, { transform: "scaleY(1)" }],
      { duration: 200, easing: "ease-in-out" }
    );
  }

  function mostrarCara(cara) {
    cara.classList.add("es-visible");
    if (reducido.matches || !cara.animate) return;
    cara.animate(
      [{ opacity: 0, transform: "scale(0.7)" }, { opacity: 1, transform: "scale(1)" }],
      { duration: 600, easing: "cubic-bezier(0.34, 1.56, 0.64, 1)" }
    );
    setTimeout(function () { parpadear(cara); }, 900);
    setTimeout(function () { parpadear(cara); }, 1160);
  }

  /* Tres sorbos con pausas: escala del café de 1 a 0 */
  var SORBOS = [
    { transform: "scale(1)", easing: "cubic-bezier(0.55, 0, 0.35, 1)" },
    { transform: "scale(0.74)", offset: 0.22 },
    { transform: "scale(0.74)", offset: 0.4, easing: "cubic-bezier(0.55, 0, 0.35, 1)" },
    { transform: "scale(0.42)", offset: 0.62 },
    { transform: "scale(0.42)", offset: 0.78, easing: "cubic-bezier(0.55, 0, 0.35, 1)" },
    { transform: "scale(0)" }
  ];

  function fijarCafe(cafe, escala) {
    cafe.style.transform = "scale(" + escala + ")";
  }

  /* ── Portada: el punto de la i se bebe una vez al cargar ── */
  var heroCafe = document.getElementById("heroCafe");
  var heroCara = document.getElementById("heroCara");
  var heroBoton = document.getElementById("heroBoton");
  var heroLleno = true;

  function beberPortada() {
    heroLleno = false;
    if (reducido.matches || !heroCafe.animate) {
      fijarCafe(heroCafe, 0);
      mostrarCara(heroCara);
      return;
    }
    var anim = heroCafe.animate(SORBOS, { duration: 3000, fill: "forwards" });
    /* El final se fija por reloj, no por onfinish: así no depende de que la pestaña pinte fotogramas */
    setTimeout(function () {
      fijarCafe(heroCafe, 0);
      anim.cancel();
      mostrarCara(heroCara);
    }, 3000);
  }

  function rellenarPortada() {
    heroCara.classList.remove("es-visible");
    caraActual = (caraActual + 1) % CARAS.length;
    pintarCara(heroCara, caraActual);
    heroLleno = true;
    if (reducido.matches || !heroCafe.animate) { fijarCafe(heroCafe, 1); return; }
    var anim = heroCafe.animate(
      [{ transform: "scale(0)" }, { transform: "scale(1)" }],
      { duration: 700, easing: "cubic-bezier(0.22, 0.61, 0.36, 1)" }
    );
    fijarCafe(heroCafe, 1);
    setTimeout(function () { anim.cancel(); beberPortada(); }, 1100);
  }

  pintarCara(heroCara, caraActual);
  if (reducido.matches) {
    beberPortada();
  } else {
    setTimeout(beberPortada, 900);
  }
  heroBoton.addEventListener("click", function () {
    if (heroLleno) { beberPortada(); } else { rellenarPortada(); }
  });

  /* ── Poso: minutos de café y fin del café ── */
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
    fijarCafe(posoCafe, escalaPorMinutos(m));
    finCafe.setAttribute("aria-disabled", m < 60 ? "true" : "false");
  }

  function terminar() {
    terminado = true;
    minutos.disabled = true;
    pintarCara(avatarCara, caraPoso);
    var desde = escalaPorMinutos(60);
    if (!reducido.matches && posoCafe.animate) {
      posoCafe.animate(
        [{ transform: "scale(" + desde + ")" }, { transform: "scale(0)" }],
        { duration: 900, easing: "cubic-bezier(0.55, 0, 0.35, 1)" }
      );
    }
    fijarCafe(posoCafe, 0);
    setTimeout(function () { mostrarCara(posoCara); }, reducido.matches ? 0 : 700);
    revelado.hidden = false;
    requestAnimationFrame(function () {
      requestAnimationFrame(function () { revelado.classList.remove("es-oculto"); });
    });
    finCafe.innerHTML = '<span lang="es">Otro café</span><span lang="en">Another coffee</span>';
  }

  function otroCafe() {
    terminado = false;
    caraPoso = (caraPoso + 1) % CARAS.length;
    posoCara.classList.remove("es-visible");
    pintarCara(posoCara, caraPoso);
    revelado.classList.add("es-oculto");
    revelado.hidden = true;
    minutos.disabled = false;
    minutos.value = 0;
    if (!reducido.matches && posoCafe.animate) {
      posoCafe.animate([{ transform: "scale(0)" }, { transform: "scale(1)" }], { duration: 700, easing: "cubic-bezier(0.22, 0.61, 0.36, 1)" });
    }
    finCafe.innerHTML = '<span lang="es">Fin del café</span><span lang="en">Coffee\'s done</span>';
    actualizarMinutos();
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
    { m: "24 m", giro: -40, es: "Acércate. Está a tu izquierda.", en: "Get closer. They're on your left." },
    { m: "12 m", giro: -12, es: "Sigue recto, al fondo de la barra.", en: "Keep going, at the end of the bar." },
    { m: "4 m", giro: 18, es: "Casi. Un poco a la derecha.", en: "Almost. A little to the right." },
    { m: "1 m", giro: 0, es: "Ya estáis. Saluda.", en: "You're here. Say hi." }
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
    pista.innerHTML = '<span lang="es"></span><span lang="en"></span>';
    pista.querySelector('[lang="es"]').textContent = p.es;
    pista.querySelector('[lang="en"]').textContent = p.en;
  });

  /* ── Demos de movimiento ── */
  var estilos = getComputedStyle(document.documentElement);
  document.querySelectorAll(".tiempo").forEach(function (fila) {
    var bola = fila.querySelector(".pista i");
    var boton = fila.querySelector("button");
    boton.addEventListener("click", function () {
      if (reducido.matches || !bola.animate) return;
      var ancho = fila.querySelector(".pista").clientWidth - 28;
      var dur = parseInt(estilos.getPropertyValue(fila.getAttribute("data-dur")), 10) || 240;
      var ease = fila.getAttribute("data-ease");
      var marcos;
      if (ease === "sorbos") {
        marcos = [
          { transform: "translateX(0)", easing: "cubic-bezier(0.55, 0, 0.35, 1)" },
          { transform: "translateX(" + ancho * 0.26 + "px)", offset: 0.22 },
          { transform: "translateX(" + ancho * 0.26 + "px)", offset: 0.4, easing: "cubic-bezier(0.55, 0, 0.35, 1)" },
          { transform: "translateX(" + ancho * 0.58 + "px)", offset: 0.62 },
          { transform: "translateX(" + ancho * 0.58 + "px)", offset: 0.78, easing: "cubic-bezier(0.55, 0, 0.35, 1)" },
          { transform: "translateX(" + ancho + "px)" }
        ];
        bola.animate(marcos, { duration: dur, fill: "forwards" });
      } else {
        bola.animate(
          [{ transform: "translateX(0)" }, { transform: "translateX(" + ancho + "px)" }],
          { duration: dur, easing: estilos.getPropertyValue(ease).trim(), fill: "forwards" }
        );
      }
    });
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
