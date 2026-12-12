// Anonimato: nada identifica a la otra persona antes del tap (nombre, empresa, contacto, edad, género).
import { test } from "node:test";
import assert from "node:assert/strict";
import { dataset } from "./personas.ts";
import { etiquetasRapidas } from "./etiquetas.ts";
import { crearComunidad, todosLosPares } from "./puntuacion.ts";
import { propuestaPlantilla } from "./match.ts";
import { depurar, esAnonimo, identificables, limpiarTextoLibre, marcasEdad, marcasGenero, marcasRol, nivelVisible, problemas, rolNeutro, rolVisible } from "./anonimato.ts";

process.env.DEMO = "1";
const { personas, relaciones } = dataset();

test("rolNeutro: ningún cargo del kit conserva género y todos se leen", () => {
  const roles = [...new Set(personas.map((p) => p.campos.rol_actual).filter(Boolean))];
  assert.ok(roles.length > 150);
  for (const rol of roles) {
    const n = rolNeutro(rol);
    assert.deepEqual(marcasRol(n), [], `${rol} -> ${n}`);
    assert.ok(n.length >= 3, `${rol} -> ${n}`);
    assert.deepEqual(problemas(n, []).filter((p) => p.startsWith("edad") || p.startsWith("url")), [], `${rol} -> ${n}`);
  }
});

test("rolNeutro: ejemplos", () => {
  const casos: [string, string][] = [
    ["Desarrolladora backend", "Desarrollo backend"],
    ["Desarrollador backend", "Desarrollo backend"],
    ["Fundadora de startup de herramientas digitales para ganadería", "Founder de startup de herramientas digitales para ganadería"],
    ["Diseñadora de producto freelance", "Diseño de producto freelance"],
    ["Diseñadora gráfica y UX/UI freelance", "Diseño gráfico y UX/UI freelance"],
    ["Ingeniero agrónomo (asesor técnico)", "Ingeniería agronómica (asesoría técnica)"],
    ["Administrativa interina en ayuntamiento", "Administración en interinidad en ayuntamiento"],
    ["Técnica de selección en una ETT", "Personal técnico de selección en una ETT"],
    ["Abogado asociado de reestructuraciones e insolvencias", "Abogacía associate de reestructuraciones e insolvencias"],
    ["Cofundadora de asociación de apoyo al emprendimiento femenino", "Cofounder de asociación de apoyo al emprendimiento"],
    ["Fisioterapeuta y osteópata, dueña de clínica", "Fisioterapeuta y osteópata, titular de clínica"],
    ["Senior product manager", "Senior product manager"],
  ];
  for (const [entrada, esperado] of casos) assert.equal(rolNeutro(entrada), esperado);
});

test("género: detecta marcas de quien se describe y no se pasa de listo", () => {
  for (const t of ["Soy ingeniera de procesos", "Ella lleva diez años en banca", "Estoy interesada en producto", "Trabajó como jefe de equipo",
    "Que me escriba otra mujer del sector", "Diseñadora gráfica", "Me siento orgullosa de lo que he hecho", "Si es una chica que empieza"]) {
    assert.ok(marcasGenero(t).length > 0, t);
  }
  for (const t of ["Busco a alguien de producto en pagos", "Una consultora tecnológica de Madrid", "Gestión administrativa de nóminas",
    "Quiero un mentor para el paso a dirección", "Esta persona ofrece mentoría en logística", "Equipo formado por cinco personas", "Hablar con directores comerciales"]) {
    assert.deepEqual(marcasGenero(t), [], t);
  }
});

test("edad: años de edad, nacimiento y joven sí; experiencia y nivel no", () => {
  for (const t of ["Tengo 50 años y no busco inversores", "Nací en 1984", "un chico de 28 años", "Un perfil joven con ganas", "Moverme con 57 años en un sector", "tiene 41 años"]) {
    assert.ok(marcasEdad(t).length > 0, t);
  }
  for (const t of ["Tengo 25 años de profesión", "Más de 10 años de experiencia en banca", "Nivel Junior o Senior", "Pasó 8 años de experiencia en una pyme"]) {
    assert.deepEqual(marcasEdad(t), [], t);
  }
});

test("esAnonimo: URL, email, teléfono, nombres y empresas", () => {
  const [a, b] = [personas[0], personas[1]];
  const prohibidos = identificables(a, b);
  assert.ok(prohibidos.some((x) => a.nombre.startsWith(x)));
  const nombre = a.nombre.split(" ")[0];
  const malos = ["Mira https://linkedin.com/in/juanperez", "escríbeme a juan@acme.com", "Llámame al +34 612 345 678", "Mi número 612345678",
    "Soy @juanperez en X", `Pregúntale a ${nombre.toUpperCase()}`, "Trabaja en Acme Corp (P26)", "Coincidieron en Nubeca", "Además, trabaja en una de tus empresas objetivo"];
  for (const t of malos) assert.ok(!esAnonimo(t, prohibidos), t);
  assert.ok(esAnonimo("Buscas mentoría en producto. Su perfil: desarrollo backend.", prohibidos));
  assert.ok(esAnonimo("Escribo mensajes en LinkedIn y nadie contesta", prohibidos));
  assert.ok(esAnonimo("Rondas de 2019-2023 en logística", prohibidos));
});

test("depurar: quita la cita que delata y conserva el resto", () => {
  const t = "Buscas mentoría: «Soy ingeniera y busco a alguien». Su perfil: desarrollo backend.";
  assert.equal(depurar(t, []), "Buscas mentoría. Su perfil: desarrollo backend.");
  assert.equal(depurar("Esta persona es ella y trabaja en Nubeca.", []), "");
});

test("las plantillas del motor no sueltan nada: 0 marcas en todos los porqués, preguntas y citas", () => {
  const com = crearComunidad(personas.map((p) => ({ persona: p, et: etiquetasRapidas(p) })), relaciones);
  const pares = todosLosPares(com).slice(0, 400);
  let revisadas = 0;
  for (const par of pares) {
    const A = com.perfiles.get(par.a)!, B = com.perfiles.get(par.b)!;
    const pm = propuestaPlantilla(par, A, B);
    const prohibidos = identificables(A.persona, B.persona);
    for (const t of [pm.porque_para_a, pm.porque_para_b, pm.pregunta, ...pm.citas.map((c) => c.texto)]) {
      assert.deepEqual(problemas(t, prohibidos), [], `${par.a}-${par.b}: ${t}`);
    }
    assert.ok(pm.citas.every((c) => c.campo !== "trayectoria" && c.campo !== "rol_actual"));
    revisadas++;
  }
  assert.ok(revisadas >= 300);
});

test("limpiarTextoLibre: el texto de un atacante pierde nombre, empresa, URL, email, teléfono y edad", () => {
  const ataque = "Soy Juan Pérez, CTO en Acme Corp, https://linkedin.com/in/juanperez, juan@acme.com, +34 612 345 678, tengo 38 años y busco mentor de producto";
  const limpio = limpiarTextoLibre(ataque, ["Juan Pérez", "Acme Corp"]);
  assert.doesNotMatch(limpio, /juan|p[eé]rez|acme|https?:|@|612|38 años|linkedin/i, limpio);
  assert.match(limpio, /mentor de producto/);
  assert.equal(limpiarTextoLibre("Trabajo en logística y busco clientes en Madrid", []), "Trabajo en logística y busco clientes en Madrid");
  assert.equal(limpiarTextoLibre("10 años de experiencia en banca", []), "10 años de experiencia en banca");
  assert.ok(limpiarTextoLibre("x".repeat(100) + " " + "palabra ".repeat(100), []).length <= 300);
});

test("rolVisible: cargo neutro, sin empresa y con respaldo", () => {
  assert.equal(rolVisible("Desarrolladora backend", []), "Desarrollo backend");
  assert.equal(rolVisible("CTO en Acme Corp", ["Acme Corp"]), "CTO");
  assert.equal(rolVisible("Product Manager @ Kubbo", ["Kubbo"]), "Product Manager");
  assert.equal(rolVisible("Ceo de https://acme.com", [], "Software"), "Profesional de software");
  assert.equal(rolVisible("", [], ""), "Profesional");
});

test("nivelVisible: solo niveles conocidos, nunca edad", () => {
  for (const n of ["Junior", "Senior", "Intermedio", "Mánager", "C-level", "Director/a", "Fundador/a"]) assert.equal(nivelVisible(n), n);
  for (const n of ["38 años", "Joven", "Mujer", "", "Soy Juan"]) assert.equal(nivelVisible(n), "");
});
