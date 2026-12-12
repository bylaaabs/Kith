/* Kith, landing en scroll. Guion: ../GUION.md
   Motor: se mide al cargar y al cambiar de tamaño; en el bucle solo se lee scrollY.
   El progreso pintado (pv) persigue al del scroll con inercia, y cada pieza lee su tramo con las curvas de tokens.css.
   Solo se escriben propiedades personalizadas que el CSS convierte en transform y opacity. */
(function () {
  "use strict";

  var raiz = document.documentElement;
  var vivo = raiz.classList.contains("vivo");
  var reducido = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  var conRaton = window.matchMedia("(hover: hover) and (pointer: fine)").matches;
  var $ = function (s, r) { return (r || document).querySelector(s); };
  var $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };
  var limitar = function (v, a, b) { return Math.min(b, Math.max(a, v)); };
  var guardar = function (k, v) { try { localStorage.setItem(k, v); } catch (e) { /* sin almacenamiento */ } };
  var leer = function (k) { try { return localStorage.getItem(k); } catch (e) { return null; } };
  var borrar = function (k) { try { localStorage.removeItem(k); } catch (e) { /* sin almacenamiento */ } };
  var css = getComputedStyle(raiz);
  var dur = function (n) { return parseFloat(css.getPropertyValue("--k-dur-" + n)) || 0; };
  var ease = function (n) { return css.getPropertyValue("--k-ease-" + n).trim() || "ease"; };

  function animar(el, frames, ms, curva, extra) {
    if (!el || !el.animate || reducido) return null;
    var o = { duration: ms, easing: curva || "linear", fill: "none" };
    if (extra) Object.keys(extra).forEach(function (k) { o[k] = extra[k]; });
    return el.animate(frames, o);
  }
  function cancelar(el) { if (el && el.getAnimations) el.getAnimations().forEach(function (a) { a.cancel(); }); }

  /* ── Curvas del kit, resueltas en JS sobre el progreso ───── */
  function bezier(x1, y1, x2, y2) {
    var cx = 3 * x1, bx = 3 * (x2 - x1) - cx, ax = 1 - cx - bx;
    var cy = 3 * y1, by = 3 * (y2 - y1) - cy, ay = 1 - cy - by;
    var fx = function (t) { return ((ax * t + bx) * t + cx) * t; };
    var dx = function (t) { return (3 * ax * t + 2 * bx) * t + cx; };
    var fy = function (t) { return ((ay * t + by) * t + cy) * t; };
    return function (x) {
      if (x <= 0) return 0;
      if (x >= 1) return 1;
      var t = x, i, d;
      for (i = 0; i < 8; i++) { d = dx(t); if (Math.abs(d) < 1e-6) break; t -= (fx(t) - x) / d; }
      if (t < 0 || t > 1 || Math.abs(fx(t) - x) > 1e-4) {
        var lo = 0, hi = 1; t = x;
        for (i = 0; i < 30; i++) { if (fx(t) < x) lo = t; else hi = t; t = (lo + hi) / 2; }
      }
      return fy(t);
    };
  }
  function curvaToken(nombre) {
    var m = css.getPropertyValue("--k-ease-" + nombre).match(/cubic-bezier\(([^)]+)\)/);
    if (!m) return function (x) { return x; };
    var n = m[1].split(",").map(parseFloat);
    return bezier(n[0], n[1], n[2], n[3]);
  }
  var LI = function (x) { return x; };
  var ML = curvaToken("muelle-largo"), BI = curvaToken("bisagra"), CA = curvaToken("caida");
  var SO = curvaToken("sorbo"), OU = curvaToken("out");

  /* ── Textos ES / EN ──────────────────────────────────────── */
  var ES = {};
  var EN = {
    saltar: "Skip to the waitlist", a_inicio: "Kith, home", apuntarme: "Sign me up",
    h1a: "You won't know who.", h1b: "You'll know why.", pista: "Scroll to open it",
    f2: "You've got a coffee.", dia: "Day", jueves: "Thursday", hora: "Time", sitio: "Place", con: "With",
    con_sr: "You'll know once the coffee's done",
    f3: "Heading to Nova House, Calle Aranjuez 2.",
    mapa: "Map: from where you are to Nova House, on Calle Aranjuez 2",
    f4a: "They're in this bar. Follow the arrow.", f4b: "You're at the same table.",
    f4raton: "Move your mouse: the arrow leads the way.", aqui: "Here", otra_vez: "Again",
    f5: "At least an hour of coffee.", fin: "Coffee's done",
    era: "Coffee's done. It was", buscar_li: "Search on LinkedIn", web: "Web", tel: "Phone", correo: "Email",
    tapado: "Hidden", nota: "Phone and email: in the app, only if this person chose to share them.",
    otro_cafe: "Another coffee",
    lista_h: "Save your first coffee.", correo_label: "Email", correo_ph: "you@email.com",
    ok: "You're on the list.", ok_guardado: "Saved in this browser.", otro_correo: "Use another email",
    lista_nota: "We'll write when Madrid opens. Your email stays in this browser.",
    bares: "Own a bar? Pay to be the featured meeting spot, not per visit.", apuntar_bar: "Sign up my bar",
    pie1: "Hackathon prototype, Claude Community × Nova, Madrid, 11 to 13 December 2026. Team laaabs.",
    pie2: "We wrote the whys ourselves with the hackathon companies. Only public details of the judges are shown.",
    guia: "Brand guide"
  };
  var DIN = {
    es: {
      vacio: "Escribe tu correo para apuntarte.",
      malo: "Ese correo no está completo. Revisa lo que va después de la @.",
      metros: "A {n} m.", aqui: "Aquí.",
      revelado: "Café terminado. Era {nombre}, {quien}."
    },
    en: {
      vacio: "Type your email to sign up.",
      malo: "That email isn't complete. Check what comes after the @.",
      metros: "{n} m away.", aqui: "Here.",
      revelado: "Coffee's done. It was {nombre}, {quien}."
    }
  };
  var lang = "es";
  var t = function (k) { return lang === "en" && EN[k] != null ? EN[k] : (ES[k] != null ? ES[k] : k); };
  var d = function (k, vars) {
    var s = DIN[lang][k];
    if (vars) Object.keys(vars).forEach(function (v) { s = s.replace("{" + v + "}", vars[v]); });
    return s;
  };

  /* ── El jurado (nombres tal como salen en el PDF del hackathon) ── */
  var JURADO = [
    {
      nombre: "Javier Vadillo", empresa: "Karumi", web: "karumi.ai", url: "https://karumi.ai",
      quien: { es: "Karumi, jurado del hackathon", en: "Karumi, hackathon judge" },
      anuncio: { es: "de Karumi, jurado del hackathon", en: "from Karumi, hackathon judge" },
      porque: {
        es: "Tú montas agentes de voz para clínicas. Esta persona hace en Karumi agentes que enseñan producto.",
        en: "You build voice agents for clinics. This person builds agents that demo products, at Karumi."
      }
    },
    {
      nombre: "Ramón", empresa: "Nova", web: "novatalent.com", url: "https://novatalent.com",
      quien: { es: "Nova, jurado del hackathon", en: "Nova, hackathon judge" },
      anuncio: { es: "de Nova, jurado del hackathon", en: "from Nova, hackathon judge" },
      porque: {
        es: "Vas a contratar a tu primera persona. Esta persona está en Nova, una red de más de 25.000 profesionales seleccionados.",
        en: "You're about to make your first hire. This person is at Nova, a network of 25,000+ selected professionals."
      }
    },
    {
      nombre: "Eduardo", empresa: "Claude Community Madrid", web: "claude.com/community", url: "https://claude.com/community",
      quien: { es: "Claude Community Madrid, jurado del hackathon", en: "Claude Community Madrid, hackathon judge" },
      anuncio: { es: "de Claude Community Madrid, jurado del hackathon", en: "from Claude Community Madrid, hackathon judge" },
      porque: {
        es: "Construyes con Claude y no conoces a nadie más que lo haga. Esta persona está en Claude Community Madrid.",
        en: "You build with Claude and don't know anyone else who does. This person is part of Claude Community Madrid."
      }
    },
    {
      nombre: "Cristian", empresa: "Nova", web: "novatalent.com", url: "https://novatalent.com",
      quien: { es: "CPO de Nova, jurado del hackathon", en: "CPO at Nova, hackathon judge" },
      anuncio: { es: "CPO de Nova, jurado del hackathon", en: "CPO at Nova, hackathon judge" },
      porque: {
        es: "Haces producto para equipos de selección. Esta persona lleva el producto de Nova, que incluye Nova Recruiter.",
        en: "You build product for hiring teams. This person runs product at Nova, home of Nova Recruiter."
      }
    }
  ];
  var actual = Math.floor(Math.random() * JURADO.length);
  var nombreVisible = !vivo;

  function elegirOtra(i) { var n; do { n = Math.floor(Math.random() * JURADO.length); } while (n === i); return n; }
  function pintarPersona() {
    var p = JURADO[actual];
    $$(".js-porque").forEach(function (el) { el.textContent = p.porque[lang]; });
    $("#fQuien").textContent = p.quien[lang];
    $("#fLinkedin").href = "https://www.linkedin.com/search/results/people/?keywords=" + encodeURIComponent(p.nombre + " " + p.empresa);
    $("#fWeb").href = p.url;
    $("#fWeb").textContent = p.web;
    $("#fNombre").textContent = nombreVisible ? p.nombre : "";
  }

  /* ── Idioma ──────────────────────────────────────────────── */
  function capturarES() {
    $$("[data-i]").forEach(function (el) { if (ES[el.dataset.i] == null) ES[el.dataset.i] = el.textContent; });
    $$("[data-i-attr]").forEach(function (el) {
      el.dataset.iAttr.split(";").forEach(function (p) { var par = p.split(":"); if (ES[par[1]] == null) ES[par[1]] = el.getAttribute(par[0]); });
    });
    ES.apuntar_bar = ES.apuntar_bar || "Apuntar mi bar";
  }
  function aplicarLang(l, inicial) {
    lang = l === "en" ? "en" : "es";
    raiz.lang = lang;
    $$("[data-i]").forEach(function (el) { el.textContent = t(el.dataset.i); });
    $$("[data-i-attr]").forEach(function (el) {
      el.dataset.iAttr.split(";").forEach(function (p) { var par = p.split(":"); el.setAttribute(par[0], t(par[1])); });
    });
    document.title = lang === "en" ? "Kith: you won't know who, you'll know why" : "Kith: no sabrás con quién, sabrás por qué";
    $('meta[property="og:locale"]').content = lang === "en" ? "en_GB" : "es_ES";
    $$(".idioma__op").forEach(function (b) { b.setAttribute("aria-pressed", String(b.dataset.lang === lang)); });
    $(".idioma").style.setProperty("--idioma", lang === "en" ? 1 : 0);
    var msg = $("#esperaMsg");
    if (msg.dataset.k) msg.textContent = d(msg.dataset.k);
    pintarPersona();
    guardar("kith.lang", lang);
    if (!inicial && vivo) medir();
  }
  capturarES();
  $("#otroCafe").hidden = false;
  $$(".idioma__op").forEach(function (b) { b.addEventListener("click", function () { aplicarLang(b.dataset.lang); }); });

  /* ── Odómetros: tiras 0-9, nada de textContent en el bucle ── */
  function Odo(el) {
    this.tiras = $$(".odo__tira", el);
    this.ds = $$(".odo__d", el);
    this.k = this.tiras.length;
    this.ult = [];
    this.oc = [];
  }
  Odo.prototype.poner = function (n) {
    var s = String(Math.max(0, Math.round(n))).padStart(this.k, "0").slice(-this.k);
    for (var i = 0; i < this.k; i++) {
      var dg = +s[i];
      if (this.ult[i] !== dg) { this.ult[i] = dg; this.tiras[i].style.setProperty("--d", dg); }
      var oc = i < this.k - 1 && /^0+$/.test(s.slice(0, i + 1));
      if (this.oc[i] !== oc) { this.oc[i] = oc; if (oc) this.ds[i].setAttribute("data-oculto", "1"); else this.ds[i].removeAttribute("data-oculto"); }
    }
  };

  /* ── Piezas ──────────────────────────────────────────────── */
  var cabecera = $("#cabecera");
  var recorrido = $("#recorrido");
  var escenario = $("#escenario");
  var escenas = {};
  $$(".escena").forEach(function (s) { escenas[s.dataset.escena] = s; });
  var s1 = escenas.llegada, s2 = escenas.sobre, s3 = escenas.camino, s4 = escenas.bar, s5 = escenas.cafe, s6 = escenas.ficha;
  var ficha = $("#fichaEl"), otroCafe = $("#otroCafe"), finCafe = $("#finCafe"), otraVez = $("#otraVez");
  var aguja = $("#s4aguja");
  var odoMetros = new Odo($("#s3metros"));
  var odoCifra = new Odo($("#s4cifra"));
  var odoMin = new Odo($("#s5reloj"));

  /* ── Lista de espera (funciona en los dos modos) ─────────── */
  var form = $("#espera"), campo = $("#correo"), msg = $("#esperaMsg"), ok = $("#esperaOk"), fila = $(".espera__fila");
  var btnEspera = $("#esperaBtn"), rol = $("#rol");
  function error(k) {
    msg.dataset.k = k; msg.textContent = d(k);
    campo.setAttribute("aria-invalid", "true"); fila.setAttribute("data-error", "1");
    campo.focus();
  }
  function mostrarOk(anim) {
    form.hidden = true; ok.hidden = false;
    if (anim) {
      animar($(".espera__poso"), [
        { transform: "translateY(-40px) rotate(-6deg)", easing: ease("caida") },
        { transform: "translateY(0) rotate(-6deg) scale(1.1, 0.86)", offset: 0.56, easing: ease("muelle") },
        { transform: "translateY(-6px) rotate(-6deg) scale(0.97, 1.04)", offset: 0.8, easing: ease("caida") },
        { transform: "rotate(-6deg)" }
      ], dur("caer"));
      $("#otroCorreo").focus({ preventScroll: true });
    }
  }
  form.addEventListener("submit", function (e) {
    e.preventDefault();
    var v = campo.value.trim();
    if (!v) return error("vacio");
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(v)) return error("malo");
    msg.textContent = ""; delete msg.dataset.k;
    campo.removeAttribute("aria-invalid"); fila.removeAttribute("data-error");
    guardar("kith.espera", JSON.stringify({ correo: v, rol: rol.value, fecha: new Date().toISOString() }));
    mostrarOk(true);
  });
  campo.addEventListener("input", function () {
    if (msg.dataset.k) { msg.textContent = ""; delete msg.dataset.k; campo.removeAttribute("aria-invalid"); fila.removeAttribute("data-error"); }
  });
  function volverAlFormulario() {
    borrar("kith.espera");
    ok.hidden = true; form.hidden = false; campo.value = "";
  }
  $("#otroCorreo").addEventListener("click", function () { volverAlFormulario(); campo.focus(); });
  $("#apuntarBar").addEventListener("click", function (e) {
    e.preventDefault();
    if (!ok.hidden) volverAlFormulario();
    rol.value = "bar";
    btnEspera.dataset.i = "apuntar_bar";
    btnEspera.textContent = t("apuntar_bar");
    form.scrollIntoView({ block: "center", behavior: reducido ? "auto" : "smooth" });
    campo.focus({ preventScroll: true });
  });
  if (leer("kith.espera")) mostrarOk(false);

  /* Botones: aplastar con teclado igual que con el dedo */
  document.addEventListener("keydown", function (e) {
    if ((e.key === " " || e.key === "Enter") && e.target.classList && e.target.classList.contains("k-btn")) e.target.classList.add("es-pulsado");
  });
  ["keyup", "focusout"].forEach(function (ev) {
    document.addEventListener(ev, function (e) { if (e.target.classList) e.target.classList.remove("es-pulsado"); });
  });

  var guardado = leer("kith.lang");
  var inicialLang = guardado === "en" ? "en" : "es";

  /* Sin modo vivo (movimiento reducido): versión apilada con la persona elegida al azar */
  if (!vivo) {
    aplicarLang(inicialLang, true);
    otroCafe.addEventListener("click", function () {
      actual = elegirOtra(actual);
      pintarPersona();
      $("#s6vivo").textContent = d("revelado", { nombre: JURADO[actual].nombre, quien: JURADO[actual].anuncio[lang] });
    });
    return;
  }

  /* ════════════════ Modo vivo ════════════════ */

  var pistas = [];
  function pista(el, prop, tramos, cond) {
    tramos.forEach(function (tr) { tr[0] /= 100; tr[1] /= 100; if (!tr[4]) tr[4] = LI; });
    var p = { els: [].concat(el).filter(Boolean), prop: prop, tramos: tramos, ult: null, cond: cond };
    pistas.push(p);
    return p;
  }
  function evaluar(tr, p) {
    if (p <= tr[0][0]) return tr[0][2];
    for (var i = 0; i < tr.length; i++) {
      var s = tr[i];
      if (p < s[0]) return tr[i - 1][3];
      if (p <= s[1]) return s[1] === s[0] ? s[3] : s[2] + (s[3] - s[2]) * s[4]((p - s[0]) / (s[1] - s[0]));
    }
    return tr[tr.length - 1][3];
  }
  var golpes = [];
  function golpe(u, abajo, arriba) { golpes.push({ u: u / 100, abajo: abajo, arriba: arriba || function () {}, lado: null }); }

  /* Ventanas en las que cada escena se ve (se solapan en los relevos) */
  var VENTANAS = [
    [s1, 0, 0.06], [s2, 0.06, 0.345], [s3, 0.335, 0.585], [s4, 0.575, 0.745], [s5, 0.715, 0.895], [s6, 0.855, 1.01]
  ];

  /* Escena 1 (cada propiedad se escribe en los elementos que la usan: no se heredan) */
  pista($(".cabecera__logo"), "--logo", [[3, 6, 0, 1, ML]]);
  pista($(".pista", s1), "--pista", [[0, 3, 0, 1, OU]]);
  pista($(".frase", s1), "--h1", [[2, 6, 0, 1, SO]]);
  pista($("#s1sobre"), "--rec", [[2, 6, 0, 1, ML]]);

  /* Escena 2 */
  var f2 = $(".frase", s2), solapa2 = $(".sobre__solapa", s2), forro2 = $(".sobre__forro", s2), cuerpo2 = $(".sobre__cuerpo", s2);
  var carta2 = $("#s2carta"), grupo2 = $("#s2grupo");
  pista(f2, "--fe", [[10, 13, 0, 1, ML]]);
  pista(f2, "--fs", [[30, 33, 0, 1, OU]]);
  pista([solapa2, forro2], "--solapa", [[9, 16, 0, 1, BI]]);
  pista(carta2, "--sube", [[14, 24, 0, 1, ML]]);
  pista(grupo2, "--zoom", [[11, 19, 0, 1, OU]]);
  pista(grupo2, "--g2", [[14, 24, 0, 1, ML]]);
  pista([cuerpo2, forro2], "--bajar", [[16, 24, 0, 1, SO]]);
  pista([cuerpo2, forro2], "--cae", [[30, 34, 0, 1, CA]]);
  pista(carta2, "--centro", [[30, 34, 0, 1, ML]]);
  pista(carta2, "--carta-ve", [[34, 34, 1, 0]]);

  /* Escena 3 */
  var pos3 = $("#s3pos");
  pista(pos3, "--tarjeta-ve", [[34, 34, 0, 1]]);
  pista($(".tarjeta", s3), "--giro", [[34, 38, 0, 1, BI]]);
  pista([pos3, $("#s3metros")], "--crece", [[36, 40, 0, 1, ML]]);
  pista($(".frase", s3), "--fe", [[37, 40, 0, 1, ML]]);
  pista([$(".tarjeta-entra", s3), $("#s3metros")], "--entra", [[54, 58, 0, 1, CA]]);
  pista($("#s3noche"), "--noche", [[54, 54, 0, 0.02], [54, 58, 0.02, 1, CA]]);
  pista($(".fondo__noche"), "--fondo-noche", [[58, 58, 0, 1], [89, 89, 1, 0]]);

  /* Escena 4 */
  var pos4 = $("#s4pos"), frases4 = [$(".frase", s4), $(".bar__raton", s4)];
  pista(pos4, "--llega", [[58, 61, 0, 1, ML]]);
  pista(frases4, "--fe", [[58, 61, 0, 1, ML]]);
  pista(frases4, "--fs", [[72, 74, 0, 1, OU]]);
  var pistaAguja = pista(aguja, "--ag", [[60, 69, 150, 0, ML]], function () { return !jugando; });
  pista([$(".brujula__pieza", s4), $(".brujula__aqui", s4), $(".brujula__lleno", s4), $("#s4cifra")], "--sale4", [[72, 74, 0, 1, CA]]);
  pista([pos4, $("#s5mesa")], "--g45", [[72, 75, 0, 1, ML]]);
  pista(pos4, "--disco-ve", [[74, 74, 1, 0]]);

  /* Escena 5 */
  pista($("#s5mesa"), "--mesa-ve", [[74, 74, 0, 1]]);
  pista($(".frase", s5), "--fe", [[73, 76, 0, 1, ML]]);
  pista($(".frase", s5), "--fs", [[86, 88, 0, 1, OU]]);
  pista($("#s5reloj"), "--reloj", [[74, 76, 0, 1, ML]]);
  pista($(".reloj__mano", s5), "--mano", [[75, 84, 0, 1, LI]]);
  pista($("#tazaA .poso__cafe"), "--cafe", [[75, 77.5, 1, 0.72, SO], [78.5, 81, 0.72, 0.42, SO], [82, 84, 0.42, 0, SO]]);
  pista($("#tazaB .poso__cafe"), "--cafe", [[75.4, 77.9, 1, 0.72, SO], [78.9, 81.4, 0.72, 0.42, SO], [82.4, 84.4, 0.42, 0, SO]]);
  pista([$("#s5mesa"), $(".taza-pos--a", s5), $(".taza-pos--b", s5), $("#s5reloj"), finCafe], "--sale5", [[86, 89, 0, 1, CA]]);

  /* Escena 6 */
  var solapa6 = $(".sobre--delante .sobre__solapa", s6), forro6 = $(".sobre--atras .sobre__forro", s6), cuerpo6 = $(".sobre--delante .sobre__cuerpo", s6);
  pista($("#s6azul"), "--azul", [[86, 86, 0, 0.02], [86, 89, 0.02, 1, SO]]);
  pista([solapa6, forro6, $(".sobre--delante .sobre__sello-pos", s6)], "--solapa6", [[90, 94, 0, 1, BI]]);
  pista($("#s6col"), "--sube6", [[91, 96, 0, 1, ML]]);
  pista([forro6, cuerpo6], "--cae6", [[93, 96, 0, 1, CA]]);
  $$(".campo-f", s6).forEach(function (el, i) { var u = 93 + i * 0.6; pista(el, "--c", [[u, u + 0.5, 0, 1, ML]]); });

  /* Ruta del mapa: puntos calculados una vez, sin medir el SVG */
  var RUTA = [[90, 640], [90, 470], [300, 470], [300, 250], [430, 250], [430, 170]];
  var tramosRuta = [], largoRuta = 0;
  RUTA.forEach(function (pt, i) {
    if (!i) return;
    var a = RUTA[i - 1], l = Math.hypot(pt[0] - a[0], pt[1] - a[1]);
    tramosRuta.push({ a: a, b: pt, l: l, s: largoRuta }); largoRuta += l;
  });
  function puntoRuta(s) {
    for (var i = 0; i < tramosRuta.length; i++) {
      var g = tramosRuta[i];
      if (s <= g.s + g.l || i === tramosRuta.length - 1) {
        var k = limitar((s - g.s) / g.l, 0, 1);
        return [g.a[0] + (g.b[0] - g.a[0]) * k, g.a[1] + (g.b[1] - g.a[1]) * k];
      }
    }
  }
  var tu = $("#s3tu");
  var pisadas = $$(".pisada", s3).map(function (el) { return { el: el, u: parseFloat(el.dataset.u), ult: null }; });
  var ultTu = null;
  function pintarRuta(p) {
    var u = limitar((p - 0.40) / 0.12, 0, 1);
    var pt = puntoRuta(u * largoRuta);
    var clave = Math.round(pt[0] * 10) + "," + Math.round(pt[1] * 10);
    if (clave !== ultTu) { ultTu = clave; tu.style.setProperty("--tx", pt[0].toFixed(1)); tu.style.setProperty("--ty", pt[1].toFixed(1)); }
    pisadas.forEach(function (f) {
      var nace = 0.40 + 0.12 * f.u;
      var h = Math.round(ML(limitar((p - nace) / 0.006, 0, 1)) * 1000) / 1000;
      if (h !== f.ult) { f.ult = h; f.el.style.setProperty("--h", h); }
    });
    odoMetros.poner(Math.round((1 - u) * 35) * 10);
  }

  /* ── Golpes: piezas pequeñas que se disparan al cruzar su umbral ── */
  var E = 0, movil = false;
  var selloS2 = $(".sobre__sello", s2);
  golpe(8, function (anim) {
    s2.classList.add("sello-fuera");
    if (!anim) return;
    var dx = E * (movil ? 0.38 : 0.6), dy = E * (movil ? 0.24 : 0.14);
    animar(selloS2, [
      { transform: "none", easing: ease("aplastar") },
      { transform: "scale(1.06, 0.9)", offset: 0.12, easing: ease("out") },
      { transform: "translate(" + dx * 0.45 + "px, " + (-28) + "px) rotate(7deg)", offset: 0.4, easing: ease("caida") },
      { transform: "translate(" + dx + "px, " + dy + "px) rotate(14deg) scale(1.1, 0.86)", offset: 0.72, easing: ease("muelle") },
      { transform: "translate(" + dx + "px, " + (dy - 5) + "px) rotate(14deg) scale(0.97, 1.04)", offset: 0.86, easing: ease("caida") },
      { transform: "translate(" + dx + "px, " + dy + "px) rotate(14deg)" }
    ], 90 + dur("caer"));
  }, function () { s2.classList.remove("sello-fuera"); cancelar(selloS2); });

  golpe(24, function (anim) {
    if (anim) animar($(".carta__con .tapado", s2), [{ transform: "scaleX(1)" }, { transform: "scaleX(0.94)" }, { transform: "scaleX(1)" }], dur("rebote-corto"), ease("muelle"));
  });

  golpe(52, function (anim) {
    if (anim) animar($("#s3pin"), [{ transform: "scale(1.1, 0.9)" }, { transform: "none" }], dur("rebote"), ease("muelle"));
  });

  /* Brújula: llegada por scroll o con el ratón */
  var llegado = false, jugando = false;
  var s4vivo = $("#s4vivo");
  function llegar(porRaton, anim) {
    if (llegado) return;
    llegado = true;
    s4.classList.add("llegado");
    $(".frase__a", s4).setAttribute("aria-hidden", "true");
    $(".frase__b", s4).removeAttribute("aria-hidden");
    s4vivo.textContent = d("aqui");
    if (anim) {
      animar($(".brujula__lleno", s4), [{ transform: "scale(0)" }, { transform: "scale(1)" }], dur("rebote"), ease("muelle"));
      animar($(".brujula__aqui", s4), [{ opacity: 0, transform: "scale(0.6)" }, { opacity: 1, transform: "none" }], dur("rebote"), ease("muelle"), { delay: 60, fill: "backwards" });
      animar($("#brujula"), [{ transform: "translateX(0)" }, { transform: "translateX(-4px)" }, { transform: "translateX(4px)" }, { transform: "translateX(-2px)" }, { transform: "translateX(0)" }], dur("rebote-corto"), ease("aplastar"));
      animar($(".frase__b", s4), [{ opacity: 0, transform: "translateY(16px)" }, { opacity: 1, transform: "none" }], dur("rebote"), ease("muelle"));
    }
    if (porRaton) {
      animar($("#caliente"), [{ opacity: 0.8, transform: "translate(" + hot.x + "px, " + hot.y + "px) scale(0.6)" }, { opacity: 0, transform: "translate(" + hot.x + "px, " + hot.y + "px) scale(1.4)" }], dur("onda"), ease("out"));
      otraVez.classList.add("ve");
    }
  }
  function quitarLlegada() {
    llegado = false;
    s4.classList.remove("llegado");
    $(".frase__a", s4).removeAttribute("aria-hidden");
    $(".frase__b", s4).setAttribute("aria-hidden", "true");
    [".brujula__lleno", ".brujula__aqui", ".frase__b"].forEach(function (s) { cancelar($(s, s4)); });
    otraVez.classList.remove("ve");
  }
  golpe(69, function (anim) { llegar(false, anim); }, quitarLlegada);

  /* Café */
  function caerTaza(el, anim) {
    if (!anim) return;
    animar(el, [
      { opacity: 0, transform: "translateY(-40px)", easing: ease("caida") },
      { opacity: 1, transform: "translateY(-30px)", offset: 0.12, easing: ease("caida") },
      { opacity: 1, transform: "translateY(0) scale(1.1, 0.86)", offset: 0.56, easing: ease("muelle") },
      { opacity: 1, transform: "translateY(-6px) scale(0.97, 1.04)", offset: 0.8, easing: ease("caida") },
      { opacity: 1, transform: "none" }
    ], dur("caer"));
  }
  golpe(74, function (anim) { s5.classList.add("taza-a"); caerTaza($("#tazaA"), anim); }, function () { s5.classList.remove("taza-a"); cancelar($("#tazaA")); });
  golpe(74.4, function (anim) { s5.classList.add("taza-b"); caerTaza($("#tazaB"), anim); }, function () { s5.classList.remove("taza-b"); cancelar($("#tazaB")); });
  golpe(84, function (anim) {
    s5.classList.add("caras", "fin");
    finCafe.inert = false;
    if (anim) $$(".poso__cara", s5).forEach(function (c, i) {
      animar(c, [{ opacity: 0, transform: (i ? "" : "rotate(180deg) ") + "scale(0.55)" }, { opacity: 1, transform: i ? "none" : "rotate(180deg)" }], dur("rebote"), ease("muelle"), { delay: i * 120, fill: "backwards" });
    });
  }, function () { s5.classList.remove("caras", "fin"); finCafe.inert = true; $$(".poso__cara", s5).forEach(cancelar); });
  golpe(84.6, function (anim) {
    if (!anim) return;
    var m = movil ? 6 : 8.5;
    [["#tazaA", 1], ["#tazaB", -1]].forEach(function (par) {
      var s = par[1];
      animar($(par[0]), [
        { transform: "none", easing: ease("aplastar") },
        { transform: "translate(" + s * m + "px, " + s * m + "px)", offset: 0.25, easing: ease("aplastar") },
        { transform: "translate(" + s * m + "px, " + s * m + "px) rotate(" + s * 5 + "deg)", offset: 0.45, easing: ease("muelle") },
        { transform: "none" }
      ], dur("aplastar") + dur("rebote-corto") + 160);
    });
  });

  /* Ficha */
  var s6vivo = $("#s6vivo");
  golpe(89, function (anim) {
    s6.classList.add("sobre6");
    if (!anim) return;
    animar($("#s6caja"), [
      { opacity: 0, transform: "translateY(-40px)", easing: ease("caida") },
      { opacity: 1, transform: "translateY(-28px)", offset: 0.15, easing: ease("caida") },
      { opacity: 1, transform: "translateY(0) scale(1.025, 0.975)", offset: 0.56, easing: ease("muelle") },
      { opacity: 1, transform: "translateY(-3px) scale(0.995, 1.008)", offset: 0.8, easing: ease("caida") },
      { opacity: 1, transform: "none" }
    ], dur("caer"));
    animar($(".sobre--delante .sobre__sello", s6), [{ transform: "none" }, { transform: "scaleY(0.86)" }, { transform: "none" }], dur("parpadeo"), ease("muelle"), { delay: dur("caer") });
  }, function () { s6.classList.remove("sobre6"); cancelar($("#s6caja")); });

  function ocultarIdentidad() {
    nombreVisible = false;
    $("#fNombre").textContent = "";
    ficha.inert = true;
    ficha.setAttribute("aria-hidden", "true");
    otroCafe.inert = true;
    s6.classList.remove("revelado");
  }
  function anunciar() {
    var p = JURADO[actual];
    s6vivo.textContent = d("revelado", { nombre: p.nombre, quien: p.anuncio[lang] });
  }
  function caerNombre() {
    animar($("#fNombre"), [
      { opacity: 0, transform: "translateY(-40px)", easing: ease("caida") },
      { opacity: 1, transform: "translateY(-30px)", offset: 0.1, easing: ease("caida") },
      { opacity: 1, transform: "translateY(0) scale(1.06, 0.9)", offset: 0.56, easing: ease("muelle") },
      { opacity: 1, transform: "translateY(-5px) scale(0.98, 1.03)", offset: 0.8, easing: ease("caida") },
      { opacity: 1, transform: "none" }
    ], dur("caer"));
  }
  var enfocarFicha = false;
  function revelar(anim) {
    nombreVisible = true;
    $("#fNombre").textContent = JURADO[actual].nombre;
    ficha.inert = false;
    ficha.removeAttribute("aria-hidden");
    otroCafe.inert = false;
    s6.classList.add("revelado");
    if (anim) { caerNombre(); anunciar(); }
    if (enfocarFicha) { enfocarFicha = false; otroCafe.focus({ preventScroll: true }); }
  }
  golpe(93, function () {}, ocultarIdentidad);
  golpe(97, revelar, function () { cancelar($("#fNombre")); });

  otroCafe.addEventListener("click", function () {
    var nueva = elegirOtra(actual);
    var cambiar = function () { actual = nueva; pintarPersona(); medir(); };
    if (reducido) { cambiar(); anunciar(); return; }
    var plegar = ficha.animate([{ transform: "perspective(1200px) rotateX(0deg)" }, { transform: "perspective(1200px) rotateX(-90deg)" }], { duration: dur("solapa") * 0.4 + 0, easing: ease("aplastar"), fill: "forwards" });
    plegar.finished.then(function () {
      cambiar();
      ficha.animate([{ transform: "perspective(1200px) rotateX(-90deg)" }, { transform: "perspective(1200px) rotateX(0deg)" }], { duration: dur("rebote"), easing: ease("bisagra") });
      plegar.cancel();
      caerNombre();
      anunciar();
    }).catch(function () {});
  });

  /* ── Juego de la brújula con el ratón (solo puntero fino) ── */
  var raton = $("#raton"), caliente = $("#caliente");
  var hot = null, dmax = 1, mx = 0, my = 0, rafRaton = 0, avisoUlt = null, pulsoT = 0;
  var zonas = [], centroDisco = { x: 0, y: 0 };
  function elegirHot() {
    var w = window.innerWidth, h = window.innerHeight, x, y, i, ok2;
    for (i = 0; i < 300; i++) {
      x = 60 + Math.random() * (w - 120);
      y = 100 + Math.random() * (h - 160);
      ok2 = Math.hypot(x - centroDisco.x, y - centroDisco.y) > 220;
      for (var j = 0; ok2 && j < zonas.length; j++) {
        var z = zonas[j];
        if (x > z.x - 24 && x < z.x + z.w + 24 && y > z.y - 24 && y < z.y + z.h + 24) ok2 = false;
      }
      if (ok2) break;
    }
    hot = { x: x, y: y };
    dmax = Math.max(Math.hypot(x, y), Math.hypot(w - x, y), Math.hypot(x, h - y), Math.hypot(w - x, h - y));
  }
  function pulso() {
    clearTimeout(pulsoT);
    if (!jugando || llegado) return;
    animar($("#s4aro"), [{ transform: "scale(1)" }, { transform: "scale(1.04)" }, { transform: "scale(1)" }], dur("rebote-corto"), ease("muelle"));
    var dist = Math.hypot(hot.x - mx, hot.y - my);
    pulsoT = setTimeout(pulso, 180 + dist * 2);
  }
  function moverRaton() {
    rafRaton = 0;
    if (!jugando) return;
    raton.style.setProperty("--rx", mx + "px");
    raton.style.setProperty("--ry", my + "px");
    var ang = Math.atan2(hot.y - my, hot.x - mx) * 180 / Math.PI + 90;
    aguja.style.setProperty("--ag", ang.toFixed(1));
    $("svg", raton).style.setProperty("--ra", ang.toFixed(1) + "deg");
    var dist = Math.hypot(hot.x - mx, hot.y - my);
    var m = llegado ? 0 : Math.round(40 * dist / dmax);
    odoCifra.poner(m);
    var cubo = Math.floor(m / 5);
    if (!llegado && cubo !== avisoUlt) { avisoUlt = cubo; s4vivo.textContent = d("metros", { n: cubo * 5 }); }
    if (dist < 32 && !llegado) llegar(true, true);
  }
  function empezarJuego() {
    jugando = true;
    if (!hot) elegirHot();
    raton.classList.add("ve");
    pulso();
  }
  function dejarJuego() {
    if (!jugando) return;
    jugando = false;
    clearTimeout(pulsoT);
    raton.classList.remove("ve");
    aguja.classList.add("vuelve");
    pistaAguja.ult = null;
    ultCifra = null;
    pintar(pv);
    setTimeout(function () { aguja.classList.remove("vuelve"); }, dur("rebote") + 40);
  }
  if (conRaton) {
    escenario.addEventListener("pointermove", function (e) {
      if (e.pointerType && e.pointerType !== "mouse") return;
      if (pv < 0.58 || pv > 0.72) { dejarJuego(); return; }
      mx = e.clientX; my = e.clientY;
      if (!jugando) empezarJuego();
      if (!rafRaton) rafRaton = requestAnimationFrame(moverRaton);
    });
    escenario.addEventListener("pointerleave", dejarJuego);
  }
  otraVez.addEventListener("click", function () {
    quitarLlegada();
    elegirHot();
    avisoUlt = null;
    if (jugando) { pulso(); moverRaton(); }
  });

  /* ── Medir: solo al cargar, al cambiar de tamaño y con las fuentes ── */
  var inicio = 0, largo = 1, pieTop = Infinity;
  function rel(el, er) { var r = el.getBoundingClientRect(); return { x: r.left - er.left, y: r.top - er.top, w: r.width, h: r.height }; }
  function medir() {
    var rr = recorrido.getBoundingClientRect();
    inicio = rr.top + window.scrollY;
    largo = Math.max(1, recorrido.offsetHeight - escenario.offsetHeight);
    pieTop = $("#pie").getBoundingClientRect().top + window.scrollY;
    var W = window.innerWidth;
    movil = W < 700;
    var er = escenario.getBoundingClientRect();
    var sobre1 = $("#s1sobre");
    E = sobre1.offsetWidth;
    var objH = sobre1.parentElement.clientHeight;
    var s1v = Math.max(1, Math.min(600, W - 48, objH * 0.9 / 0.643) / E);
    escenario.style.setProperty("--s1", s1v.toFixed(4));

    /* Escena 3: la tarjeta empieza donde acaba la carta del sobre (centro del hueco), al tamaño de la carta */
    var hueco3 = rel($("#s3hueco"), er), obj3 = rel($("#s3hueco").parentElement, er);
    var C = $("#s2carta").offsetWidth, C3 = $("#s3hueco").offsetWidth;
    escenario.style.setProperty("--d3", ((obj3.y + obj3.h / 2) - (hueco3.y + hueco3.h / 2)).toFixed(1) + "px");
    escenario.style.setProperty("--s3a", (C / C3).toFixed(4));
    escenario.style.setProperty("--s3b", (C3 / C).toFixed(4));
    $("#s3noche").style.setProperty("--pin-x", (hueco3.x + hueco3.w * 0.71667).toFixed(1) + "px");
    $("#s3noche").style.setProperty("--pin-y", (hueco3.y + hueco3.h * 0.24286).toFixed(1) + "px");

    /* Escenas 4 y 5: el disco y la mesa son el mismo círculo */
    var h4 = rel($("#s4hueco"), er), h5 = rel($("#s5hueco"), er);
    escenario.style.setProperty("--d45x", ((h5.x + h5.w / 2) - (h4.x + h4.w / 2)).toFixed(1) + "px");
    escenario.style.setProperty("--d45y", ((h5.y + h5.h / 2) - (h4.y + h4.h / 2)).toFixed(1) + "px");
    escenario.style.setProperty("--r45", (h5.w / h4.w).toFixed(4));
    centroDisco = { x: h4.x + h4.w / 2, y: h4.y + h4.h / 2 };
    zonas = [rel($(".frase", s4), er), rel($("#s4cifra"), er), rel($(".bar__raton", s4), er), rel(otraVez, er), { x: 0, y: 0, w: W, h: 90 }];

    /* Escena 6: la ficha empieza dentro del sobre, con su borde de arriba un 5 % por debajo del borde del sobre */
    var caja = $("#s6caja"), col = $("#s6col");
    var E6 = $(".sobre--delante", s6).offsetWidth;
    var arribaSobre = caja.clientHeight / 2 - 0.3215 * E6;
    var arribaFicha = col.offsetTop + ficha.offsetTop;
    escenario.style.setProperty("--f6y", (arribaSobre + 0.05 * E6 - arribaFicha).toFixed(1) + "px");

    pObjetivo = leerP();
    pintar(pv, true);
  }

  /* ── Bucle ───────────────────────────────────────────────── */
  var pObjetivo = 0, pv = 0, tPrev = 0, corriendo = false, primera = true, ultCifra = null, ultMin = null, clara = null;
  function leerP() { return limitar((window.scrollY - inicio) / largo, 0, 1); }
  function pintarCabecera(p) {
    var c = (p >= 0.57 && p < 0.88) || window.scrollY + 36 >= pieTop;
    if (c !== clara) { clara = c; cabecera.classList.toggle("clara", c); }
  }
  function pintar(p, forzar) {
    var i, s;
    for (i = 0; i < pistas.length; i++) {
      s = pistas[i];
      if (s.cond && !s.cond()) continue;
      var v = Math.round(evaluar(s.tramos, p) * 10000) / 10000;
      if (forzar || v !== s.ult) { s.ult = v; for (var j = 0; j < s.els.length; j++) s.els[j].style.setProperty(s.prop, v); }
    }
    for (i = 0; i < VENTANAS.length; i++) {
      var w = VENTANAS[i], ve = p >= w[1] && p < w[2];
      if (w[3] !== ve) { w[3] = ve; w[0].classList.toggle("ve", ve); }
    }
    pintarRuta(p);
    if (!jugando) {
      var c = Math.max(0, Math.round(12 * (1 - ML(limitar((p - 0.60) / 0.09, 0, 1)))));
      if (c !== ultCifra) { ultCifra = c; odoCifra.poner(c); }
    }
    var m = Math.round(60 * limitar((p - 0.75) / 0.09, 0, 1));
    if (m !== ultMin) { ultMin = m; odoMin.poner(m); }
    for (i = 0; i < golpes.length; i++) {
      var g = golpes[i], lado = p >= g.u;
      if (g.lado === null) { g.lado = lado; if (lado) g.abajo(false); continue; }
      if (lado !== g.lado) { g.lado = lado; if (lado) g.abajo(!primera); else g.arriba(); }
    }
    pintarCabecera(p);
  }
  function frame(t) {
    var dt = Math.min(64, t - tPrev || 16.7);
    tPrev = t;
    pObjetivo = leerP();
    pv += (pObjetivo - pv) * (1 - Math.pow(0.8, dt / 16.7));
    if (Math.abs(pObjetivo - pv) < 0.0002) pv = pObjetivo;
    pintar(pv);
    if (pv !== pObjetivo) requestAnimationFrame(frame);
    else corriendo = false;
  }
  function alScroll() {
    pintarCabecera(pv);
    if (corriendo) return;
    corriendo = true;
    tPrev = performance.now();
    requestAnimationFrame(frame);
  }

  /* ── Arranque ────────────────────────────────────────────── */
  finCafe.inert = true;
  ocultarIdentidad();
  $(".frase__b", s4).setAttribute("aria-hidden", "true");
  s4.classList.remove("llegado");
  aplicarLang(inicialLang, true);
  medir();
  pv = pObjetivo;
  pintar(pv, true);
  primera = false;

  window.addEventListener("scroll", alScroll, { passive: true });
  var tMedir = 0;
  window.addEventListener("resize", function () { clearTimeout(tMedir); tMedir = setTimeout(medir, 150); });
  window.addEventListener("load", medir);
  if (document.fonts && document.fonts.ready) document.fonts.ready.then(medir);

  finCafe.addEventListener("click", function (e) {
    e.preventDefault();
    enfocarFicha = true;
    window.scrollTo({ top: inicio + 0.97 * largo + 2, behavior: "smooth" });
  });

  /* Al cargar: el sobre cae, el sello parpadea y, si nadie baja, la solapa se entreabre una vez */
  if (pv < 0.01) {
    animar($(".escena__obj", s1), [
      { transform: "translateY(-40px)", easing: ease("caida") },
      { transform: "translateY(0) scale(1.025, 0.975)", offset: 0.56, easing: ease("muelle") },
      { transform: "translateY(-3px) scale(0.995, 1.008)", offset: 0.8, easing: ease("caida") },
      { transform: "none" }
    ], dur("caer"), "linear", { delay: 200 });
    animar($(".sobre__sello", s1), [{ transform: "none" }, { transform: "scaleY(0.86)" }, { transform: "none" }], dur("parpadeo"), ease("muelle"), { delay: 1100 });
    setTimeout(function () {
      if (window.scrollY > 4 || pv > 0.002) return;
      var sol = $(".sobre__solapa", s1);
      animar(sol, [
        { transform: "perspective(1200px) rotateX(0deg)", easing: ease("muelle") },
        { transform: "perspective(1200px) rotateX(-12deg)", offset: 0.54, easing: ease("caida") },
        { transform: "perspective(1200px) rotateX(0deg)" }
      ], dur("rebote") + dur("caida"));
    }, 2400);
  }

  window.kithEstado = function () { return { pv: pv, p: pObjetivo, inicio: inicio, largo: largo, llegado: llegado, jugando: jugando, hot: hot, actual: actual }; };
})();
