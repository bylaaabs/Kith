// Módulo compartido por todas las landings.
//  - Nombre de marca en un solo sitio: cualquier [data-brand] recibe BRAND.
//  - [data-alta]: aquí se pinta el formulario de alta (POST /api/alta).
//  - [data-contador]: "N personas ya dentro" (GET /api/stats), solo si hay 5 o más.
//  - ?src=... de la URL se guarda como origen del alta (qr-mesa3, tag, pitch…).
// Estilos en shared/alta.css. Cada landing pone sus colores con variables CSS:
//   --alta-bg, --alta-field, --alta-line, --alta-text, --alta-muted, --alta-accent, --alta-accent-text, --alta-radius
(() => {
  const BRAND = "Kith";
  window.BRAND = BRAND;
  document.querySelectorAll("[data-brand]").forEach((el) => (el.textContent = BRAND));

  const origen = (new URLSearchParams(location.search).get("src") || "").slice(0, 40);

  fetch("/api/stats")
    .then((r) => (r.ok ? r.json() : null))
    .then((s) => {
      if (!s || s.altas < 5) return;
      document.querySelectorAll("[data-contador]").forEach((el) => {
        el.innerHTML = `<b>${s.altas}</b> personas ya dentro`;
      });
    })
    .catch(() => {});

  const html = (boton, hecho) => `
<form class="alta" novalidate>
  <div class="alta-f">
    <span class="alta-l">Soy</span>
    <div class="alta-seg" role="radiogroup" aria-label="Soy">
      <input type="radio" name="rol" id="_r1" value="profesional" checked><label for="_r1">Profesional</label>
      <input type="radio" name="rol" id="_r2" value="local"><label for="_r2">Tengo un local</label>
      <input type="radio" name="rol" id="_r3" value="eventos"><label for="_r3">Organizo eventos</label>
    </div>
  </div>
  <div class="alta-row">
    <label class="alta-f"><span class="alta-l">Nombre</span><input type="text" name="nombre" autocomplete="given-name" required maxlength="80"></label>
    <label class="alta-f"><span class="alta-l">Email</span><input type="email" name="email" autocomplete="email" inputmode="email" required maxlength="200"></label>
  </div>
  <label class="alta-f"><span class="alta-l">Ciudad <i>(opcional)</i></span><input type="text" name="ciudad" autocomplete="address-level2" placeholder="Madrid" maxlength="80"></label>
  <label class="alta-f"><span class="alta-l" data-l-busca>¿Qué buscas ahora?</span><textarea name="busca" maxlength="500" placeholder="Pasar de consultoría a producto en una fintech de Madrid"></textarea></label>
  <label class="alta-f" data-solo-pro><span class="alta-l">¿Qué puedes ofrecer?</span><textarea name="ofrece" maxlength="500" placeholder="Te cuento cómo monté dos equipos de datos desde cero"></textarea></label>
  <div class="alta-f" data-solo-pro>
    <span class="alta-l">¿Pagarías 9 €/mes por más propuestas y prioridad?</span>
    <div class="alta-seg" role="radiogroup" aria-label="¿Pagarías 9 € al mes?">
      <input type="radio" name="pro" id="_p1" value="si"><label for="_p1">Sí</label>
      <input type="radio" name="pro" id="_p2" value="quiza"><label for="_p2">Quizá</label>
      <input type="radio" name="pro" id="_p3" value="no"><label for="_p3">No</label>
    </div>
  </div>
  <input class="alta-hp" type="text" name="web" tabindex="-1" autocomplete="off" aria-hidden="true">
  <label class="alta-check"><input type="checkbox" name="acepto" required><span>Acepto que guardéis estos datos para darme de alta en la beta y escribirme sobre ella. Puedo pedir que los borréis cuando quiera.</span></label>
  <p class="alta-msg" role="status"></p>
  <button class="alta-btn" type="submit">${boton}</button>
</form>
<div class="alta-hecho" hidden tabindex="-1">${hecho}</div>`;

  const copyBusca = {
    profesional: "¿Qué buscas ahora?",
    local: "Cuéntanos de tu local (nombre, zona, horario)",
    eventos: "¿Qué eventos organizas?",
  };

  document.querySelectorAll("[data-alta]").forEach((slot) => {
    const boton = slot.dataset.boton || "Quiero entrar";
    const hecho =
      slot.querySelector("template")?.innerHTML ||
      "<h3>Ya estás dentro.</h3><p>Te escribimos en cuanto tengas tu primera propuesta.</p>";
    slot.innerHTML = html(boton, hecho);
    const form = slot.querySelector("form");
    const msg = slot.querySelector(".alta-msg");
    const done = slot.querySelector(".alta-hecho");

    form.addEventListener("change", (e) => {
      if (e.target.name !== "rol") return;
      form.querySelector("[data-l-busca]").textContent = copyBusca[e.target.value];
      form.querySelectorAll("[data-solo-pro]").forEach((el) => (el.hidden = e.target.value !== "profesional"));
    });

    form.addEventListener("submit", async (e) => {
      e.preventDefault();
      const body = Object.fromEntries(new FormData(form));
      body.acepto = form.acepto.checked;
      body.origen = origen;
      if (body.rol !== "profesional") {
        delete body.pro;
        delete body.ofrece;
      }
      const error = (t, el) => {
        msg.className = "alta-msg err";
        msg.textContent = t;
        el?.focus();
      };
      if (!String(body.nombre).trim()) return error("Falta tu nombre.", form.nombre);
      if (!body.email || !form.email.checkValidity()) return error("Revisa el email.", form.email);
      if (!body.acepto) return error("Marca la casilla de consentimiento para continuar.");

      const btn = form.querySelector("button");
      btn.disabled = true;
      msg.className = "alta-msg";
      msg.textContent = "Enviando…";
      try {
        const r = await fetch("/api/alta", {
          method: "POST",
          headers: { "content-type": "application/json" },
          body: JSON.stringify(body),
        });
        const res = await r.json().catch(() => ({}));
        if (!r.ok || !res.ok) throw new Error(res.error || "No se ha podido enviar.");
        form.hidden = true;
        done.hidden = false;
        done.focus({ preventScroll: true });
        slot.dispatchEvent(new CustomEvent("alta:hecha", { bubbles: true, detail: { nombre: body.nombre } }));
      } catch (err) {
        error(err.message + " Prueba otra vez.");
        btn.disabled = false;
      }
    });
  });
})();
