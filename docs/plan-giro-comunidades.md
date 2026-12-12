---
fecha: 2026-12-12
tags: [plan, hackathon-nova, estado/activo]
proyecto: Kith (Claude x Nova)
spec: docs/giro-comunidades.md
status: EN EJECUCIÓN
---

# Kith para comunidades: plan de implementación

**Goal:** que el domingo a las 15:30 la demo enseñe a un miembro de una comunidad recibiendo propuestas solo de su comunidad y, 24 h después de un café, las presentaciones de su red.

**Architecture:** la comunidad es una etiqueta del usuario (`comunidades` en SQLite) que filtra el emparejamiento en tres sitios: preselección del motor real, stub del modo demo y una última comprobación en el servidor. Las presentaciones son una función pura en `server/agents/` sin dependencias ni Claude (funciona en `DEMO=1`), y un módulo nuevo `server/api/presentaciones.ts` con sus estados y rutas, para no engordar `app.ts` (627 líneas). La app iOS añade tipos, llamadas, su versión en `DemoService` (demo sin red) y las pantallas.

**Tech Stack:** el del repo. Node 26 + TypeScript sin compilar, `node:http` + `node:sqlite`, tests con `node --test`. App SwiftUI con `KithTests`. Nada nuevo.

**Issues:** madre #55 · #58 #59 #60 #61 #62 #63 #64 #65 #66 · #41 #42 #35

**Calendario:**

| Cuándo | Qué |
|---|---|
| Sáb 12, hasta las 22:00 | Fases 0, 1 y 2 (contrato, comunidad, datos de demo y motor de presentaciones) |
| Dom 13, hasta las 10:00 | Fases 3 y 4 (servidor y app de presentaciones, alta con correo) |
| Dom 13, 10:00 a 12:30 | Fases 5 a 7 solo si sobra tiempo (seguridad, puesto oculto, eventos) |
| Dom 13, 12:30 | Congelado. Ensayo con dos iPhone y build nueva a TestFlight |
| Dom 13, 15:30 | Entrega |

**Reparto:** cada tarea lleva su issue y su parte. Quién coge cada una se dice en el tablón (#1) antes de empezar. Ramas `<issue>-<slug>`, PR con `Closes #N`.

---

## File Structure

```
shared/api.md                                  # v1.3: comunidad, presentaciones, registro
server/api/
  db.ts                                        # columnas comunidades, tablas presentaciones, registros, bloqueos
  comunidades.ts                    (nuevo)    # comunidades de un usuario, compartenComunidad()
  presentaciones.ts                 (nuevo)    # generar a las 24 h, estados, vistas por papel, rutas
  app.ts                                       # filtro de comunidad, comunidad en las vistas, montar rutas nuevas
  motor-stub.ts                                # filtro de comunidad en el stub
  comunidades.test.ts               (nuevo)
  presentaciones.test.ts            (nuevo)
  api.test.ts                                  # casos nuevos de alta, demo y puesto oculto
server/agents/
  personas.ts                                  # Persona.comunidades?
  preseleccion.ts                              # solo candidatos con comunidad común
  presentaciones.ts                 (nuevo)    # sugerirPresentaciones(): función pura, sin Claude
  presentaciones.test.ts            (nuevo)
  trio-demo.ts                      (nuevo)    # elige la pareja y la red de la demo
server/data/demo/red-sembrada.json  (nuevo)    # Mi red de demo, sacada de relaciones.json
ios/Kith/
  Model/Models.swift                           # comunidad, Presentacion
  Services/APIClient.swift, KithService.swift, DemoService.swift
  Views/Proposals/ProposalCard.swift           # etiqueta de comunidad
  Views/Network/NetworkView.swift              # comunidad y presentaciones de cada encuentro
  Views/Me/MeView.swift                        # comunidades y botón oculto "adelantar 24 h"
  Views/Red/PresentacionCard.swift  (nuevo)    # tarjetas de Ana, Bruno y Carla
  Views/Onboarding/WelcomeView.swift           # demo arriba, Apple abajo
  Views/Onboarding/DatosFinalesView.swift (nuevo)  # nombre y correo
ios/KithTests/KithTests.swift
```

---

## Fase 0: Contrato

### Task 1: Contrato v1.3 en `shared/api.md` (#58, #61, #63)

**Files:**
- Modify: `shared/api.md`

- [ ] **Step 1:** Avisar en el tablón de que se toca `shared/` y qué cambia.
- [ ] **Step 2:** Tipos nuevos o cambiados:
  - `Usuario.comunidades: string[]`
  - `Propuesta.comunidad: string`
  - `Conexion.comunidad?: string`
  - `Presentacion = { id, conexion_id, papel: "presentas" | "te_presentan" | "recibes", estado: "sugerida" | "propuesta" | "aceptada" | "rechazada", porque, otra?: PersonaRevelada, con_cafe: boolean, quedada_id? }`. Papeles: `presentas` = Ana (tiene el contacto), `recibes` = Bruno (a quien le interesa), `te_presentan` = Carla (la presentada). `otra` va en `presentas` (Ana ve a Carla) y en `te_presentan` (Carla ve a Bruno, para decidir); en `recibes` (Bruno) solo cuando `estado = aceptada`.
- [ ] **Step 3:** Endpoints nuevos:
  - `GET /api/presentaciones`
  - `POST /api/presentaciones/:id/presentar { con_cafe }`
  - `POST /api/presentaciones/:id/responder { acepta }`
  - `POST /api/demo/adelantar { conexion_id? }`
  - `POST /api/registro { nombre, email }`
  - `GET /api/stats`
  - `POST /api/alta` acepta `comunidad?`.
- [ ] **Step 4:** Commit: `docs(api): contrato v1.3 con comunidades y presentaciones`

---

## Fase 1: Comunidad (#58, #59)

### Task 2: Columna de comunidades y siembra (#58, #65)

**Files:**
- Create: `server/api/comunidades.ts`, `server/api/comunidades.test.ts`
- Modify: `server/api/db.ts`

- [ ] **Step 1:** Test que falla: al abrir la BD, todas las personas del kit tienen `nova`; las 40 del evento E001 tienen además `claude-community-madrid`; `compartenComunidad("R001", "U…solo-ccm")` es `false`.
- [ ] **Step 2:** `node --test server/api/comunidades.test.ts`, debe FALLAR.
- [ ] **Step 3:** `ALTER TABLE usuarios ADD COLUMN comunidades TEXT NOT NULL DEFAULT '["nova"]'` con el mismo patrón try/catch de `db.ts`. La siembra marca a los asistentes del kit. `comunidades.ts` exporta `comunidadesDe(db, id)` y `compartenComunidad(db, a, b)`.
- [ ] **Step 4:** Test, debe PASAR. Pasar también `npm test` entero.
- [ ] **Step 5:** Commit: `feat(comunidad): comunidades en el usuario y siembra Nova y Claude Community Madrid`

### Task 3: El alta entra en una comunidad (#58)

**Files:**
- Modify: `server/api/app.ts` (ruta `/api/alta`), `server/api/api.test.ts`

- [ ] **Step 1:** Test que falla:
  - `POST /api/alta` sin `comunidad` guarda `["claude-community-madrid"]`.
  - Con `comunidad: "nova"`, guarda `["nova"]`.
  - Una comunidad desconocida da 400.
- [ ] **Step 2:** Run, debe FALLAR.
- [ ] **Step 3:** Implementar con una lista cerrada de comunidades válidas en `comunidades.ts`.
- [ ] **Step 4:** Run, debe PASAR.
- [ ] **Step 5:** Commit: `feat(alta): el alta entra en una comunidad`

### Task 4: Propuestas solo dentro de tu comunidad (#58)

**Files:**
- Modify: `server/agents/personas.ts`, `server/agents/preseleccion.ts`, `server/agents/motor.test.ts`, `server/api/motor-stub.ts`, `server/api/app.ts` (`fuente`, `asegurarSemana`, sala del evento, `agitar`)

- [ ] **Step 1:** Test que falla en el motor: `preseleccionar` con `quien.comunidades = ["ccm"]` nunca devuelve a alguien con solo `["nova"]`. Si `comunidades` no viene, se comporta como hoy.
- [ ] **Step 2:** Test que falla en el servidor: un usuario solo de `claude-community-madrid` no recibe ninguna propuesta de una persona solo de `nova`, ni con el motor real ni con el stub (`DEMO=1`).
- [ ] **Step 3:** Run los dos, deben FALLAR.
- [ ] **Step 4:** `Persona.comunidades?: string[]`. La `fuente` del servidor las rellena. Filtro en `preseleccionar` y en el stub. Última comprobación en el servidor con `compartenComunidad` antes de `insertarPropuesta`.
- [ ] **Step 5:** Run, deben PASAR. Correr también `npm test` y los tests de `server/agents`.
- [ ] **Step 6:** Commit: `feat(motor): propuestas solo entre gente de la misma comunidad`

### Task 5: La comunidad sale en propuestas, conexiones y usuario (#58)

**Files:**
- Modify: `server/api/app.ts` (`verPropuesta`, `verConexion`, `verUsuario`), `server/api/api.test.ts`

- [ ] **Step 1:** Test que falla:
  - `GET /api/propuestas` trae `comunidad` en cada propuesta: la primera en común, con `claude-community-madrid` por delante de `nova` si comparten las dos.
  - `GET /api/red` trae `comunidad`.
  - `GET /api/yo` trae `comunidades`.
- [ ] **Step 2:** Run, debe FALLAR.
- [ ] **Step 3:** Implementar. El nombre visible ("Nova", "Claude Community Madrid") sale de `comunidades.ts`.
- [ ] **Step 4:** Run, debe PASAR.
- [ ] **Step 5:** Commit: `feat(api): comunidad en propuestas, conexiones y usuario`

### Task 6: Etiqueta de comunidad en la app (#59)

**Files:**
- Modify: `ios/Kith/Model/Models.swift`, `ios/Kith/Services/DemoService.swift`, `ios/Kith/Views/Proposals/ProposalCard.swift`, `ios/Kith/Views/Network/NetworkView.swift`, `ios/Kith/Views/Me/MeView.swift`
- Test: `ios/KithTests/KithTests.swift`

- [ ] **Step 1:** Test que falla: un JSON de propuesta con `comunidad` se decodifica, y uno sin `comunidad` también (opcional, para no romper con un servidor viejo).
- [ ] **Step 2:** Run `xcodebuild test`, debe FALLAR.
- [ ] **Step 3:** Añadir `comunidad: String?` y `comunidades: [String]`. Datos de `DemoService` con comunidad.
- [ ] **Step 4:** Run, debe PASAR.
- [ ] **Step 5:** Vistas:
  - En `ProposalCard`, una etiqueta pequeña con la comunidad junto a la frase del porqué.
  - En `NetworkView`, la comunidad de cada conexión.
  - En `MeView`, "Tus comunidades".
- [ ] **Step 6:** Verlo en el simulador con el servidor en `DEMO=1` y sin red (`DemoService`). Captura de cada pantalla.
- [ ] **Step 7:** Commit: `feat(ios): etiqueta de comunidad en propuestas, Mi red y Yo`

---

## Fase 2: Datos de demo y motor de presentaciones (#65, #60)

### Task 7: Mi red sembrada y trío de demo (#65)

**Files:**
- Create: `server/agents/trio-demo.ts`, `server/data/demo/red-sembrada.json`
- Modify: `server/api/db.ts` (siembra de conexiones en `DEMO=1`), `server/api/api.test.ts`

- [ ] **Step 1:** `trio-demo.ts` lee `relaciones.json` (415 relaciones) y se queda con las que no son "Contacto online sin trato". Esas pasan a ser encuentros verificados de demo (`origen: "encuentro"`, `donde: "Comunidad Nova"`, `cuando` hace entre 2 y 8 semanas).
- [ ] **Step 2:** Para la persona de demo `R007` (7 relaciones), busca la pareja X con la que, al quedar, salen presentaciones buenas en los dos sentidos: R007 presenta a alguien a X, y X tiene a alguien para R007. Escribe `red-sembrada.json` con las conexiones, la pareja y las presentaciones esperadas.
- [ ] **Step 3:** Test que falla: con `DEMO=1`, `GET /api/red` de R007 devuelve al menos 3 conexiones.
- [ ] **Step 4:** Run, debe FALLAR. Sembrar desde `red-sembrada.json` solo en `DEMO=1`. Run, debe PASAR.
- [ ] **Step 5:** Apuntar la pareja y el trío en el guion de la demo (#27).
- [ ] **Step 6:** Commit: `feat(demo): Mi red sembrada y trío de demo para presentaciones`

### Task 8: `sugerirPresentaciones()` (#60)

**Files:**
- Create: `server/agents/presentaciones.ts`, `server/agents/presentaciones.test.ts`

Firma: `sugerirPresentaciones({ a, b, personas, redDe, bloqueados }) → Sugerencia[]`, con `Sugerencia = { presenta, a_quien, presentado, puntos, porque, cita: { campo, texto } }`.

- [ ] **Step 1:** Tests que fallan:
  - (1) Devuelve como máximo 2.
  - (2) Si nadie de las dos redes supera el umbral, devuelve `[]`.
  - (3) Nunca sugiere a alguien que ya está en la red del otro, ni al propio a o b, ni a un bloqueado.
  - (4) Cada `cita.texto` aparece literal en `cita.campo` del presentado.
  - (5) Busca en los dos sentidos: la red de a para b y la de b para a.
- [ ] **Step 2:** `node --test server/agents/presentaciones.test.ts`, debe FALLAR.
- [ ] **Step 3:** Implementar reutilizando `palabras()` de `preseleccion.ts` (exportarla). Se cruza lo que busca el que recibe (p09 y p11) con lo que ofrece el candidato (p22, rol y trayectoria), más empresas objetivo P26. El porqué sale de plantilla, con la cita literal: "Ofrece {cita} y {quien} busca {lo que busca}". Sin Claude, para que funcione en `DEMO=1`.
- [ ] **Step 4:** Run, debe PASAR.
- [ ] **Step 5:** Comprobar con el trío de la Task 7 que la sugerencia se entiende y es creíble. Si no, ajustar el umbral.
- [ ] **Step 6:** Commit: `feat(motor): presentaciones de tu red sin IA, con cita verificada`

---

## Fase 3: Servidor de presentaciones (#61)

### Task 9: Generar a las 24 h (#61)

**Files:**
- Create: `server/api/presentaciones.ts`, `server/api/presentaciones.test.ts`
- Modify: `server/api/db.ts` (tabla `presentaciones`), `server/api/app.ts` (montar el módulo)

Tabla `presentaciones (id, conexion_id, presenta, a_quien, presentado, porque, cita, estado, con_cafe, quedada_id, creada)`.

- [ ] **Step 1:** Test que falla, con el reloj inyectado (`o.ahora`):
  - A las 23 h de una conexión, `GET /api/presentaciones` devuelve `[]`.
  - A las 24 h genera las sugerencias una sola vez (si se llama dos veces, no se duplican).
- [ ] **Step 2:** Run, debe FALLAR.
- [ ] **Step 3:** Generación perezosa al pedir `GET /api/presentaciones`: por cada conexión mía con más de 24 h y sin generar, llama a `sugerirPresentaciones` con `redDe` sacado de la tabla `conexiones`.
- [ ] **Step 4:** Run, debe PASAR.
- [ ] **Step 5:** Commit: `feat(presentaciones): generar las sugerencias 24 h después del café`

### Task 10: Lo que ve cada uno y el permiso del presentado (#61)

**Files:**
- Modify: `server/api/presentaciones.ts`, `server/api/presentaciones.test.ts`

- [ ] **Step 1:** Tests que fallan:
  - Ana (`presentas`, tiene el contacto) ve a Carla con nombre, foto y porqué.
  - Bruno (`recibes`) ve el porqué y **ningún dato de Carla**: se comprueba que su nombre no aparece en todo el JSON.
  - Carla no ve nada hasta que Ana presenta.
  - `presentar` → Carla ve "Ana te quiere presentar a Bruno".
  - Carla `responder { acepta: false }` → Bruno sigue sin ver su nombre, nunca.
  - `acepta: true` → Bruno ve a Carla (`otra`).
  - Solo Ana puede presentar y solo Carla puede responder; cualquier otro recibe 403.
- [ ] **Step 2:** Run, debe FALLAR.
- [ ] **Step 3:** Implementar las vistas por papel y las dos rutas.
- [ ] **Step 4:** Run, debe PASAR.
- [ ] **Step 5:** Commit: `feat(presentaciones): vistas por papel y sí obligatorio del presentado`

### Task 11: Quedada directa sin algoritmo (#61)

**Files:**
- Modify: `server/api/presentaciones.ts`, `server/api/app.ts` (exponer `crearQuedada` y `kithPropone` al módulo), `server/api/presentaciones.test.ts`

- [ ] **Step 1:** Tests que fallan:
  - `presentar { con_cafe: true }` y Carla acepta → se crea una quedada entre Bruno y Carla, propuesta por Kith, con `a_ciegas: false` (los dos ven a quién van a ver).
  - No cuenta en las 3 propuestas semanales.
  - Al hacer tap crea una conexión con `origen: "presentacion"`.
- [ ] **Step 2:** Run, debe FALLAR.
- [ ] **Step 3:** Implementar reutilizando `crearQuedada` y `kithPropone`. Añadir `a_ciegas` a `verQuedada` (por defecto `true`).
- [ ] **Step 4:** Run, debe PASAR.
- [ ] **Step 5:** Commit: `feat(presentaciones): café directo entre los dos sin pasar por el algoritmo`

### Task 12: Adelantar 24 h en la demo (#61, #62)

**Files:**
- Modify: `server/api/presentaciones.ts`, `server/api/presentaciones.test.ts`

- [ ] **Step 1:** Test que falla:
  - Con `DEMO=1` (o `ATAJOS_DEMO=1`), `POST /api/demo/adelantar` retrasa 24 h la última conexión del usuario, y `GET /api/presentaciones` ya trae sugerencias.
  - Sin esa configuración, la ruta da 404.
- [ ] **Step 2:** Run, debe FALLAR.
- [ ] **Step 3:** Implementar. Run, debe PASAR.
- [ ] **Step 4:** Recorrido completo con curl (adelantar → presentar → aceptar → quedada directa) y pegar la salida en la PR.
- [ ] **Step 5:** Commit: `feat(demo): adelantar 24 h para enseñar las presentaciones`

---

## Fase 4: App de presentaciones y alta (#62, #63)

### Task 13: Tipos, llamadas y demo sin red (#62)

**Files:**
- Modify: `ios/Kith/Model/Models.swift`, `ios/Kith/Services/KithService.swift`, `ios/Kith/Services/APIClient.swift`, `ios/Kith/Services/DemoService.swift`
- Test: `ios/KithTests/KithTests.swift`

- [ ] **Step 1:** Tests que fallan:
  - `Presentacion` se decodifica en los tres papeles.
  - `DemoService` recorre adelantar → presentar → aceptar y Bruno solo ve a Carla al final.
- [ ] **Step 2:** Run, debe FALLAR.
- [ ] **Step 3:** Implementar en el protocolo, en `APIClient` y en `DemoService` (mismo trío que `red-sembrada.json`).
- [ ] **Step 4:** Run, debe PASAR.
- [ ] **Step 5:** Commit: `feat(ios): presentaciones en el modelo, la API y la demo sin red`

### Task 14: Pantallas de presentaciones (#62)

**Files:**
- Create: `ios/Kith/Views/Red/PresentacionCard.swift`
- Modify: `ios/Kith/Views/Network/NetworkView.swift`, `ios/Kith/Views/Proposals/ProposalsView.swift` (destacado en Inicio), `ios/Kith/Views/Me/MeView.swift`

- [ ] **Step 1:** Ana (`presentas`): "En tu red está Carla. Le puede interesar a Bruno", con foto, porqué, **Presentar** y **Proponer un café entre los dos**.
- [ ] **Step 2:** Bruno (`recibes`): "Ana conoce a alguien que te puede interesar", el porqué y **Pedírselo a Ana**. Cuando Carla acepta, la tarjeta pasa a enseñar a Carla.
- [ ] **Step 3:** Carla (`te_presentan`): "Ana te quiere presentar a Bruno", con **Aceptar** y **Pasar**.
- [ ] **Step 4:** Dónde aparecen: dentro de la ficha del encuentro en Mi red, y una tarjeta destacada en Inicio cuando hay alguna nueva.
- [ ] **Step 5:** Botón oculto en Yo (con pulsación larga sobre la versión, solo con demo activo): "Adelantar 24 h".
- [ ] **Step 6:** Probar en simulador sin red y con el servidor en `DEMO=1`. Capturas de los tres papeles.
- [ ] **Step 7:** Commit: `feat(ios): pantallas de presentaciones de tu red`

### Task 15: Nombre y correo al final del alta de demo (#63)

**Files:**
- Modify: `server/api/db.ts` (tabla `registros (email, nombre, comunidad, usuario, en)`), `server/api/app.ts`, `server/api/api.test.ts`

- [ ] **Step 1:** Tests que fallan:
  - `POST /api/registro` sin nombre o con un correo no válido da 400.
  - Con datos válidos lo guarda.
  - `GET /api/stats` devuelve `{ altas }` por comunidad.
- [ ] **Step 2:** Run, debe FALLAR.
- [ ] **Step 3:** Implementar.
- [ ] **Step 4:** Run, debe PASAR.
- [ ] **Step 5:** Commit: `feat(alta): registro de nombre y correo y contador de altas`

### Task 16: Bienvenida y pantalla final del alta (#63)

**Files:**
- Create: `ios/Kith/Views/Onboarding/DatosFinalesView.swift`
- Modify: `ios/Kith/Views/Onboarding/WelcomeView.swift`, `ios/Kith/Services/AppModel.swift` (paso del alta)

- [ ] **Step 1:** En `WelcomeView`, "Entrar como persona de demo" pasa arriba con estilo primario. `SignInWithAppleButton` queda debajo, más pequeño, con estilo secundario.
- [ ] **Step 2:** `DatosFinalesView` va al final del alta de demo: nombre y correo obligatorios, el botón se activa solo con un correo válido y llama a `/api/registro` (en `DemoService`, se guarda en local).
- [ ] **Step 3:** Test que falla: la validación del correo (`a@b.co` sí, `a@b` no).
- [ ] **Step 4:** Run, debe FALLAR. Implementar. Run, debe PASAR.
- [ ] **Step 5:** Probar el alta entera en el simulador. Comprobar que no se puede terminar sin correo.
- [ ] **Step 6:** Commit: `feat(ios): demo por delante de Apple y nombre y correo al final del alta`

---

## Fase 5: Seguridad (#41, #42), solo si sobra tiempo

### Task 17: Bloquear y denunciar (#41)

**Files:**
- Modify: `server/api/db.ts` (tablas `bloqueos`, `denuncias`), `server/api/app.ts`, `server/api/presentaciones.ts`, `server/api/api.test.ts`

- [ ] **Step 1:** Tests que fallan:
  - Tras bloquear, ni el motor, ni la sala, ni el agitar, ni las presentaciones vuelven a juntar a esas dos personas, en los dos sentidos.
  - Una denuncia pausa las propuestas de la persona denunciada.
- [ ] **Step 2:** Run, debe FALLAR. Implementar. Run, debe PASAR.
- [ ] **Step 3:** En la app, "Denunciar" (3 motivos) y "No volver a coincidir" en la valoración de Mi red.
- [ ] **Step 4:** Commit: `feat(seguridad): bloquear y denunciar tras una cita`

### Task 18: Los que no se presentan (#42)

**Files:**
- Modify: `server/api/app.ts`, `server/api/api.test.ts`

- [ ] **Step 1:** Test que falla: una quedada confirmada sin "he llegado" 1 h después de su hora cuenta como ausencia; con 2 ausencias, la persona no recibe propuestas durante 14 días.
- [ ] **Step 2:** Run, debe FALLAR. Implementar con el reloj inyectado. Run, debe PASAR.
- [ ] **Step 3:** Commit: `feat(seguridad): pausa de propuestas tras 2 ausencias`

---

## Fase 6: Puesto oculto antes del café (#64), solo si sobra tiempo

### Task 19: Ninguna respuesta anterior al tap lleva el puesto

**Files:**
- Modify: `server/api/app.ts` (`ficha`), `shared/api.md` (`Ficha`), `server/api/api.test.ts`, vistas de la app que lean `rol` o `nivel`

- [ ] **Step 1:** Test que falla: `GET /api/propuestas`, `/api/quedadas` y `/api/eventos/:id/sala` no contienen el `puesto`, la `empresa` ni el `nivel` de la otra persona. `GET /api/red` sí los trae.
- [ ] **Step 2:** Run, debe FALLAR.
- [ ] **Step 3:** `Ficha` se queda en `{ comunidad, ciudad, distancia_km? }`. Avisar en el tablón (cambio de contrato) y comprobar que la app no se rompe. Tras la PR #50 la tarjeta ya solo enseña la frase.
- [ ] **Step 4:** Run, debe PASAR.
- [ ] **Step 5:** Commit: `fix(privacidad): el puesto no sale antes del café`

---

## Fase 7: Eventos (#66, #35), stretch

### Task 20: Aviso antes del evento y 3 en la sala

- [ ] **Step 1:** El evento E001 pertenece a `claude-community-madrid`. `/api/eventos/:id/sala` solo propone gente de la comunidad del evento, con un máximo de 3 (una nueva cuando cierras una). Test.
- [ ] **Step 2:** En la app, una notificación local al abrir la app el día del evento: "En el evento de hoy hay 3 personas para ti".
- [ ] **Step 3:** Commit: `feat(eventos): 3 personas para ti en el evento de tu comunidad`

---

## Fase 8: Validación final (dom 12:30)

### Task 21: Verificación de punta a punta

- [ ] `npm test` en verde y tests de `server/agents` en verde.
- [ ] `xcodebuild test` en verde.
- [ ] Ensayo con dos iPhone siguiendo el guion:
  1. Alta de demo con correo.
  2. Propuestas con la etiqueta de comunidad.
  3. Quedada, flecha y juntar los móviles.
  4. Adelantar 24 h.
  5. Presentación en los tres papeles.
  6. Café directo.
- [ ] El mismo ensayo con un solo iPhone sin red (`DemoService`), como plan B.
- [ ] Build nueva a TestFlight: **subir `CFBundleVersion`** (el `Info.plist` lo fija a 1 y la build 1 ya está subida).
- [ ] Todo fusionado en `main` y push.
- [ ] Resumen en el tablón y en `docs/build-log.md`.

---

## Criterios de "Done"

- [ ] Un usuario de una comunidad nunca recibe propuestas de alguien que solo está en otra (#58). Test en verde con el motor real y con el stub.
- [ ] Cada propuesta y cada conexión enseñan su comunidad en el iPhone (#59).
- [ ] 24 h después de un café salen como máximo 2 presentaciones con cita verificada, y 0 si no hay ninguna buena (#60).
- [ ] Bruno nunca ve el nombre de Carla sin el sí de Carla (#61). Test que busca el nombre en todo el JSON.
- [ ] La quedada directa no es a ciegas, no cuenta en el límite semanal y cuenta como encuentro verificado (#61).
- [ ] La demo enseña los tres papeles con el botón de adelantar 24 h, con servidor y sin red (#62, #65).
- [ ] Ningún alta de demo termina sin nombre y correo, y el contador sube (#63).
- [ ] El botón de demo está por encima del de Apple (#63).

## Assumptions (decididas por defecto, corregir en el tablón si no encajan)

1. **Las presentaciones del domingo no usan Claude.** El porqué sale de plantilla con cita literal, para que funcione en `DEMO=1` y sin red. Que Claude reescriba el porqué en el motor real va después.
2. **Compartir un contacto no lo mete en Mi red.** Mi red sigue siendo solo gente vista en persona. Carla entra en la red de Bruno cuando quedan y juntan los móviles.
3. **Comunidades de la demo:** los 200 del kit en `nova`. Los 40 que ya están en el evento E001, también en `claude-community-madrid`. Las altas nuevas, por defecto en `claude-community-madrid`.
4. **El evento E001 es de Claude Community Madrid.**
5. **Lista cerrada de comunidades** en `comunidades.ts`. Sin crear comunidades desde la app (no hay gestor).
6. **El alta de demo sigue entrando como R007.** El nombre y el correo se guardan aparte, en `registros`, para el pitch.
7. **Las presentaciones van en un módulo aparte** (`server/api/presentaciones.ts`) para no pasar de 800 líneas en `app.ts`.

## Relacionado

- `docs/giro-comunidades.md` · issue madre #55 · tablón #1
