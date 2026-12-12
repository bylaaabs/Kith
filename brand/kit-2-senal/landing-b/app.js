/* Kith, kit 2 Señal, landing b: informe de medición. Sin dependencias.
   Nada espera al scroll: las matrices se construyen síncronas en su estado final. */
(function () {
  "use strict";

  var CLAVE_IDIOMA = "kith-k2b-idioma";
  var CLAVE_LISTA = "kith-k2b-lista";
  var reducir = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  var TIC = 120;          /* un paso de fila: 10 filas = 1200 ms de barrido */

  var $ = function (s, r) { return (r || document).querySelector(s); };
  var $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };
  function leer(k) { try { return localStorage.getItem(k); } catch (e) { return null; } }
  function guardar(k, v) { try { localStorage.setItem(k, v); } catch (e) {} }
  function borrar(k) { try { localStorage.removeItem(k); } catch (e) {} }

  var T = {
    es: {
      title: "Kith: a 91 de 200 profesionales les llegan mensajes de máquina",
      desc: "Informe de medición sobre el networking: qué canales funcionan, cuántas relaciones son débiles y por qué Kith propone un café a ciegas con un porqué. Datos del dataset de Nova.",
      ogt: "Kith: a 91 de 200 profesionales les llegan mensajes de máquina",
      porque: "Tú buscas tu primera ronda. La otra persona ya levantó una y quiere entrar en retail, de donde vienes tú.",
      placeholder: "nombre@empresa.com",
      errorVacio: "Escribe tu correo para apuntarte.",
      errorArroba: "A ese correo le falta la arroba. Revísalo y vuelve a probar.",
      errorFormato: "Ese correo no parece completo. Revisa lo que va después de la arroba.",
      ok: ["Apuntado con ", ". Cuando abramos en Madrid, eres de los primeros."],
      horaBloq: "Fin del café bloqueado: se abre a los 60 minutos y solo si los dos fuisteis.",
      horaCorre: "Contando la hora...",
      horaListo: "Han pasado 60 minutos y los dos estáis. Fin del café disponible: ahora sí se revela la otra persona.",
      horaBtn: ["Pasar la hora", "Volver a la mesa"],
      matriz: function (n) { return "Matriz de 200 profesionales, " + n + " marcados"; },
      medidas: {
        91: { h1: "A 91 de 200 profesionales les llegan a menudo mensajes que parecen escritos por una máquina.", que: "mensajes que parecen de una IA" },
        63: { h1: "63 de 200 profesionales se sienten incómodos haciendo networking.", que: "se sienten incómodos" },
        40: { h1: "40 de 200 profesionales piden algo cara a cara al describir su herramienta ideal.", que: "piden algo cara a cara" }
      },
      de: "de 200",
      medido: function (n) { return "Medido: " + n + " de 200."; }
    },
    en: {
      title: "Kith: 91 of 200 professionals get messages written by a machine",
      desc: "A measurement report on networking: which channels work, how many relationships are weak and why Kith proposes a blind coffee with a why. Data from Nova's dataset.",
      ogt: "Kith: 91 of 200 professionals get messages written by a machine",
      porque: "You want your first round. They have raised one and want to get into retail, where you come from.",
      placeholder: "name@company.com",
      errorVacio: "Type your email to join.",
      errorArroba: "That email is missing an @. Check it and try again.",
      errorFormato: "That email looks incomplete. Check what comes after the @.",
      ok: ["You're on the list with ", ". When we open in Madrid, you're near the front."],
      horaBloq: "Coffee's done is locked: it opens at 60 minutes and only if you both showed up.",
      horaCorre: "Counting the hour...",
      horaListo: "60 minutes have passed and you're both here. Coffee's done is available: now the other person is revealed.",
      horaBtn: ["Let the hour pass", "Back to the table"],
      matriz: function (n) { return "Grid of 200 professionals, " + n + " marked"; },
      medidas: {
        91: { h1: "91 of 200 professionals often get messages that look written by a machine.", que: "messages that look like AI" },
        63: { h1: "63 of 200 professionals feel uneasy networking.", que: "feel uneasy" },
        40: { h1: "40 of 200 professionals ask for something face to face when describing their ideal tool.", que: "ask for something face to face" }
      },
      de: "of 200",
      medido: function (n) { return "Measured: " + n + " of 200."; }
    }
  };
  var idioma = leer(CLAVE_IDIOMA) === "en" ? "en" : "es";
  var t = function () { return T[idioma]; };

  /* ---------- Orden fijo y repetible de puntos (nada aleatorio entre cargas) ---------- */
  function permutacion(n, semilla) {
    var a = [], i, s = semilla >>> 0;
    for (i = 0; i < n; i++) a.push(i);
    for (i = n - 1; i > 0; i--) {
      s = (Math.imul(s, 1664525) + 1013904223) >>> 0;
      var j = s % (i + 1), x = a[i]; a[i] = a[j]; a[j] = x;
    }
    return a;
  }
  function construir(el, total, semilla) {
    var f = document.createDocumentFragment(), puntos = [];
    for (var i = 0; i < total; i++) { var s = document.createElement("span"); puntos.push(s); f.appendChild(s); }
    el.appendChild(f);
    return { puntos: puntos, orden: permutacion(total, semilla) };
  }
  function encender(m, n) {
    var set = {}; for (var i = 0; i < n; i++) set[m.orden[i]] = true;
    m.puntos.forEach(function (p, k) { p.classList.toggle("on", !!set[k]); });
  }

  /* Matrices de 415: estado final desde el primer fotograma */
  $$(".matriz--415").forEach(function (el) {
    var m = construir(el, +el.dataset.total, +el.dataset.seed);
    encender(m, +el.dataset.n);
  });

  /* Franja de 100 marcas: 95 rellenas */
  (function () {
    var c = $(".cien"), f = document.createDocumentFragment();
    for (var i = 0; i < 100; i++) { var s = document.createElement("span"); if (i >= 95) s.className = "vacio"; f.appendChild(s); }
    c.appendChild(f);
  })();

  /* ---------- Hero: matriz de 200 y "Medir otra vez" ---------- */
  var elMatriz = $("#matriz"), hero = construir(elMatriz, 200, 2026);
  var cifra = $("#cifra"), h1 = $("#h1"), barrido = $("#barrido"), wrap = $("#matriz-wrap");
  var estado = $("#estado-medida"), btnMedir = $("#medir-otra"), chipsMed = $$(".medir .kt-chip");
  var valor = 91, midiendo = false, timers = [];
  encender(hero, 91);

  function pintarH1(v) {
    h1.innerHTML = "";
    ["es", "en"].forEach(function (l) {
      var s = document.createElement("span"); s.setAttribute("data-l", l); s.textContent = T[l].medidas[v].h1; h1.appendChild(s);
    });
    var q = $("#cifra-que"); q.innerHTML = "";
    ["es", "en"].forEach(function (l) {
      var s = document.createElement("span"); s.setAttribute("data-l", l); s.textContent = T[l].medidas[v].que; q.appendChild(s);
    });
  }
  function etiquetaMatriz(n) { elMatriz.setAttribute("aria-label", t().matriz(n)); }

  function medir(v) {
    if (midiendo) return;
    valor = v;
    chipsMed.forEach(function (c) { c.setAttribute("aria-pressed", String(+c.dataset.med === v)); });
    var set = {}; for (var i = 0; i < v; i++) set[hero.orden[i]] = true;
    function final() {
      encender(hero, v); cifra.textContent = v; pintarH1(v); etiquetaMatriz(v);
      estado.textContent = t().medido(v);
      midiendo = false; btnMedir.removeAttribute("aria-disabled");
    }
    if (reducir) { final(); return; }
    midiendo = true; btnMedir.setAttribute("aria-disabled", "true");
    /* paso 0: se apaga todo de golpe */
    hero.puntos.forEach(function (p) { p.classList.remove("on"); });
    cifra.textContent = 0;
    var alto = wrap.offsetHeight, filas = 10, acum = 0;
    barrido.style.opacity = "1";
    var anim = barrido.animate(
      [{ transform: "translateY(-4px)" }, { transform: "translateY(" + alto + "px)" }],
      { duration: TIC * filas, easing: "linear", fill: "forwards" });
    for (var r = 0; r < filas; r++) {
      (function (r) {
        timers.push(setTimeout(function () {
          for (var c = 0; c < 20; c++) {
            var k = r * 20 + c;
            if (set[k]) { hero.puntos[k].classList.add("on"); acum++; }
          }
          cifra.textContent = acum;
        }, TIC * (r + 1)));
      })(r);
    }
    timers.push(setTimeout(function () { anim.cancel(); barrido.style.opacity = "0"; final(); timers = []; }, TIC * filas + 40));
  }
  chipsMed.forEach(function (c) { c.addEventListener("click", function () { medir(+c.dataset.med); }); });
  btnMedir.addEventListener("click", function () { medir(valor); });

  /* ---------- El porqué: se teclea solo al pulsar ---------- */
  var vis = $("#porque-vis"), sr = $("#porque-sr"), porqueEl = $("#porque"), tecT = null;
  function pintarPorque() { clearInterval(tecT); vis.textContent = t().porque; sr.textContent = t().porque; vis.style.minHeight = ""; }
  $("#reteclear").addEventListener("click", function () {
    var texto = t().porque;
    clearInterval(tecT);
    sr.textContent = texto;
    if (reducir) { vis.textContent = texto; return; }
    vis.style.display = "block"; vis.style.minHeight = vis.offsetHeight + "px";
    vis.textContent = "";
    porqueEl.classList.remove("kt-porque--traza"); void porqueEl.offsetWidth; porqueEl.classList.add("kt-porque--traza");
    var i = 0;
    tecT = setInterval(function () {
      i += 1; vis.textContent = texto.slice(0, i);
      if (i >= texto.length) { clearInterval(tecT); vis.style.minHeight = ""; vis.style.display = ""; }
    }, 22);
  });

  /* ---------- La regla de la hora ---------- */
  var hora = $("#hora"), horaMin = $("#hora-min"), horaCur = $("#hora-cur"), horaEstado = $("#hora-estado"), horaBtn = $("#hora-btn");
  var horaFase = "bloq", horaT = null;
  function pintarHora(min) {
    horaMin.textContent = min + " / 60 min";
    horaCur.style.setProperty("--p", String(min / 60));
  }
  function textoHora() {
    var k = horaFase === "listo" ? "horaListo" : horaFase === "corre" ? "horaCorre" : "horaBloq";
    horaEstado.textContent = t()[k];
    horaBtn.textContent = t().horaBtn[horaFase === "listo" ? 1 : 0];
  }
  horaBtn.addEventListener("click", function () {
    if (horaFase === "corre") return;
    var porqueOk = $("#porque");
    if (horaFase === "listo") {
      horaFase = "bloq"; hora.classList.remove("is-listo"); porqueOk.classList.remove("is-revelado");
      pintarHora(0); textoHora(); return;
    }
    function fin() { horaFase = "listo"; hora.classList.add("is-listo"); porqueOk.classList.add("is-revelado"); pintarHora(60); textoHora(); horaBtn.removeAttribute("aria-disabled"); }
    if (reducir) { fin(); return; }
    horaFase = "corre"; horaBtn.setAttribute("aria-disabled", "true"); textoHora();
    var m = 0;
    horaT = setInterval(function () {
      m += 5; pintarHora(m);
      if (m >= 60) { clearInterval(horaT); fin(); }
    }, 100);
  });

  /* ---------- Idioma ---------- */
  var errorActivo = "";
  function aplicarIdioma(l, inicial) {
    idioma = l;
    document.documentElement.lang = l;
    document.title = t().title;
    $('meta[name="description"]').setAttribute("content", t().desc);
    $('meta[property="og:locale"]').setAttribute("content", l === "en" ? "en_GB" : "es_ES");
    $('meta[property="og:title"]').setAttribute("content", t().ogt);
    $('meta[name="twitter:title"]').setAttribute("content", t().ogt);
    $("#correo").setAttribute("placeholder", t().placeholder);
    $$("[data-idioma]").forEach(function (b) { b.setAttribute("aria-pressed", String(b.dataset.idioma === l)); });
    $$("[data-al-en]").forEach(function (el) { el.setAttribute("aria-label", l === "en" ? el.dataset.alEn : el.dataset.alEs); });
    if (!inicial) guardar(CLAVE_IDIOMA, l);
    if (!midiendo) etiquetaMatriz(valor);
    pintarPorque(); textoHora();
    if (!$("#lista-ok").hidden) pintarOk();
    if (errorActivo) mostrarError(errorActivo);
  }
  $$("[data-idioma]").forEach(function (b) { b.addEventListener("click", function () { aplicarIdioma(b.dataset.idioma); }); });

  /* ---------- Lista de espera ---------- */
  var form = $("#lista-form"), inputC = $("#correo"), errC = $("#correo-error"), okBox = $("#lista-ok"), okTxt = $("#ok-texto");
  function validar(v) {
    if (!v) return "errorVacio";
    if (v.indexOf("@") < 0) return "errorArroba";
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(v)) return "errorFormato";
    return "";
  }
  function mostrarError(k) { errorActivo = k; errC.textContent = t()[k]; errC.hidden = false; inputC.setAttribute("aria-invalid", "true"); }
  function limpiarError() { errorActivo = ""; errC.hidden = true; errC.textContent = ""; inputC.removeAttribute("aria-invalid"); }
  inputC.addEventListener("input", function () { if (errorActivo) limpiarError(); });
  function pintarOk() {
    var datos = null;
    try { datos = JSON.parse(leer(CLAVE_LISTA) || "null"); } catch (e) {}
    okTxt.textContent = t().ok[0] + (datos ? datos.correo : "") + t().ok[1];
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
    guardar(CLAVE_LISTA, JSON.stringify({ correo: v, fecha: new Date().toISOString() }));
    verOk(true);
  });
  $("#lista-otro").addEventListener("click", function () {
    borrar(CLAVE_LISTA); form.reset();
    okBox.hidden = true; form.hidden = false; inputC.focus();
  });

  /* ---------- Arranque ---------- */
  aplicarIdioma(idioma, true);
  if (leer(CLAVE_LISTA)) verOk(false);
})();
