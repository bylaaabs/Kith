/* Kith, guía de marca: lo común de la página. Sin dependencias.
   - window.KithGuia: curvas y tiempos leídos de tokens.css, reproducir(), idioma.
   - Idioma ES / EN (clave kith.lang, la misma que la landing), cabecera que toma el color del capítulo,
     índice en hoja (dialog), rejilla superpuesta, Poso de la portada y del capítulo Poso, cotas y curvas.
   Sin IntersectionObserver: un scroll con requestAnimationFrame y posiciones guardadas. */
(function () {
  "use strict";
  var raiz = document.documentElement;
  var reducido = window.matchMedia("(prefers-reduced-motion: reduce)");
  var estilo = getComputedStyle(raiz);

  function token(nombre) { return estilo.getPropertyValue(nombre).trim(); }
  function ms(nombre, porDefecto) {
    var v = token(nombre), n = parseFloat(v);
    if (isNaN(n)) return porDefecto;
    return /ms$/.test(v) ? n : /s$/.test(v) ? n * 1000 : n;
  }

  /* Cúbica de Bézier como la de CSS: x(t) se invierte por Newton y, si no converge, por bisección */
  function bezier(x1, y1, x2, y2) {
    function eje(a1, a2, t) { var u = 1 - t; return 3 * u * u * t * a1 + 3 * u * t * t * a2 + t * t * t; }
    function deriv(a1, a2, t) { var u = 1 - t; return 3 * u * u * a1 + 6 * u * t * (a2 - a1) + 3 * t * t * (1 - a2); }
    return function (x) {
      if (x <= 0) return 0;
      if (x >= 1) return 1;
      var t = x;
      for (var i = 0; i < 8; i++) {
        var d = deriv(x1, x2, t);
        if (Math.abs(d) < 1e-6) break;
        var nt = t - (eje(x1, x2, t) - x) / d;
        if (nt < 0 || nt > 1) break;
        t = nt;
      }
      if (Math.abs(eje(x1, x2, t) - x) > 1e-4) {
        var lo = 0, hi = 1;
        for (var j = 0; j < 30; j++) { t = (lo + hi) / 2; if (eje(x1, x2, t) < x) lo = t; else hi = t; }
      }
      return eje(y1, y2, t);
    };
  }
  function curva(nombre, porDefecto) {
    var m = token(nombre).match(/cubic-bezier\(([^)]+)\)/);
    var p = (m ? m[1] : porDefecto).split(",").map(Number);
    var f = bezier(p[0], p[1], p[2], p[3]);
    f.puntos = p;
    return f;
  }
  var E = {
    muelle: curva("--k-ease-muelle", "0.34,1.56,0.64,1"),
    "muelle-largo": curva("--g-ease-muelle-largo", "0.3,1.15,0.5,1"),
    caida: curva("--k-ease-caida", "0.55,0,1,0.45"),
    aplastar: curva("--k-ease-aplastar", "0.3,0,0.4,1"),
    sorbo: curva("--k-ease-sorbo", "0.55,0,0.35,1"),
    bisagra: curva("--k-ease-bisagra", "0.45,0,0.15,1.25")
  };

  /* Reproduce de 0 a dur ms. Con movimiento reducido salta al final. Devuelve una función para parar */
  function reproducir(dur, pintar, alFinal) {
    if (reducido.matches) { pintar(dur); if (alFinal) alFinal(); return function () {}; }
    var t0 = null, id = 0, vivo = true;
    function paso(ahora) {
      if (!vivo) return;
      if (t0 === null) t0 = ahora;
      var t = Math.min(dur, ahora - t0);
      pintar(t);
      if (t < dur) id = requestAnimationFrame(paso);
      else if (alFinal) alFinal();
    }
    id = requestAnimationFrame(paso);
    return function () { vivo = false; cancelAnimationFrame(id); };
  }

  /* ── Idioma ── */
  var oyentes = [];
  function idioma() { return raiz.lang === "en" ? "en" : "es"; }
  function texto(es, en) { return idioma() === "en" ? en : es; }
  function traducirAtributos() {
    var l = idioma();
    document.querySelectorAll("[data-a]").forEach(function (el) {
      var v = el.getAttribute("data-" + l);
      if (v !== null) el.setAttribute(el.getAttribute("data-a"), v);
    });
    document.querySelectorAll("[data-a2]").forEach(function (el) {
      var v = el.getAttribute("data-" + l + "2");
      if (v !== null) el.setAttribute(el.getAttribute("data-a2"), v);
    });
  }
  function ponerIdioma(l) {
    raiz.lang = l;
    try { localStorage.setItem("kith.lang", l); } catch (e) { /* sin almacenamiento: se queda en la sesión */ }
    document.querySelectorAll(".g-cab .idioma__op").forEach(function (b) {
      b.setAttribute("aria-pressed", String(b.getAttribute("data-lang") === l));
    });
    document.title = texto("Kith, guía de marca", "Kith, brand guide");
    traducirAtributos();
    oyentes.forEach(function (fn) { fn(l); });
  }
  document.querySelectorAll(".g-cab .idioma__op").forEach(function (b) {
    b.addEventListener("click", function () { ponerIdioma(b.getAttribute("data-lang")); });
  });

  window.KithGuia = {
    E: E, ms: ms, curva: curva, reproducir: reproducir, reducido: reducido,
    idioma: idioma, texto: texto, alCambiarIdioma: function (fn) { oyentes.push(fn); }
  };
  ponerIdioma(idioma());

  /* Botones con teclado: se aplastan igual que con el dedo */
  document.addEventListener("keydown", function (ev) {
    if (ev.key !== "Enter" && ev.key !== " ") return;
    var b = ev.target.closest && ev.target.closest(".k-btn");
    if (!b || b.disabled) return;
    b.classList.add("es-pulsado");
    setTimeout(function () { b.classList.remove("es-pulsado"); }, ms("--k-dur-aplastar", 90) + 40);
  });

  /* ── Cabecera: color del capítulo que tiene debajo y capítulo activo ── */
  var cab = document.getElementById("cab");
  var bloques = Array.prototype.slice.call(document.querySelectorAll("main > section[data-fondo], body > footer[data-fondo]"));
  var enlaces = Array.prototype.slice.call(document.querySelectorAll("a[data-cap]"));
  var tramos = [], pendiente = false;
  function medir() {
    var y = window.scrollY;
    tramos = bloques.map(function (s) {
      var r = s.getBoundingClientRect();
      return { arriba: r.top + y, abajo: r.bottom + y, fondo: s.getAttribute("data-fondo"), cap: s.getAttribute("data-cap") || "" };
    });
  }
  function actualizar() {
    pendiente = false;
    var linea = window.scrollY + cab.offsetHeight / 2;
    var actual = tramos[0];
    for (var i = 0; i < tramos.length; i++) if (tramos[i].arriba <= linea) actual = tramos[i];
    if (!actual) return;
    if (cab.getAttribute("data-fondo") !== actual.fondo) cab.setAttribute("data-fondo", actual.fondo);
    var lectura = window.scrollY + window.innerHeight * 0.35, cap = "";
    for (var j = 0; j < tramos.length; j++) if (tramos[j].arriba <= lectura) cap = tramos[j].cap;
    enlaces.forEach(function (a) {
      var si = a.getAttribute("data-cap") === cap;
      if (si) a.setAttribute("aria-current", "true"); else a.removeAttribute("aria-current");
    });
  }
  function pedir() { if (!pendiente) { pendiente = true; requestAnimationFrame(actualizar); } }
  window.addEventListener("scroll", pedir, { passive: true });
  window.addEventListener("resize", function () { medir(); pedir(); });
  window.addEventListener("load", function () { medir(); pedir(); });
  if (document.fonts && document.fonts.ready) document.fonts.ready.then(function () { medir(); pedir(); });
  medir(); actualizar();
  window.KithGuia.remedir = function () { medir(); pedir(); };

  /* ── Índice en hoja (390 a 1099) ── */
  var hoja = document.getElementById("hoja");
  var abrirIndice = document.getElementById("abrirIndice");
  abrirIndice.addEventListener("click", function () {
    if (typeof hoja.showModal === "function") hoja.showModal(); else hoja.setAttribute("open", "");
    abrirIndice.setAttribute("aria-expanded", "true");
  });
  function cerrarHoja() { if (hoja.open) hoja.close(); }
  hoja.addEventListener("close", function () { abrirIndice.setAttribute("aria-expanded", "false"); abrirIndice.focus(); });
  document.getElementById("cerrarIndice").addEventListener("click", cerrarHoja);
  hoja.querySelectorAll("a").forEach(function (a) { a.addEventListener("click", cerrarHoja); });
  abrirIndice.setAttribute("aria-expanded", "false");

  /* ── Rejilla superpuesta ── */
  var botonesRejilla = document.querySelectorAll(".g-rejilla-btn");
  botonesRejilla.forEach(function (b) {
    b.addEventListener("click", function () {
      var on = !document.body.classList.contains("ver-rejilla");
      document.body.classList.toggle("ver-rejilla", on);
      botonesRejilla.forEach(function (o) { o.setAttribute("aria-pressed", String(on)); });
    });
  });

  /* ── Poso: beber (3 sorbos, 1.700 ms) y rellenar (700 ms) ── */
  function crearPoso(svg, boton, etiquetas) {
    var reloj = 0;
    function estado() { return svg.getAttribute("data-estado"); }
    function rotular() {
      var lleno = estado() === "lleno" || estado() === "rellenando";
      boton.setAttribute("aria-label", lleno ? texto(etiquetas[0], etiquetas[1]) : texto(etiquetas[2], etiquetas[3]));
    }
    function poner(e) { svg.setAttribute("data-estado", e); rotular(); }
    function beber() { clearTimeout(reloj); poner("bebiendo"); reloj = setTimeout(function () { poner("vacio"); }, ms("--k-dur-beber", 1700)); }
    function rellenar() { clearTimeout(reloj); poner("rellenando"); reloj = setTimeout(function () { poner("lleno"); }, ms("--k-dur-rellenar", 700)); }
    boton.addEventListener("click", function () {
      var e = estado();
      if (e === "lleno") beber(); else if (e === "vacio") rellenar();
    });
    window.KithGuia.alCambiarIdioma(rotular);
    rotular();
    return { beber: beber };
  }
  var etiquetas = ["Beber el café", "Drink the coffee", "Rellenar la taza", "Refill the cup"];
  var hero = crearPoso(document.getElementById("heroPoso"), document.getElementById("heroTaza"), etiquetas);
  setTimeout(hero.beber, reducido.matches ? 0 : 1100);
  crearPoso(document.getElementById("posoSvg"), document.getElementById("posoBtn"), etiquetas);

  /* ── Cotas: la letra de las cotas mide 13 px en pantalla sea cual sea el ancho del dibujo ── */
  var cotas = document.querySelectorAll(".g-cotas[data-ancho]");
  function ajustarCotas() {
    cotas.forEach(function (svg) {
      var ancho = svg.getBoundingClientRect().width;
      if (!ancho) return;
      var unidades = Number(svg.getAttribute("data-ancho"));
      svg.style.setProperty("--g-cota", (13 * unidades / ancho).toFixed(2) + "px");
      svg.classList.toggle("es-pequeno", ancho < 600);
    });
  }
  ajustarCotas();
  window.addEventListener("resize", ajustarCotas);

  /* ── Curvas: se dibujan con su cúbica; pasar o enfocar mueve el punto con su tiempo ── */
  document.querySelectorAll(".g-curva").forEach(function (b) {
    var f = E[b.getAttribute("data-curva")];
    var dur = Number(b.getAttribute("data-ms"));
    var p = f.puntos, linea = b.querySelector(".g-curva__linea"), punto = b.querySelector(".g-curva__punto");
    var X = function (v) { return (v * 96).toFixed(1); }, Y = function (v) { return (96 - v * 96).toFixed(1); };
    linea.setAttribute("d", "M0 96C" + X(p[0]) + " " + Y(p[1]) + " " + X(p[2]) + " " + Y(p[3]) + " 96 0");
    function situar(t) { var x = t / dur; punto.setAttribute("cx", X(x)); punto.setAttribute("cy", Y(f(x))); }
    situar(dur);
    var parar = function () {};
    function jugar() { parar(); situar(0); parar = reproducir(dur, situar); }
    b.addEventListener("pointerenter", function (ev) { if (ev.pointerType === "mouse") jugar(); });
    b.addEventListener("focus", jugar);
    b.addEventListener("click", jugar);
  });
})();
