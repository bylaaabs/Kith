/* Kith, landing. Sin dependencias.
   El español vive en el HTML (data-i); aquí va el inglés y los textos que cambian.
   Las duraciones se leen de los tokens: con movimiento reducido valen 0 y todo salta a su estado final. */
(function () {
  "use strict";

  var reducido = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  var puntero = window.matchMedia("(hover: hover) and (pointer: fine)").matches;
  var raiz = document.documentElement;
  var $ = function (s, r) { return (r || document).querySelector(s); };
  var $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };
  var guardar = function (k, v) { try { localStorage.setItem(k, v); } catch (e) { /* sin almacenamiento */ } };
  var leer = function (k) { try { return localStorage.getItem(k); } catch (e) { return null; } };
  var reflow = function (el) { return el.offsetWidth; };
  var css = getComputedStyle(raiz);
  var ms = function (n) { return parseFloat(css.getPropertyValue("--k-" + n)) || 0; };
  var ez = function (n) { return css.getPropertyValue("--k-ease-" + n).trim() || "ease"; };
  var limitar = function (v, a, b) { return Math.min(b, Math.max(a, v)); };

  /* Anima con la Web Animations API. Con movimiento reducido no anima: devuelve resuelto. */
  function animar(el, frames, dur, easing, extra) {
    if (reducido || !el.animate) return Promise.resolve();
    var o = { duration: dur, easing: easing || "linear", fill: "none" };
    if (extra) Object.keys(extra).forEach(function (k) { o[k] = extra[k]; });
    var a = el.animate(frames, o);
    return a.finished.catch(function () {});
  }
  /* Programa pasos [ms, fn]. Con movimiento reducido los ejecuta todos ya, en orden. */
  function pasos(lista) {
    var ids = [];
    if (reducido) { lista.forEach(function (p) { p[1](); }); return ids; }
    lista.forEach(function (p) { ids.push(setTimeout(p[1], p[0])); });
    return ids;
  }
  function volverACaer(el, clase) { el.classList.remove(clase); reflow(el); el.classList.add(clase); }

  /* ---------------- Textos ---------------- */
  var EN = {
    saltar: "Skip to content", a_inicio: "Kith, home", a_nav: "Main", menu: "Open menu",
    nav_como: "How it works", nav_bares: "For venues", nav_datos: "Data", nav_lista: "Sign me up",
    h1a: "You won't know who.", h1b: "You'll know why.",
    hero_sub: "Coffee with someone you don't know, and a reason to go. Kith pairs two professionals who can help each other and books them a table in a bar.",
    f_label: "Email", f_ph: "you@email.com", f_btn: "Sign me up",
    f_ok: "You're on the list.", f_guardado: "Saved in this browser.", f_otro: "Use another email",
    f_nota: "Your email stays in this browser. This page doesn't send it anywhere.",
    f_rol: "I am", f_persona: "A professional", f_bar: "I run a bar or restaurant",
    hero_nota: "iOS app. Starting in Madrid, no date yet.",
    porque: "You build voice agents for clinics at Prosper. This person demos products with agents and is looking for someone who has sold to healthcare.",
    sobre_dia: "Thursday,", sobre_sitio: "Near Nova House",
    sobre_pie: "This is how a coffee arrives. You read the why through the window; the name stays inside.",
    ti_titulo: "Coffee for two", c_dia: "Day", c_hora: "Time", c_sitio: "Place", ti_porque: "Why",
    ti_con: "Who with: you'll know when the coffee's over.", ti_otra: "Another invite",
    ti_h: "Claude pairs you and the coffee books itself.",
    ti_p1: "It pairs you when you both win: each can help with what the other is after, and your schedules match. Then it creates the coffee: day, time and bar.",
    ti_p2: "Bars and restaurants pay to be featured as the meeting place, not per visit. If a venue in your area pays, the coffee goes there.",
    ti_cta: "I want my venue featured",
    br_h: "At the bar you find each other by holding your phones out.",
    br_p1: "An arrow and a distance, like Apple's Find My. The small awkwardness of looking for each other is part of the coffee.",
    br_btn: "Get closer", br_otra: "Again",
    sv_h: "When the coffee's over, the napkin says who it was.",
    sv_p1: "Once at least an hour has passed, and only if you both went, the Coffee's done button appears. Then you see everything about the other person, and each of you decides which contact details to hand over.",
    sv_p2: "Here the napkin is hiding someone from the hackathon jury. Drag the clock to 60 minutes and finish the coffee.",
    sv_p3: "If one of you doesn't come, nothing is revealed. No thread, no list of contacts, no guilt.",
    sv_antes: "Name, company and contact details: covered until the coffee's done.",
    sv_reloj: "Coffee time", b_fin: "Coffee's done", b_otro: "Another coffee", b_doblar: "Fold the napkin",
    sv_fija: "Only if you're both at the bar.",
    sv_buscar: "Search on LinkedIn", sv_web: "Website", sv_tel: "Phone", sv_correo: "Email", sv_tapado: "Covered",
    sv_nota: "Phone and email: in the app, only if that person has chosen to share them.",
    da_h: "Why a coffee and not another message.",
    da1c: "91 of 200", da1: "professionals often or almost always get messages that look written by AI.",
    da2c: "291 of 415", da2: "relationships are weak, and in 196 the person wouldn't dare ask for help.",
    da3c: "About 13 times", da3: "more likely to be hired, if someone recommended you.",
    na: "Nova dataset: 200 professionals and 415 relationships. They said it happens “often” or “almost always”.",
    nb: "Nova dataset, the same 200 professionals and 415 relationships.",
    nc: "Nova's talk at the hackathon. They added that 95% of the people their clients hire don't come from published job ads.",
    li_h: "Book your first coffee.",
    li_p: "We'll write when Madrid opens. If you run a bar or restaurant, tell us too.",
    pie_mesa: "Serve another coffee",
    pie_1: "Prototype from the Claude Community × Nova hackathon, Madrid, 11 to 13 December 2026. Team laaabs.",
    pie_2: "We wrote the whys on this page ourselves, using the hackathon companies. Only public details of the jury appear.",
    pie_marca: "Brand guide",
    meta_title: "Kith: you won't know who, you'll know why",
    meta_desc: "Kith pairs two professionals who can help each other and books them a table in a bar. When the coffee's done, you know who it was. iOS app, waiting list open."
  };
  /* Textos que no están en el HTML, en los dos idiomas */
  var DIN = {
    es: {
      f_vacio: "Escribe tu correo para apuntarte.",
      f_mal: "Ese correo no está completo. Revisa lo que va después de la @.",
      br_uso_puntero: "Pruébalo: mueve el ratón por esta parte de la página. La flecha te lleva hasta la mesa. Con teclado, usa Acercarse.",
      br_uso_tactil: "Pruébalo: toca o arrastra el dedo de lado a lado por esta parte de la página. La flecha te lleva hasta la mesa.",
      br_esta: "Está a {m} m, {d}.",
      br_dirs: ["hacia arriba", "arriba a la derecha", "a la derecha", "abajo a la derecha", "hacia abajo", "abajo a la izquierda", "a la izquierda", "arriba a la izquierda"],
      br_llegada: "Estáis en la misma mesa.",
      br_aqui: "Aquí",
      br_vivo: "Está a {m} metros.",
      br_vivo_fin: "Has llegado. Estáis en la misma mesa.",
      reloj_falta: "Faltan {n} minutos para poder terminar el café.",
      reloj_falta1: "Falta 1 minuto para poder terminar el café.",
      reloj_ya: "Ya podéis terminar el café.",
      est_fin: "Café terminado. Era {n}, {q}.",
      est_doblada: "Servilleta doblada. Nombre, empresa y contacto vuelven a estar tapados.",
      sv_despues: "Café terminado. Esto es lo que ha dejado en la servilleta.",
      linkedin_aria: "Buscar a {n} en LinkedIn (se abre en otra pestaña)",
      web_aria: "{w} (se abre en otra pestaña)",
      ticket_nuevo: "Nueva cita: {d}, {h}, {s}. Por qué: {p}"
    },
    en: {
      f_vacio: "Type your email to sign up.",
      f_mal: "That email isn't complete. Check what comes after the @.",
      br_uso_puntero: "Try it: move your mouse around this part of the page. The arrow leads you to the table. With a keyboard, use Get closer.",
      br_uso_tactil: "Try it: tap, or drag your finger side to side, across this part of the page. The arrow leads you to the table.",
      br_esta: "They're {m} m away, {d}.",
      br_dirs: ["straight up", "up and to the right", "to the right", "down and to the right", "straight down", "down and to the left", "to the left", "up and to the left"],
      br_llegada: "You're at the same table.",
      br_aqui: "Here",
      br_vivo: "They're {m} metres away.",
      br_vivo_fin: "You've arrived. You're at the same table.",
      reloj_falta: "{n} more minutes before you can finish the coffee.",
      reloj_falta1: "1 more minute before you can finish the coffee.",
      reloj_ya: "You can finish the coffee now.",
      est_fin: "Coffee's done. It was {n}, {q}.",
      est_doblada: "Napkin folded. Name, company and contact details are covered again.",
      sv_despues: "Coffee's done. This is what they left on the napkin.",
      linkedin_aria: "Search for {n} on LinkedIn (opens in a new tab)",
      web_aria: "{w} (opens in a new tab)",
      ticket_nuevo: "New coffee: {d}, {h}, {s}. Why: {p}"
    }
  };
  var ES = {};
  var lang = "es";
  var t = function (k) { return lang === "en" && EN[k] != null ? EN[k] : (ES[k] != null ? ES[k] : k); };
  var d = function (k, vars) {
    var s = DIN[lang][k];
    if (vars) Object.keys(vars).forEach(function (v) { s = s.replace("{" + v + "}", vars[v]); });
    return s;
  };
  var L = function (o) { return o[lang] || o.es; };

  function capturarES() {
    $$("[data-i]").forEach(function (el) { if (ES[el.dataset.i] == null) ES[el.dataset.i] = el.innerHTML; });
    $$("[data-i-attr]").forEach(function (el) {
      el.dataset.iAttr.split(";").forEach(function (p) { var par = p.split(":"); if (ES[par[1]] == null) ES[par[1]] = el.getAttribute(par[0]); });
    });
    ES.meta_title = document.title;
    ES.meta_desc = $('meta[name="description"]').content;
  }

  function aplicarLang(l) {
    lang = l === "en" ? "en" : "es";
    raiz.lang = lang;
    $$("[data-i]").forEach(function (el) { el.innerHTML = t(el.dataset.i); });
    $$("[data-i-attr]").forEach(function (el) {
      el.dataset.iAttr.split(";").forEach(function (p) { var par = p.split(":"); el.setAttribute(par[0], t(par[1])); });
    });
    document.title = t("meta_title");
    $('meta[name="description"]').content = t("meta_desc");
    $('meta[property="og:title"]').content = t("meta_title");
    $('meta[property="og:locale"]').content = lang === "en" ? "en_GB" : "es_ES";
    $$(".idioma__op").forEach(function (b) { b.setAttribute("aria-pressed", String(b.dataset.lang === lang)); });
    $$(".js-espera .espera__msg").forEach(function (m) { if (m.dataset.k) m.textContent = d(m.dataset.k); });
    ["a", "b", "c"].forEach(function (x) { $("#ref-" + x).setAttribute("aria-label", (lang === "en" ? "Note " : "Nota ") + x); });
    pintarTicket();
    brujulaTextos();
    relojTexto();
    if (persona) { pintarPersona(persona); textoArriba.textContent = d("sv_despues"); }
    guardar("kith.lang", lang);
  }

  /* ---------------- Cabecera ---------------- */
  var menuBtn = $("#menuBtn"), nav = $("#nav");
  function cerrarMenu() { nav.classList.remove("is-abierto"); menuBtn.setAttribute("aria-expanded", "false"); menuBtn.setAttribute("aria-label", t("menu")); }
  menuBtn.addEventListener("click", function () {
    var abierto = nav.classList.toggle("is-abierto");
    menuBtn.setAttribute("aria-expanded", String(abierto));
    menuBtn.setAttribute("aria-label", abierto ? (lang === "en" ? "Close menu" : "Cerrar menú") : t("menu"));
  });
  nav.addEventListener("click", function (e) { if (e.target.closest("a")) cerrarMenu(); });
  document.addEventListener("keydown", function (e) { if (e.key === "Escape" && nav.classList.contains("is-abierto")) { cerrarMenu(); menuBtn.focus(); } });
  $$(".idioma__op").forEach(function (b) { b.addEventListener("click", function () { aplicarLang(b.dataset.lang); }); });

  /* Botones con teclado: el mismo aplastamiento que con el dedo */
  document.addEventListener("keydown", function (e) {
    if ((e.key === "Enter" || e.key === " ") && e.target.classList && e.target.classList.contains("k-btn")) e.target.classList.add("es-pulsado");
  });
  ["keyup", "focusout"].forEach(function (ev) {
    document.addEventListener(ev, function (e) { if (e.target.classList) e.target.classList.remove("es-pulsado"); });
  });

  /* ---------------- El sobre: solapa ligada al scroll ----------------
     Con animation-timeline lo hace el CSS. Si el navegador no lo tiene, escribimos --p aquí. */
  (function () {
    var sobre = $("#sobre");
    var soporta = window.CSS && CSS.supports && CSS.supports("animation-timeline: scroll()");
    if (reducido || soporta) return;
    var pendiente = false;
    /* Misma curva que el CSS (--k-ease-aplastar, 0.3 0 0.4 1) y el mismo recorrido: el 40 % del alto de la ventana */
    var curva = function (x) {
      var lo = 0, hi = 1, u, bx;
      for (var i = 0; i < 18; i++) {
        u = (lo + hi) / 2;
        bx = 3 * (1 - u) * (1 - u) * u * 0.3 + 3 * (1 - u) * u * u * 0.4 + u * u * u;
        if (bx < x) lo = u; else hi = u;
      }
      return 3 * (1 - u) * u * u + u * u * u;
    };
    function pintar() { pendiente = false; sobre.style.setProperty("--p", curva(limitar(window.scrollY / (window.innerHeight * 0.4), 0, 1)).toFixed(4)); }
    window.addEventListener("scroll", function () { if (!pendiente) { pendiente = true; requestAnimationFrame(pintar); } }, { passive: true });
    pintar();
  })();

  /* ---------------- La cita: cuatro casos con empresas del hackathon ---------------- */
  var CASOS = [
    { dia: { es: "Jueves", en: "Thursday" }, hora: "18:30", sitio: { es: "Cerca de Nova House", en: "Near Nova House" },
      porque: { es: "Tú haces agentes que dan demos de producto en Karumi. Esta persona lanza un producto y no tiene quien lo enseñe.",
                en: "You build agents that demo products at Karumi. This person is launching a product and has nobody to show it." } },
    { dia: { es: "Martes", en: "Tuesday" }, hora: "09:00", sitio: { es: "Nova House", en: "Nova House" },
      porque: { es: "Tú buscas freelances en Shakers. Esta persona acaba de dejar su empresa y quiere su primer cliente por su cuenta.",
                en: "You look for freelancers at Shakers. This person has just left their company and wants a first client of their own." } },
    { dia: { es: "Viernes", en: "Friday" }, hora: "13:30", sitio: { es: "Cerca de Nova House", en: "Near Nova House" },
      porque: { es: "Tú organizas encuentros de Claude Community Madrid. Esta persona construye con Claude por su cuenta y quiere enseñar lo que hace.",
                en: "You run meetups for Claude Community Madrid. This person builds with Claude alone and wants to show what they've made." } },
    { dia: { es: "Lunes", en: "Monday" }, hora: "10:00", sitio: { es: "Nova House", en: "Nova House" },
      porque: { es: "Tú seleccionas perfiles para la red de Nova. Esta persona va a contratar a su primer equipo y no sabe por dónde empezar.",
                en: "You vet profiles for Nova's network. This person is hiring a first team and doesn't know where to start." } }
  ];
  var casoN = 0, ticket = $("#ticket"), btnTicket = $("#btnTicket"), ticketOcupado = false;
  function pintarTicket() {
    var c = CASOS[casoN];
    $("#tDia").textContent = L(c.dia); $("#tHora").textContent = c.hora;
    $("#tSitio").textContent = L(c.sitio); $("#tPorque").textContent = L(c.porque);
  }
  btnTicket.addEventListener("click", function () {
    if (ticketOcupado) return;
    ticketOcupado = true;
    casoN = (casoN + 1) % CASOS.length;
    var cambiar = function () {
      pintarTicket();
      var c = CASOS[casoN];
      $("#ticketEstado").textContent = d("ticket_nuevo", { d: L(c.dia), h: c.hora, s: L(c.sitio), p: L(c.porque) });
    };
    if (reducido) { cambiar(); ticketOcupado = false; return; }
    /* El ticket actual cae 40 px y se va; a los 380 ms el nuevo sale de la ranura con muelle */
    animar(ticket, [
      { transform: "none", opacity: 1, offset: 0 },
      { transform: "translateY(26px)", opacity: 1, offset: 0.66 },
      { transform: "translateY(40px)", opacity: 0, offset: 1 }
    ], ms("dur-caida"), ez("caida"), { fill: "forwards" }).then(function () {
      cambiar();
      return animar(ticket, [{ transform: "translateY(-105%)", opacity: 1 }, { transform: "none", opacity: 1 }], ms("dur-imprimir"), ez("muelle-largo"), { delay: 20 });
    }).then(function () {
      ticket.getAnimations().forEach(function (a) { a.cancel(); });
      ticketOcupado = false;
    });
  });

  /* ---------------- La brújula: busca un punto caliente al azar ---------------- */
  var bSec = $("#brujula"), disco = $("#disco"), aguja = $("#dAguja"), pulso = $("#dPulso");
  var buscador = $("#buscador"), mini = $(".brujula__mini", buscador), caliente = $("#caliente"), onda = $(".brujula__onda");
  var bDist = $("#bDist"), bPista = $("#bPista"), bUso = $("#bUso"), bVivo = $("#bVivo");
  var btnAcercar = $("#btnAcercar"), btnOtraVez = $("#btnOtraVez");
  var hot = { fx: 0.5, fy: 0.5 }, yo = null, llegado = false, LLEGAR = 32;
  var metros = 0, sector = 0, cubeta = -1, ultimoMov = 0, pulsoId = 0;
  var ang = 0, angObj = 0, vel = 0, rafAguja = 0;

  function relativo(el) {
    var r = el.getBoundingClientRect(), s = bSec.getBoundingClientRect();
    return { x: r.left - s.left, y: r.top - s.top, w: r.width, h: r.height };
  }
  function hotPx() { return { x: hot.fx * bSec.clientWidth, y: hot.fy * bSec.clientHeight }; }
  function centroDisco() { var r = relativo(disco); return { x: r.x + r.w / 2, y: r.y + r.h / 2 }; }
  function elegirPunto() {
    var w = bSec.clientWidth, h = bSec.clientHeight, ancho = w >= 900;
    /* En ancho, cualquier hueco de la sección. En estrecho el texto ocupa todo el ancho:
       el punto cae a los lados del disco, para que se vea a la vez que la brújula */
    var m = ancho ? 28 : 8;
    var fuera = (ancho ? [".brujula__texto", ".brujula__objeto"] : [".brujula__texto", ".disco", ".distancia", ".distancia__pista", ".brujula__objeto .botonera"])
      .map(function (s) { return relativo($(s, bSec)); });
    var dr = relativo(disco);
    var y0 = ancho ? 48 : dr.y - 40, y1 = ancho ? h - 48 : dr.y + dr.h + 40;
    var x0 = ancho ? 36 : 16, x1 = ancho ? w - 36 : w - 16;
    var libre = function (x, y) {
      return fuera.every(function (r) { return x < r.x - m || x > r.x + r.w + m || y < r.y - m || y > r.y + r.h + m; });
    };
    var x, y, i, prev = hotPx(), lejos = ancho ? 160 : 60;
    for (i = 0; i < 400; i++) {
      x = x0 + Math.random() * (x1 - x0);
      y = y0 + Math.random() * (y1 - y0);
      if (libre(x, y) && Math.hypot(x - prev.x, y - prev.y) > lejos) break;
    }
    hot = { fx: x / w, fy: y / h };
    caliente.style.transform = "scale(0)";
    caliente.style.left = (hot.fx * 100) + "%";
    caliente.style.top = (hot.fy * 100) + "%";
  }
  var agujaQuieta = true;   /* la primera medida coloca la aguja sin muelle: la captura estática no la pilla a medio girar */
  function girarAguja() {
    if (agujaQuieta) { agujaQuieta = false; ang = angObj; vel = 0; aguja.style.transform = "rotate(" + ang + "deg)"; return; }
    if (reducido) { ang = angObj; aguja.style.transform = "rotate(" + ang + "deg)"; return; }
    if (rafAguja) return;
    var paso = function () {
      var dif = ((angObj - ang) % 360 + 540) % 360 - 180;
      vel = (vel + dif * 0.11) * 0.74;   /* muelle con un poco de inercia: se pasa y vuelve */
      ang += vel;
      aguja.style.transform = "rotate(" + ang.toFixed(2) + "deg)";
      if (Math.abs(dif) > 0.05 || Math.abs(vel) > 0.05) rafAguja = requestAnimationFrame(paso);
      else rafAguja = 0;
    };
    rafAguja = requestAnimationFrame(paso);
  }
  function brujulaTextos() {
    bUso.textContent = d(puntero ? "br_uso_puntero" : "br_uso_tactil");
    if (llegado) { bPista.textContent = d("br_llegada"); return; }
    bPista.textContent = d("br_esta", { m: metros, d: DIN[lang].br_dirs[sector] });
  }
  function medir(desde, anunciar) {
    var h = hotPx(), dx = h.x - desde.x, dy = h.y - desde.y, dist = Math.hypot(dx, dy);
    var max = Math.max(Math.hypot(h.x, h.y), Math.hypot(bSec.clientWidth - h.x, h.y),
      Math.hypot(h.x, bSec.clientHeight - h.y), Math.hypot(bSec.clientWidth - h.x, bSec.clientHeight - h.y));
    angObj = Math.atan2(dx, -dy) * 180 / Math.PI;
    girarAguja();
    mini.style.transform = "rotate(" + angObj.toFixed(1) + "deg)";
    if (dist < LLEGAR) { llegar(); return; }
    /* Raíz: más resolución cerca del punto, donde la búsqueda tiene tensión */
    var m = Math.max(1, Math.round(40 * Math.sqrt(limitar((dist - LLEGAR) / (max - LLEGAR), 0, 1))));
    var s = ((Math.round(angObj / 45) % 8) + 8) % 8;
    if (m !== metros || s !== sector) { metros = m; sector = s; bDist.textContent = m; brujulaTextos(); }
    var c = Math.floor(m / 5);
    if (anunciar || c !== cubeta) { if (cubeta !== -1 || anunciar) bVivo.textContent = d("br_vivo", { m: m }); cubeta = c; }
  }
  function ponerBuscador(p) {
    buscador.style.transform = "translate(" + (p.x + 14).toFixed(1) + "px," + (p.y + 14).toFixed(1) + "px)";
    buscador.classList.add("is-visible");
  }
  /* Pulso: más rápido cuanto más cerca. Solo mientras alguien busca */
  function latir() {
    clearTimeout(pulsoId);
    if (reducido || llegado || Date.now() - ultimoMov > 1400) { pulsoId = 0; return; }
    animar(pulso, [{ transform: "scale(0.9)", opacity: 0.9 }, { transform: "scale(1.07)", opacity: 0 }], 520, ez("out"));
    pulsoId = setTimeout(latir, 260 + 1140 * (metros / 40));
  }
  function mover(p, anunciar) {
    if (llegado) return;
    yo = p; ultimoMov = Date.now();
    ponerBuscador(p);
    medir(p, anunciar);
    if (!pulsoId && !llegado) latir();
  }
  function llegar() {
    var conTeclado = document.activeElement === btnAcercar;
    llegado = true; metros = 0;
    bSec.classList.add("is-llegada");
    bDist.textContent = d("br_aqui");
    brujulaTextos();
    bVivo.textContent = d("br_vivo_fin");
    btnAcercar.hidden = true; btnOtraVez.hidden = false;
    clearTimeout(pulsoId); pulsoId = 0;
    /* Llegada con la goma: el disco se aplasta, tiembla corto y el punto caliente se deja ver un momento */
    /* El relleno entra primero (280 ms, sin pasarse); el aplastamiento con la sacudida llega cuando ya está lleno */
    animar(disco, [
      { transform: "none" }, { transform: "scale(1.04, 0.96) translateX(-5px)", offset: 0.25 },
      { transform: "scale(0.99, 1.01) translateX(4px)", offset: 0.5 }, { transform: "translateX(-2px)", offset: 0.75 }, { transform: "none" }
    ], 380, ez("aplastar"), { delay: 200 });
    caliente.style.transform = "scale(1)";
    animar(caliente, [{ transform: "scale(0)" }, { transform: "scale(1)" }], ms("dur-rebote"), ez("muelle"));
    animar(onda, [{ transform: "scale(1)", opacity: 0.6 }, { transform: "scale(2.2)", opacity: 0 }], ms("dur-onda"), ez("out"), { delay: 80 });
    /* Tras la onda, el indicador del cursor se va: ya no queda nada que buscar */
    setTimeout(function () { if (llegado) buscador.classList.remove("is-visible"); }, reducido ? 0 : ms("dur-onda"));
    setTimeout(function () {
      if (!llegado) return;
      animar(caliente, [{ transform: "scale(1)" }, { transform: "scale(0)" }], 280, ez("aplastar")).then(function () { if (llegado) caliente.style.transform = "scale(0)"; });
      if (reducido) caliente.style.transform = "scale(0)";
    }, reducido ? 1600 : 1800);
    if (conTeclado) btnOtraVez.focus({ preventScroll: true });
  }
  function reiniciarBrujula() {
    llegado = false; yo = null; cubeta = -1; metros = -1;
    bSec.classList.remove("is-llegada");
    btnAcercar.hidden = false; btnOtraVez.hidden = true;
    buscador.classList.remove("is-visible");
    elegirPunto();
    agujaQuieta = false;
    medir(centroDisco(), false);
  }
  function desdeEvento(e) { var s = bSec.getBoundingClientRect(); return { x: e.clientX - s.left, y: e.clientY - s.top }; }
  bSec.addEventListener("pointermove", function (e) { if (e.pointerType === "mouse" || e.pointerType === "pen" || e.buttons) mover(desdeEvento(e), false); });
  bSec.addEventListener("pointerdown", function (e) { if (e.pointerType === "touch" && !e.target.closest("button, a")) mover(desdeEvento(e), false); });
  bSec.addEventListener("pointerleave", function (e) { if (e.pointerType === "mouse") buscador.classList.remove("is-visible"); });
  btnAcercar.addEventListener("click", function () {
    var desde = yo || centroDisco(), h = hotPx();
    var dx = h.x - desde.x, dy = h.y - desde.y, dist = Math.hypot(dx, dy);
    var p = dist * 0.55 < LLEGAR * 2 ? { x: h.x, y: h.y } : { x: desde.x + dx * 0.45, y: desde.y + dy * 0.45 };
    if (reducido) { mover(p, true); return; }
    /* El indicador camina hasta el siguiente punto en un paso de 640 ms */
    var a = { x: desde.x, y: desde.y }, t0 = performance.now(), dur = ms("dur-paso") || 640;
    yo = a; ponerBuscador(a);
    var andar = function (now) {
      var k = limitar((now - t0) / dur, 0, 1), e = 1 - Math.pow(1 - k, 3);
      var q = { x: a.x + (p.x - a.x) * e, y: a.y + (p.y - a.y) * e };
      if (k < 1) { yo = q; ponerBuscador(q); medir(q, false); requestAnimationFrame(andar); }
      else mover(p, true);
    };
    requestAnimationFrame(andar);
  });
  btnOtraVez.addEventListener("click", function () { reiniciarBrujula(); btnAcercar.focus({ preventScroll: true }); });
  var anchoPrevio = window.innerWidth;
  window.addEventListener("resize", function () {
    if (window.innerWidth === anchoPrevio) return;
    anchoPrevio = window.innerWidth;
    if (!llegado) medir(yo || centroDisco(), false);
  });

  /* ---------------- La servilleta: fin del café con alguien del jurado ---------------- */
  var JURADO = [
    { nombre: "Javier Vadillo", empresa: "Karumi", web: "https://karumi.ai", webTxt: "karumi.ai",
      quien: { es: "Karumi, jurado del hackathon", en: "Karumi, hackathon judge" },
      porque: { es: "Tú montas agentes de voz para clínicas. En Karumi hacen agentes que enseñan producto: el mismo reto visto desde el otro lado.",
                en: "You build voice agents for clinics. Karumi builds agents that demo products: the same challenge from the other side." } },
    { nombre: "Ramón", empresa: "Nova", web: "https://www.novatalent.com", webTxt: "novatalent.com",
      quien: { es: "Nova, jurado del hackathon", en: "Nova, hackathon judge" },
      porque: { es: "Tú vas a contratar a tu primera persona. Nova es una red de más de 25.000 profesionales seleccionados y organiza este hackathon.",
                en: "You're about to make your first hire. Nova is a network of more than 25,000 selected professionals, and it runs this hackathon." } },
    { nombre: "Eduardo", empresa: "Claude Community Madrid", web: "https://claude.com/community", webTxt: "claude.com/community",
      quien: { es: "Claude Community Madrid, jurado del hackathon", en: "Claude Community Madrid, hackathon judge" },
      porque: { es: "Tú construyes con Claude y no conoces a nadie más que lo haga. Claude Community Madrid junta a los builders de la ciudad.",
                en: "You build with Claude and don't know anyone else who does. Claude Community Madrid brings the city's builders together." } },
    { nombre: "Cristian", empresa: "Nova", web: "https://www.novatalent.com", webTxt: "novatalent.com",
      quien: { es: "CPO de Nova, jurado del hackathon", en: "CPO at Nova, hackathon judge" },
      porque: { es: "Tú haces producto para equipos de selección. Cristian lleva el producto de Nova, que incluye Nova Recruiter.",
                en: "You build product for hiring teams. Cristian leads product at Nova, which includes Nova Recruiter." } }
  ];
  var serv = $("#serv"), servGiro = $(".servilleta-giro"), abajo = $("#svAbajo");
  var tazaA = $("#tazaA"), tazaB = $("#tazaB"), posoA = $(".k-poso", tazaA), posoB = $(".k-poso", tazaB);
  var cafeA = $(".k-poso__cafe", posoA), cafeB = $(".k-poso__cafe", posoB);
  var reloj = $("#reloj"), relojValor = $("#relojValor"), relojPista = $("#relojPista");
  var btnFin = $("#btnFin"), btnOtroCafe = $("#btnOtroCafe"), btnDoblar = $("#btnDoblar"), servEstado = $("#servEstado");
  var campos = ["#svQuien", "#svPorque", "#svFLinkedin", "#svFWeb", "#svFTel", "#svFCorreo", "#svNota"].map(function (s) { return $(s); });
  var nombreEl = $("#svNombre"), textoArriba = $(".servilleta__antes"), fija = $(".servilleta__fija");
  var persona = null, ultimo = -1, ocupado = false, temporizadores = [];

  var escalaCafe = function (v) { return 1 - 0.75 * v / 60; };
  function relojTexto() {
    var v = +reloj.value, falta = 60 - v;
    relojValor.textContent = v + " min";
    reloj.setAttribute("aria-valuetext", v + " min");
    relojPista.textContent = falta <= 0 ? d("reloj_ya") : falta === 1 ? d("reloj_falta1") : d("reloj_falta", { n: falta });
  }
  function pintarReloj(desdeUsuario) {
    var v = +reloj.value;
    reloj.style.setProperty("--llenado", (v / 60 * 100) + "%");
    relojTexto();
    if (!persona && !ocupado) {
      var s = "scale(" + escalaCafe(v).toFixed(3) + ")";
      cafeA.style.transform = s; cafeB.style.transform = s;
    }
    var antes = btnFin.disabled;
    btnFin.disabled = v < 60 || ocupado;
    if (antes && !btnFin.disabled && desdeUsuario) animar(btnFin, [{ transform: "scale(1.06)" }, { transform: "none" }], ms("dur-rebote"), ez("muelle"));
  }
  reloj.addEventListener("input", function () { pintarReloj(true); });

  function pintarPersona(p) {
    nombreEl.textContent = p.nombre;
    $("#svQuien").textContent = L(p.quien);
    $("#svPorque").textContent = L(p.porque);
    var li = $("#svLinkedin");
    li.href = "https://www.linkedin.com/search/results/people/?keywords=" + encodeURIComponent(p.nombre + " " + p.empresa);
    li.setAttribute("aria-label", d("linkedin_aria", { n: p.nombre }));
    var w = $("#svWeb");
    w.innerHTML = "";
    var a = document.createElement("a");
    a.className = "enlace"; a.href = p.web; a.target = "_blank"; a.rel = "noopener"; a.textContent = p.webTxt;
    a.setAttribute("aria-label", d("web_aria", { w: p.webTxt }));
    w.appendChild(a);
  }
  function limpiarPersona() {
    nombreEl.textContent = ""; $("#svQuien").textContent = ""; $("#svPorque").textContent = ""; $("#svWeb").innerHTML = "";
    $("#svLinkedin").href = "https://www.linkedin.com/";
  }
  function cancelarTemporizadores() { temporizadores.forEach(clearTimeout); temporizadores = []; }
  function quitarAnimaciones(el) { if (el.getAnimations) el.getAnimations().forEach(function (a) { a.cancel(); }); }

  /* En móvil los controles van encima de la servilleta: si queda por debajo de la pantalla, la acercamos lo justo.
     Primero las tazas; al desplegar, el nombre (cuando la página ya ha crecido: así no asoma lo de debajo y salta) */
  function acercarServilleta(extra) {
    var ra = serv.querySelector(".servilleta__arriba").getBoundingClientRect(), top = serv.getBoundingClientRect().top;
    var falta = ra.bottom + extra - window.innerHeight;
    if (falta > 0) window.scrollBy({ top: Math.min(falta, top - 16), behavior: reducido ? "auto" : "smooth" });
  }
  function finCafe() {
    if (ocupado) return;
    ocupado = true; btnFin.disabled = true;
    var i; do { i = Math.floor(Math.random() * JURADO.length); } while (JURADO.length > 1 && i === ultimo);
    ultimo = i; persona = JURADO[i];
    acercarServilleta(24);
    var e = escalaCafe(+reloj.value);
    var sorbo = function (cafe, poso) {
      return function () {
        /* El último sorbo se queda en 0 (fill forwards) hasta que la taza pasa a "vacio" */
        animar(cafe, [{ transform: "scale(" + e + ")" }, { transform: "scale(0)" }], ms("dur-sorbo"), ez("sorbo"), { fill: "forwards" });
        if (reducido) { cafe.style.transform = ""; poso.dataset.estado = "vacio"; }
      };
    };
    temporizadores = pasos([
      [60, sorbo(cafeA, posoA)],
      [180, sorbo(cafeB, posoB)],
      [460, function () { cafeA.style.transform = ""; posoA.dataset.estado = "vacio"; }],
      [580, function () { cafeB.style.transform = ""; posoB.dataset.estado = "vacio"; }],
      [700, function () {
        tazaA.style.transform = "translateX(24px)"; tazaB.style.transform = "translateX(-24px)";
        animar(tazaA, [{ transform: "none" }, { transform: "translateX(24px)" }], ms("dur-rebote"), ez("muelle"));
        animar(tazaB, [{ transform: "none" }, { transform: "translateX(-24px)" }], ms("dur-rebote"), ez("muelle"));
      }],
      [1000, function () {
        var brindis = function (el, x, g) {
          animar(el, [
            { transform: "translateX(" + x + "px) rotate(0deg)", easing: ez("aplastar") },
            { transform: "translateX(" + x + "px) rotate(" + g + "deg)", offset: 0.24, easing: ez("muelle") },
            { transform: "translateX(" + x + "px) rotate(0deg)" }
          ], 370);
        };
        brindis(tazaA, 24, 5); brindis(tazaB, -24, -5);
      }],
      [1120, function () {
        pintarPersona(persona);
        /* Todo entra reservando su sitio (visibility: hidden también lo oculta a lectores de pantalla): nada empuja al escribir */
        campos.concat(nombreEl).forEach(function (c) { c.classList.add("por-escribir"); c.hidden = false; });
        abajo.hidden = false;
        serv.dataset.estado = "abierta";
        servGiro.classList.add("is-recta");
        textoArriba.dataset.i = ""; textoArriba.textContent = d("sv_despues");
        /* visibility y no hidden: guardan su sitio y la servilleta no sube 58 px mientras se despliega */
        relojPista.style.visibility = "hidden"; fija.style.visibility = "hidden";
        animar(abajo, [{ transform: "rotateX(-180deg)" }, { transform: "rotateX(0deg)" }], ms("dur-desplegar"), ez("bisagra"));
        acercarServilleta(220);
      }]
    ].concat(campos.map(function (c, n) {
      return [1680 + n * (ms("dur-campo") || 70), function () { c.classList.remove("por-escribir"); volverACaer(c, "k-llega"); }];
    })).concat([
      [1680 + campos.length * 70, function () {
        nombreEl.classList.remove("por-escribir"); volverACaer(nombreEl, "k-cae");
      }],
      [2400 + campos.length * 70 - 70, function () {
        servEstado.textContent = d("est_fin", { n: persona.nombre, q: L(persona.quien) });
        btnFin.hidden = true; btnOtroCafe.hidden = false; btnDoblar.hidden = false;
        ocupado = false;
        btnDoblar.focus({ preventScroll: true });
      }]
    ]));
  }

  function doblar(minutos, despues) {
    cancelarTemporizadores();
    ocupado = true;
    /* Primer fotograma: lo revelado vuelve a estar oculto para todos */
    campos.concat(nombreEl).forEach(function (c) { c.hidden = true; c.classList.remove("k-llega", "k-cae", "por-escribir"); });
    persona = null;
    reloj.value = minutos;
    pintarReloj(false);
    textoArriba.dataset.i = "sv_antes"; textoArriba.innerHTML = t("sv_antes");
    relojPista.style.visibility = ""; fija.style.visibility = "";
    var fin = function () {
      abajo.hidden = true; limpiarPersona();
      serv.dataset.estado = "doblada";
      servGiro.classList.remove("is-recta");
    };
    /* La mitad de abajo se pliega hasta quedar de canto (280 ms acelerando) y entonces se recoge; la de arriba bota una vez */
    animar(abajo, [{ transform: "rotateX(0deg)" }, { transform: "rotateX(-90deg)" }], ms("dur-rebote-corto"), ez("caida"), { fill: "forwards" }).then(function () {
      fin();
      quitarAnimaciones(abajo);
      animar(serv.querySelector(".servilleta__arriba"), [{ transform: "none" }, { transform: "scale(1.02, 0.98)", offset: 0.4 }, { transform: "none" }], 220, ez("aplastar"));
    });
    if (reducido) fin();
    [[tazaA, 24], [tazaB, -24]].forEach(function (p) {
      quitarAnimaciones(p[0]);
      p[0].style.transform = "";
      animar(p[0], [{ transform: "translateX(" + p[1] + "px)" }, { transform: "none" }], ms("dur-rebote"), ez("muelle"));
    });
    var e = escalaCafe(minutos);
    [[posoA, cafeA, 0], [posoB, cafeB, 120]].forEach(function (p) {
      quitarAnimaciones(p[1]);
      p[0].dataset.estado = "lleno";
      p[1].style.transform = "scale(" + e.toFixed(3) + ")";
      animar(p[1], [{ transform: "scale(0)" }, { transform: "scale(" + e.toFixed(3) + ")" }], ms("dur-rellenar"), ez("muelle"), { delay: p[2], fill: "backwards" });
    });
    btnOtroCafe.hidden = true; btnDoblar.hidden = true; btnFin.hidden = false;
    servEstado.textContent = d("est_doblada");
    temporizadores = pasos([[ms("dur-rellenar") + 160, function () {
      ocupado = false; pintarReloj(false);
      if (despues) despues();
    }]]);
  }
  btnFin.addEventListener("click", finCafe);
  btnDoblar.addEventListener("click", function () { doblar(48, function () { reloj.focus({ preventScroll: true }); }); });
  btnOtroCafe.addEventListener("click", function () { doblar(60, function () { finCafe(); }); });

  /* ---------------- Pie: servir otro café ---------------- */
  $("#mesa").addEventListener("click", function () {
    $$(".mesa .k-poso__cafe").forEach(function (c, n) {
      animar(c, [{ transform: "scale(0)" }, { transform: "scale(1)" }], ms("dur-rellenar"), ez("muelle"), { delay: n * 120, fill: "backwards" });
    });
  });

  /* ---------------- "Quiero que mi local salga" marca el rol de bar ---------------- */
  $$("[data-rol]").forEach(function (a) {
    a.addEventListener("click", function () { var r = $('input[name="rol"][value="' + a.dataset.rol + '"]'); if (r) r.checked = true; });
  });

  /* ---------------- Lista de espera ---------------- */
  var CLAVE = "kith.lista-espera";
  var forms = $$(".js-espera");
  var reCorreo = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
  function lista() { try { return JSON.parse(leer(CLAVE) || "[]"); } catch (e) { return []; } }
  function hecho(on, animado) {
    forms.forEach(function (f) {
      f.classList.toggle("is-hecho", on);
      $(".espera__ok", f).hidden = !on;
      if (on && animado) {
        var poso = $(".hoja__poso", f);
        if (poso) volverACaer(poso, "k-cae");
        $$(".espera__ok > *:not(.hoja__poso)", f).forEach(function (el) { volverACaer(el, "k-llega"); });
      }
    });
  }
  function error(f, clave) {
    var m = $(".espera__msg", f), c = $(".campo", f);
    m.dataset.k = clave || "";
    m.textContent = clave ? d(clave) : "";
    if (clave) {
      c.setAttribute("aria-invalid", "true"); c.focus();
      animar($(".pastilla__fila", f) || c, [
        { transform: "none" }, { transform: "translateX(-6px)", offset: 0.25 }, { transform: "translateX(5px)", offset: 0.5 },
        { transform: "translateX(-3px)", offset: 0.75 }, { transform: "none" }
      ], 320, ez("aplastar"));
      volverACaer(m, "k-llega");
    } else { c.removeAttribute("aria-invalid"); }
  }
  forms.forEach(function (f) {
    var campo = $(".campo", f);
    campo.addEventListener("input", function () { if (campo.getAttribute("aria-invalid")) error(f, ""); });
    f.addEventListener("submit", function (e) {
      e.preventDefault();
      var v = campo.value.trim();
      if (!v) return error(f, "f_vacio");
      if (!reCorreo.test(v)) return error(f, "f_mal");
      error(f, "");
      var rolEl = $('input[name="rol"]:checked');
      var l = lista().filter(function (x) { return x.correo !== v.toLowerCase(); });
      l.push({ correo: v.toLowerCase(), rol: rolEl ? rolEl.value : "persona", fecha: new Date().toISOString() });
      guardar(CLAVE, JSON.stringify(l));
      hecho(true, true);
      var ok = $(".espera__ok", f); ok.setAttribute("tabindex", "-1"); ok.focus({ preventScroll: true });
    });
  });
  $$(".js-espera-reset").forEach(function (b) {
    b.addEventListener("click", function () {
      var f = b.closest("form");
      hecho(false); forms.forEach(function (x) { $(".campo", x).value = ""; error(x, ""); });
      $(".campo", f).focus();
    });
  });

  /* ---------------- Arranque ---------------- */
  capturarES();
  elegirPunto();
  pintarReloj(false);
  var guardado = leer("kith.lang"), param = /[?&]lang=(en|es)/.exec(location.search);
  aplicarLang(param ? param[1] : (guardado === "en" ? "en" : "es"));
  medir(centroDisco(), false);
  if (lista().length) hecho(true, false);
  window.addEventListener("load", function () { if (!llegado && !yo) { agujaQuieta = true; medir(centroDisco(), false); } });
})();
