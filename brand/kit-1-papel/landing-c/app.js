/* Kith, landing C (hub, mesa-índice). Sin dependencias. */
(function () {
  "use strict";
  var doc = document, root = doc.documentElement;
  var $ = function (s, c) { return (c || doc).querySelector(s); };
  var $$ = function (s, c) { return Array.prototype.slice.call((c || doc).querySelectorAll(s)); };
  var lang = "es";
  try { lang = localStorage.getItem("kith-lang") === "en" ? "en" : "es"; } catch (e) {}

  var T = {
    es: { titulo: "Kith, encima de la mesa. Hub del proyecto", pronto: { demo: "Demo: próximamente.", video: "Vídeo: próximamente.", deck: "Deck: próximamente." }, proximamente: "Próximamente" },
    en: { titulo: "Kith, all on one table. Project hub", pronto: { demo: "Demo: coming soon.", video: "Video: coming soon.", deck: "Deck: coming soon." }, proximamente: "Coming soon" }
  };
  var ERR = {
    es: { vacio: "Escribe tu correo para apuntarte.", mal: "Ese correo no está completo. Revisa lo que va después de la @.", ko: "No hemos podido guardar el correo en este navegador. Prueba a permitir el almacenamiento." },
    en: { vacio: "Type your email to join.", mal: "That email isn't complete. Check what comes after the @.", ko: "We couldn't save the email in this browser. Try allowing storage." }
  };

  /* ---------- Idioma ---------- */
  $$("[data-en]").forEach(function (el) { el.dataset.es = el.innerHTML; });
  $$("[data-en-placeholder]").forEach(function (el) { el.dataset.esPlaceholder = el.getAttribute("placeholder"); });
  $$("[data-en-label]").forEach(function (el) { el.dataset.esLabel = el.getAttribute("aria-label"); });
  var msgEl = $("#form-msg"), anuncio = $("#anuncio");
  function aplicarIdioma(l) {
    lang = l; root.lang = l;
    $$("[data-en]").forEach(function (el) { el.innerHTML = l === "en" ? el.dataset.en : el.dataset.es; });
    $$("[data-en-placeholder]").forEach(function (el) { el.setAttribute("placeholder", l === "en" ? el.dataset.enPlaceholder : el.dataset.esPlaceholder); });
    $$("[data-en-label]").forEach(function (el) { el.setAttribute("aria-label", l === "en" ? el.dataset.enLabel : el.dataset.esLabel); });
    $$(".idioma button").forEach(function (b) { b.setAttribute("aria-pressed", String(b.dataset.lang === l)); });
    doc.title = T[l].titulo;
    try { localStorage.setItem("kith-lang", l); } catch (e) {}
    $$(".obj.sorbo .est").forEach(function (el) { el.textContent = T[l].proximamente; });
    if (msgEl.dataset.k) msgEl.textContent = ERR[l][msgEl.dataset.k];
  }
  $$(".idioma button").forEach(function (b) { b.addEventListener("click", function () { aplicarIdioma(b.dataset.lang); }); });

  /* ---------- Piezas próximamente: el café baja un sorbo y aparece "Próximamente" ---------- */
  $$("button.obj").forEach(function (b) {
    b.addEventListener("click", function () {
      b.classList.add("sorbo");
      var est = $(".est", b);
      if (est) { est.removeAttribute("data-en"); est.textContent = T[lang].proximamente; }
      anuncio.textContent = T[lang].pronto[b.dataset.pieza];
    });
  });

  /* ---------- Lista de espera ---------- */
  var form = $("#form"), correo = $("#correo"), exito = $("#exito"), KEY = "kith-lista-c";
  function error(k) { msgEl.dataset.k = k; msgEl.textContent = ERR[lang][k]; correo.setAttribute("aria-invalid", "true"); correo.focus(); }
  function limpiar() { msgEl.dataset.k = ""; msgEl.textContent = ""; correo.removeAttribute("aria-invalid"); }
  function guardado() { try { return localStorage.getItem(KEY); } catch (e) { return null; } }
  function pintarExito() {
    var g = guardado();
    form.hidden = !!g; exito.hidden = !g;
    $("#exito-mail").textContent = g || "";
  }
  form.addEventListener("submit", function (e) {
    e.preventDefault();
    var v = correo.value.trim();
    if (!v) return error("vacio");
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(v)) return error("mal");
    try { localStorage.setItem(KEY, v); } catch (x) { return error("ko"); }
    limpiar(); pintarExito();
  });
  correo.addEventListener("input", limpiar);
  $("#otro").addEventListener("click", function () {
    try { localStorage.removeItem(KEY); } catch (e) {}
    correo.value = ""; pintarExito(); correo.focus();
  });

  aplicarIdioma(lang);
  pintarExito();
})();
