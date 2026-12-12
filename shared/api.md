# Contrato app iOS ↔ servidor ↔ motor (v1.4)

Una sola fuente de verdad. Si hay que cambiarlo, se cambia aquí primero y se avisa.

- Servidor: Node 26 + TypeScript sin compilar, `node:http` + `node:sqlite`. Puerto `8787`. JSON en todo.
- Autenticación: `POST /api/alta` o `POST /api/demo/entrar` devuelven `token`; el resto lleva `Authorization: Bearer <token>`.
- Fechas en ISO 8601. Ids: personas del kit `R001…`, usuarios reales `U…`, resto con prefijo (`P…`, `Q…`, `C…`, `L…`, `E…`).
- Errores: `{ "error": "texto para la persona" }` con 4xx/5xx.
- Modo demo (`DEMO=1` o `GET /api/salud` → `demo: true`): sin red ni Claude; el kit sale de `server/data/kit/` y las propuestas de la caché del motor (`server/agents/cache/`) o del stub (`server/api/motor-stub.ts`).

## Tipos

```ts
type Ficha = {            // lo que se ve ANTES del tap: nada que identifique
  rol: string             // "Product Lead en logística"
  nivel: string           // "Senior" | "Mid" | "Junior" | "Fundador/a" ...
  ciudad: string
  sector: string
  distancia_km?: number
  comunidad?: string      // v1.3: nombre visible de la primera comunidad en común ("Claude Community Madrid", "Nova")
}
type Cita = { campo: string, texto: string }   // campo del perfil, texto literal
type Propuesta = {
  id: string
  otro: Ficha
  porque_para_ti: string
  porque_para_el_otro: string
  pregunta: string                    // primera pregunta para romper el hielo
  citas: Cita[]
  estado: "pendiente" | "aceptada" | "pasada" | "match" | "caducada"
  quedada_id?: string                 // cuando estado = "match"
  semana: string                      // "2026-W50"
  comunidad: string                   // v1.3: nombre visible de la primera comunidad en común (Claude Community Madrid va antes que Nova)
  encaje_para_ti: number              // 0-100: cuánto te aporta esta persona (puntuacion_a del motor escalada; si falta, estimado con las etiquetas)
  encaje_para_el_otro: number         // 0-100: cuánto le aportas tú (siempre presente)
  te_aporta?: string[]                // 2-3 etiquetas cortas (≤3 palabras), p. ej. ["Mentoría", "Producto"]
  le_aportas?: string[]               // ídem, lo que tú le das
}
type Local = { id: string, nombre: string, barrio: string, minutos_a: number, minutos_b: number,
               patrocinado: boolean, oferta?: string, foto_url?: string, lat: number, lon: number }
type Quedada = {
  id: string, propuesta_id: string, otro: Ficha,
  locales: Local[]                    // sugeridos, patrocinados marcados
  local?: Local, hora?: string
  propuesta_por_mi?: boolean
  propuesta_por?: "kith" | "yo" | "otro"   // v1.2: "kith" = la propone el sistema al hacer match
  yo_acepto?: boolean, otro_acepto?: boolean // v1.2: solo si propuesta_por = "kith"
  estado: "eligiendo" | "propuesta" | "confirmada" | "llegado" | "conectados" | "cancelada"
  yo_llegado: boolean, otro_llegado: boolean
  otro_ni_token?: string              // base64 del NIDiscoveryToken del otro, solo cuando los dos han llegado
  a_ciegas: boolean                   // v1.4: por defecto true; false en las quedadas directas de una presentación (la otra persona ya se ve)
  pregunta: string
}
type PersonaRevelada = { id: string, nombre: string, foto_url?: string, puesto: string, empresa: string, ciudad: string }
type Conexion = { id: string, otra: PersonaRevelada, donde: string, cuando: string,
                  pregunta?: string, servido?: boolean, origen: "quedada" | "evento" | "encuentro" | "presentacion",
                  comunidad?: string }   // v1.3
// v1.3, papeles corregidos en v1.4. Presentaciones de tu red, 24 h después de un encuentro. Ana (tiene a Carla en su red)
// y Bruno (a quien le interesa) quedan; Ana ve a Carla, Bruno ve el porqué sin el nombre y Carla recibe la petición.
// Sin el sí de Carla no se comparte nada de ella con Bruno.
type Presentacion = {
  id: string, conexion_id: string,
  papel: "presentas" | "recibes" | "te_presentan",   // el papel es el de TU pantalla (tabla de abajo)
  estado: "sugerida" | "propuesta" | "aceptada" | "rechazada",
  porque: string, con_cafe: boolean, quedada_id?: string,
  pedida?: boolean         // v1.4: Bruno ya se lo ha pedido a Ana; solo aparece si es true, en la tarjeta de Ana (presentas) y en la de Bruno (recibes)
  otra?: PersonaRevelada   // ver la tabla de abajo
}
// Quién es quién (decisión de Antonio, v1.4; vale sobre el plan de #55 y sobre la v1.3 de este fichero):
//   Ana   = tiene a Carla en su red, quedó con Bruno.  papel `presentas`    ve a Carla en `otra` (nombre, foto, porqué) y decide presentar.
//   Bruno = a quien le interesa Carla.                  papel `recibes`      ve solo `porque`; `otra` (Carla) solo con estado `aceptada`. Puede "pedírselo a Ana".
//   Carla = la presentada.                              papel `te_presentan` ve a Bruno en `otra` (nombre y porqué) para aceptar o pasar.
// El puesto y la empresa de nadie se ven antes del café: `PersonaRevelada.puesto` y `empresa` van vacíos ("") en `Presentacion.otra`
// hasta que hay tap (después, en Mi red, sí).
type Usuario = { id: string, nombre: string, puesto: string, empresa: string, ciudad: string,
                 foto_url?: string, busca: string[], ofrece: string[], regla?: string, nova_importado: boolean,
                 disponibilidad: Franja[],   // v1.2
                 comunidades: string[] }     // v1.3: nombres visibles
// v1.2. Entre semana (lab) o fin de semana (fin) × mañana 9-12 / comida 13-16 / tarde 17-20, hora de Madrid.
type Franja = "lab-manana" | "lab-comida" | "lab-tarde" | "fin-manana" | "fin-comida" | "fin-tarde"
```

## Endpoints

| Método y ruta | Entrada | Salida |
|---|---|---|
| `GET /api/salud` | | `{ ok, demo, version, motor, motivo, motor_degradado }`. `demo` es `true` solo si el servidor arrancó con `DEMO=1`; que el motor real falle o sea el stub va aparte en `motor_degradado` (la app no simula nada por eso) |
| `POST /api/demo/entrar` | `{ persona_id: "R007" }` | `{ token, usuario: Usuario }` |
| `POST /api/alta` | `{ apple_user: string, nombre: string, email?: string, nova_perfil?: string, disponibilidad?: Franja[], comunidad?: "nova" \| "claude-community-madrid" }` (v1.3: sin `comunidad` entra en `claude-community-madrid`; otra cosa da 400) (`nova_perfil`: URL o texto para buscar en Nova Recruiter) | `{ token, usuario: Usuario }` con el perfil importado de Nova si lo hay |
| `POST /api/entrevista/turno` | `{ historial: {quien:"agente"\|"yo", texto}[] }` (la voz se transcribe en el iPhone) | `{ pregunta?: string, terminado: boolean, usuario?: Usuario }` (al terminar guarda busca/ofrece/regla) |
| `GET /api/yo` | | `Usuario` |
| `PUT /api/yo` | `{ disponibilidad: Franja[] }` (v1.2; ids desconocidos se ignoran) | `Usuario` |
| `POST /api/repaso` | `{ texto }` (repaso semanal de 30 s) | `Usuario` |
| `GET /api/propuestas` | | `{ semana, propuestas: Propuesta[], nadie_encaja: boolean }` |
| `POST /api/propuestas/:id/responder` | `{ acepta: boolean }` | `Propuesta` (si el otro ya aceptó → `match` y `quedada_id`; la quedada nace ya propuesta por Kith, ver Notas) |
| `GET /api/quedadas` | | `Quedada[]` |
| `GET /api/quedadas/:id` | | `Quedada` (la app la consulta cada 2 s en Buscar) |
| `POST /api/quedadas/:id/proponer` | `{ local_id, hora }` | `Quedada` ("Cambiar": también sobre la propuesta de Kith; pasa a `propuesta_por: "yo"` y la confirma el otro) |
| `POST /api/quedadas/:id/confirmar` | | `Quedada`. Si `propuesta_por = "kith"`, marca `yo_acepto` y pasa a `confirmada` cuando han aceptado los dos. Si la propuso una persona, la confirma la otra (409 si la confirma quien la propuso) |
| `POST /api/quedadas/:id/llegado` | `{ ni_token?: string }` | `Quedada` |
| `POST /api/tap` | `{ con: string }`: id del otro (recibido por MultipeerConnectivity) o id de la quedada `Q…` (demo con un solo iPhone, el otro es del kit) | `{ estado: "esperando" \| "conectados", conexion?: Conexion }`. Conecta solo si los dos lo envían en menos de 30 s. Durante esos 30 s, cualquier tap del par (también de una pareja ya conectada en un ensayo) devuelve `conectados` con la misma conexión. En una quedada (también la del agitar) la app manda siempre el id de la quedada |
| `GET /api/red` | | `Conexion[]` |
| `POST /api/conexiones/:id/valoracion` | `{ servido: boolean }` | `Conexion` |
| `GET /api/eventos/actual` | | `{ id, nombre, lugar, asistentes, lat, lon, radio_m }` o `null` (geocerca del evento: centro y radio en metros) |
| `POST /api/eventos/:id/checkin` | | `{ ok }` |
| `GET /api/eventos/:id/sala` | | `{ propuestas: Propuesta[] }` (quién te conviene en la sala, a ciegas) |
| `POST /api/eventos/:id/agitar` | `{ en: string }` (ISO del agitado) | `{ otro?: Ficha, propuesta?: Propuesta }` si otra persona agitó en ±3 s (la propuesta trae `quedada_id`: el tap va en modo quedada). El servidor espera hasta 6 s a que llegue el otro y otros 6 s a la propuesta (timeout del cliente: 16 s). Si nadie llega devuelve `{}` y cierra el agitado: uno que llegue después no se empareja con él. Solo con `DEMO=1` (o `KIT_AGITA=1`) empareja con alguien del kit si no agita nadie más |
| `POST /api/demo/pareja` | `{ a, b, match? }` | `{ propuesta_id, quedada_id? }` (prueba con dos iPhone) |
| `GET /api/presentaciones` | | `Presentacion[]` (v1.3). Se generan de forma perezosa al pedirlo, 24 h después de cada conexión, como máximo 2 por encuentro, 0 si ninguna es buena |
| `POST /api/presentaciones/:id/presentar` | `{ con_cafe: boolean }` | `Presentacion`. Solo quien presenta (Ana, papel `presentas`). Carla pasa a verla como `te_presentan` con estado `propuesta` |
| `POST /api/presentaciones/:id/responder` | `{ acepta: boolean }` | `Presentacion`. Solo Carla (papel `te_presentan`). Con `acepta: true` Bruno ve ya a Carla (`otra`); con `acepta: true` y `con_cafe` nace una quedada directa entre Bruno y Carla (`a_ciegas: false`, no cuenta en las 3 semanales); su tap crea una conexión `origen: "presentacion"` |
| `POST /api/presentaciones/:id/pedir` | | `Presentacion` (v1.4). Solo Bruno (papel `recibes`), mientras el estado es `sugerida`. Avisa a Ana de que Bruno quiere esa presentación (su `Presentacion` pasa a `pedida: true`; no cambia el estado). Repetirlo no avisa dos veces. 403 si no es Bruno, 409 si ya no está `sugerida` |
| `POST /api/demo/adelantar` | `{ conexion_id? }` | `{ ok }`. Retrasa 24 h la conexión (por defecto la última del usuario) para enseñar las presentaciones. Solo con `DEMO=1` o `ATAJOS_DEMO=1`; si no, 404 |
| `POST /api/registro` | `{ nombre, email, comunidad? }` | `{ ok }`. 400 si falta el nombre, el correo no es válido o la comunidad no existe. Se guarda con `comunidad` (la indicada, o la de origen del alta de quien se registra: la primera de su lista, no la primera por orden) |
| `GET /api/stats` | | `{ altas: { total, por_comunidad: { [id]: number } } }` (registros de nombre y correo) |
| `GET /api/locales` | `?quedada=Q…` | `Local[]` (patrocinados primero, dentro de la distancia máxima) |

`MultipeerConnectivity`: servicio `kith-tap`; `displayName` fijo `kith-<id>`, `discoveryInfo` `{ id, n, q }` (`q` = id de la quedada: en una quedada solo se conecta con el iPhone que anuncia la misma). Por la sesión van `{ id, nombre, ni_token }` (se reenvía en cada reconexión y cuando cambia el token) y `{ "tap": true }` cuando un iPhone detecta el tap: el otro dispara también. El tap se detecta con dos lecturas de NearbyInteraction < 0,20 m seguidas (o si se pierde al otro estando a < 0,30 m), o al pulsar "Estamos juntos", siempre visible si hay quedada o par conectado. El token NI que llega por Multipeer manda sobre el del servidor; al reabrir Buscar se sube el nuevo con `/llegado`.

## Motor (`server/agents/index.ts`) que usa el servidor

```ts
etiquetar(p: PerfilTexto): Promise<Etiquetas>                 // en caché por id + hash
proponerSemana(ids?: string[]): Promise<Map<string, PropuestaMotor[]>>   // reparto de toda la comunidad
proponerPara(id: string): Promise<PropuestaMotor[]>          // usuario nuevo, sin esperar a la semana
turnoEntrevista(historial, perfilNova?): Promise<{ pregunta?, terminado, perfil? }>
importarNova(consulta: string): Promise<PerfilTexto | null>   // Nova Recruiter, con caché y modo demo
configurarFuente(f: { personas: () => Persona[], relaciones: Relacion[] }): void   // el servidor pasa kit + usuarios reales
registrarSenal(s: { de: string, a: string, tipo: "acepta"|"pasa"|"tap"|"servido"|"no_servido" }): void
```

`PropuestaMotor = { a, b, puntuacion, puntuacion_a, puntuacion_b, porque_para_a, porque_para_b, pregunta, citas: Cita[], verificada }`.

Notas:
- **Quedada propuesta por Kith (v1.2).** Al hacer match el servidor crea la quedada en `propuesta` con `propuesta_por: "kith"`: hora = primera franja común de los dos en los próximos 7 días (al menos 1 h después; mañana 10:00, comida 13:30, tarde 18:00, hora de Madrid); si no hay común, la primera de cualquiera de los dos; si ninguno tiene, mañana a las 18:00. Local = el primero de `ordenarLocales` (patrocinados primero dentro de la distancia máxima). La app enseña "Kith os propone: jueves 18:00 en <local>" con **Aceptar** (`/confirmar`) y **Cambiar** (`/proponer`). Las personas del kit tienen una disponibilidad fija por su id y aceptan solas. Las quedadas del agitar siguen naciendo `confirmada` en Nova House.
- Si tú aceptas y el otro pasa, sigues viendo `aceptada` (no se revela el rechazo) hasta que caduca.
- `PerfilTexto` = los campos de `Persona` en `server/agents/personas.ts` (puesto, empresa, ciudad y respuestas p09…p26).
- **Comunidades (v1.3).** Cada usuario tiene `comunidades` (ids internos `nova`, `claude-community-madrid`; los 200 del kit en `nova`, los 40 del evento E001 también en `claude-community-madrid`). Las propuestas, la sala del evento y el agitar solo juntan a personas que comparten alguna; el servidor lo comprueba siempre antes de guardar una propuesta, tenga el motor real o el stub. `Quedada.a_ciegas` (v1.4): `true` salvo en las quedadas directas de una presentación.
- **Presentaciones en el servidor (v1.4).** Bruno nunca ve un rechazo: si Carla dice que no, su tarjeta sigue en `propuesta`; Ana sí ve `rechazada`. Carla (y cualquiera que no esté en la presentación) recibe 404 en las acciones mientras Ana no haya presentado; un participante con otro papel recibe 403. `quedada_id` solo lo ven Bruno y Carla. Las propuestas del café directo llevan `evento = "presentacion"` en la base y no cuentan en las 3 semanales; el tap de un café directo contra una persona del kit conecta solo. En esa quedada `otro.rol` va vacío (el puesto no se ve antes del café).
- **Demo de presentaciones (v1.4).** Dos iPhone (Ana y Bruno); Carla es una persona del kit que acepta sola a los 3 s. Con `DEMO=1` `GET /api/red` de R007 trae sus 7 encuentros sembrados (335 en todo el kit) de `server/data/demo/red-sembrada.json` (todos ya pasados, no generan presentaciones) y el café de hace 2 h con la pareja, que es el que `POST /api/demo/adelantar` deja a 26 h. `CARLA_ACEPTA_MS` cambia los 3 s. En Yo hay un botón oculto "Ver como Carla" para enseñar su tarjeta. Basta un sentido: Ana presenta a Carla a Bruno.
- `/api/salud` añade `motor: "real" | "stub"` y `motivo`.
