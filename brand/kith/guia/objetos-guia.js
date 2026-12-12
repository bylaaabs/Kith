/* Kith, guía de marca: los objetos del producto, vivos (sobre, mapa, brújula, taza, ficha y lista de espera).
   Mismos datos, rutas y textos que landing/app.js (12 dic 2026); aquí los mueven botones y no el scroll.
   Con movimiento reducido cada pieza salta a su estado final. Sin dependencias; usa window.KithGuia (marca.js). */
(function () {
  "use strict";
  var K = window.KithGuia;
  if (!K) return;
  var $ = function (id) { return document.getElementById(id); };
  var ms = K.ms, texto = K.texto;
  function lim(v, a, b) { return Math.min(b, Math.max(a, v)); }
  function reiniciar(el, clase) { el.classList.remove(clase); void el.getBoundingClientRect(); el.classList.add(clase); }
  function anunciar(el, t) { el.textContent = ""; setTimeout(function () { el.textContent = t; }, 60); }

  /* ── El sobre: «Abrir» cierra en seco y reproduce solapa 520 + carta 620 ── */
  var sobre = $("sobreVivo");
  $("abrirSobre").addEventListener("click", function () {
    sobre.classList.remove("es-anima");
    sobre.style.setProperty("--solapa", 0); sobre.style.setProperty("--sube", 0); sobre.style.setProperty("--sello", 0);
    void sobre.getBoundingClientRect();
    sobre.classList.add("es-anima");
    requestAnimationFrame(function () {
      sobre.style.setProperty("--solapa", 1); sobre.style.setProperty("--sube", 1); sobre.style.setProperty("--sello", 1);
    });
  });

  /* ── El mapa: 16 pisadas por la ruta de la landing y los metros de 350 a 0 ── */
  var RUTA = [[90, 640], [90, 470], [300, 470], [300, 250], [430, 250], [430, 170]];
  var largos = [], total = 0;
  RUTA.forEach(function (p, i) { if (i) { var l = Math.abs(p[0] - RUTA[i - 1][0]) + Math.abs(p[1] - RUTA[i - 1][1]); largos.push(l); total += l; } });
  function enRuta(f) {
    var d = f * total, i = 0;
    while (i < largos.length - 1 && d > largos[i]) { d -= largos[i]; i++; }
    var a = RUTA[i], b = RUTA[i + 1], t = lim(d / largos[i], 0, 1);
    return [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t];
  }
  var mapa = $("mapaVivo"), tu = mapa.querySelector(".mapa__tu"), pisadas = mapa.querySelectorAll(".pisada");
  var metros = $("metros"), metrosVivo = $("metrosVivo"), pararMapa = function () {};
  function pintarMapa(f) {
    var pt = enRuta(f);
    tu.style.setProperty("--tx", pt[0].toFixed(1));
    tu.style.setProperty("--ty", pt[1].toFixed(1));
    pisadas.forEach(function (p, i) { p.style.setProperty("--h", f * pisadas.length >= i + 0.5 ? 1 : 0); });
    var m = String(Math.round(350 * (1 - f) / 10) * 10);
    if (metros.textContent !== m) metros.textContent = m;
  }
  $("caminar").addEventListener("click", function () {
    pararMapa();
    mapa.classList.add("es-anda");
    pintarMapa(0);
    pararMapa = K.reproducir(2800, function (t) { pintarMapa(t / 2800); }, function () {
      anunciar(metrosVivo, texto("Has llegado a Nova House, Calle Aranjuez 2.", "You’ve reached Nova House, Calle Aranjuez 2."));
    });
  });

  /* ── La brújula: punto caliente escondido; la flecha lo señala y los metros bajan al acercarse ── */
  var campo = $("brujulaCampo"), pieza = campo.querySelector(".g-brujula-pieza");
  var brujula = $("brujula"), aguja = $("aguja"), cifra = $("cifra"), caliente = $("caliente");
  var acercarse = $("acercarse"), otraVez = $("otraVez"), brujulaVivo = $("brujulaVivo");
  var punto = { x: 0, y: 0 }, llegado = false, pasos = 0, PASOS = [40, 24, 12, 4, 0];
  function esconderPunto() {
    var r = pieza.getBoundingClientRect();
    var ang = Math.random() * Math.PI * 2;
    punto.x = r.width / 2 + Math.cos(ang) * r.width * 0.34;
    punto.y = r.height / 2 + Math.sin(ang) * r.height * 0.3;
    caliente.style.setProperty("--hx", punto.x.toFixed(0) + "px");
    caliente.style.setProperty("--hy", punto.y.toFixed(0) + "px");
  }
  function ponerCifra(m) { var t = String(m); if (cifra.textContent !== t) cifra.textContent = t; }
  function llegar(conFoco) {
    llegado = true;
    campo.classList.add("llegado");
    ponerCifra(0);
    acercarse.hidden = true; otraVez.hidden = false;
    anunciar(brujulaVivo, texto("Estáis en la misma mesa.", "You’re at the same table."));
    if (conFoco) otraVez.focus();
  }
  function empezar(conFoco) {
    llegado = false; pasos = 0;
    campo.classList.remove("llegado");
    brujula.classList.add("es-vuelve");
    aguja.style.setProperty("--ag", 150);
    ponerCifra(40);
    esconderPunto();
    acercarse.hidden = false; otraVez.hidden = true;
    if (conFoco) acercarse.focus();
  }
  campo.addEventListener("pointermove", function (ev) {
    if (llegado || ev.target.closest("button")) return;
    var r = pieza.getBoundingClientRect();
    var x = ev.clientX - r.left, y = ev.clientY - r.top;
    var dx = punto.x - x, dy = punto.y - y, d = Math.sqrt(dx * dx + dy * dy);
    brujula.classList.remove("es-vuelve");
    aguja.style.setProperty("--ag", (Math.atan2(dx, -dy) * 180 / Math.PI).toFixed(1));
    var maximo = Math.sqrt(r.width * r.width + r.height * r.height) * 0.8;
    ponerCifra(Math.round(lim(d / maximo, 0, 1) * 40));
    if (d < 32) llegar(false);
  });
  campo.addEventListener("pointerleave", function () {
    if (llegado) return;
    brujula.classList.add("es-vuelve");
    aguja.style.setProperty("--ag", 0);
  });
  acercarse.addEventListener("click", function () {
    if (llegado) return;
    pasos = Math.min(PASOS.length - 1, pasos + 1);
    brujula.classList.add("es-vuelve");
    aguja.style.setProperty("--ag", [150, 70, 25, 6, 0][pasos]);
    ponerCifra(PASOS[pasos]);
    if (PASOS[pasos] === 0) llegar(true);
    else anunciar(brujulaVivo, texto("A " + PASOS[pasos] + " m.", PASOS[pasos] + " m away."));
  });
  otraVez.addEventListener("click", function () { empezar(true); });
  empezar(false);
  window.addEventListener("resize", function () { if (!llegado) esconderPunto(); });

  /* ── La taza: caen dos Poso, tres sorbos de 400 con pausas de 250, el reloj llega a 60, caras y brindis ── */
  var mesa = $("mesa"), tazaA = $("tazaA"), tazaB = $("tazaB"), mano = $("manoMesa"), minMesa = $("minMesa"), mesaVivo = $("mesaVivo");
  var relojes = [], pararReloj = function () {};
  function luego(ms_, fn) { relojes.push(setTimeout(fn, ms_)); }
  function ponerCafe(v, retraso) {
    luego(retraso, function () { tazaA.style.setProperty("--cafe", v); });
    luego(retraso + 160, function () { tazaB.style.setProperty("--cafe", v); });
  }
  function pintarReloj(f) {
    mano.style.setProperty("--mano", f.toFixed(3));
    var m = String(Math.round(60 * f));
    if (minMesa.textContent !== m) minMesa.textContent = m;
  }
  $("tomarCafe").addEventListener("click", function () {
    relojes.forEach(clearTimeout); relojes = []; pararReloj();
    mesa.classList.remove("es-bebe", "es-caras", "es-brinda");
    tazaA.style.setProperty("--cafe", 1); tazaB.style.setProperty("--cafe", 1);
    pintarReloj(0);
    if (K.reducido.matches) {
      tazaA.style.setProperty("--cafe", 0); tazaB.style.setProperty("--cafe", 0);
      pintarReloj(1); mesa.classList.add("es-caras");
      anunciar(mesaVivo, texto("60 minutos. Las tazas están vacías y ya se ven las caras.", "60 minutes. The cups are empty and the faces show."));
      return;
    }
    reiniciar(tazaA, "k-cae");
    luego(120, function () { reiniciar(tazaB, "k-cae"); });
    var caer = ms("--k-dur-caer", 640) + 120, sorbo = ms("--k-dur-sorbo", 400), pausa = ms("--k-dur-sorbo-pausa", 250);
    luego(caer, function () {
      mesa.classList.add("es-bebe");
      var beber = 3 * sorbo + 2 * pausa + 160;
      pararReloj = K.reproducir(beber, function (t) { pintarReloj(t / beber); });
    });
    ponerCafe(0.72, caer);
    ponerCafe(0.42, caer + sorbo + pausa);
    ponerCafe(0, caer + 2 * (sorbo + pausa));
    var fin = caer + 3 * sorbo + 2 * pausa + 160;
    luego(fin, function () { mesa.classList.add("es-caras"); });
    luego(fin + ms("--k-dur-rebote", 420), function () { mesa.classList.add("es-brinda"); });
    luego(fin + 2 * ms("--k-dur-rebote", 420), function () {
      mesa.classList.remove("es-brinda");
      anunciar(mesaVivo, texto("60 minutos. Las tazas están vacías y ya se ven las caras.", "60 minutes. The cups are empty and the faces show."));
    });
  });

  /* ── La ficha: «Fin del café» solo con el reloj en 60. Jurado del hackathon, solo datos públicos (landing/app.js) ── */
  var JURADO = [
    { nombre: "Javier Vadillo", web: "karumi.ai", url: "https://karumi.ai", empresa: "Karumi",
      quien: ["Karumi, jurado del hackathon", "Karumi, hackathon judge"],
      porque: ["Tú montas agentes de voz para clínicas. Esta persona hace en Karumi agentes que enseñan producto.", "You build voice agents for clinics. This person builds agents that demo products, at Karumi."] },
    { nombre: "Ramón", web: "novatalent.com", url: "https://novatalent.com", empresa: "Nova",
      quien: ["Nova, jurado del hackathon", "Nova, hackathon judge"],
      porque: ["Vas a contratar a tu primera persona. Esta persona está en Nova, una red de más de 25.000 profesionales seleccionados.", "You’re about to make your first hire. This person is at Nova, a network of 25,000+ selected professionals."] },
    { nombre: "Eduardo", web: "claude.com/community", url: "https://claude.com/community", empresa: "Claude Community Madrid",
      quien: ["Claude Community Madrid, jurado del hackathon", "Claude Community Madrid, hackathon judge"],
      porque: ["Construyes con Claude y no conoces a nadie más que lo haga. Esta persona está en Claude Community Madrid.", "You build with Claude and don’t know anyone else who does. This person is part of Claude Community Madrid."] },
    { nombre: "Cristian", web: "novatalent.com", url: "https://novatalent.com", empresa: "Nova",
      quien: ["CPO de Nova, jurado del hackathon", "CPO at Nova, hackathon judge"],
      porque: ["Haces producto para equipos de selección. Esta persona lleva el producto de Nova, que incluye Nova Recruiter.", "You build product for hiring teams. This person runs product at Nova, home of Nova Recruiter."] }
  ];
  var rango = $("relojCafe"), relojVer = $("relojVer"), faltan = $("faltan");
  var finCafe = $("finCafe"), otroCafe = $("otroCafe"), serv = $("serv"), ficha = $("ficha");
  var servSobre = serv.querySelector(".g-serv__sobre"), servTapado = $("servTapado"), fichaVivo = $("fichaVivo");
  var quien = $("fQuien"), link = $("fLinkedin"), web = $("fWeb");
  var tapaQuien = ficha.querySelector(".ficha__tapa-quien"), tapaLink = ficha.querySelector(".ficha__tapa-link");
  var turno = 0, actual = null, siguiente = JURADO[0];
  function relojFicha() {
    var v = Number(rango.value), quedan = 60 - v;
    rango.style.setProperty("--lleno", (v / 60 * 100).toFixed(1) + "%");
    relojVer.textContent = v + " min";
    rango.setAttribute("aria-valuetext", v + " min");
    faltan.textContent = quedan === 0 ? texto("Ya podéis terminar el café.", "You can finish the coffee now.")
      : quedan === 1 ? texto("Falta 1 minuto para poder terminar el café.", "1 more minute before you can finish the coffee.")
      : texto("Faltan " + quedan + " minutos para poder terminar el café.", quedan + " more minutes before you can finish the coffee.");
    finCafe.disabled = quedan !== 0;
  }
  function rellenarFicha() {
    var l = K.idioma() === "en" ? 1 : 0;
    $("fPorque").textContent = (actual || siguiente).porque[l];
    if (actual) quien.textContent = actual.quien[l];
  }
  /* Reposo: la ficha a la vista con el porqué y la web; nombre, empresa y LinkedIn en barras noche y fuera del documento */
  function reposo() {
    actual = null;
    siguiente = JURADO[turno % JURADO.length];
    $("fNombre").textContent = ""; $("fNombre").classList.remove("k-cae");
    quien.textContent = ""; quien.hidden = true; tapaQuien.hidden = false;
    link.hidden = true; tapaLink.hidden = false; link.href = "https://www.linkedin.com/";
    web.href = siguiente.url; web.textContent = siguiente.web;
    rellenarFicha();
    servSobre.hidden = true; ficha.hidden = false; servTapado.hidden = false;
    serv.setAttribute("data-estado", "reposo");
  }
  function revelar() {
    $("fNombre").textContent = actual.nombre;
    rellenarFicha();
    quien.hidden = false; tapaQuien.hidden = true;
    link.href = "https://www.linkedin.com/search/results/people/?keywords=" + encodeURIComponent(actual.nombre + " " + actual.empresa);
    link.hidden = false; tapaLink.hidden = true;
    servSobre.hidden = true; servTapado.hidden = true; ficha.hidden = false;
    serv.setAttribute("data-estado", "abierto");
    reiniciar($("fNombre"), "k-cae");
    finCafe.hidden = true; otroCafe.hidden = false; otroCafe.focus();
    anunciar(fichaVivo, texto("Café terminado. Era " + actual.nombre + ", " + actual.quien[0] + ".", "Coffee’s done. It was " + actual.nombre + ", " + actual.quien[1] + "."));
  }
  /* «Fin del café»: el sobre vuelve cerrado, se abre la solapa (520) y sale la ficha con el nombre */
  finCafe.addEventListener("click", function () {
    if (finCafe.disabled || actual) return;
    actual = siguiente;
    turno++;
    if (K.reducido.matches) { revelar(); return; }
    ficha.hidden = true; servSobre.hidden = false;
    serv.setAttribute("data-estado", "cerrado");
    void serv.getBoundingClientRect();
    requestAnimationFrame(function () { serv.setAttribute("data-estado", "abriendo"); });
    setTimeout(revelar, ms("--k-dur-solapa", 520));
  });
  otroCafe.addEventListener("click", function () {
    fichaVivo.textContent = "";
    reposo();
    rango.value = 0; relojFicha();
    otroCafe.hidden = true; finCafe.hidden = false;
    rango.focus();
  });
  rango.addEventListener("input", relojFicha);
  relojFicha();
  reposo();

  /* ── Lista de espera: mismos mensajes que la landing; se guarda solo en este navegador ── */
  var form = $("espera"), correo = $("correoDemo"), msg = $("esperaMsg"), ok = $("esperaOk"), fila = form.querySelector(".espera__fila");
  var CLAVE = "kith.guia.espera", errorActual = "";
  var ERRORES = {
    vacio: ["Escribe tu correo para apuntarte.", "Type your email to sign up."],
    mal: ["Ese correo no está completo. Revisa lo que va después de la @.", "That email isn’t complete. Check what comes after the @."]
  };
  function pintarError() {
    var e = ERRORES[errorActual];
    msg.textContent = e ? texto(e[0], e[1]) : "";
    msg.classList.toggle("es-error", !!e);
    if (e) { correo.setAttribute("aria-invalid", "true"); fila.setAttribute("data-error", "1"); }
    else { correo.removeAttribute("aria-invalid"); fila.removeAttribute("data-error"); }
  }
  form.addEventListener("submit", function (ev) {
    ev.preventDefault();
    var v = correo.value.trim();
    errorActual = !v ? "vacio" : /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(v) ? "" : "mal";
    pintarError();
    if (errorActual) { correo.focus(); return; }
    try { localStorage.setItem(CLAVE, v); } catch (e) { /* sin almacenamiento: sigue la demostración */ }
    form.hidden = true; ok.hidden = false;
    reiniciar(ok.querySelector(".espera__poso"), "k-cae");
    $("otroCorreo").focus();
  });
  correo.addEventListener("input", function () { if (errorActual) { errorActual = ""; pintarError(); } });
  $("otroCorreo").addEventListener("click", function () {
    ok.hidden = true; form.hidden = false; correo.value = ""; correo.focus();
  });

  K.alCambiarIdioma(function () {
    relojFicha();
    if (actual) rellenarFicha();
    pintarError();
  });
})();
