/* Guía de marca de Kith. Sin dependencias. Los objetos viven en objetos.js (se carga antes). */
(function () {
  "use strict";

  var raiz = document.documentElement;
  var reducido = window.matchMedia("(prefers-reduced-motion: reduce)");
  var K = window.KithObjetos;
  var CLAVE_IDIOMA = "kith-idioma";
  var CLAVE_ESPERA = "kith-espera";
  var ms = K.ms;

  function reiniciarClase(el, clase) { el.classList.remove(clase); void el.offsetWidth; el.classList.add(clase); }
  function bilingue(es, en) { return '<span lang="es">' + es + '</span><span lang="en">' + en + "</span>"; }

  /* Pulsar con teclado: el aplastamiento de :active no salta con Intro, así que se pone a mano */
  document.addEventListener("click", function (ev) {
    if (ev.detail !== 0 || reducido.matches) return;
    var b = ev.target.closest && ev.target.closest(".k-btn, .k-chip");
    if (!b) return;
    b.classList.add("es-pulsado");
    setTimeout(function () { b.classList.remove("es-pulsado"); }, ms("--k-dur-aplastar") + 30);
  });

  /* Poso como máquina de estados: lleno, bebiendo (1700 ms), vacío (asoma y parpadea), rellenando (700 ms) */
  function crearPoso(svg) {
    var reloj = 0;
    function poner(e) { svg.setAttribute("data-estado", e); }
    function tras(dur, fn) { clearTimeout(reloj); reloj = setTimeout(fn, dur); }
    return {
      estado: function () { return svg.getAttribute("data-estado"); },
      beber: function (luego) { poner("bebiendo"); tras(ms("--k-dur-beber"), function () { poner("vacio"); if (luego) luego(); }); },
      rellenar: function (luego) { poner("rellenando"); tras(ms("--k-dur-rellenar"), function () { poner("lleno"); if (luego) luego(); }); }
    };
  }

  /* ── Portada: el punto de la i se bebe una vez al cargar ── */
  var heroCara = document.getElementById("heroCara");
  var heroPoso = crearPoso(document.getElementById("heroPoso"));
  var caraHero = 0;
  K.pintarCara(heroCara, caraHero);
  setTimeout(function () { heroPoso.beber(); }, reducido.matches ? 0 : 1100);
  document.getElementById("heroBoton").addEventListener("click", function () {
    var e = heroPoso.estado();
    if (e === "lleno") { heroPoso.beber(); return; }
    if (e !== "vacio") return;
    heroPoso.rellenar(function () {
      caraHero += 1;
      K.pintarCara(heroCara, caraHero);
      setTimeout(function () { heroPoso.beber(); }, reducido.matches ? 0 : 250);
    });
  });

  /* ── Poso: beber y rellenar ── */
  var posoCara = document.getElementById("posoCara");
  var poso = crearPoso(document.getElementById("posoSvg"));
  var botonPoso = document.getElementById("posoBeber");
  var caraPoso = 2;
  K.pintarCara(posoCara, caraPoso);
  botonPoso.addEventListener("click", function () {
    var e = poso.estado();
    if (e === "lleno") { poso.beber(function () { botonPoso.innerHTML = bilingue("Rellenar", "Refill"); }); }
    else if (e === "vacio") {
      poso.rellenar(function () { caraPoso += 1; K.pintarCara(posoCara, caraPoso); botonPoso.innerHTML = bilingue("Beber", "Drink"); });
    }
  });

  /* ── Chips ── */
  document.querySelectorAll(".k-chip").forEach(function (chip) {
    chip.addEventListener("click", function () {
      chip.setAttribute("aria-pressed", chip.getAttribute("aria-pressed") === "true" ? "false" : "true");
    });
  });

  /* ── Avisos ── */
  var bandeja = document.getElementById("bandeja");
  var TEXTOS_AVISO = {
    info: { es: "Tu café es mañana a las 9:30 en Nova House.", en: "Your coffee is tomorrow at 9:30 at Nova House." },
    aviso: { es: "Faltan 12 minutos para poder terminar el café.", en: "12 more minutes before you can finish the coffee." },
    error: { es: "Ese correo no está completo. Revisa lo que va después de la @.", en: "That email isn't complete. Check what comes after the @." }
  };
  function avisar(tipo) {
    var t = TEXTOS_AVISO[tipo];
    var el = document.createElement("p");
    el.className = "k-aviso" + (tipo === "info" ? "" : " k-aviso--" + tipo);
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

  /* ── Lista de espera: se guarda en este navegador ── */
  var form = document.getElementById("formEspera");
  var correo = document.getElementById("correo");
  var msg = document.getElementById("correoMsg");
  var pastilla = form.querySelector(".espera__pastilla");
  var ok = document.getElementById("esperaOk");
  var MENSAJES = {
    vacio: { es: "Escribe tu correo para apuntarte.", en: "Type your email to sign up." },
    mal: { es: "Ese correo no está completo. Revisa lo que va después de la @.", en: "That email isn't complete. Check what comes after the @." },
    ya: { es: "Ya estabas en la lista con este correo.", en: "You were already on the list with this email." }
  };
  var ultimo = null;
  function ponerMensaje(clave) {
    ultimo = clave;
    msg.textContent = clave ? (MENSAJES[clave][raiz.lang] || MENSAJES[clave].es) : "";
    if (clave) reiniciarClase(msg, "k-llega");
  }
  function leerLista() { try { return JSON.parse(localStorage.getItem(CLAVE_ESPERA)) || []; } catch (e) { return []; } }
  function fallo(clave) {
    correo.setAttribute("aria-invalid", "true");
    ponerMensaje(clave);
    if (!reducido.matches) reiniciarClase(pastilla, "es-sacude");
    correo.focus();
  }
  form.addEventListener("submit", function (ev) {
    ev.preventDefault();
    var valor = correo.value.trim().toLowerCase();
    if (!valor) { fallo("vacio"); return; }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(valor)) { fallo("mal"); return; }
    correo.removeAttribute("aria-invalid");
    var lista = leerLista();
    if (lista.indexOf(valor) !== -1) { ponerMensaje("ya"); return; }
    try { localStorage.setItem(CLAVE_ESPERA, JSON.stringify(lista.concat([valor]))); } catch (e) { fallo("mal"); return; }
    ponerMensaje(null);
    form.reset();
    form.hidden = true;
    ok.hidden = false;
    reiniciarClase(ok.querySelector(".espera__poso"), "k-cae");
    reiniciarClase(ok.querySelector(".espera__anotado"), "k-llega");
    ok.querySelector(".espera__anotado").setAttribute("tabindex", "-1");
    ok.querySelector(".espera__anotado").focus({ preventScroll: true });
  });
  correo.addEventListener("input", function () {
    if (correo.getAttribute("aria-invalid")) { correo.removeAttribute("aria-invalid"); ponerMensaje(null); }
  });
  document.getElementById("esperaOtro").addEventListener("click", function () {
    ok.hidden = true;
    form.hidden = false;
    correo.focus();
  });

  /* ── Rejilla superpuesta ── */
  var capa = document.getElementById("rejillaCapa");
  var verRejilla = document.getElementById("verRejilla");
  verRejilla.addEventListener("click", function () {
    var activa = capa.hidden;
    capa.hidden = !activa;
    verRejilla.setAttribute("aria-pressed", activa ? "true" : "false");
    verRejilla.innerHTML = activa ? bilingue("Quitar rejilla", "Hide grid") : bilingue("Ver rejilla", "Show grid");
  });

  /* ── Ensayo 1: el sobre ligado al scroll, con un deslizador que hace de scroll ── */
  function marcarFila(tabla, t) {
    var filas = tabla.querySelectorAll("tr[data-t]");
    var actual = null;
    filas.forEach(function (f) { if (Number(f.getAttribute("data-t")) <= t) actual = f; });
    filas.forEach(function (f) { f.classList.toggle("es-ahora", f === actual); });
  }
  function llenarRango(r) { r.style.setProperty("--lleno", ((r.value - r.min) / (r.max - r.min) * 100).toFixed(1) + "%"); }

  var sobre = document.getElementById("sobreEnsayo");
  var sobreRango = document.getElementById("sobreRango");
  var sobreVer = document.getElementById("sobreVer");
  var sobreTabla = document.getElementById("sobreFotogramas");
  function pintarSobre(p) {
    K.abrirSobre(sobre, p / 100);
    sobreVer.textContent = Math.round(p) + " %";
    sobreRango.value = Math.round(p);
    llenarRango(sobreRango);
    marcarFila(sobreTabla, p);
  }
  var pararSobre = function () {};
  sobreRango.addEventListener("input", function () { pararSobre(); pintarSobre(Number(sobreRango.value)); });
  document.getElementById("sobreReproducir").addEventListener("click", function () {
    pararSobre();
    pararSobre = K.reproducir(1600, function (t) { pintarSobre(t / 16); });
  });
  pintarSobre(0);

  /* ── Ensayo 2: el fin del café, congelable en cualquier ms ── */
  var fin = K.crearServilleta(document.getElementById("servilletaEnsayo"));
  var finRango = document.getElementById("finRango");
  var finVer = document.getElementById("finVer");
  var finTabla = document.getElementById("finFotogramas");
  function pintarEnsayo(t) {
    K.pintarFin(fin, t);
    finVer.textContent = Math.round(t) + " ms";
    finRango.value = Math.round(t);
    llenarRango(finRango);
    marcarFila(finTabla, t);
  }
  var pararFin = function () {};
  finRango.addEventListener("input", function () { pararFin(); pintarEnsayo(Number(finRango.value)); });
  document.getElementById("finReproducir").addEventListener("click", function () {
    pararFin();
    pararFin = K.reproducir(K.FIN.total, pintarEnsayo);
  });
  pintarEnsayo(0);

  /* ── Curvas: al pasar o con el foco, un punto recorre la curva y una muestra se mueve con ella. Una vez, sin bucle ── */
  function jugar(fila) { if (!reducido.matches) reiniciarClase(fila, "es-juega"); }
  document.querySelectorAll(".curvas tbody tr").forEach(function (fila) {
    var boton = fila.querySelector(".curva__ver");
    fila.addEventListener("pointerenter", function (ev) { if (ev.pointerType === "mouse") jugar(fila); });
    boton.addEventListener("focus", function () { jugar(fila); });
    boton.addEventListener("click", function () { jugar(fila); });
  });
  /* Tiempos: cada barra se llena en sus milisegundos */
  document.querySelectorAll(".tiempos tbody tr").forEach(function (fila) {
    fila.addEventListener("pointerenter", function (ev) { if (ev.pointerType === "mouse") jugar(fila); });
  });

  /* ── Menú de la cabecera: las rayas giran a equis ── */
  var menuDemo = document.getElementById("menuDemo");
  function etiquetaMenu() {
    var abierto = menuDemo.getAttribute("aria-expanded") === "true";
    var es = abierto ? "Cerrar menú" : "Abrir menú", en = abierto ? "Close menu" : "Open menu";
    menuDemo.setAttribute("data-aria-es", es);
    menuDemo.setAttribute("data-aria-en", en);
    menuDemo.setAttribute("aria-label", raiz.lang === "en" ? en : es);
  }
  menuDemo.addEventListener("click", function () {
    menuDemo.setAttribute("aria-expanded", menuDemo.getAttribute("aria-expanded") === "true" ? "false" : "true");
    etiquetaMenu();
  });

  /* ── Idioma ── */
  var botonesIdioma = document.querySelectorAll("[data-idioma]");
  function ponerIdioma(lang) {
    raiz.lang = lang;
    botonesIdioma.forEach(function (b) { b.setAttribute("aria-pressed", b.getAttribute("data-idioma") === lang ? "true" : "false"); });
    document.querySelectorAll("[data-ph-" + lang + "]").forEach(function (el) { el.placeholder = el.getAttribute("data-ph-" + lang); });
    document.querySelectorAll("[data-aria-" + lang + "]").forEach(function (el) { el.setAttribute("aria-label", el.getAttribute("data-aria-" + lang)); });
    document.querySelectorAll("[data-txt-" + lang + "]").forEach(function (el) { el.textContent = el.getAttribute("data-txt-" + lang); });
    document.title = lang === "en" ? "Kith, brand guide" : "Kith, guía de marca";
    if (ultimo) ponerMensaje(ultimo);
    try { localStorage.setItem(CLAVE_IDIOMA, lang); } catch (e) { /* sin almacenamiento: no pasa nada */ }
  }
  botonesIdioma.forEach(function (b) { b.addEventListener("click", function () { ponerIdioma(b.getAttribute("data-idioma")); }); });
  var guardado = null;
  try { guardado = localStorage.getItem(CLAVE_IDIOMA); } catch (e) { guardado = null; }
  if (guardado === "en" || guardado === "es") ponerIdioma(guardado);
})();
