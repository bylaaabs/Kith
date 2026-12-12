/* Guía de marca de Kith, kit 2 Señal. Sin dependencias.
   Regla de la ronda 2: el texto ya está en el HTML. El JS solo lo reescribe por pasos (tecleo) o cambia estados. */
(function () {
  "use strict";

  var CLAVE_IDIOMA = "kith-k2-idioma";
  var CLAVE_LISTA = "kith-k2-lista";
  var reducir = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  var TEXTOS = {
    es: {
      traza: "Tú quieres montar tu primer equipo de ventas; la otra persona ya lo ha hecho y busca a alguien que sepa de producto, como tú.",
      banco: "La otra persona busca socio técnico; tú lo eres y quieres entender cómo se vende a empresas.",
      avisoInicial: "Ya tienes el porqué. Decide antes de las 21:00.",
      avisoAceptado: "Aceptado. Cuando llegues al bar, te guiamos hasta su mesa.",
      avisoAhoraNo: "Hecho. No se lo diremos: buscaremos otro café para los dos.",
      avisoJuntos: "Los dos estáis en el bar. Buscaos con el móvil.",
      avisoRevelado: "Fin del café. Ya os conocéis: el contacto queda guardado.",
      anonimo: "Alguien a ciegas",
      anonimoSub: "sin nombre ni foto",
      revelado: "Marta, ejemplo",
      reveladoSub: "producto en una fintech",
      giraIzq: "Gira un poco a la izquierda.",
      recto: "Sigue recto, casi estás.",
      aqui: "Está aquí. Saluda.",
      errorVacio: "Escribe tu correo para apuntarte.",
      errorArroba: "A ese correo le falta la arroba. Revísalo y vuelve a probar.",
      errorFormato: "Ese correo no parece completo. Revisa lo que va después de la arroba.",
      listaOk: "Apuntado con {correo}. Cuando abramos en Madrid, eres de los primeros. Demo: se guarda solo en este navegador.",
      copiado: "Copiado: {hex}",
      noCopiado: "No se ha podido copiar. Selecciona {hex} a mano.",
      maxChips: "Elige dos como mucho. Quita uno para cambiarlo."
    },
    en: {
      traza: "You want to build your first sales team; they've done it before and need someone who knows product, like you.",
      banco: "They're looking for a technical co-founder; you are one, and you want to learn how to sell to companies.",
      avisoInicial: "The why is in. Decide before 9 pm.",
      avisoAceptado: "Accepted. When you get to the bar, we'll guide you to their table.",
      avisoAhoraNo: "Done. We won't tell them: we'll find another coffee for both of you.",
      avisoJuntos: "You're both at the bar. Use your phone to find each other.",
      avisoRevelado: "Coffee's done. Now you know each other: the contact is saved.",
      anonimo: "Someone, blind",
      anonimoSub: "no name, no photo",
      revelado: "Marta, example",
      reveladoSub: "product at a fintech",
      giraIzq: "Turn slightly left.",
      recto: "Keep going straight, nearly there.",
      aqui: "They're right here. Say hi.",
      errorVacio: "Type your email to join.",
      errorArroba: "That email is missing an @. Check it and try again.",
      errorFormato: "That email looks incomplete. Check what comes after the @.",
      listaOk: "You're on the list with {correo}. When we open in Madrid, you're near the front. Demo: saved in this browser only.",
      copiado: "Copied: {hex}",
      noCopiado: "Couldn't copy. Select {hex} by hand.",
      maxChips: "Pick two at most. Remove one to swap it."
    }
  };

  var idioma = leer(CLAVE_IDIOMA) === "en" ? "en" : "es";
  var t = function (k) { return TEXTOS[idioma][k]; };
  var $ = function (s) { return document.querySelector(s); };
  var $$ = function (s) { return Array.prototype.slice.call(document.querySelectorAll(s)); };
  var ms = function (nombre, defecto) {
    var v = parseFloat(getComputedStyle(document.documentElement).getPropertyValue(nombre));
    return isNaN(v) ? defecto : v;
  };

  function leer(clave) { try { return localStorage.getItem(clave); } catch (e) { return null; } }
  function guardar(clave, valor) { try { localStorage.setItem(clave, valor); return true; } catch (e) { return false; } }

  /* ---------- Tecleo: reescribe un texto ya visible, un carácter por --kt-dur-tecleo ---------- */
  var tecleos = {};
  function escribir(id, frase, conTecleo, espera) {
    var el = document.getElementById(id);
    if (!el) return;
    clearTimeout(tecleos[id]);
    if (!conTecleo || reducir) { el.textContent = frase; return; }
    var paso = ms("--kt-dur-tecleo", 22);
    var cursor = document.createElement("span");
    cursor.className = "cursor";
    var i = 0;
    el.textContent = "";
    el.appendChild(cursor);
    function teclea() {
      i += 1;
      el.textContent = frase.slice(0, i);
      if (i < frase.length) {
        el.appendChild(cursor);
        tecleos[id] = setTimeout(teclea, paso);
      }
    }
    tecleos[id] = setTimeout(teclea, espera || 0);
  }

  /* ---------- Idioma ---------- */
  function aplicarIdioma(nuevo, conTecleo) {
    idioma = nuevo;
    document.documentElement.lang = nuevo;
    $$("[data-idioma]").forEach(function (b) { b.setAttribute("aria-pressed", String(b.dataset.idioma === nuevo)); });
    $$("[data-ph-" + nuevo + "]").forEach(function (el) { el.placeholder = el.getAttribute("data-ph-" + nuevo); });
    $$("[data-al-en]").forEach(function (el) {
      if (!el.dataset.alEs) el.dataset.alEs = el.getAttribute("aria-label");
      el.setAttribute("aria-label", nuevo === "en" ? el.dataset.alEn : el.dataset.alEs);
    });
    document.title = nuevo === "es" ? "Kith: guía de marca, kit 2 Señal" : "Kith: brand guide, kit 2 Signal";
    guardar(CLAVE_IDIOMA, nuevo);
    escribir("traza-texto", t("traza"), conTecleo, 0);
    escribir("banco-texto", t("banco"), false);
    pintarDemo();
    var ok = $("#lista-ok");
    if (!ok.hidden && ok.dataset.correo) $("#lista-ok-texto").textContent = t("listaOk").replace("{correo}", ok.dataset.correo);
  }
  $$("[data-idioma]").forEach(function (b) {
    b.addEventListener("click", function () { aplicarIdioma(b.dataset.idioma, false); });
  });

  /* ---------- Logo: guías de construcción ---------- */
  var btnGuias = $("#btn-guias");
  btnGuias.addEventListener("click", function () {
    var activo = btnGuias.getAttribute("aria-pressed") !== "true";
    btnGuias.setAttribute("aria-pressed", String(activo));
    $("#logo-lamina").classList.toggle("is-guias", activo);
  });

  /* ---------- Símbolo: estados. El CSS hace el resto ---------- */
  var lamina = $("#simbolo-lamina");
  $$(".segmentado button").forEach(function (b) {
    b.addEventListener("click", function () {
      lamina.dataset.estado = b.dataset.estado;
      $$(".segmentado button").forEach(function (o) { o.setAttribute("aria-pressed", String(o === b)); });
    });
  });

  /* ---------- Copiar color ---------- */
  var tostada = $("#tostada");
  var tostadaT = null;
  function avisar(texto) {
    tostada.textContent = texto;
    tostada.classList.add("is-visible");
    clearTimeout(tostadaT);
    tostadaT = setTimeout(function () { tostada.classList.remove("is-visible"); }, 2400);
  }
  $$(".copiar").forEach(function (b) {
    b.addEventListener("click", function () {
      var hex = b.dataset.hex;
      var fallo = function () { avisar(t("noCopiado").replace("{hex}", hex)); };
      if (navigator.clipboard && window.isSecureContext) {
        navigator.clipboard.writeText(hex).then(function () { avisar(t("copiado").replace("{hex}", hex)); }, fallo);
      } else {
        fallo();
      }
    });
  });

  /* ---------- Ancho de Martian Mono ---------- */
  var ancho = $("#ancho-mono");
  ancho.addEventListener("input", function () {
    var v = ancho.value + "%";
    $("#muestra-cifra").style.fontStretch = v;
    $("#muestra-porque").style.fontStretch = v;
    $("#ancho-valor").textContent = ancho.value;
  });

  /* ---------- Demo de la app: match a ciegas, encuentro por proximidad, fin del café ---------- */
  var demo = { paso: "inicio", metros: 12 };
  var metrosT = null;

  function pintarDemo() {
    var cita = $("#cita");
    var aviso = $("#app-aviso");
    var claveAviso = { inicio: "avisoInicial", aceptado: "avisoAceptado", ahoraNo: "avisoAhoraNo", juntos: "avisoJuntos", revelado: "avisoRevelado" }[demo.paso];
    $("#app-aviso-texto").textContent = t(claveAviso);
    aviso.classList.toggle("kt-aviso--ok", demo.paso === "juntos" || demo.paso === "revelado" || demo.paso === "aceptado");
    /* Antes del fin del café la identidad no está en el DOM: ni visible ni para lectores de pantalla */
    var revelado = demo.paso === "revelado";
    $("#cita-nombre").textContent = revelado ? t("revelado") : t("anonimo");
    $("#cita-sub").textContent = revelado ? t("reveladoSub") : t("anonimoSub");
    $("#cita-avatar").textContent = revelado ? "M" : "?";
    cita.classList.toggle("is-revelada", revelado);
    cita.classList.toggle("is-aceptada", demo.paso !== "inicio" && demo.paso !== "ahoraNo");
    $("#cita-porque").classList.toggle("is-revelado", revelado);
    $("#cita-acciones").hidden = demo.paso !== "inicio";
    $("#encuentro").hidden = !(demo.paso === "aceptado" || demo.paso === "juntos");
    $("#btn-fin").hidden = demo.paso !== "juntos";
    $("#btn-reiniciar").hidden = demo.paso === "inicio";
    pintarMetros();
  }

  /* La distancia baja de metro en metro: dígitos tabulares que saltan, nunca decimales intermedios */
  function pintarMetros() {
    var m = demo.metros;
    $("#metros").innerHTML = m + "<small>m</small>";
    $("#encuentro-texto").textContent = m > 6 ? t("giraIzq") : (m > 1 ? t("recto") : t("aqui"));
    var giro = m > 6 ? -38 : (m > 1 ? -8 : 0);
    $("#flecha").style.transform = "rotate(" + giro + "deg)";
  }

  function acercar() {
    clearInterval(metrosT);
    if (reducir) { demo.metros = 1; demo.paso = "juntos"; pintarDemo(); return; }
    metrosT = setInterval(function () {
      demo.metros = Math.max(1, demo.metros - 1);
      if (demo.metros <= 1) { clearInterval(metrosT); demo.paso = "juntos"; pintarDemo(); return; }
      pintarMetros();
    }, ms("--kt-dur-tic", 120) * 3);
  }

  $("#btn-aceptar").addEventListener("click", function () { demo.paso = "aceptado"; demo.metros = 12; pintarDemo(); acercar(); $("#btn-reiniciar").focus({ preventScroll: true }); });
  $("#btn-ahora-no").addEventListener("click", function () { demo.paso = "ahoraNo"; pintarDemo(); $("#btn-reiniciar").focus({ preventScroll: true }); });
  $("#btn-fin").addEventListener("click", function () { demo.paso = "revelado"; pintarDemo(); $("#btn-reiniciar").focus({ preventScroll: true }); });
  $("#btn-reiniciar").addEventListener("click", function () { clearInterval(metrosT); demo.paso = "inicio"; demo.metros = 12; pintarDemo(); $("#btn-aceptar").focus(); });

  /* ---------- Chips: máximo dos ---------- */
  $$("#chips .kt-chip").forEach(function (c) {
    c.addEventListener("click", function () {
      var activo = c.getAttribute("aria-pressed") === "true";
      var marcados = $$('#chips .kt-chip[aria-pressed="true"]').length;
      if (!activo && marcados >= 2) { avisar(t("maxChips")); return; }
      c.setAttribute("aria-pressed", String(!activo));
    });
  });

  /* ---------- Lista de espera ---------- */
  var form = $("#form-lista");
  var correo = $("#correo");
  var error = $("#correo-error");
  function validar(valor) {
    var v = valor.trim();
    if (!v) return "errorVacio";
    if (v.indexOf("@") === -1) return "errorArroba";
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(v)) return "errorFormato";
    return null;
  }
  function mostrarError(clave) {
    if (!clave) { error.hidden = true; correo.removeAttribute("aria-invalid"); return; }
    error.textContent = t(clave);
    error.hidden = false;
    correo.setAttribute("aria-invalid", "true");
  }
  correo.addEventListener("input", function () { if (correo.getAttribute("aria-invalid")) mostrarError(validar(correo.value)); });
  form.addEventListener("submit", function (ev) {
    ev.preventDefault();
    var clave = validar(correo.value);
    mostrarError(clave);
    if (clave) { correo.focus(); return; }
    var lista = [];
    try { lista = JSON.parse(leer(CLAVE_LISTA) || "[]"); } catch (e) { lista = []; }
    var limpio = correo.value.trim().toLowerCase();
    if (lista.indexOf(limpio) === -1) lista = lista.concat([limpio]);
    guardar(CLAVE_LISTA, JSON.stringify(lista));
    var ok = $("#lista-ok");
    ok.dataset.correo = limpio;
    $("#lista-ok-texto").textContent = t("listaOk").replace("{correo}", limpio);
    ok.hidden = false;
    form.hidden = true;
  });

  /* ---------- Banco de calibración: reposo = estado final; Calibrar lo repite ---------- */
  var banco = $("#banco");
  $("#btn-calibrar").addEventListener("click", function () {
    banco.classList.remove("is-calibrando");
    void banco.offsetWidth;
    banco.classList.add("is-calibrando");
    escribir("banco-texto", t("banco"), true, ms("--kt-dur-barrido", 1200));
  });

  /* ---------- Arranque: el hero teclea su porqué una vez, sobre el texto que ya estaba ---------- */
  aplicarIdioma(idioma, true);
})();
