/* Kith - interacción de la guía de marca. Sin dependencias. */
(function () {
  "use strict";

  var reducido = window.matchMedia("(prefers-reduced-motion: reduce)");
  var CLAVE_IDIOMA = "kith-kit5-idioma";
  var CLAVE_ESPERA = "kith-kit5-espera";
  var idioma = "es";

  function leer(clave) {
    try { return window.localStorage.getItem(clave); } catch (e) { return null; }
  }
  function guardar(clave, valor) {
    try { window.localStorage.setItem(clave, valor); return true; } catch (e) { return false; }
  }
  function t(es, en) { return idioma === "en" ? en : es; }

  /* Tostada */
  var tostada = document.querySelector(".tostada");
  var tostadaTimer = null;
  function avisar(texto) {
    tostada.textContent = texto;
    tostada.hidden = false;
    clearTimeout(tostadaTimer);
    tostadaTimer = setTimeout(function () { tostada.hidden = true; }, 2200);
  }

  /* Idioma ES / EN: el español se guarda la primera vez y el inglés vive en data-en */
  var listeners = [];
  function aplicarIdioma(nuevo) {
    idioma = nuevo === "en" ? "en" : "es";
    document.documentElement.lang = idioma;
    document.querySelectorAll("[data-en]").forEach(function (el) {
      if (!el.hasAttribute("data-es")) el.setAttribute("data-es", el.innerHTML);
      el.innerHTML = idioma === "en" ? el.getAttribute("data-en") : el.getAttribute("data-es");
    });
    [["data-en-aria-label", "aria-label"], ["data-en-placeholder", "placeholder"], ["data-en-alt", "alt"]].forEach(function (par) {
      document.querySelectorAll("[" + par[0] + "]").forEach(function (el) {
        var claveEs = "data-es-" + par[1];
        if (!el.hasAttribute(claveEs)) el.setAttribute(claveEs, el.getAttribute(par[1]) || "");
        el.setAttribute(par[1], idioma === "en" ? el.getAttribute(par[0]) : el.getAttribute(claveEs));
      });
    });
    document.title = t("Kith, guía de marca (kit 5)", "Kith, brand guide (kit 5)");
    document.querySelectorAll("[data-idioma]").forEach(function (b) {
      b.setAttribute("aria-pressed", String(b.getAttribute("data-idioma") === idioma));
    });
    guardar(CLAVE_IDIOMA, idioma);
    listeners.forEach(function (fn) { fn(); });
  }
  document.querySelectorAll("[data-idioma]").forEach(function (b) {
    b.addEventListener("click", function () { aplicarIdioma(b.getAttribute("data-idioma")); });
  });

  /* Demo del hero: buscar, cerca, juntos y espera a que pulses "Fin del café".
     Es una demo acotada (unos 5,2 s) y se para sola: el perfil solo se abre si lo pulsas. */
  var hero = document.getElementById("demo-hero");
  var distEl = hero.querySelector(".js-distancia");
  var estadoEl = hero.querySelector(".js-estado");
  var notaEl = hero.querySelector(".js-nota");
  var finBtn = hero.querySelector(".telefono__fin");
  var revelado = hero.querySelector(".telefono__revelado");
  var repetirHero = document.querySelector(".js-repetir-hero");
  var FASES = [
    { id: "buscar", ms: 2000, desde: 24, hasta: 9, es: "Sigue la flecha", en: "Follow the arrow" },
    { id: "cerca", ms: 2000, desde: 9, hasta: 1, es: "Está cerca. Mira a tu alrededor", en: "Close by. Look around" },
    { id: "juntos", ms: 1200, desde: 0, hasta: 0, es: "Os habéis encontrado", en: "You found each other" },
    { id: "listo", ms: 0, desde: 0, hasta: 0, es: "1 h después. Ya podéis pulsarlo", en: "1 h later. You can both press it" },
    { id: "revelar", ms: 0, desde: 0, hasta: 0, es: "Ya sabes quién era", en: "Now you know who it was" }
  ];
  var faseIdx = 0, faseTimer = null, raf = null;

  function pintarFase(f) {
    hero.setAttribute("data-fase", f.id);
    estadoEl.textContent = t(f.es, f.en);
    var listo = f.id === "listo";
    finBtn.disabled = !listo;
    if (listo) finBtn.removeAttribute("tabindex"); else finBtn.setAttribute("tabindex", "-1");
    notaEl.textContent = f.id === "revelar" ? t("Contacto guardado", "Contact saved")
      : listo ? t("Los dos lleváis 1 h aquí", "You've both been here 1 h")
      : t("Se activa tras 1 h juntos", "Unlocks after 1 h together");
    revelado.hidden = f.id !== "revelar";
  }
  function contar(f) {
    cancelAnimationFrame(raf);
    if (f.desde === f.hasta || reducido.matches) { distEl.textContent = String(f.hasta); return; }
    var inicio = performance.now();
    (function paso(ahora) {
      var p = Math.min(1, (ahora - inicio) / f.ms);
      distEl.textContent = String(Math.round(f.desde + (f.hasta - f.desde) * p)); /* lineal, como la luz */
      if (p < 1) raf = requestAnimationFrame(paso);
    })(inicio);
  }
  function irAFase(i) {
    clearTimeout(faseTimer);
    faseIdx = i;
    var f = FASES[i];
    pintarFase(f);
    contar(f);
    if (f.ms > 0) faseTimer = setTimeout(function () { irAFase(i + 1); }, f.ms);
  }
  function empezarHero() {
    clearTimeout(faseTimer);
    cancelAnimationFrame(raf);
    if (reducido.matches) { irAFase(3); distEl.textContent = "0"; return; }
    hero.setAttribute("data-fase", "");
    void hero.offsetWidth; /* reinicia el giro de la flecha */
    irAFase(0);
  }
  finBtn.addEventListener("click", function () {
    if (faseIdx !== 3) return;
    irAFase(4);
    repetirHero.focus();
  });
  repetirHero.addEventListener("click", empezarHero);
  listeners.push(function () { pintarFase(FASES[faseIdx]); });

  /* Símbolo: cuatro estados */
  var demoSimbolo = document.getElementById("demo-simbolo");
  var botonesFase = document.querySelectorAll(".fases [data-fase]");
  function elegirFase(btn) {
    botonesFase.forEach(function (b) { b.setAttribute("aria-checked", String(b === btn)); b.tabIndex = b === btn ? 0 : -1; });
    var fase = btn.getAttribute("data-fase");
    demoSimbolo.setAttribute("data-fase", "");
    void demoSimbolo.offsetWidth; /* reinicia la animación de buscar */
    demoSimbolo.setAttribute("data-fase", fase);
  }
  botonesFase.forEach(function (b, i) {
    b.tabIndex = b.getAttribute("aria-checked") === "true" ? 0 : -1;
    b.addEventListener("click", function () { elegirFase(b); });
    b.addEventListener("keydown", function (ev) {
      var d = ev.key === "ArrowDown" || ev.key === "ArrowRight" ? 1 : ev.key === "ArrowUp" || ev.key === "ArrowLeft" ? -1 : 0;
      if (!d) return;
      ev.preventDefault();
      var sig = botonesFase[(i + d + botonesFase.length) % botonesFase.length];
      sig.focus();
      elegirFase(sig);
    });
  });

  /* Muestras de color: copiar hex */
  document.querySelectorAll(".muestra").forEach(function (b) {
    b.addEventListener("click", function () {
      var hex = b.getAttribute("data-hex");
      var hecho = function () { avisar(t("Copiado ", "Copied ") + hex); };
      if (navigator.clipboard && window.isSecureContext) {
        navigator.clipboard.writeText(hex).then(hecho, function () { copiarAntiguo(hex); hecho(); });
      } else { copiarAntiguo(hex); hecho(); }
    });
  });
  function copiarAntiguo(texto) {
    var ta = document.createElement("textarea");
    ta.value = texto; ta.setAttribute("readonly", ""); ta.style.position = "fixed"; ta.style.opacity = "0";
    document.body.appendChild(ta); ta.select();
    try { document.execCommand("copy"); } catch (e) { /* sin portapapeles: el hex sigue visible en pantalla */ }
    document.body.removeChild(ta);
  }

  /* Tarjeta a ciegas */
  var tarjeta = document.getElementById("tarjeta-ciega");
  var unaHora = tarjeta.querySelector(".js-una-hora");
  var fin = tarjeta.querySelector(".js-fin");
  var finAyuda = tarjeta.querySelector(".js-fin-ayuda");
  var acciones = tarjeta.querySelector(".js-acciones-cita");
  var tcOculto = tarjeta.querySelector(".tarjeta-ciega__oculto");
  var tcVisible = tarjeta.querySelector(".tarjeta-ciega__visible");
  function revelarTarjeta(si) {
    tarjeta.setAttribute("data-revelada", String(si));
    tcVisible.hidden = !si;
    tcOculto.hidden = si;
  }
  var accionesHtml = acciones.innerHTML;
  function textoAyudaFin() {
    if (tarjeta.getAttribute("data-revelada") === "true") return t("Contacto guardado. Kith es esto: gente que conoces de verdad.", "Contact saved. That's Kith: people you actually know.");
    return unaHora.checked ? t("Ya podéis pulsarlo los dos.", "You can both press it now.") : t("Se activa tras 1 h y solo si fuisteis los dos.", "Unlocks after 1 h, and only if you both went.");
  }
  function pintarTarjeta() {
    fin.disabled = !unaHora.checked || tarjeta.getAttribute("data-revelada") === "true";
    finAyuda.textContent = textoAyudaFin();
  }
  unaHora.addEventListener("change", function () {
    if (!unaHora.checked) revelarTarjeta(false);
    pintarTarjeta();
  });
  fin.addEventListener("click", function () {
    revelarTarjeta(true);
    pintarTarjeta();
  });
  acciones.addEventListener("click", function (ev) {
    var btn = ev.target.closest(".js-aceptar, .js-rechazar");
    if (!btn) return;
    var acepta = btn.classList.contains("js-aceptar");
    acciones.setAttribute("data-estado", acepta ? "aceptada" : "rechazada");
    acciones.innerHTML = "";
    var p = document.createElement("p");
    p.setAttribute("role", "status");
    p.textContent = acepta ? t("Café aceptado. Mesa reservada el jueves a las 18:30.", "Coffee accepted. Table booked for Thursday at 18:30.")
                           : t("Sin problema. No le diremos nada a la otra persona.", "No problem. We won't tell the other person anything.");
    var deshacer = document.createElement("button");
    deshacer.type = "button";
    deshacer.className = "enlace-boton";
    deshacer.textContent = t("Deshacer", "Undo");
    deshacer.addEventListener("click", function (e) {
      e.stopPropagation();
      acciones.removeAttribute("data-estado");
      acciones.innerHTML = accionesHtml;
      aplicarTextos(acciones);
    });
    acciones.appendChild(p);
    acciones.appendChild(deshacer);
  });
  function aplicarTextos(raiz) {
    raiz.querySelectorAll("[data-en]").forEach(function (el) {
      if (!el.hasAttribute("data-es")) el.setAttribute("data-es", el.innerHTML);
      el.innerHTML = idioma === "en" ? el.getAttribute("data-en") : el.getAttribute("data-es");
    });
  }
  listeners.push(pintarTarjeta);

  /* Chips: hasta 3 */
  var chips = document.querySelectorAll(".chip");
  chips.forEach(function (c) {
    c.addEventListener("click", function () {
      var activo = c.getAttribute("aria-pressed") === "true";
      var activos = document.querySelectorAll('.chip[aria-pressed="true"]').length;
      if (!activo && activos >= 3) { avisar(t("Máximo 3. Quita uno para elegir otro.", "3 at most. Remove one to pick another.")); return; }
      c.setAttribute("aria-pressed", String(!activo));
    });
  });

  /* Formulario de lista de espera: validación y guardado local */
  var form = document.getElementById("form-espera");
  var campo = document.getElementById("correo");
  var msg = document.getElementById("correo-msg");
  var EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
  var ultimoMsg = null;
  function mostrar(tipo, es, en) {
    ultimoMsg = { tipo: tipo, es: es, en: en };
    msg.setAttribute("data-tipo", tipo);
    msg.textContent = t(es, en);
    campo.setAttribute("aria-invalid", String(tipo === "error"));
    form.removeAttribute("data-estado");
    msg.classList.remove("entra");
    void form.offsetWidth; /* vuelve a correr la línea y el velo en cada mensaje */
    form.setAttribute("data-estado", tipo);
    msg.classList.add("entra");
  }
  form.addEventListener("submit", function (ev) {
    ev.preventDefault();
    var valor = campo.value.trim().toLowerCase();
    if (!valor) { mostrar("error", "Escribe tu correo para apuntarte.", "Type your email to join."); campo.focus(); return; }
    if (!EMAIL.test(valor)) { mostrar("error", "A ese correo le falta algo. Revisa la @ y el dominio.", "That email is missing something. Check the @ and the domain."); campo.focus(); return; }
    var lista = [];
    try { lista = JSON.parse(leer(CLAVE_ESPERA) || "[]"); } catch (e) { lista = []; }
    if (lista.indexOf(valor) !== -1) { mostrar("ok", "Ya estabas en la lista con este correo.", "You were already on the list with this email."); return; }
    var ok = guardar(CLAVE_ESPERA, JSON.stringify(lista.concat([valor])));
    if (!ok) { mostrar("error", "Este navegador no deja guardar datos. Prueba en otro o sin modo privado.", "This browser won't store data. Try another one, or leave private mode."); return; }
    form.reset();
    mostrar("ok", "Apuntado. Guardado en este navegador; todavía no enviamos correos.", "You're on the list. Saved in this browser; we don't send emails yet.");
  });
  campo.addEventListener("input", function () {
    if (campo.getAttribute("aria-invalid") === "true") { campo.setAttribute("aria-invalid", "false"); msg.textContent = ""; ultimoMsg = null; form.removeAttribute("data-estado"); }
  });
  listeners.push(function () { if (ultimoMsg) msg.textContent = t(ultimoMsg.es, ultimoMsg.en); });

  /* Movimiento: tres demos. El estado de reposo (el del HTML) es el final y se lee sin JS.
     Cada demo corre una vez al entrar en pantalla y otra cada vez que pulsas "Repetir". */
  var demos = {
    luz: document.getElementById("demo-luz"),
    velo: document.getElementById("demo-velo"),
    flecha: document.getElementById("demo-flecha")
  };
  var metrosEl = demos.flecha.querySelector(".js-metros");
  var identidad = demos.velo.querySelector(".perfil-demo__contenido");
  var rafMetros = null, timerFlecha = null, timerVelo = null;
  function msVar(nombre) {
    var v = getComputedStyle(document.documentElement).getPropertyValue(nombre).trim();
    return parseFloat(v) || 0;
  }
  function reiniciar(el) { el.classList.remove("corre"); void el.offsetWidth; el.classList.add("corre"); }
  var correr = {
    luz: function () { reiniciar(demos.luz); },
    velo: function () {
      clearTimeout(timerVelo);
      demos.velo.classList.remove("corre");
      demos.velo.setAttribute("data-estado", "tapado");
      identidad.setAttribute("aria-hidden", "true"); /* tapada también para lectores de pantalla */
      timerVelo = setTimeout(function () {
        demos.velo.removeAttribute("data-estado");
        identidad.removeAttribute("aria-hidden");
        reiniciar(demos.velo);
      }, 500);
    },
    flecha: function () {
      cancelAnimationFrame(rafMetros);
      clearTimeout(timerFlecha);
      demos.flecha.setAttribute("data-cerrado", "false");
      reiniciar(demos.flecha);
      var dur = msVar("--kith-dur-revelar"), retardo = 200, inicio = performance.now();
      (function paso(ahora) {
        var p = Math.min(1, Math.max(0, (ahora - inicio - retardo) / (dur || 1)));
        metrosEl.textContent = String(Math.round(12 * (1 - p)));
        if (p < 1) rafMetros = requestAnimationFrame(paso);
        else demos.flecha.setAttribute("data-cerrado", "true"); /* a 0 m se cierra el hueco */
      })(inicio);
    }
  };
  document.querySelectorAll(".js-repetir").forEach(function (b) {
    b.addEventListener("click", function () { if (!reducido.matches) correr[b.getAttribute("data-demo")](); });
  });
  /* Cuando llegas a una demo desplazándote, corre una vez. Antes de que te muevas no pasa nada:
     al cargar, cada demo está en su estado final y todo su texto se lee */
  function vigilarDemos() {
    window.removeEventListener("scroll", vigilarDemos);
    if (!("IntersectionObserver" in window) || reducido.matches) return;
    var vistas = new IntersectionObserver(function (entradas) {
      entradas.forEach(function (en) {
        if (!en.isIntersecting) return;
        vistas.unobserve(en.target);
        var clave = en.target.id.replace("demo-", "");
        if (correr[clave]) correr[clave]();
      });
    }, { threshold: 0.6 });
    Object.keys(demos).forEach(function (k) { vistas.observe(demos[k]); });
  }
  window.addEventListener("scroll", vigilarDemos, { passive: true });

  /* Navegación: marca la sección visible */
  var enlaces = document.querySelectorAll(".barra__nav a");
  if ("IntersectionObserver" in window) {
    var io = new IntersectionObserver(function (entradas) {
      entradas.forEach(function (en) {
        if (!en.isIntersecting) return;
        enlaces.forEach(function (a) { a.setAttribute("aria-current", String(a.getAttribute("href") === "#" + en.target.id)); });
      });
    }, { rootMargin: "-45% 0px -50% 0px" });
    document.querySelectorAll("main section[id]").forEach(function (s) { io.observe(s); });
  }

  /* Arranque */
  aplicarIdioma(leer(CLAVE_IDIOMA) === "en" ? "en" : "es");
  empezarHero();
})();
