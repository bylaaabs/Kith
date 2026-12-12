/* Kith, guía de marca: el recorrido de la landing en pequeño (adaptado de marca-recorrido.js) y el fin del café
   fotograma a fotograma. Sin dependencias; curvas y tiempos de window.KithGuia (marca.js), leídos de tokens.css.
   La regla hace de scroll (0 a 100 %). Aquí se pinta con atributos SVG porque es una demostración.
   El nombre del jurado no entra en el documento hasta que la persona llega al final con la regla o con Reproducir. */
(function () {
  "use strict";
  var K = window.KithGuia;
  var cont = document.getElementById("recEscenario");
  if (!K || !K.E || !cont) return;
  var E = K.E;
  var ML = E["muelle-largo"];
  var NOCHE = "#03192E", AZUL = "#1193FF", CIELO = "#AAD8FF", HIELO = "#E4F0FB", PIZARRA = "#4A5F75", AZUL7 = "#066ABD";
  var PIN = { x: 226, y: 166 };
  var RUTA = [[-42, 68], [-42, 22], [2, 22], [2, -24], [46, -24], [46, -70]];

  function lim(v, a, b) { return Math.min(b, Math.max(a, v)); }
  function T(p, a, b, e) { var t = lim((p - a) / (b - a), 0, 1); return e ? e(t) : t; }
  function mezcla(a, b, t) { return a + (b - a) * t; }
  function bi(es, en, attrs) { return '<text lang="es" ' + attrs + ">" + es + '</text><text lang="en" ' + attrs + ">" + en + "</text>"; }

  /* Puntos de la ruta a distancia fija: se calculan una vez, nunca en el bucle de pintado */
  var largos = [], total = 0;
  RUTA.forEach(function (pt, i) { if (i) { var l = Math.abs(pt[0] - RUTA[i - 1][0]) + Math.abs(pt[1] - RUTA[i - 1][1]); largos.push(l); total += l; } });
  function enRuta(f) {
    var d = f * total, i = 0;
    while (i < largos.length - 1 && d > largos[i]) { d -= largos[i]; i++; }
    var a = RUTA[i], b = RUTA[i + 1], t = lim(d / largos[i], 0, 1);
    return [mezcla(a[0], b[0], t), mezcla(a[1], b[1], t)];
  }
  var PASOS = 16, pasos = [];
  for (var i = 0; i < PASOS; i++) pasos.push(enRuta((i + 0.5) / PASOS));

  function sobreAtras(id) {
    return '<g id="' + id + 'A"><g id="' + id + 'FA"><path d="M-110 -56 a14 14 0 0 1 14 -14 H96 a14 14 0 0 1 14 14 L0 4Z" fill="' + NOCHE + '"/></g><rect x="-110" y="-70" width="220" height="140" rx="14" fill="#fff"/></g>';
  }
  function sobreFrente(id, logo) {
    return '<g id="' + id + 'F"><path d="M-110 -56 L0 4 L110 -56 V56 a14 14 0 0 1 -14 14 H-96 a14 14 0 0 1 -14 -14Z" fill="#fff"/>' +
      '<path d="M-108 -54 L0 2 L108 -54 M-108 68 L-20 8 M108 68 L20 8" fill="none" stroke="' + CIELO + '" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>' +
      (logo ? '<g color="' + NOCHE + '" transform="translate(-34 38)"><svg width="68" height="32" viewBox="0 6 198 94"><use href="#k-logo"/></svg></g>' : "") +
      '<g id="' + id + 'FC"><path d="M-110 -56 a14 14 0 0 1 14 -14 H96 a14 14 0 0 1 14 14 L0 4Z" fill="#fff" stroke="' + CIELO + '" stroke-width="3" stroke-linejoin="round"/></g>' +
      '<g id="' + id + 'S"><svg x="-22" y="-22" width="44" height="44" viewBox="0 0 120 120"><use href="#k-poso"/></svg></g></g>';
  }
  function carta() {
    return '<rect x="-90" y="-64" width="180" height="128" rx="12" fill="#fff"/>' +
      '<rect x="-74" y="-50" width="148" height="8" rx="4" fill="' + HIELO + '"/><rect x="-74" y="-34" width="104" height="8" rx="4" fill="' + HIELO + '"/>' +
      '<rect x="-74" y="-16" width="148" height="2" fill="' + HIELO + '"/>' +
      '<text x="-74" y="10" font-family="Martian Mono, monospace" font-weight="500" font-size="17" fill="' + NOCHE + '">18:30</text>' +
      '<text x="-74" y="32" font-family="Gabarito, sans-serif" font-weight="700" font-size="15" fill="' + NOCHE + '">Nova House</text>' +
      '<rect id="recCon" x="-74" y="44" width="92" height="9" rx="4.5" fill="' + NOCHE + '"/>';
  }
  function mapa() {
    var b = "";
    for (var x = 0; x < 4; x++) for (var y = 0; y < 5; y++) b += '<rect x="' + (-82 + x * 44) + '" y="' + (-112 + y * 46) + '" width="36" height="38" rx="8" fill="' + HIELO + '"/>';
    var d = "M" + RUTA.map(function (p) { return p[0] + " " + p[1]; }).join(" L");
    var pisadas = pasos.map(function (p, k) { return '<circle id="recPaso' + k + '" cx="' + p[0].toFixed(1) + '" cy="' + p[1].toFixed(1) + '" r="4.5" fill="' + AZUL + '"/>'; }).join("");
    return '<rect x="-90" y="-120" width="180" height="240" rx="12" fill="#fff"/>' + b +
      '<path d="' + d + '" fill="none" stroke="#fff" stroke-width="0"/>' + pisadas +
      '<g id="recPin" transform="translate(' + RUTA[5][0] + " " + RUTA[5][1] + ')"><svg x="-15" y="-15" width="30" height="30" viewBox="0 0 120 120"><use href="#k-poso"/></svg></g>' +
      '<g id="recTu"><circle r="9" fill="#fff"/><circle r="6" fill="' + NOCHE + '"/></g>';
  }
  function taza(id, espejo) {
    return '<g id="' + id + '"><g transform="scale(' + (espejo ? -1 : 1) + ' 1)"><svg x="-42" y="-42" width="84" height="84" viewBox="0 0 120 120"><use href="#k-poso-vivo"/></svg></g>' +
      '<g id="' + id + 'Cara" stroke="' + AZUL + '" stroke-width="2.6" stroke-linecap="round" fill="none"><path d="M-9 -8v5M9 -8v5M-9 6c5 5 13 5 18 0"/></g>' +
      '<circle id="' + id + 'Cafe" r="18.9" fill="' + NOCHE + '"/></g>';
  }
  function marcas() {
    return '<circle r="88" fill="none" stroke="' + CIELO + '" stroke-width="8" stroke-dasharray="2 13.36"/><circle r="66" fill="none" stroke="' + HIELO + '" stroke-width="2"/>';
  }

  function ficha(pre, web) {
    var linea = function (id, y, es, en, valor) {
      return '<g id="' + pre + id + '" class="rec__campo">' + bi(es, en, 'x="-96" y="' + y + '" font-family="Onest, sans-serif" font-weight="500" font-size="11" fill="' + PIZARRA + '"') + valor + "</g>";
    };
    return '<rect x="-110" y="-125" width="220" height="250" rx="14" fill="#fff"/>' +
      bi("Café terminado. Era", "Coffee’s done. It was", 'x="-96" y="-98" font-family="Onest, sans-serif" font-weight="500" font-size="11" fill="' + PIZARRA + '"') +
      '<g id="' + pre + 'Nombre"><rect id="' + pre + 'Tapa" x="-96" y="-88" width="120" height="18" rx="9" fill="' + NOCHE + '"/><text id="' + pre + 'NombreT" x="-96" y="-70" font-family="Gabarito, sans-serif" font-weight="800" font-size="26" letter-spacing="-0.6" fill="' + NOCHE + '"></text></g>' +
      '<g id="' + pre + 'Rol" class="rec__campo">' + bi("Karumi, jurado del hackathon", "Karumi, hackathon judge", 'x="-96" y="-50" font-family="Onest, sans-serif" font-weight="500" font-size="11.5" fill="' + NOCHE + '"') + '<rect x="-96" y="-38" width="192" height="2" fill="' + HIELO + '"/></g>' +
      linea("F1", -14, "LinkedIn", "LinkedIn", bi("Buscar", "Search", 'x="96" y="-14" text-anchor="end" font-family="Onest, sans-serif" font-weight="600" font-size="11" fill="' + AZUL7 + '"')) +
      linea("F2", 18, "Web", "Web", '<text x="96" y="18" text-anchor="end" font-family="Onest, sans-serif" font-weight="600" font-size="11" fill="' + AZUL7 + '">' + web + '</text>') +
      linea("F3", 50, "Teléfono", "Phone", '<rect x="52" y="42" width="44" height="10" rx="5" fill="' + NOCHE + '"/>') +
      linea("F4", 82, "Correo", "Email", '<rect x="32" y="74" width="64" height="10" rx="5" fill="' + NOCHE + '"/>') +
      '<g id="' + pre + 'Fnota" class="rec__campo">' + bi("Solo si esa persona lo comparte", "Only if they share it", 'x="-96" y="110" font-family="Onest, sans-serif" font-weight="400" font-size="10.5" fill="' + PIZARRA + '"') + "</g>";
  }
  var NOMBRE = "Javier Vadillo";
  /* La ficha asienta a 1.3: ocupa el 79 % del marco y sus campos se leen a unos 13 px en pantalla */
  var FICHA_K = 1.3;
  /* El nombre solo se escribe al llegar al final por decisión de quien mira (regla o Reproducir) */
  function nombre(pre, ver) {
    var t = document.getElementById(pre + "NombreT"), tapa = document.getElementById(pre + "Tapa");
    var txt = ver ? NOMBRE : "";
    if (t.textContent !== txt) t.textContent = txt;
    tapa.style.opacity = ver ? 0 : 1;
  }

  var svg =
    '<svg viewBox="0 0 360 440" role="img" aria-labelledby="recTitulo" focusable="false">' +
    '<title id="recTitulo"></title>' +
    '<rect width="360" height="440" fill="' + AZUL + '"/>' +
    '<g id="rs1">' + sobreAtras("a") + '<g id="recCarta1">' + carta() + "</g>" + sobreFrente("a", true) + "</g>" +
    '<g id="recZoom"><g id="recTarjeta"><g id="recCaraA">' + carta().replace('id="recCon"', 'id="recCon2"') + '</g><g id="recCaraB">' + mapa() + "</g></g></g>" +
    '<text id="recMetros" x="180" y="404" text-anchor="middle" font-family="Martian Mono, monospace" font-weight="500" font-size="30" fill="' + NOCHE + '">350 m</text>' +
    '<circle id="recDisNoche" cx="' + PIN.x + '" cy="' + PIN.y + '" r="560" fill="' + NOCHE + '"/>' +
    '<g id="recBrujula"><circle id="recMesa" r="100" fill="#fff"/><g id="recBrujulaI">' + marcas() + '<circle id="recLleno" r="93" fill="' + AZUL + '"/>' +
    '<g id="recAguja"><path d="M0 -50 L13 22 L0 10 L-13 22Z" fill="' + AZUL + '" stroke="' + AZUL + '" stroke-width="5" stroke-linejoin="round"/><circle cy="-84" r="6.5" fill="' + NOCHE + '"/></g>' +
    '<g id="recAqui">' + bi("Aquí", "Here", 'y="12" text-anchor="middle" font-family="Gabarito, sans-serif" font-weight="800" font-size="38" fill="' + NOCHE + '"') + "</g></g></g>" +
    '<text id="recCifra" x="180" y="404" text-anchor="middle" font-family="Martian Mono, monospace" font-weight="500" font-size="30" fill="#fff">12 m</text>' +
    '<g id="recTazas">' + taza("recTA", false) + taza("recTB", true) + "</g>" +
    '<g id="recReloj"><circle r="22" fill="none" stroke="#fff" stroke-opacity=".2" stroke-width="4"/><line id="recMano" y2="-17" stroke="' + CIELO + '" stroke-width="4" stroke-linecap="round"/></g>' +
    '<text id="recMin" x="172" y="400" font-family="Martian Mono, monospace" font-weight="500" font-size="20" fill="#fff">0 min</text>' +
    '<circle id="recDisAzul" cx="180" cy="220" r="560" fill="' + AZUL + '"/>' +
    '<g id="rs2">' + sobreAtras("b") + '<g id="recFicha">' + ficha("rec", "karumi.ai") + "</g>" + sobreFrente("b", false) + "</g>" +
    "</svg>";
  cont.querySelector(".rec__marco").innerHTML = svg;
  var $ = function (id) { return document.getElementById(id); };

  var ultimo = {}, revelar = false;
  function pon(el, tr, op) {
    var clave = tr + "|" + op;
    if (ultimo[el.id] === clave) return;
    ultimo[el.id] = clave;
    el.setAttribute("transform", tr);
    el.style.opacity = op;
  }
  var tx = function (x, y, r, sx, sy) { return "translate(" + x.toFixed(2) + " " + y.toFixed(2) + ") rotate(" + (r || 0).toFixed(2) + ") scale(" + (sx === undefined ? 1 : sx).toFixed(3) + " " + (sy === undefined ? (sx === undefined ? 1 : sx) : sy).toFixed(3) + ")"; };
  function aro(v) { return Math.round(v * 1000) / 1000; }

  var el = {};
  ["rs1","rs2","aA","aF","aFA","aFC","aS","bA","bF","bFA","bFC","bS","recCarta1","recTarjeta","recCaraA","recCaraB","recZoom","recMetros","recDisNoche","recBrujula","recBrujulaI","recMesa","recLleno","recAguja","recAqui","recCifra","recTazas","recTA","recTB","recTACara","recTBCara","recTACafe","recTBCafe","recReloj","recMano","recMin","recDisAzul","recFicha","recNombre","recTu","recCon","recCon2","recRol","recF1","recF2","recF3","recF4","recFnota"].forEach(function (id) { el[id] = $(id); });
  var pasosEl = pasos.map(function (_, k) { return $("recPaso" + k); });
  var campos = [["recRol", 93.0], ["recF1", 94.2], ["recF2", 94.8], ["recF3", 95.4], ["recF4", 96.0], ["recFnota", 96.6]];

  function sobre(pref, y, rot, flapT, selloT, op) {
    var base = tx(180, y, rot);
    pon(el[pref + "A"], base, op);
    pon(el[pref + "F"], base, op);
    var s = Math.cos(flapT * Math.PI);
    /* mitad de la bisagra: la solapa se ve por fuera hasta los 90° y por dentro después */
    pon(el[pref + "FC"], "translate(0 -70) scale(1 " + aro(Math.max(0, s)) + ") translate(0 70)", flapT < 0.5 ? 1 : 0);
    pon(el[pref + "FA"], "translate(0 -70) scale(1 " + aro(s) + ") translate(0 70)", flapT < 0.5 ? 0 : 1);
    pon(el[pref + "S"], tx(mezcla(0, 130, selloT), 2 - 30 * Math.sin(selloT * Math.PI) + 40 * selloT, mezcla(0, 14, selloT)), op);
  }

  var FRASES = cont.querySelectorAll(".rec__f");
  function frase(p) {
    var activa = p < 4 ? 0 : (p >= 10 && p < 33) ? 1 : (p >= 37 && p < 58) ? 2 : (p >= 58 && p < 72) ? 3 : (p >= 72 && p < 86) ? 4 : -1;
    FRASES.forEach(function (f, i) { f.classList.toggle("es-activa", i === activa); });
    var llegada = p >= 69;
    cont.querySelector('.rec__f[data-f="3"]').classList.toggle("es-llegada", llegada);
    cont.setAttribute("data-tinta", p >= 57 && p < 87 ? "noche" : "azul");
    cont.setAttribute("data-escena", p < 6 ? 1 : p < 30 ? 2 : p < 58 ? 3 : p < 72 ? 4 : p < 86 ? 5 : 6);
  }

  function pintar(p) {
    frase(p);
    /* Escenas 1 y 2: el sobre */
    var llegada = T(p, 2, 6, ML);
    var flap = T(p, 9, 16, E.bisagra), sube = T(p, 14, 24, ML), baja = T(p, 16, 24, E.sorbo);
    var sello = T(p, 7.5, 9, E.muelle);
    var cae = T(p, 30, 34, E.caida);
    var y = mezcla(274, 240, llegada) + 50 * baja + 260 * cae;
    sobre("a", y, mezcla(-2, 0, llegada) + 6 * cae, lim(flap, 0, 1), sello, p >= 34.5 ? 0 : 1);
    pon(el.recCarta1, "translate(180 " + aro(y - 110 * sube) + ")", p >= 30 ? 0 : 1);
    var conMeneo = 1 - 0.06 * Math.sin(Math.PI * T(p, 24, 25.5));
    el.recCon.setAttribute("transform", "scale(" + aro(conMeneo) + " 1)");

    /* Escena 3: la carta se da la vuelta y es el mapa */
    var cy = mezcla(180, 236, T(p, 31, 36, ML));
    var theta = T(p, 33, 38, E.bisagra) * Math.PI;
    var sx = Math.abs(Math.cos(theta));
    var k = mezcla(1, 3, T(p, 54, 58, E.caida));
    pon(el.recTarjeta, tx(180, cy, 0, sx, 1), p >= 30 && p < 58.5 ? 1 : 0);
    el.recCaraA.style.opacity = theta < Math.PI / 2 ? 1 : 0;
    el.recCaraB.style.opacity = theta < Math.PI / 2 ? 0 : 1;
    pon(el.recZoom, "translate(" + PIN.x + " " + PIN.y + ") scale(" + aro(k) + ") translate(" + -PIN.x + " " + -PIN.y + ")", 1);
    var avance = T(p, 40, 52);
    var pt = enRuta(avance);
    el.recTu.setAttribute("transform", "translate(" + aro(pt[0]) + " " + aro(pt[1]) + ")");
    pasosEl.forEach(function (c, i) {
      var nace = lim((avance * PASOS - (i + 0.5)) / 0.5 + 0.5, 0, 1);
      c.setAttribute("transform", "translate(" + pasos[i][0].toFixed(1) + " " + pasos[i][1].toFixed(1) + ") scale(" + aro(ML(nace)) + ") translate(" + (-pasos[i][0]).toFixed(1) + " " + (-pasos[i][1]).toFixed(1) + ")");
    });
    var metros = Math.round(mezcla(350, 0, avance) / 10) * 10;
    var mOp = (p >= 36 && p < 58) ? 1 : 0;
    el.recMetros.style.opacity = mOp;
    if (el.recMetros.textContent !== metros + " m") el.recMetros.textContent = metros + " m";
    var golpe = Math.sin(Math.PI * T(p, 52, 54));
    el.recCaraB.querySelector("#recPin").setAttribute("transform", "translate(" + RUTA[5][0] + " " + RUTA[5][1] + ") scale(" + aro(1 + 0.1 * golpe) + " " + aro(1 - 0.1 * golpe) + ")");
    pon(el.recDisNoche, "translate(" + PIN.x + " " + PIN.y + ") scale(" + aro(mezcla(0.02, 1, T(p, 54, 58, E.caida))) + ") translate(" + -PIN.x + " " + -PIN.y + ")", p >= 54 ? 1 : 0);

    /* Escenas 4 y 5: brújula, mesa, café */
    var llega = T(p, 58, 61, ML), giro = T(p, 60, 69, ML), aquiT = T(p, 69, 71, E.muelle);
    var interior = 1 - T(p, 72, 74, E.caida);
    var mesa = T(p, 72, 75, ML);
    var sale = T(p, 86, 89, E.caida);
    pon(el.recBrujula, tx(180, 224 + 420 * sale, 0, mezcla(0.6, 1, llega) * mezcla(1, 1.1, mesa)), p >= 58 && p < 89.5 ? 1 : 0);
    pon(el.recBrujulaI, tx(0, 0, 0, mezcla(0.6, 1, interior)), interior);
    pon(el.recAguja, tx(0, 0, mezcla(150, 0, giro)), 1);
    pon(el.recLleno, tx(0, 0, 0, aquiT), 1);
    pon(el.recAqui, tx(0, 0, 0, 1), aquiT > 0.2 ? 1 : 0);
    var m = Math.round(mezcla(12, 0, giro));
    el.recCifra.style.opacity = p >= 59 && p < 72.5 ? 1 : 0;
    if (el.recCifra.textContent !== m + " m") el.recCifra.textContent = m + " m";
    var cuenta = T(p, 75, 84);
    function cafe(d) {
      var q = p - d;
      if (q < 75) return 1;
      if (q < 77.5) return mezcla(1, 0.72, T(q, 75, 77.5, E.sorbo));
      if (q < 78.5) return 0.72;
      if (q < 81) return mezcla(0.72, 0.42, T(q, 78.5, 81, E.sorbo));
      if (q < 82) return 0.42;
      return mezcla(0.42, 0, T(q, 82, 84, E.sorbo));
    }
    var cA = T(p, 74, 75, E.caida), cB = T(p, 74.4, 75.4, E.caida);
    var brinda = Math.sin(Math.PI * T(p, 84.6, 85.4)) * 5;
    var acerca = 24 * T(p, 84.6, 85.4) / 2;
    pon(el.recTazas, tx(180, 224 + 420 * sale, 0), p >= 74 && p < 89.5 ? 1 : 0);
    pon(el.recTA, tx(-34 + acerca, -22 - 40 * (1 - cA) - 0, brinda), cA > 0 ? 1 : 0);
    pon(el.recTB, tx(36 - acerca, 24 - 40 * (1 - cB), -brinda), cB > 0 ? 1 : 0);
    pon(el.recTACafe, tx(0, 0, 0, cafe(0)), 1);
    pon(el.recTBCafe, tx(0, 0, 0, cafe(0.4)), 1);
    pon(el.recTACara, tx(0, 0, 0, T(p, 84, 85, E.muelle)), 1);
    pon(el.recTBCara, tx(0, 0, 0, T(p, 84.3, 85.3, E.muelle)), 1);
    pon(el.recReloj, tx(140, 394, 0), p >= 74 && p < 87 ? 1 : 0);
    el.recMano.setAttribute("transform", "rotate(" + aro(cuenta * 360) + ")");
    el.recMin.style.opacity = p >= 74 && p < 87 ? 1 : 0;
    var mins = Math.round(cuenta * 60);
    if (el.recMin.textContent !== mins + " min") el.recMin.textContent = mins + " min";

    /* Escena 6: vuelve el sobre con la ficha */
    pon(el.recDisAzul, "translate(180 220) scale(" + aro(mezcla(0.02, 1, T(p, 86, 89, E.sorbo))) + ") translate(-180 -220)", p >= 86 ? 1 : 0);
    var cae2 = T(p, 89, 91, E.muelle);
    var y2 = mezcla(-160, 240, cae2) + 470 * T(p, 93, 96, E.caida);
    sobre("b", y2, 0, T(p, 90, 94, E.bisagra), 0, p >= 89 ? 1 : 0);
    var rise = T(p, 91, 96, ML);
    pon(el.recFicha, tx(180, mezcla(278, 236, rise), 0, mezcla(0.52, FICHA_K, rise)), p >= 89 ? 1 : 0);
    campos.forEach(function (c) {
      var t = T(p, c[1], c[1] + 0.5, ML);
      pon(el[c[0]], tx(0, 10 * (1 - t)), t);
    });
    var n = T(p, 97, 98.5, E.muelle);
    var ver = p >= 97 && revelar;
    nombre("rec", ver);
    pon(el.recNombre, tx(0, ver ? -40 * (1 - n) : 0), 1);
  }


  /* ── La regla del recorrido ── */
  var ESCENAS = [["Llegada", "Arrival"], ["El sobre", "The envelope"], ["El camino", "The way there"], ["El bar", "The bar"], ["El café", "The coffee"], ["Fin del café", "Coffee’s done"]];
  var LIMITES = [0, 6, 34, 58, 74, 89, 100.01];
  function enRegla(regla, rango, ver, nombreEscena, limites, nombres, valor, total, unidad) {
    var p = valor / total * 100, activo = 0;
    for (var i = 0; i < limites.length - 1; i++) if (p >= limites[i]) activo = i;
    regla.style.setProperty("--p", p.toFixed(2));
    regla.querySelectorAll(".g-regla__tramos li").forEach(function (li, k) {
      var idx = li.hasAttribute("data-tramo") ? Number(li.getAttribute("data-tramo")) : k;
      li.classList.toggle("es-activo", idx === activo);
      li.classList.toggle("es-pasado", idx < activo);
    });
    var n = nombres[activo];
    nombreEscena.textContent = K.texto(n[0], n[1]);
    ver.textContent = unidad === "%" ? Math.round(p) + " %" : Math.round(valor) + " ms";
    if (Number(rango.value) !== valor) rango.value = valor;
    rango.setAttribute("aria-valuetext", K.texto(n[0], n[1]) + ", " + ver.textContent);
  }

  var rango = $("recRango"), ver = $("recVer"), escena = $("recEscena"), regla = $("recRegla");
  var ahoraRec = 0;
  function aplicar(p) {
    ahoraRec = p;
    pintar(p);
    enRegla(regla, rango, ver, escena, LIMITES, ESCENAS, Math.round(p * 2) / 2, 100, "%");
  }
  var parar = function () {};
  rango.addEventListener("input", function () { parar(); revelar = true; aplicar(Number(rango.value)); });
  $("recPlay").addEventListener("click", function () {
    parar(); revelar = true;
    parar = K.reproducir(9000, function (t) { aplicar(t / 90); });
  });

  /* ── El fin del café, fotograma a fotograma (2.400 ms) ── */
  var contFin = document.getElementById("finEscenario");
  contFin.querySelector(".rec__marco").innerHTML =
    '<svg viewBox="0 0 360 440" role="img" aria-labelledby="finTitulo" focusable="false"><title id="finTitulo"></title>' +
    '<rect width="360" height="440" fill="' + AZUL + '"/>' +
    '<g id="rs3">' + sobreAtras("c") + '<g id="finFicha">' + ficha("fin", "karumi.ai") + "</g>" + sobreFrente("c", false) + "</g></svg>";
  ["cA","cF","cFA","cFC","cS","finFicha","finNombre","finRol","finF1","finF2","finF3","finF4","finFnota"].forEach(function (id) { el[id] = $(id); });
  var camposFin = ["finRol", "finF1", "finF2", "finF3", "finF4", "finFnota"];
  var revelarFin = false;
  function pintarFin(t) {
    var cae = T(t, 0, 360, E.caida);
    var bote = 14 * Math.sin(Math.PI * T(t, 360, 640));
    var y = mezcla(-160, 250, cae) - bote;
    var flap = T(t, 640, 1160, E.bisagra);
    var fuera = T(t, 1160, 1520, E.caida);
    sobre("c", y + 470 * fuera, 0, lim(flap, 0, 1), 0, 1);
    var sube = T(t, 760, 1380, ML);
    pon(el.finFicha, tx(180, mezcla(y + 40, 220, sube), 0, mezcla(0.52, FICHA_K, sube)), t >= 640 ? 1 : 0);
    camposFin.forEach(function (id, i) {
      var c = T(t, 1160 + i * 70, 1580 + i * 70, ML);
      pon(el[id], tx(0, 10 * (1 - c)), c);
    });
    var ve = t >= 1600 && revelarFin;
    nombre("fin", ve);
    pon(el.finNombre, tx(0, ve ? -40 * (1 - T(t, 1600, 2240, E.muelle)) : 0), 1);
  }
  var FIN = [["Cae el sobre", "The envelope drops"], ["Se abre la solapa", "The flap opens"], ["Sube la ficha", "The card rises"], ["Se escriben los campos", "The fields write in"], ["Cae el nombre", "The name drops"], ["Asentado", "Settled"]];
  var LIM_FIN = [0, 26.67, 31.67, 48.33, 66.67, 93.33, 100.01];
  var rangoFin = $("finRango"), verFin = $("finVer"), escenaFin = $("finEscena"), reglaFin = $("finRegla");
  var ahoraFin = 0;
  function aplicarFin(t) {
    ahoraFin = t;
    pintarFin(t);
    enRegla(reglaFin, rangoFin, verFin, escenaFin, LIM_FIN, FIN, Math.round(t / 10) * 10, 2400, "ms");
  }
  var pararFin = function () {};
  rangoFin.addEventListener("input", function () { pararFin(); revelarFin = true; aplicarFin(Number(rangoFin.value)); });
  $("finPlay").addEventListener("click", function () {
    pararFin(); revelarFin = true;
    pararFin = K.reproducir(2400, aplicarFin);
  });

  function titulos() {
    $("recTitulo").textContent = K.texto("El recorrido en pequeño: un sobre se abre, se convierte en mapa, en brújula, en mesa y vuelve con la ficha", "The journey in miniature: an envelope opens, turns into a map, a compass, a table and comes back with the card");
    $("finTitulo").textContent = K.texto("El fin del café: cae el sobre, se abre la solapa, sube la ficha, se escriben los campos y llega el nombre", "The end of the coffee: the envelope drops, the flap opens, the card rises, the fields write in and the name lands");
  }
  titulos();
  K.alCambiarIdioma(function () { titulos(); aplicar(ahoraRec); aplicarFin(ahoraFin); });

  /* Con movimiento reducido, todo en su estado final. El fin del café arranca en su último fotograma,
     con el nombre tapado hasta que se pida */
  var quieto = K.reducido.matches;
  aplicar(quieto ? 100 : 0);
  aplicarFin(2400);
})();
