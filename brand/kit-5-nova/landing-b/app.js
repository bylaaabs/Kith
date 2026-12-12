/* Kith, landing B: manifiesto como hilo. Sin dependencias. */
(function () {
  "use strict";
  var doc = document.documentElement;
  var reducir = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  var $ = function (s, r) { return (r || document).querySelector(s); };
  var $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };
  function leer(k) { try { return window.localStorage.getItem(k); } catch (e) { return null; } }
  function guardar(k, v) { try { window.localStorage.setItem(k, v); return true; } catch (e) { return false; } }

  var T = {
    limpia: ["Bandeja limpia. Queda solo el porqué de Kith.", "Inbox cleared. Only Kith's why is left."],
    sucia: ["Bandeja como estaba.", "Inbox as it was."],
    fin: ["Perfil de ejemplo revelado: Inés, persona de ejemplo.", "Example profile revealed: Inés, example person."],
    oculto: ["Perfil oculto otra vez.", "Profile hidden again."],
    vacio: ["Escribe tu correo para responder.", "Enter your email to reply."],
    malo: ["A ese correo le falta algo. Revisa la @ y el dominio.", "That email is missing something. Check the @ and the domain."],
    fallo: ["No hemos podido guardarlo en este navegador. Revisa que permita guardar datos y vuelve a intentarlo.", "We couldn't save it in this browser. Check that it allows storing data and try again."]
  };
  var idioma = "es";
  function t(k) { return T[k][idioma === "en" ? 1 : 0]; }

  /* Idioma */
  var meta = {
    title: ["Kith. Tu bandeja está llena y nadie te conoce.", "Kith. Your inbox is full and nobody knows you."],
    desc: ["Kith es una app de iOS de cafés profesionales a ciegas. La IA junta a dos personas que pueden ayudarse y elige día, hora y bar. Solo al acabar el café sabes quién era.", "Kith is an iOS app for blind professional coffees. AI pairs two people who can help each other and picks the day, time and bar. You only find out who it was once the coffee is over."],
    ogdesc: ["Cafés profesionales a ciegas. Día, hora y bar ya elegidos. Solo al acabar el café sabes quién era.", "Blind professional coffees. Day, time and bar already picked. You only find out who it was once the coffee is over."]
  };
  $$("[data-en]").forEach(function (el) { el.setAttribute("data-es", el.innerHTML); });
  var attrs = [["data-en-aria-label", "aria-label"], ["data-en-placeholder", "placeholder"]];
  attrs.forEach(function (p) {
    $$("[" + p[0] + "]").forEach(function (el) { el.setAttribute(p[0].replace("-en-", "-es-"), el.getAttribute(p[1]) || ""); });
  });
  function aplicarIdioma(i) {
    idioma = i; doc.lang = i;
    var n = i === "en" ? 1 : 0;
    $$("[data-en]").forEach(function (el) { el.innerHTML = el.getAttribute(i === "en" ? "data-en" : "data-es"); });
    attrs.forEach(function (p) {
      $$("[" + p[0] + "]").forEach(function (el) {
        el.setAttribute(p[1], el.getAttribute(i === "en" ? p[0] : p[0].replace("-en-", "-es-")));
      });
    });
    document.title = meta.title[n];
    $('meta[name="description"]').setAttribute("content", meta.desc[n]);
    $('meta[property="og:title"]').setAttribute("content", meta.title[n]);
    $('meta[property="og:description"]').setAttribute("content", meta.ogdesc[n]);
    $('meta[property="og:locale"]').setAttribute("content", i === "en" ? "en_GB" : "es_ES");
    $$(".idioma button").forEach(function (b) { b.setAttribute("aria-pressed", String(b.getAttribute("data-idioma") === i)); });
    guardar("kith-idioma", i);
  }
  $$(".idioma button").forEach(function (b) {
    b.addEventListener("click", function () { aplicarIdioma(b.getAttribute("data-idioma")); });
  });

  /* Bandeja: el barrido */
  var bandeja = $("#bandeja"), estado = $("#bandeja-estado"), tm = null;
  function limpiar(anunciar) {
    clearTimeout(tm);
    bandeja.classList.remove("barre");
    bandeja.classList.add("sucia");
    if (reducir) { bandeja.classList.remove("sucia"); if (anunciar) estado.textContent = t("limpia"); return; }
    bandeja.style.setProperty("--ancho", bandeja.clientWidth + "px");
    void bandeja.offsetWidth;
    bandeja.classList.add("barre");
    bandeja.classList.remove("sucia");
    if (anunciar) estado.textContent = t("limpia");
    tm = setTimeout(function () { bandeja.classList.remove("barre"); }, 1000);
  }
  function deshacer() {
    clearTimeout(tm);
    bandeja.classList.remove("barre");
    bandeja.classList.add("sucia");
    estado.textContent = t("sucia");
  }
  $("#b-limpiar").addEventListener("click", function () { limpiar(true); });
  $("#b-deshacer").addEventListener("click", deshacer);
  limpiar(false); /* al cargar, una vez */

  /* Fin del café */
  var fin = $("#fin"), perfil = $("#perfil"), bFin = $("#b-fin"), bRep = $("#b-repetir"), finEst = $("#fin-estado");
  bFin.addEventListener("click", function () {
    perfil.hidden = false;
    perfil.classList.remove("abre"); void perfil.offsetWidth; perfil.classList.add("abre");
    fin.setAttribute("data-fase", "revelado");
    bFin.disabled = true; bRep.hidden = false;
    finEst.textContent = t("fin");
  });
  bRep.addEventListener("click", function () {
    perfil.hidden = true; perfil.classList.remove("abre");
    fin.setAttribute("data-fase", "espera");
    bFin.disabled = false; bRep.hidden = true;
    finEst.textContent = t("oculto");
    bFin.focus();
  });

  /* Lista de espera */
  var KEY = "kith-lista-espera";
  var form = $("#form-lista"), correo = $("#correo"), msg = $("#correo-msg"), exito = $("#exito");
  function lista() { try { return JSON.parse(leer(KEY) || "[]"); } catch (e) { return []; } }
  function aviso(clave) {
    form.classList.remove("enviado", "error"); void form.offsetWidth;
    form.classList.add("error");
    msg.textContent = t(clave);
    correo.setAttribute("aria-invalid", "true");
    correo.focus();
  }
  form.addEventListener("submit", function (e) {
    e.preventDefault();
    var v = correo.value.trim();
    if (!v) { aviso("vacio"); return; }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(v)) { aviso("malo"); return; }
    var l = lista();
    if (l.indexOf(v) === -1) l.push(v);
    if (!guardar(KEY, JSON.stringify(l)) || lista().length !== l.length) { aviso("fallo"); return; }
    correo.removeAttribute("aria-invalid"); msg.textContent = "";
    form.classList.remove("error", "enviado"); void form.offsetWidth; form.classList.add("enviado");
    exito.hidden = false;
    exito.classList.remove("abre"); void exito.offsetWidth; exito.classList.add("abre");
  });
  correo.addEventListener("input", function () { correo.removeAttribute("aria-invalid"); msg.textContent = ""; });
  $("#b-otro").addEventListener("click", function () {
    exito.hidden = true; form.classList.remove("enviado", "error");
    correo.value = ""; correo.focus();
  });

  var ini = leer("kith-idioma");
  if (ini === "en") aplicarIdioma("en");
})();
