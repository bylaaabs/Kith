/* Kith: comportamiento de los objetos de la marca (sobre, ticket, brújula y servilleta). Sin dependencias.
   Se engancha a los contenedores [data-objeto="sobre|ticket|brujula|servilleta"] y expone window.KithObjetos
   para que la guía de marca pueda congelar las coreografías en cualquier instante. */
(function () {
  "use strict";

  var raiz = document.documentElement;
  var reducido = window.matchMedia("(prefers-reduced-motion: reduce)");

  /* ── Utilidades ── */
  function ms(nombre) {
    var v = getComputedStyle(raiz).getPropertyValue(nombre).trim();
    var n = parseFloat(v);
    if (isNaN(n)) return 0;
    return /ms$/.test(v) ? n : n * 1000;
  }
  function limitar(v, a, b) { return Math.min(b, Math.max(a, v)); }
  function tramo(t, inicio, dur) { return dur <= 0 ? (t >= inicio ? 1 : 0) : limitar((t - inicio) / dur, 0, 1); }
  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]; }); }
  function bilingue(es, en) { return '<span lang="es">' + esc(es) + '</span><span lang="en">' + esc(en) + "</span>"; }
  function idioma() { return raiz.lang === "en" ? "en" : "es"; }
  function ocultar(el, si) { if (el && el.hidden !== si) el.hidden = si; }
  function reiniciarClase(el, clase) { el.classList.remove(clase); void el.offsetWidth; el.classList.add(clase); }
  function anunciar(el, es, en) { if (el) el.textContent = idioma() === "en" ? en : es; }

  /* Curvas cúbicas leídas de tokens.css, evaluadas en JS para poder congelar una coreografía en cualquier ms */
  function bezier(x1, y1, x2, y2) {
    function f(t, a, b) { return ((1 - 3 * b + 3 * a) * t + (3 * b - 6 * a)) * t * t + 3 * a * t; }
    function d(t, a, b) { return 3 * (1 - 3 * b + 3 * a) * t * t + 2 * (3 * b - 6 * a) * t + 3 * a; }
    return function (x) {
      if (x <= 0) return 0;
      if (x >= 1) return 1;
      var t = x, i;
      for (i = 0; i < 8; i++) {
        var p = d(t, x1, x2);
        if (Math.abs(p) < 1e-6) break;
        t -= (f(t, x1, x2) - x) / p;
      }
      if (t < 0 || t > 1 || Math.abs(f(t, x1, x2) - x) > 1e-4) {
        var lo = 0, hi = 1;
        for (i = 0; i < 30; i++) { t = (lo + hi) / 2; if (f(t, x1, x2) < x) lo = t; else hi = t; }
      }
      return f(t, y1, y2);
    };
  }
  function curva(nombre, defecto) {
    var v = getComputedStyle(raiz).getPropertyValue(nombre);
    var m = v.match(/cubic-bezier\(([^)]+)\)/);
    return bezier.apply(null, (m ? m[1] : defecto).split(",").map(parseFloat));
  }
  var E = {
    muelle: curva("--k-ease-muelle", "0.34,1.56,0.64,1"),
    caida: curva("--k-ease-caida", "0.55,0,1,0.45"),
    aplastar: curva("--k-ease-aplastar", "0.3,0,0.4,1"),
    sorbo: curva("--k-ease-sorbo", "0.55,0,0.35,1"),
    out: curva("--k-ease-out", "0.22,0.61,0.36,1"),
    bisagra: curva("--k-ease-bisagra", "0.45,0,0.15,1.25")
  };

  /* Reproduce una coreografía t = 0..fin con requestAnimationFrame. Con movimiento reducido salta al final. */
  function reproducir(fin, pintar, alAcabar) {
    if (reducido.matches) { pintar(fin); if (alAcabar) alAcabar(); return function () {}; }
    var inicio = null, id = 0, parado = false;
    function paso(ahora) {
      if (parado) return;
      if (inicio === null) inicio = ahora;
      var t = Math.min(fin, ahora - inicio);
      pintar(t);
      if (t < fin) id = requestAnimationFrame(paso);
      else if (alAcabar) alAcabar();
    }
    id = requestAnimationFrame(paso);
    return function () { parado = true; cancelAnimationFrame(id); };
  }

  /* ── Caras de Poso (fondo de taza de radio 10) ── */
  var CARAS = [
    { ojos: '<path d="M-3.6 -2.6v1.8M3.6 -2.6v1.8"/>', boca: '<path d="M-3.8 2.2q3.8 3.4 7.6 0"/>' },
    { ojos: '<path d="M-5 -1.7h2.8M3.6 -2.6v1.8"/>', boca: '<path d="M-3.2 2.4q3.2 2.8 6.4 0"/>' },
    { ojos: '<circle cx="-3.6" cy="-1.4" r="2.2"/><circle cx="3.6" cy="-1.4" r="2.2"/><path d="M-1.4 -1.4h2.8"/>', boca: '<path d="M-2.2 3.6h4.4"/>' },
    { ojos: '<path d="M-3.6 -2.6v1.8M3.6 -2.6v1.8"/>', boca: '<circle cx="0" cy="3.4" r="1.4"/>' },
    { ojos: '<path d="M-5.2 -4.8q1.6 -1.3 3.2 0M2 -4.8q1.6 -1.3 3.2 0M-3.6 -2v1.4M3.6 -2v1.4"/>', boca: '<path d="M-4.2 1.8q4.2 4 8.4 0"/>' }
  ];
  function pintarCara(el, i) {
    var c = CARAS[((i % CARAS.length) + CARAS.length) % CARAS.length];
    el.innerHTML = '<g class="k-poso__ojos">' + c.ojos + "</g>" + c.boca;
  }

  /* ═══ Sobre: se abre con el scroll ═══
     Con soporte de animation-timeline lo hace objetos.css. Si no, aquí: misma ventana (cover 30 % a 55 %). */
  function abrirSobre(el, p) { el.style.setProperty("--abre", limitar(p, 0, 1).toFixed(3)); }
  function iniciarSobres() {
    var sobres = [].slice.call(document.querySelectorAll('.k-sobre[data-abre="scroll"]'));
    var conCss = window.CSS && CSS.supports && CSS.supports("animation-timeline: view()");
    if (!sobres.length || conCss) return;
    var pendiente = false;
    function medir() {
      pendiente = false;
      var vh = window.innerHeight;
      sobres.forEach(function (s) {
        if (reducido.matches) { abrirSobre(s, 0); return; }
        var r = s.getBoundingClientRect();
        var cubierto = (vh - r.top) / (vh + r.height);
        abrirSobre(s, (cubierto - 0.3) / 0.25);
      });
    }
    window.addEventListener("scroll", function () { if (!pendiente) { pendiente = true; requestAnimationFrame(medir); } }, { passive: true });
    window.addEventListener("resize", medir);
    medir();
  }

  /* ═══ Ticket: otra cita ═══ */
  /* Los mismos cuatro casos que la landing, con el día escrito como dato */
  var CITAS = [
    { dia: ["jue 17 dic", "Thu 17 Dec"], hora: "18:30", sitio: ["Cerca de Nova House", "Near Nova House"],
      porque: ["Tú haces agentes que dan demos de producto en Karumi. Esta persona lanza un producto y no tiene quien lo enseñe.",
               "You build agents that demo products at Karumi. This person is launching a product and has nobody to show it."] },
    { dia: ["mar 22 dic", "Tue 22 Dec"], hora: "09:00", sitio: ["Nova House", "Nova House"],
      porque: ["Tú buscas freelances en Shakers. Esta persona acaba de dejar su empresa y quiere su primer cliente por su cuenta.",
               "You look for freelancers at Shakers. This person has just left their company and wants a first client of their own."] },
    { dia: ["vie 18 dic", "Fri 18 Dec"], hora: "13:30", sitio: ["Cerca de Nova House", "Near Nova House"],
      porque: ["Tú organizas encuentros de Claude Community Madrid. Esta persona construye con Claude por su cuenta y quiere enseñar lo que hace.",
               "You run meetups for Claude Community Madrid. This person builds with Claude alone and wants to show what they've made."] },
    { dia: ["lun 21 dic", "Mon 21 Dec"], hora: "10:00", sitio: ["Nova House", "Nova House"],
      porque: ["Tú seleccionas perfiles para la red de Nova. Esta persona va a contratar a su primer equipo y no sabe por dónde empezar.",
               "You vet profiles for Nova's network. This person is hiring a first team and doesn't know where to start."] }
  ];
  function iniciarTicket(caja) {
    var ticket = caja.querySelector(".k-ticket");
    var boton = caja.querySelector('[data-accion="otra-cita"]');
    var aviso = caja.querySelector("[data-anuncio]");
    if (!ticket || !boton) return;
    var i = 0, ocupado = false;
    function poner(c) {
      ticket.querySelector('[data-cita="dia"]').innerHTML = bilingue(c.dia[0], c.dia[1]);
      ticket.querySelector('[data-cita="hora"]').textContent = c.hora;
      ticket.querySelector('[data-cita="sitio"]').innerHTML = bilingue(c.sitio[0], c.sitio[1]);
      ticket.querySelector('[data-cita="porque"]').innerHTML = bilingue(c.porque[0], c.porque[1]);
    }
    boton.addEventListener("click", function () {
      if (ocupado) return;
      ocupado = true;
      i = (i + 1) % CITAS.length;
      var c = CITAS[i];
      ticket.classList.remove("es-sale");
      reiniciarClase(ticket, "es-cae");
      setTimeout(function () {
        poner(c);
        ticket.classList.remove("es-cae");
        reiniciarClase(ticket, "es-sale");
        anunciar(aviso, "Cita nueva: " + c.dia[0] + ", " + c.hora + ", " + c.sitio[0] + ". Por qué: " + c.porque[0], "New date: " + c.dia[1] + ", " + c.hora + ", " + c.sitio[1] + ". Why: " + c.porque[1]);
        setTimeout(function () { ticket.classList.remove("es-sale"); ocupado = false; }, ms("--k-dur-imprimir"));
      }, reducido.matches ? 0 : ms("--k-dur-caida") + 20);
    });
  }

  /* ═══ Brújula: sigue al puntero hacia un punto caliente al azar ═══ */
  function iniciarBrujula(caja) {
    var campo = caja.closest("[data-brujula-campo]") || caja;
    var disco = caja.querySelector(".k-brujula__disco");
    var aguja = caja.querySelector(".k-brujula__aguja");
    var onda = caja.querySelector(".k-brujula__onda");
    var cifra = caja.querySelector(".k-brujula__cifra");
    var metros = caja.querySelector(".k-brujula__metros");
    var aqui = caja.querySelector(".k-brujula__aqui");
    var pista = caja.querySelector(".k-brujula__pista");
    var aviso = caja.querySelector("[data-anuncio]");
    var botonAcercar = caja.querySelector('[data-accion="acercarse"]');
    var botonOtra = caja.querySelector('[data-accion="otra-vez"]');
    var cursor = document.createElement("span");
    var caliente = document.createElement("span");
    cursor.className = "k-brujula__cursor";
    caliente.className = "k-brujula__caliente";
    cursor.setAttribute("aria-hidden", "true");
    caliente.setAttribute("aria-hidden", "true");
    campo.appendChild(caliente);
    campo.appendChild(cursor);

    var punto = null, pos = null, rumbo = 0, m = 24, tramoVoz = -1, llegado = false;
    var dentro = false, temporizador = 0, ocultarCaliente = 0;

    function relativo(x, y) { var r = campo.getBoundingClientRect(); return { x: x - r.left, y: y - r.top }; }
    function centroDisco() { var r = disco.getBoundingClientRect(); return relativo(r.left + r.width / 2, r.top + r.height / 2); }

    function elegirPunto() {
      var r = campo.getBoundingClientRect();
      var evitar = [].slice.call(campo.querySelectorAll("h2, h3, p, dl, table, button, a, input, label, .k-brujula__disco, .k-brujula__lectura"))
        .map(function (el) { var b = el.getBoundingClientRect(); return { l: b.left - r.left - 40, t: b.top - r.top - 40, r: b.right - r.left + 40, b: b.bottom - r.top + 40 }; })
        .filter(function (b) { return b.r - b.l > 80; });
      var margen = 56;
      for (var i = 0; i < 400; i++) {
        var x = margen + Math.random() * (r.width - 2 * margen);
        var y = margen + Math.random() * (r.height - 2 * margen);
        var choca = evitar.some(function (b) { return x > b.l && x < b.r && y > b.t && y < b.b; });
        if (!choca) return { x: x, y: y };
      }
      return { x: r.width - margen, y: margen };
    }

    function direccion(dx, dy) {
      if (Math.abs(dx) > Math.abs(dy)) return dx > 0 ? ["a tu derecha", "to your right"] : ["a tu izquierda", "to your left"];
      return dy > 0 ? ["más abajo", "further down"] : ["más arriba", "further up"];
    }

    function pulso() {
      clearTimeout(temporizador);
      if (!dentro || llegado || reducido.matches) return;
      reiniciarClase(onda, "es-onda");
      temporizador = setTimeout(pulso, 300 + (m / 40) * 1300);
    }

    function pintar(desde, modo) {
      var dx = punto.x - desde.x, dy = punto.y - desde.y;
      var d = Math.sqrt(dx * dx + dy * dy);
      var giro = Math.atan2(dy, dx) * 180 / Math.PI + 90;
      rumbo += ((giro - rumbo) % 360 + 540) % 360 - 180;
      aguja.style.transform = "rotate(" + rumbo.toFixed(1) + "deg)";
      var nuevo = d < 32 ? 0 : Math.min(40, Math.max(1, Math.ceil((d - 32) / 16)));
      if (nuevo !== m || modo === "inicio") {
        m = nuevo;
        cifra.textContent = String(m);
        if (modo === "paso") reiniciarClase(cifra, "es-rueda");
        var dir = direccion(dx, dy);
        pista.innerHTML = bilingue("Está a " + m + " m, " + dir[0] + ".", "They're " + m + " m away, " + dir[1] + ".");
      }
      var tv = Math.ceil(m / 5);
      if (tv !== tramoVoz && modo !== "inicio") { tramoVoz = tv; anunciar(aviso, "A " + m + " m.", m + " m away."); }
      if (d < 32 && !llegado) llegar();
    }

    function llegar() {
      llegado = true;
      clearTimeout(temporizador);
      caja.classList.add("es-aqui");
      metros.hidden = true;
      aqui.hidden = false;
      pista.innerHTML = bilingue("Es esa persona. Levanta la vista.", "That's them. Look up.");
      caliente.style.transform = "";
      caliente.style.left = punto.x + "px";
      caliente.style.top = punto.y + "px";
      caliente.classList.add("es-visible");
      reiniciarClase(onda, "es-onda");
      anunciar(aviso, "Estáis en la misma mesa.", "You're at the same table.");
      var conTeclado = document.activeElement === botonAcercar;
      if (botonAcercar) botonAcercar.hidden = true;
      if (botonOtra) { botonOtra.hidden = false; if (conTeclado) botonOtra.focus({ preventScroll: true }); }
      clearTimeout(ocultarCaliente);
      ocultarCaliente = setTimeout(function () { caliente.classList.remove("es-visible"); }, 1600);
    }

    function empezar() {
      llegado = false;
      clearTimeout(ocultarCaliente);
      caliente.classList.remove("es-visible");
      caja.classList.remove("es-aqui");
      metros.hidden = false;
      aqui.hidden = true;
      if (botonAcercar) botonAcercar.hidden = false;
      if (botonOtra) botonOtra.hidden = true;
      punto = elegirPunto();
      pos = null;
      tramoVoz = -1;
      pintar(centroDisco(), "inicio");
    }

    campo.addEventListener("pointermove", function (ev) {
      if (ev.pointerType !== "mouse" || llegado) return;
      pos = relativo(ev.clientX, ev.clientY);
      cursor.classList.remove("es-paso");
      cursor.style.transform = "translate(" + pos.x + "px," + pos.y + "px)";
      cursor.classList.add("es-visible");
      if (!dentro) { dentro = true; pulso(); }
      pintar(pos, "puntero");
    });
    campo.addEventListener("pointerleave", function (ev) {
      if (ev.pointerType !== "mouse") return;
      dentro = false;
      clearTimeout(temporizador);
      cursor.classList.remove("es-visible");
    });

    /* Con el dedo: se arrastra desde el disco (touch-action: none solo ahí) y el dedo hace de puntero */
    disco.addEventListener("pointerdown", function (ev) {
      if (ev.pointerType === "mouse" || llegado) return;
      disco.setPointerCapture(ev.pointerId);
      dentro = true;
      pulso();
    });
    disco.addEventListener("pointermove", function (ev) {
      if (ev.pointerType === "mouse" || !disco.hasPointerCapture(ev.pointerId) || llegado) return;
      pos = relativo(ev.clientX, ev.clientY);
      cursor.classList.remove("es-paso");
      cursor.style.transform = "translate(" + pos.x + "px," + pos.y + "px)";
      cursor.classList.add("es-visible");
      pintar(pos, "puntero");
    });
    function soltar() { dentro = false; clearTimeout(temporizador); }
    disco.addEventListener("pointerup", soltar);
    disco.addEventListener("pointercancel", soltar);

    /* Sin puntero: Acercarse avanza por pasos hacia el punto */
    if (botonAcercar) botonAcercar.addEventListener("click", function () {
      if (llegado) return;
      var desde = pos || centroDisco();
      var dx = punto.x - desde.x, dy = punto.y - desde.y;
      var d = Math.sqrt(dx * dx + dy * dy);
      var f = d * 0.55 < 64 ? 1 : 0.45;
      pos = { x: desde.x + dx * f, y: desde.y + dy * f };
      cursor.classList.add("es-paso", "es-visible");
      cursor.style.transform = "translate(" + pos.x + "px," + pos.y + "px)";
      pintar(pos, "paso");
      if (!reducido.matches && !llegado) reiniciarClase(onda, "es-onda");
    });
    if (botonOtra) botonOtra.addEventListener("click", function () {
      cursor.classList.remove("es-visible");
      empezar();
      if (botonAcercar) botonAcercar.focus({ preventScroll: true });
      anunciar(aviso, "Nuevo punto. Está a " + m + " m.", "New spot. It's " + m + " m away.");
    });

    var espera = 0;
    window.addEventListener("resize", function () { clearTimeout(espera); espera = setTimeout(function () { if (!llegado) empezar(); }, 200); });
    empezar();
  }

  /* ═══ Servilleta: el fin del café revela a alguien del jurado ═══
     Solo datos del PDF del hackathon y webs comprobadas. Teléfono y correo no se publican. */
  var JURADO = [
    { nombre: "Javier Vadillo", empresa: "Karumi", web: "https://karumi.ai", webTexto: "karumi.ai",
      rol: ["Karumi, jurado del hackathon", "Karumi, hackathon judge"],
      porque: ["Tú montas agentes de voz para clínicas. En Karumi hacen agentes que enseñan producto: el mismo reto visto desde el otro lado.",
               "You build voice agents for clinics. Karumi builds agents that demo products: the same challenge from the other side."] },
    { nombre: "Ramón", empresa: "Nova", web: "https://www.novatalent.com", webTexto: "novatalent.com",
      rol: ["Nova, jurado del hackathon", "Nova, hackathon judge"],
      porque: ["Tú vas a contratar a tu primera persona. Nova es una red de más de 25.000 profesionales seleccionados y organiza este hackathon.",
               "You're about to make your first hire. Nova is a network of more than 25,000 selected professionals, and it runs this hackathon."] },
    { nombre: "Eduardo", empresa: "Claude Community Madrid", web: "https://claude.com/community", webTexto: "claude.com/community",
      rol: ["Claude Community Madrid, jurado del hackathon", "Claude Community Madrid, hackathon judge"],
      porque: ["Tú construyes con Claude y no conoces a nadie más que lo haga. Claude Community Madrid junta a los builders de la ciudad.",
               "You build with Claude and don't know anyone else who does. Claude Community Madrid brings the city's builders together."] },
    { nombre: "Cristian", empresa: "Nova", web: "https://www.novatalent.com", webTexto: "novatalent.com",
      rol: ["CPO de Nova, jurado del hackathon", "CPO at Nova, hackathon judge"],
      porque: ["Tú haces producto para equipos de selección. Cristian lleva el producto de Nova, que incluye Nova Recruiter.",
               "You build product for hiring teams. Cristian leads product at Nova, which includes Nova Recruiter."] }
  ];
  function linkedin(p) {
    return "https://www.linkedin.com/search/results/people/?keywords=" + encodeURIComponent(p.nombre + " " + p.empresa);
  }

  /* Instantes de la coreografía (ms). La guía pinta su tabla de fotogramas con estos mismos números. */
  var FIN = { sorboL: 60, sorboR: 180, caraL: 460, caraR: 580, acercar: 640, brindis: 900, vuelta: 990, desplegar: 1000, campos: 1480, paso: 70, nombre: 1760, total: 2400 };
  var DOBLAR = 700;

  function crearServilleta(el) {
    var tazas = [].slice.call(el.querySelectorAll(".k-servilleta__taza"));
    var inst = {
      el: el,
      tazas: tazas,
      svgs: tazas.map(function (t) { return t.querySelector("svg"); }),
      cafes: tazas.map(function (t) { return t.querySelector(".k-poso__cafe"); }),
      caras: tazas.map(function (t) { return t.querySelector(".k-poso__cara"); }),
      abajo: el.querySelector(".k-servilleta__abajo"),
      tapado: el.querySelector(".k-servilleta__tapado"),
      frase: -1,
      nombre: el.querySelector("[data-nombre]"),
      campos: [].slice.call(el.querySelectorAll("[data-campo]")),
      persona: Math.floor(Math.random() * JURADO.length),
      nivel: 0.25,
      lleno: false
    };
    inst.caras.forEach(function (c, i) { pintarCara(c, inst.persona + i * 2 + 1); });
    return inst;
  }

  function rellenar(inst) {
    var p = JURADO[inst.persona];
    inst.nombre.textContent = p.nombre;
    inst.campos[0].innerHTML = bilingue(p.rol[0], p.rol[1]);
    inst.campos[1].innerHTML = bilingue(p.porque[0], p.porque[1]);
    inst.campos[2].innerHTML =
      '<a href="' + esc(linkedin(p)) + '" target="_blank" rel="noopener">' + bilingue("Buscar en LinkedIn", "Find on LinkedIn") + "</a>" +
      '<a href="' + esc(p.web) + '" target="_blank" rel="noopener">' + esc(p.webTexto) + "</a>";
    inst.lleno = true;
  }
  function vaciar(inst) {
    inst.nombre.textContent = "";
    inst.campos[0].textContent = "";
    inst.campos[1].textContent = "";
    inst.campos[2].textContent = "";
    inst.lleno = false;
  }

  /* La frase de arriba: «tapados hasta el fin del café» se va en 160 ms antes de desplegar y llega «Café terminado» */
  var FRASES = [
    ["Nombre, empresa y contacto: tapados hasta el fin del café.", "Name, company and contact details: covered until the coffee's done."],
    ["Café terminado. Esto es lo que ha dejado en la servilleta.", "Coffee's done. This is what they left on the napkin."]
  ];
  function pintarFrase(inst, t, inicio) {
    if (!inst.tapado) return;
    var cual = t >= inicio ? 1 : 0;
    if (inst.frase !== cual) { inst.frase = cual; inst.tapado.innerHTML = bilingue(FRASES[cual][0], FRASES[cual][1]); }
    var op = cual ? tramo(t, inicio, 160) : 1 - tramo(t, inicio - 160, 160);
    inst.tapado.style.opacity = op.toFixed(3);
  }

  /* El fin del café en el instante t (0..2400). Función pura del tiempo: se reproduce o se congela igual. */
  function pintarFin(inst, t) {
    var s0 = inst.nivel;
    [FIN.sorboL, FIN.sorboR].forEach(function (inicio, i) {
      var c = inst.cafes[i];
      c.classList.remove("sigue-reloj");
      c.style.transform = "scale(" + (s0 * (1 - E.sorbo(tramo(t, inicio, 400)))).toFixed(4) + ")";
    });
    [FIN.caraL, FIN.caraR].forEach(function (inicio, i) {
      var p = tramo(t, inicio, 420);
      inst.caras[i].style.opacity = p > 0 ? Math.min(1, p * 2.5).toFixed(3) : "0";
      inst.caras[i].style.transform = "scale(" + (0.55 + 0.45 * E.muelle(p)).toFixed(4) + ")";
    });
    var dx = 24 * E.muelle(tramo(t, FIN.acercar, 420));
    var brinda = t < FIN.vuelta ? 5 * E.aplastar(tramo(t, FIN.brindis, 90)) : 5 * (1 - E.muelle(tramo(t, FIN.vuelta, 280)));
    inst.tazas[0].style.transform = "translateX(" + dx.toFixed(2) + "px) rotate(" + brinda.toFixed(2) + "deg)";
    inst.tazas[1].style.transform = "translateX(" + (-dx).toFixed(2) + "px) rotate(" + (-brinda).toFixed(2) + "deg)";
    inst.el.style.transform = "rotate(" + (-1.5 * (1 - E.muelle(tramo(t, FIN.desplegar, 420)))).toFixed(3) + "deg)";
    var abierto = t >= FIN.desplegar;
    pintarFrase(inst, t, FIN.desplegar);
    if (abierto && !inst.lleno) rellenar(inst);
    if (!abierto && inst.lleno) vaciar(inst);
    inst.el.classList.toggle("es-doblada", !abierto);
    ocultar(inst.abajo, !abierto);
    inst.abajo.style.transform = "rotateX(" + (-180 * (1 - E.bisagra(tramo(t, FIN.desplegar, 560)))).toFixed(2) + "deg)";
    inst.campos.forEach(function (c, i) {
      var inicio = FIN.campos + i * FIN.paso;
      ocultar(c, t < inicio);
      var p = E.muelle(tramo(t, inicio, 420));
      c.style.transform = "translateY(" + (14 * (1 - p)).toFixed(2) + "px) scale(" + (0.96 + 0.04 * p).toFixed(4) + ")";
    });
    ocultar(inst.nombre, t < FIN.nombre);
    inst.nombre.style.transform = caer(tramo(t, FIN.nombre, 640));
    inst.svgs.forEach(function (s) { s.classList.toggle("es-parpadea", t >= FIN.total); });
  }
  /* k-caer de tokens.css en JS: cae 40 px acelerando (56 %), se aplasta, bota y se para */
  function caer(p) {
    var y, sx, sy;
    if (p < 0.56) { var a = E.caida(p / 0.56); y = -40 * (1 - a); sx = 1 + 0.1 * a; sy = 1 - 0.14 * a; }
    else if (p < 0.8) { var b = E.muelle((p - 0.56) / 0.24); y = -6 * b; sx = 1.1 - 0.13 * b; sy = 0.86 + 0.18 * b; }
    else { var c = E.caida((p - 0.8) / 0.2); y = -6 * (1 - c); sx = 0.97 + 0.03 * c; sy = 1.04 - 0.04 * c; }
    if (p <= 0) return "translateY(-40px)";
    if (p >= 1) return "none";
    return "translateY(" + y.toFixed(2) + "px) scale(" + sx.toFixed(4) + "," + sy.toFixed(4) + ")";
  }
  /* Doblar: el contenido se oculta en el primer fotograma, la mitad se dobla (360) y las tazas se rellenan (700) */
  function pintarDoblar(inst, t) {
    inst.campos.forEach(function (c) { ocultar(c, true); });
    ocultar(inst.nombre, true);
    pintarFrase(inst, 360 - t, 200);
    var p = E.aplastar(tramo(t, 0, 360));
    inst.abajo.style.transform = "rotateX(" + (-180 * p).toFixed(2) + "deg)";
    if (t >= 360) { ocultar(inst.abajo, true); inst.el.classList.add("es-doblada"); if (inst.lleno) vaciar(inst); }
    var vuelve = 24 * (1 - E.muelle(tramo(t, 0, 420)));
    inst.tazas[0].style.transform = "translateX(" + vuelve.toFixed(2) + "px)";
    inst.tazas[1].style.transform = "translateX(" + (-vuelve).toFixed(2) + "px)";
    inst.el.style.transform = "rotate(" + (-1.5 * E.muelle(tramo(t, 0, 420))).toFixed(3) + "deg)";
    inst.caras.forEach(function (c) { c.style.opacity = "0"; });
    inst.cafes.forEach(function (c) { c.style.transform = "scale(" + (inst.nivel * E.muelle(tramo(t, 0, DOBLAR))).toFixed(4) + ")"; });
    inst.svgs.forEach(function (s) { s.classList.remove("es-parpadea"); });
  }

  function iniciarServilleta(caja) {
    var inst = crearServilleta(caja.querySelector(".k-servilleta"));
    var reloj = caja.querySelector("[data-reloj]");
    var verReloj = caja.querySelector("[data-reloj-ver]");
    var boton = caja.querySelector('[data-accion="fin"]');
    var faltan = caja.querySelector("[data-faltan]");
    var aviso = caja.querySelector("[data-anuncio]");
    var estado = "antes";
    var parar = function () {};
    inst.persona = -1;

    function siguientePersona() {
      var n;
      do { n = Math.floor(Math.random() * JURADO.length); } while (n === inst.persona && JURADO.length > 1);
      inst.persona = n;
      inst.caras.forEach(function (c, i) { pintarCara(c, n + i * 2 + 1); });
    }
    function textoBoton(es, en) { boton.innerHTML = bilingue(es, en); }
    function leerReloj() {
      var m = Number(reloj.value);
      verReloj.textContent = m + " min";
      reloj.style.setProperty("--lleno", (m / 60 * 100).toFixed(1) + "%");
      inst.nivel = 1 - 0.75 * (m / 60);
      inst.cafes.forEach(function (c) { c.classList.add("sigue-reloj"); c.style.transform = "scale(" + inst.nivel.toFixed(4) + ")"; });
      var listo = m >= 60;
      var antes = boton.getAttribute("aria-disabled") === "false";
      boton.setAttribute("aria-disabled", listo ? "false" : "true");
      if (listo && !antes && !reducido.matches) reiniciarClase(boton, "es-listo");
      var falta = 60 - m;
      faltan.innerHTML = listo
        ? bilingue("Ya ha pasado la hora: podéis terminar el café.", "The hour is up: you can finish the coffee.")
        : bilingue("Faltan " + falta + (falta === 1 ? " minuto" : " minutos") + " para poder terminar el café.", falta + " more minute" + (falta === 1 ? "" : "s") + " before you can finish the coffee.");
    }
    function terminar() {
      estado = "corriendo";
      /* En móvil la servilleta queda bajo los mandos: se sube a la vista para ver cómo se despliega */
      var r = inst.el.getBoundingClientRect();
      if (r.top > window.innerHeight * 0.45) window.scrollBy({ top: r.top - 96, behavior: reducido.matches ? "auto" : "smooth" });
      reloj.disabled = true;
      boton.setAttribute("aria-disabled", "true");
      siguientePersona();
      parar = reproducir(FIN.total, function (t) { pintarFin(inst, t); }, function () {
        estado = "revelado";
        var p = JURADO[inst.persona];
        textoBoton("Otro café", "Another coffee");
        boton.setAttribute("aria-disabled", "false");
        anunciar(aviso, "Café terminado. Era " + p.nombre + ", " + p.rol[0] + ".", "Coffee's done. It was " + p.nombre + ", " + p.rol[1] + ".");
        boton.focus({ preventScroll: true });
      });
    }
    function otroCafe() {
      estado = "corriendo";
      boton.setAttribute("aria-disabled", "true");
      parar = reproducir(DOBLAR, function (t) { pintarDoblar(inst, t); }, function () {
        textoBoton("Fin del café", "Coffee's done");
        setTimeout(terminar, reducido.matches ? 0 : 160);
      });
    }

    reloj.addEventListener("input", leerReloj);
    boton.addEventListener("click", function () {
      if (estado === "corriendo") return;
      if (estado === "revelado") { otroCafe(); return; }
      if (boton.getAttribute("aria-disabled") === "true") {
        var falta = 60 - Number(reloj.value);
        anunciar(aviso, "Faltan " + falta + " minutos para poder terminar el café.", falta + " more minutes before you can finish the coffee.");
        if (!reducido.matches) reiniciarClase(boton, "es-listo");
        return;
      }
      terminar();
    });
    leerReloj();
  }

  /* ── Arranque ── */
  iniciarSobres();
  document.querySelectorAll('[data-objeto="ticket"]').forEach(iniciarTicket);
  document.querySelectorAll('[data-objeto="brujula"]').forEach(iniciarBrujula);
  document.querySelectorAll('[data-objeto="servilleta"]').forEach(iniciarServilleta);

  window.KithObjetos = {
    CARAS: CARAS, pintarCara: pintarCara, abrirSobre: abrirSobre,
    crearServilleta: crearServilleta, pintarFin: pintarFin, FIN: FIN, JURADO: JURADO,
    reproducir: reproducir, ms: ms, E: E, curva: curva
  };
})();
