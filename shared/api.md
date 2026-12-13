# Contrato app iOS ↔ servidor ↔ motor (v1.4)

Una sola fuente de verdad. Si hay que cambiarlo, se cambia aquí primero y se avisa.

- Servidor: Node 26 + TypeScript sin compilar, `node:http` + `node:sqlite`. Puerto `8787`. JSON en todo.
- Autenticación: `POST /api/alta` o `POST /api/demo/entrar` devuelven `token`; el resto lleva `Authorization: Bearer <token>`.
- Fechas en ISO 8601. Ids: personas del kit `R001…`, usuarios reales `U…`, resto con prefijo (`P…`, `Q…`, `C…`, `L…`, `E…`).
- Errores: `{ "error": "texto para la persona" }` con 4xx/5xx. Un cuerpo o un campo mal tipado es siempre un `400`, nunca un `500`.
- `429`: has llegado al límite de ritmo. Lleva `Retry-After` (segundos) y `reintentar_en_s` en el cuerpo; el `error` dice qué y cuándo volver a intentarlo. Ver "Límites de ritmo".
- Cabecera `Authorization: Bearer <token>` exacta: sin `Bearer`, o con otro esquema, es `401`.
- Modo demo (`DEMO=1` o `GET /api/salud` → `demo: true`): sin red ni Claude; el kit sale de `server/data/kit/` y las propuestas de la caché del motor (`server/agents/cache/`) o del stub (`server/api/motor-stub.ts`).

## Tipos

```ts
type Ficha = {            // lo que se ve ANTES del tap: nada que identifique (ver "Anonimato antes del revelado")
  rol: string             // cargo NEUTRO, sin género ni empresa: "Desarrollo backend", "Founder de startup", "Product Lead en logística"
  nivel: string           // "Senior" | "Mid" | "Junior" | "Fundador/a" ... (nunca edad; "" si no es un nivel conocido)
  ciudad: string
  sector: string
  distancia_km?: number   // solo si los dos sois de la misma ciudad (la ubicación es aproximada); si no, no viene
  comunidad?: string      // v1.3: nombre visible de la primera comunidad en común ("Claude Community Madrid", "Nova")
  te_lo_pide?: true       // v1.7: solicitud. La otra persona ya ha dicho que sí y tú no has contestado (solo con estado "pendiente"); la app abre ese sobre
  nombre?: string         // v1.5, retirado en v1.6: el café de una presentación también es a ciegas y `Quedada.otro` ya no lo trae
  foto_url?: string       // v1.5: ídem, si la tiene
}
type Cita = {
  campo: string, texto: string   // campo del perfil, texto literal. Sin persona_id; nunca de trayectoria ni rol_actual
  verificada: boolean            // el verificador comprobó que el texto está literal en ese campo del perfil (dataset de Nova o Nova Recruiter)
  del_otro: boolean              // true = frase de la otra persona; false = frase tuya
}
type Propuesta = {
  id: string
  otro: Ficha
  porque_para_ti: string
  porque_para_el_otro: string
  pregunta: string                    // primera pregunta para romper el hielo
  citas: Cita[]
  origen: "nova" | "dataset" | "kith"   // de dónde viene la otra persona: red de Nova Recruiter, dataset del hackathon o usuario de Kith. Solo el origen, nada que la identifique
  estado: "pendiente" | "aceptada" | "pasada" | "match" | "caducada"
  quedada_id?: string                 // cuando estado = "match"
  semana: string                      // "2026-W50"
  comunidad: string                   // v1.3: nombre visible de la primera comunidad en común (Claude Community Madrid va antes que Nova)
  encaje_para_ti: number              // 0-100: cuánto te aporta esta persona (puntuacion_a del motor escalada; si falta, estimado con las etiquetas)
  encaje_para_el_otro: number         // 0-100: cuánto le aportas tú (siempre presente)
  te_aporta?: string[]                // 2-3 etiquetas cortas (≤3 palabras), p. ej. ["Mentoría", "Producto"]
  le_aportas?: string[]               // ídem, lo que tú le das
}
type Local = { id: string, nombre: string, barrio: string, minutos_a?: number, minutos_b?: number,
               patrocinado: boolean, oferta?: string, foto_url?: string, lat: number, lon: number }
// v1.4: minutos_a (desde ti) y minutos_b (desde el otro) solo salen si se conoce la zona de esa persona
// (POST /api/yo/ubicacion) o con DEMO=1 (zona fija inventada por id). lat/lon son las de la puerta, comprobadas en Apple Maps.
// Igual con Ficha.distancia_km: solo si se conocen las dos zonas.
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
  otro_tap?: true                     // el otro ya ha hecho tap ("Estamos juntos") y espera el tuyo (ventana de 30 s)
  a_ciegas: boolean                   // v1.6: siempre true, también en el café de una presentación (se queda a ciegas, como uno de Kith)
  otra?: PersonaRevelada              // v1.6: ya no se manda (a_ciegas siempre es true)
  otro_sin_movil: boolean             // v1.5: la otra persona no lleva Kith en un iPhone (persona del kit). La app no la busca: pasa a cara a cara y el tap lo confirma quien está allí
  pregunta: string
  huecos?: { hora: string, comun: boolean }[] // v1.5: horas que se pueden proponer (franjas de los dos, 14 días, en orden; `comun` = les va bien a los dos). Solo mientras se puede cambiar
  pasada?: boolean                    // v1.5: confirmada (o con solo uno llegado) y la hora pasó hace más de 3 h: "No llegasteis a veros"
}
type PersonaRevelada = { id: string, nombre: string, foto_url?: string, puesto: string, empresa: string, ciudad: string,
                         contacto?: Contacto }  // v1.5: solo en Conexion.otra (tras el tap) y solo si esa persona lo dio en Yo
type Contacto = { linkedin?: string, email?: string }  // v1.5: linkedin siempre como https://www.linkedin.com/in/<usuario>
type Conexion = { id: string, otra: PersonaRevelada, donde: string, cuando: string,
                  pregunta?: string, servido?: boolean, origen: "quedada" | "evento" | "encuentro" | "presentacion",
                  comunidad?: string,    // v1.3; v1.5: la del encuentro, guardada al conectar (no la primera en común de hoy)
                  presentada_por?: { id: string, nombre: string } }  // v1.5: solo con origen "presentacion": quién os presentó
// v1.3, papeles corregidos en v1.4. Presentaciones de tu red, 24 h después de un encuentro. Ana (tiene a Carla en su red)
// y Bruno (a quien le interesa) quedan; Ana ve a Carla, Bruno ve el porqué sin el nombre y Carla recibe la petición.
// Sin el sí de Carla no se comparte nada de ella con Bruno.
type Presentacion = {
  id: string, conexion_id: string,
  papel: "presentas" | "recibes" | "te_presentan",   // el papel es el de TU pantalla (tabla de abajo)
  estado: "sugerida" | "propuesta" | "aceptada" | "rechazada",
  porque: string, con_cafe: boolean, quedada_id?: string,   // v1.5: el porqué va en segunda persona para cada papel
  cita?: string            // v1.5: frase literal de Carla (lo que ofrece). Ana y Carla la ven siempre; Bruno, solo con estado `aceptada`
  pedida?: boolean         // v1.4: Bruno ya se lo ha pedido a Ana; solo aparece si es true, en la tarjeta de Ana (presentas) y en la de Bruno (recibes)
  otra?: PersonaRevelada   // ver la tabla de abajo
  presenta?: PersonaRevelada // v1.4: solo en la tarjeta de Carla (te_presentan): quién la presenta (Ana), sin puesto ni empresa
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
                 comunidades: string[],      // v1.3: nombres visibles
                 contacto?: Contacto,        // v1.5: el que das a tus kith (opcional)
                 demo?: true }               // solo si la cuenta se creó con "Entrar con la demo" (persona del kit). La app pinta los sellos de verificación únicamente en ese modo
// v1.2. Entre semana (lab) o fin de semana (fin) × mañana 9-12 / comida 13-16 / tarde 17-20, hora de Madrid.
type Franja = "lab-manana" | "lab-comida" | "lab-tarde" | "fin-manana" | "fin-comida" | "fin-tarde"
```

## Endpoints

| Método y ruta | Entrada | Salida |
|---|---|---|
| `GET /api/salud` | | `{ ok, demo, atajos, version, motor, motivo, motor_degradado }`. `demo` es `true` solo si el servidor arrancó con `DEMO=1`. `atajos` es `true` con `DEMO=1` o `ATAJOS_DEMO=1`: rutas `/api/demo/*` con el kit y red sembrada de Ana y Bruno, también en un servidor real con dos iPhone (la app enseña los atajos de demo con `atajos`, sin simular encuentros); que el motor real falle o sea el stub va aparte en `motor_degradado` (la app no simula nada por eso). Fuera de `DEMO=1`, sin `ANTHROPIC_API_KEY` el motor real va solo con plantillas: `motor_degradado: true` y `motivo` lo dice |
| `POST /api/demo/entrar` | `{ persona_id: "R007" }` | `{ token, usuario: Usuario }`. Solo con `DEMO=1` o `ATAJOS_DEMO=1`; si no, 404 |
                 disponibilidad: Franja[],   // v1.2
                 comunidades: string[],      // v1.3: nombres visibles
                 demo?: true }               // solo si la cuenta se creó con "Entrar con la demo" (persona del kit). La app pinta los sellos de verificación únicamente en ese modo
| `POST /api/entrevista/turno` | `{ historial: {quien:"agente"\|"yo", texto}[] }` (la voz se transcribe en el iPhone) | `{ pregunta?: string, terminado: boolean, usuario?: Usuario }` (al terminar guarda busca/ofrece/regla) |
| `POST /api/perfil` | `{ rol: string, ciudad: string, busca: string[], ofrece: string[], regla?: string, eleccion?: true }` (alta sin chat, todo de una vez; `eleccion: true` activa la elección de 3 entre 6 sobres, ver Notas) | `{ usuario: Usuario, candidatos: number }` (candidatos = personas del dataset y de Nova entre las que se busca). 400 si busca u ofrece quedan vacíos tras quitar datos personales. Lanza la búsqueda en Nova en segundo plano |
| `GET /api/yo` | | `Usuario` |
| `PUT /api/yo` | `{ disponibilidad?: Franja[], contacto?: Contacto \| null }` (v1.2; ids desconocidos se ignoran). v1.5: `contacto` es opcional y solo lo ven tus kith tras el tap; una clave con `""` la quita, `null` lo quita entero, una clave que no se manda se conserva. `linkedin` acepta el enlace o el usuario. 400 si falta todo, si el correo no es válido o el LinkedIn no lo parece | `Usuario` |
| `POST /api/yo/ubicacion` | `{ lat: number, lon: number }` (v1.4; la app la manda cuando ya tiene permiso de ubicación, como mucho cada 30 min) | `{ ok: true }`. Se guarda redondeada a una rejilla de ~200 m, nunca el punto exacto; sirve para `minutos_a`/`minutos_b` y `distancia_km`. 400 si no son números válidos |
| `DELETE /api/yo/ubicacion` | | `{ ok: true }`: olvida la zona (sin zona no hay minutos) |
| `DELETE /api/yo` | | `{ ok: true }`. Elimina la cuenta y todo lo suyo (propuestas, quedadas, conexiones, presentaciones, tokens). 409 para personas del kit |
| `POST /api/salir` | | `{ ok: true }`. Cerrar sesión: borra el token con el que se llama (deja de valer; 401 a partir de entonces). Los demás tokens de la cuenta siguen valiendo |
| `POST /api/repaso` | `{ texto }` (repaso semanal de 30 s). El agente (Claude; sin Claude o en `DEMO=1`, un guion) decide si **sigue** ("sí, sigue valiendo": no cambia nada), **añade** algo nuevo a `busca` o lo **sustituye** ("ya no busco…"). Sin duplicados, máximo 3. Se guarda sin URL, email, teléfono, edad, nombre ni empresa; si no queda nada que entender, 400. Si cambia, Nova busca de nuevo y las propuestas de la semana que nadie ha tocado se rehacen | `Usuario & { repaso: { accion: "sigue"\|"anade"\|"sustituye" } }` |
| `GET /api/propuestas` | | `{ semana, propuestas: Propuesta[], nadie_encaja: boolean }`. Con `?eleccion=1` (opt-in) añade `eleccion: null \| { pendiente: true, elegir: number, candidatas: Propuesta[], motor_real: boolean, con_claude: boolean }` (ver Notas «Elección de 3 entre 6 sobres»); sin el parámetro el cuerpo no cambia y no lleva la clave `eleccion` |
| `POST /api/propuestas/elegir` | `{ ids: string[] }` (ids de candidatas, exactamente `eleccion.elegir`, sin repetir) | Lo mismo que `GET /api/propuestas?eleccion=1` ya aplicada la elección (`eleccion: null`, las elegidas en `propuestas` en `pendiente`). **400** si el número no cuadra, hay repetidos o `ids` no es una lista de textos; **404** `Ese sobre no es tuyo.` si algún id no es una candidata tuya de esta semana; **409** `Esa persona ya tiene sus 3 de esta semana.` si alguna se llenó (no se aplica nada: la app vuelve a pedir el GET). Idempotente |
| `GET /api/propuestas/:id` | | `Propuesta`. Sin motor y sin el tope de propuestas: la app lo consulta mientras espera el sí de la otra persona. **404** si no es tuya |
| `POST /api/propuestas/:id/responder` | `{ acepta: boolean }` | `Propuesta` (si el otro ya aceptó → `match` y `quedada_id`; la quedada nace ya propuesta por Kith, ver Notas). **409** si la propuesta está `caducada` (de otra semana): no crea nada; **409** `Primero elige tus sobres.` si es una candidata o una descartada de la elección |
| `POST /api/propuestas/:id/deshacer` | | `Propuesta` en `pendiente`: deshace un «Pasar» de esta semana. **409** si no está `pasada` (o ya hay quedada, o caducó); **404** si no es tuya |
| `GET /api/propuestas/:id/traza` | | `TrazaNova` (v1.5, ver abajo). 404 si la propuesta no es tuya. Si el motor no conoce a alguno de los dos (usuario real sin persona en el motor, motor sin dependencias) o falla: `{ disponible: false }` con 200 |
| `GET /api/quedadas` | | `Quedada[]` |
| `GET /api/quedadas/:id` | | `Quedada` (la app la consulta cada 2 s en Buscar) |
| `POST /api/quedadas/:id/proponer` | `{ local_id, hora }` | `Quedada` ("Cambiar": solo en `eligiendo`, `propuesta` o `pasada`; pasa a `propuesta` con `propuesta_por: "yo"`, se borran los "sí" y las llegadas, y la confirma el otro. Sobre una `confirmada` ya no se puede: **409** «Ya está confirmado. Si no puedes ir, cancela el café.» (se cancela); con alguien llegado, 409. Si ya dijiste que sí (propusiste tú, o aceptaste la propuesta de Kith), **409** «Ya dijiste que sí a esto…» hasta que la otra persona cambie algo (tu sí se borra y ves su propuesta, `propuesta_por_mi: false`: aceptas o propones otra) o cancele. Proponer exactamente el mismo sitio y hora que ya hay es idempotente: sobre una `confirmada` no cambia nada y sobre la propuesta del otro cuenta como confirmarla). `local_id` tiene que ser uno de `GET /api/locales?quedada=:id`; `hora`, ISO 8601 futura (máximo 30 días) dentro de 9-12, 13-16 o 17-20 hora de Madrid. Si no, `400` |
| `POST /api/quedadas/:id/confirmar` | | `Quedada`. Si `propuesta_por = "kith"`, marca `yo_acepto` y pasa a `confirmada` cuando han aceptado los dos. Si la propuso una persona, la confirma la otra (409 si la confirma quien la propuso). v1.5: si la hora ya ha pasado, **409** y Kith propone otra (`propuesta_por: "kith"`, hay que aceptarla de nuevo) |
| `POST /api/quedadas/:id/llegado` | `{ ni_token?: string }` | `Quedada`. Fuera de `DEMO=1`/`ATAJOS_DEMO=1`, solo de 30 min antes a 3 h después de `hora` (si la tiene); si no, **409** "Aún no es la hora". El tap de una quedada sigue la misma ventana (403 fuera de ella). Con la quedada `conectados` devuelve la quedada sin cambios (la app puede subir un token tarde); `cancelada`, 409. La persona del kit solo «llega» sola con `DEMO=1`/`ATAJOS_DEMO=1` |
| `POST /api/quedadas/:id/cancelar` | | `Quedada` con `estado: "cancelada"`. La puede cancelar cualquiera de los dos mientras no estén `conectados` (409 si ya lo están). Los dos ven solo "cancelada": no se dice quién, y se borran llegadas y tokens de NearbyInteraction. Cancelar otra vez es inocuo. La propuesta sigue en `match`, pero el par puede volver a quedar con otro match |
| `POST /api/tap` | `{ con: string }`: id del otro (recibido por MultipeerConnectivity) o id de la quedada `Q…` (si el otro es del kit, `otro_sin_movil`, conecta al momento; fuera de la demo solo si ya has marcado «He llegado» o es la quedada del agitar en el evento, si no 409) | `{ estado: "esperando" \| "conectados", conexion?: Conexion }`. Conecta solo si los dos lo envían en menos de 30 s. Durante esos 30 s, cualquier tap del par (también de una pareja ya conectada en un ensayo) devuelve `conectados` con la misma conexión. En una quedada (también la del agitar) la app manda siempre el id de la quedada. Con el id de una quedada `cancelada` responde 409; con una ya `conectados` devuelve `conectados` con la conexión del par (al reabrir la pantalla). `con: "cerca"` (encuentro sin el otro iPhone): solo con `DEMO=1` o `KIT_AGITA=1` y con check-in en el evento actual, conecta con una persona del kit que está dentro (sin demo, 400) |
| `GET /api/tap/puedo` | | `{ puede: boolean, motivo: "evento" \| "quedada" \| null }` (v1.5). `true` con una quedada `confirmada`/`llegado` o con check-in en el evento de hoy: la app solo abre "He conocido a alguien" entonces (si no, el tap daría 403) |
| `GET /api/red` | | `Conexion[]` |
| `GET /api/grafo` | | `{ yo: { id, nombre }, kith: [{ conexion_id, id, nombre, foto_url?, ocultos: [{ id, cita, porque, caminos }] }] }`. Tus caminos: de cada kith, hasta 2 personas de su red que te podría presentar (ocultas: solo su frase literal y el porqué, nunca nombre ni empresa) y cuántas más hay detrás (`caminos`). Se calcula en cada petición con el puntuador de las presentaciones. Con atajos, los del equipo de la demo toman prestada la red de una persona del kit para que el árbol no salga vacío |
| `POST /api/conexiones/:id/valoracion` | `{ servido: boolean }` | `Conexion`. Privada. Guarda el último valor; solo la primera valoración llega al motor como señal (repetir o cambiar no suma) |
| `GET /api/eventos/actual` | | `{ id, nombre, lugar, asistentes, lat, lon, radio_m, dentro }` o `null` (geocerca del evento: centro y radio en metros; `dentro`: ya has hecho check-in) |
| `POST /api/eventos/:id/checkin` | `{ lat, lon, precision? }` (precisión en metros) | `{ ok, asistentes }`. Fuera de la demo (`DEMO=1` o `ATAJOS_DEMO=1`) el servidor mira que la posición esté a `radio_m` + precisión (máx. 150 m) del centro; si no, `403` con "Estás a X m de <lugar>…" o pidiendo la ubicación |
| `GET /api/eventos/:id/sala` | | `{ propuestas: Propuesta[], conectados: Propuesta[], asistentes }`. `propuestas`: quién te conviene en la sala, a ciegas (pendientes, aceptadas y con match; se completa hasta 3 pendientes cuando entra gente nueva). `conectados`: los pares del agitar. Exige check-in (fuera de la demo, `403` sin él). Se acepta con `POST /api/propuestas/:id/responder`; no salen en `GET /api/propuestas` |
| `POST /api/eventos/:id/agitar` | `{ en: string, lat?, lon?, precision? }` (ISO del agitado; la posición hace el check-in si aún no lo tienes, con la misma geocerca) | `{ otro?: Ficha, propuesta?: Propuesta }` si otra persona agitó en ±3 s (la propuesta trae `quedada_id`: el tap va en modo quedada; agitar otra vez con la misma persona en el mismo evento devuelve la misma propuesta y quedada). El servidor espera hasta 6 s a que llegue el otro y otros 6 s a la propuesta (timeout del cliente: 16 s). Si nadie llega devuelve `{}` y cierra el agitado: uno que llegue después no se empareja con él. Solo con `DEMO=1` (o `KIT_AGITA=1`) empareja con alguien del kit si no agita nadie más |
| `POST /api/demo/pareja` | `{ a, b, match? }` (ids sin importar mayúsculas) | `{ propuesta_id, quedada_id? }` (prueba con dos iPhone). 404 si un id no existe. Con `DEMO=1` o `ATAJOS_DEMO=1` es idempotente: si ya hay quedada viva o propuesta abierta entre los dos, devuelve esa. Sin `DEMO=1` ni `ATAJOS_DEMO=1`: 403 si `a` o `b` es del kit, `match` se ignora (la propuesta nace aceptada por quien la pide y la otra persona decide), cuenta en las 3 semanales de los dos y da 409 si alguno ya las tiene o el par ya tiene propuesta esta semana |
| `GET /api/presentaciones` | | `Presentacion[]` (v1.3). Se generan de forma perezosa al pedirlo, 24 h después de cada conexión, como máximo 2 por encuentro, 0 si ninguna es buena. v1.6: con atajos, las conexiones del equipo de la demo (angel1, antonio1, alvaro1) las generan al momento, a partir de la red prestada de `GET /api/grafo` |
| `POST /api/presentaciones/:id/presentar` | `{ con_cafe: boolean }` | `Presentacion`. Solo quien presenta (Ana, papel `presentas`). Carla pasa a verla como `te_presentan` con estado `propuesta` |
| `POST /api/presentaciones/:id/responder` | `{ acepta: boolean }` | `Presentacion`. Solo Carla (papel `te_presentan`). Con `acepta: true` y sin café, Bruno ve ya a Carla (`otra`). v1.6: con `acepta: true` y `con_cafe` nace una quedada entre Bruno y Carla **a ciegas** (`a_ciegas: true`, sin `otra` ni `nombre`, no cuenta en las 3 semanales); ni Bruno ni Carla ven el nombre del otro en la presentación hasta el tap, que crea una conexión `origen: "presentacion"` |
| `POST /api/presentaciones/:id/pedir` | | `Presentacion` (v1.4). Solo Bruno (papel `recibes`), mientras el estado es `sugerida`. Avisa a Ana de que Bruno quiere esa presentación (su `Presentacion` pasa a `pedida: true`; no cambia el estado). Repetirlo no avisa dos veces. 403 si no es Bruno, 409 si ya no está `sugerida` |
| `POST /api/presentaciones/:id/bloquear` | `{ denuncia?: boolean }` | `{ ok }` (v1.5). Cualquiera de los tres. Bloquea a la persona de la que trata la tarjeta (Ana y Bruno, a Carla; Carla, a Bruno) y guarda la denuncia (por defecto `true`). La presentación desaparece para los tres (404 en sus acciones) y no vuelve a salir ninguna entre ellos. Con estado `propuesta` cuenta como un no (bloquee quien bloquee) y, si ya había café directo, la quedada pasa a `cancelada`. No afecta a las propuestas a ciegas |
| `POST /api/demo/adelantar` | `{ conexion_id? }` | `{ ok }`. Retrasa 24 h esa conexión o, sin `conexion_id`, todas las del usuario de las últimas 24 h para enseñar las presentaciones. Solo con `DEMO=1` o `ATAJOS_DEMO=1`; si no, 404 |
| `POST /api/registro` | `{ nombre, email, comunidad? }` | `{ ok }`. 400 si falta el nombre, el correo no es válido o la comunidad no existe. Se guarda con `comunidad` (la indicada, o la de origen del alta de quien se registra: la primera de su lista, no la primera por orden) |
| `GET /api/stats` | | `{ altas: { total, por_comunidad: { [id]: number } } }` (registros de nombre y correo) |
| `GET /api/locales` | `?quedada=Q…` | `Local[]` (patrocinados primero, dentro de la distancia máxima) |
| `POST /api/conexiones/:id/gracias` | `{ rasgos: string[], texto?: string, presentacion_id?: string }` | `Gracias` (v1.5). Solo quien está en la conexión (si no, 404). `rasgos`: 1 o 2 distintos de `generosidad`, `claridad`, `franqueza`, `paciencia`, `me_hizo_pensar` (si no, 400). `texto` opcional, se limpia (sin URL, email, teléfono, nombre ni empresa) y se corta a 200; vacío = sin texto. Idempotente: si ya las diste en esa conexión, devuelve las mismas. Registra la señal `gracias` |
| `GET /api/gracias` | | `{ recibidas: Gracias[], enviadas: Gracias[] }` (v1.5), lo más nuevo primero |
| `POST /api/gracias/:id/reaccion` | `{ reaccion: "alegrado" }` | `Gracias` (v1.5). Solo quien la recibe (403 si la enviaste tú, 404 si no es tuya). Se fija una vez; repetir no cambia nada. Quien la envió la ve en `enviadas` |

`MultipeerConnectivity`: servicio `kith-tap`; `displayName` fijo `kith-<id>`, `discoveryInfo` `{ id, n, q }` (`q` = id de la quedada: en una quedada solo se conecta con el iPhone que anuncia la misma). Por la sesión van `{ id, nombre, ni_token }` (se reenvía en cada reconexión y cuando cambia el token) y `{ "tap": true }` cuando un iPhone detecta el tap: el otro dispara también. El tap se detecta con dos lecturas de NearbyInteraction < 0,20 m seguidas (o si se pierde al otro estando a < 0,30 m), o al pulsar "Estamos juntos", siempre visible si hay quedada o par conectado (y, con el servidor en demo, en un encuentro suelto: manda `con: "cerca"`). El token NI que llega por Multipeer manda sobre el del servidor; al reabrir Buscar se sube el nuevo con `/llegado`.

## v1.5 Traza Nova

"Así te ha encontrado Nova": cómo ha llegado el motor a esta propuesta y cuánto ha decidido Nova Recruiter. Sale del mismo motor que propone (`server/agents/traza.ts`); con `DEMO=1`, de la caché versionada (`nova-criterios.json`, etiquetas), sin red.

```ts
type TrazaNova =
  | { disponible: false }
  | { disponible: true,
      criterios: { roles: string[], sectores: string[], seniority: string[], ubicaciones: string[] }, // lo que Nova entiende que buscas (máx. 4 por grupo, sin enumerados MUST/CURRENT…)
      fuente_criterios: "nova" | "reglas",   // "reglas": Nova aún no ha leído tu texto; la app lo dice ("Leído por Kith")
      embudo: { comunidad, de_nova, comparten, pasan_tau, a_claude, por_semana: number }, // monótono desde comparten
      nova: { e: number, motivos: string[], peso: number },  // e ∈ [0,1] encaje con tus criterios; motivos "rol: …", "sector: …", "nivel: …", "ubicación: …"; peso efectivo en s(tú←otro)
      desglose: { sin_nova: number, final: number, aporte_nova: number }, // s(tú←otro) antes y después de mezclar Nova; aporte_nova = final − sin_nova (puede ser < 0)
      contrafactual: { rango_con_nova: number, rango_sin_nova: number, // puesto de esta persona en tu orden con y sin Nova (pesoNova = 0)
                       sin_nova: { rol, nivel, ciudad, sector: string }[] } } // a quién te habría tocado sin Nova (máx. 2), solo ficha
```

Todo pasa por el filtro de anonimato (`problemas`): criterios y motivos que nombran a alguien o una empresa se quitan. Nunca salen ids ni nombres.

## v1.5 Charla ("Antes del café")

Tres temas de conversación sacados de las propias palabras de la otra persona y "Lo que tú le aportas", para las 24-48 h antes de un café a ciegas.

```ts
Charla = {
  temas: { titulo: string, pregunta: string, por_que: string }[], // siempre 3; cada texto ≤ 120 caracteres
  tu_aporte: string,   // ≤ 160
  llevate: string,     // ≤ 120 ("Una idea concreta para tu reto de este trimestre")
  origen: "claude" | "plantilla"
}
```

| Método y ruta | Entrada | Salida |
|---|---|---|
| `GET /api/quedadas/:id/charla` | | `Charla`. 404 si la quedada no existe o no es tuya, 409 si está `cancelada`. Nunca falla por Claude: sin Claude sale la plantilla |

- **Qué lee.** Solo los campos citables de los dos: `p09_reto_profesional`, `p11_conexiones_que_buscas`, `p22_puede_ayudar`, `p22_tema_mentoria`. Nunca nombre, empresa, rol ni trayectoria.
- **Siempre a ciegas.** Cada texto pasa `problemas()` con los nombres y empresas de los dos (y las del kit); el que falla se cambia por el de la plantilla. Las preguntas de relleno ("¿a qué te dedicas?", "¿qué tal el trabajo?"…) no pasan.
- **Orden.** Caché `server/agents/cache/charlas.json` (clave `yo|otro|hash` de esos campos; `npm --prefix server/agents run precalentar:charla` la llena para las parejas de la demo), luego Claude (`MODELO_TEXTO`, herramienta forzada `dar_charla`, presupuesto `charla`) y, si no, la plantilla. Con `DEMO=1` o el tope diario de la persona agotado no se llama a Claude.
- **Lo que te gustaría llevarte** lo escribe cada persona en la app y se queda en el iPhone: no se envía.

## Motor (`server/agents/index.ts`) que usa el servidor

```ts
etiquetar(p: PerfilTexto): Promise<Etiquetas>                 // en caché por id + hash
proponerSemana(ids?: string[]): Promise<Map<string, PropuestaMotor[]>>   // reparto de toda la comunidad
proponerPara(id: string): Promise<PropuestaMotor[]>          // usuario nuevo, sin esperar a la semana
turnoEntrevista(historial, perfilNova?): Promise<{ pregunta?, terminado, perfil? }>
importarNova(consulta: string): Promise<PerfilTexto | null>   // Nova Recruiter, con caché y modo demo
configurarFuente(f: { personas: () => Persona[], relaciones: Relacion[] }): void   // el servidor pasa kit + usuarios reales
registrarSenal(s: { de: string, a: string, tipo: "acepta"|"pasa"|"tap"|"servido"|"no_servido"|"gracias" }): void
```

`PropuestaMotor = { a, b, puntuacion, puntuacion_a, puntuacion_b, porque_para_a, porque_para_b, pregunta, citas: Cita[], verificada }`.

Notas:
- **Sandbox del equipo de la demo (v1.7, solo con atajos).** Es del equipo cualquier usuario cuyo nombre, sin mayúsculas, tildes ni espacios, acabe en 1 («alvaro1», «Ángel 1»), o los correos de `DEMO_EQUIPO` si existe. El equipo solo se ve entre sí: sus cartas son el resto del equipo (una por compañero, sin elección de 6 ni sobres del kit) y crecen cuando se da de alta otro. `GET /api/propuestas` no tiene límite de ritmo para el equipo, porque la app consulta cada 4 s esperando a los demás.
- **Elección de 3 entre 6 sobres (#150, opt-in).** Solo si la app la pide: `eleccion: true` en `POST /api/perfil` y `?eleccion=1` en `GET /api/propuestas` (TestFlight y apps viejas reciben lo de siempre, 3 como mucho). Sin tabla nueva: las candidatas son filas de `propuestas` con `a = yo` y `evento = 'candidata'`; las no elegidas quedan en `'descartada'` esa semana (nadie las ve, no ocupan hueco al otro lado, no llaman a `registrarSenal`). Las candidatas son los 6 mejores del motor (`proponerPara` con `cuantas: 6`), con el mismo filtro de anonimato que cualquier propuesta y en el orden del motor. `eleccion` es `null` si ya se eligió esta semana, si ya había propuestas normales, si es del equipo de la demo (v1.7: sandbox, siempre cartas directas con el resto del equipo), si `KITH_ELECCION=0` o si hay 3 candidatas o menos (el servidor las convierte en propuestas normales). Cada GET quita de las candidatas a quien llenó su semana; si quedan `elegir` o menos, pasan solas a propuestas. `nadie_encaja` es `true` solo con `propuestas` vacío y `eleccion` null. `motor_real` = motor real sin degradar; `con_claude` = hay clave de Claude. Interruptor del servidor: `KITH_ELECCION=0` apaga la elección aunque la app la pida (`eleccion` sale siempre `null`).
- **Anonimato antes del revelado.** Todo lo que el servidor devuelve sobre la otra persona (`GET /api/propuestas`, `/api/quedadas*`, `/api/eventos/*/sala`, `agitar`, errores) sale por un único filtro (`server/agents/anonimato.ts`), venga la persona del kit, de Nova o sea un usuario real. Solo puede salir: rol neutro, nivel, ciudad, sector, distancia, porqués y pregunta. Nunca id de persona, nombre, inicial, empresa, universidad, URL, email, teléfono, edad, género ni pistas como "coincidisteis en X" o "trabaja en una de tus empresas objetivo". Los porqués y la pregunta se redactan en segunda persona y sin marcas de género ("esta persona", no "ella"); lo que no pasa el filtro se descarta o se sustituye por un texto neutro. Las citas se devuelven como `{ campo, texto }`. El texto libre de usuarios reales (busca/ofrece/regla/repaso) se limpia al guardarlo.
- **Quedada propuesta por Kith (v1.2).** Al hacer match el servidor crea la quedada en `propuesta` con `propuesta_por: "kith"`: hora = primera franja común de los dos en los próximos 7 días (al menos 1 h después; mañana 10:00, comida 13:30, tarde 18:00, hora de Madrid); si no hay común, la primera de cualquiera de los dos; si ninguno tiene, mañana a las 18:00. Local = el primero de `ordenarLocales` (patrocinados primero dentro de la distancia máxima). La app enseña "Kith os propone: jueves 18:00 en <local>" con **Aceptar** (`/confirmar`) y **Cambiar** (`/proponer`). Las personas del kit tienen una disponibilidad fija por su id y, solo con `DEMO=1` o `ATAJOS_DEMO=1`, aceptan, confirman, llegan y hacen tap solas; en modo real no (ni el evento trae asistentes del kit sembrados). Las propuestas de la semana y la sala nunca traen a quien ya está en tu red ni a quien pasaste. Si una pareja que ya tenía conexión hace tap en una quedada nueva, su conexión pasa a ese café (`donde`, `cuando`, `origen`, `pregunta`). Las quedadas del agitar siguen naciendo `confirmada` en Nova House.
- **Una quedada viva por par.** Si dos personas ya tienen una quedada que no está `cancelada` ni `conectados`, otro match entre ellas reutiliza esa misma (`quedada_id` igual), no crea otra.
- **Límites de ritmo** (en memoria, por IP y por usuario; la IP sale de `CF-Connecting-IP` o `X-Forwarded-For` solo si la petición llega del propio iMac). Valores por defecto y variable para cambiarlos:

  | Qué | Por defecto | Variable `KITH_LIMITE_…` |
  |---|---|---|
  | `POST /api/alta`, por IP (no se aplica con `DEMO=1`: en un evento toda la sala comparte wifi) | 200 / hora | `ALTAS_IP_HORA` |
  | `POST /api/alta`, todo el servidor | 300 / hora | `ALTAS_GLOBAL_HORA` |
  | `POST /api/demo/entrar`, por IP | 60 / hora | `DEMO_IP_HORA` |
  | `POST /api/perfil`, por usuario | 6 / hora | `PERFIL_HORA` |
  | Entrevistas nuevas (`historial` vacío), por usuario | 6 / hora | `ENTREVISTA_HORA` |
  | Turnos de entrevista, por usuario | 80 / hora | `TURNOS_HORA` |
  | `GET /api/propuestas` (solo si la semana no está llena y llama al motor) y `/eventos/:id/sala`, por usuario | 60 / hora | `PROPUESTAS_HORA` |
  | `POST /api/eventos/:id/agitar`, por usuario | 30 / hora | `AGITAR_HORA` |
  | `POST /api/demo/pareja`, por usuario | 20 / hora | `PAREJA_HORA` |
  | Cualquier ruta, por usuario | 240 / minuto | `USUARIO_MIN` |
  | Cualquier ruta, por IP | 900 / minuto | `IP_MIN` |

  `KITH_LIMITES=0` los apaga. Con `DEMO=1` van apagados (ensayar desde la wifi del evento no bloquea la demo); `KITH_LIMITES=1` los enciende también ahí. Los contadores están en memoria: reiniciar el servidor los pone a cero. Los tests los tienen apagados salvo en `abuso.test.ts`.
  La IP del cliente sale de `CF-Connecting-IP` / `X-Forwarded-For` solo si la conexión llega del proxy: 127.0.0.1, o también la red privada (10/8, 172.16/12, 192.168/16) con `KITH_PROXY_RED_PRIVADA=1`, que es el caso del nginx en Docker del iMac. Usarla solo si el puerto del servidor no está publicado fuera de esa red.
- **Presupuesto de Claude por persona.** Además del tope total (`KITH_PRESUPUESTO_USD`, 25 $), cada persona puede gastar como máximo `KITH_PRESUPUESTO_USUARIO_USD` (0,10 $) al día (UTC). Pasado ese tope, sus propuestas y su entrevista salen del motor sin IA (la plantilla): no hay error, solo menos finura. Lo gastado se mide mirando cuánto sube `server/agents/estado/gasto.json` durante cada llamada, así que con muchas personas a la vez el reparto es aproximado.
- **Sign in with Apple.** La app puede mandar `identity_token` (el `identityToken` de `ASAuthorizationAppleIDCredential`, en UTF-8). El servidor lo comprueba con las claves de `https://appleid.apple.com/auth/keys` (RS256, `iss` = `https://appleid.apple.com`, `aud` = `com.antonioriveroto.kith` o `com.laaabs.kith` —`KITH_APPLE_AUDIENCIAS` lo cambia—, no caducado, `sub` = `apple_user`). Al arrancar con `npm start` es obligatorio fuera de `DEMO=1` (salvo cuentas `demo-…`); `KITH_APPLE_VERIFICAR=0` lo apaga y `=1` lo fuerza también en demo. Si no es obligatorio, un `apple_user` que ya tiene cuenta tampoco entra sin token válido (409). `nombre` solo hace falta para crear la cuenta: Apple solo lo manda la primera vez, así que al volver a entrar puede llegar vacío y se devuelve la cuenta existente (con su `busca`/`ofrece`: la app salta el cuestionario si ya están). Una cuenta nueva sin nombre da 400 `Falta tu nombre.` y la app lo pide. Si llega `email` en una cuenta nueva (no demo) se guarda también como registro (cuenta en `/api/stats`). Las cuentas `demo-…` son siempre nuevas: el servidor les añade un sufijo aleatorio.
- Si tú aceptas y el otro pasa, sigues viendo `aceptada` (no se revela el rechazo) hasta que caduca.
- `PerfilTexto` = los campos de `Persona` en `server/agents/personas.ts` (puesto, empresa, ciudad y respuestas p09…p26).
- **Comunidades (v1.3).** Cada usuario tiene `comunidades` (ids internos `nova`, `claude-community-madrid`; los 200 del kit en `nova`, los 40 del evento E001 también en `claude-community-madrid`). Las propuestas, la sala del evento y el agitar solo juntan a personas que comparten alguna; el servidor lo comprueba siempre antes de guardar una propuesta, tenga el motor real o el stub. `Quedada.a_ciegas` (v1.6): siempre `true`.
- **Presentaciones en el servidor (v1.4).** Bruno nunca ve un rechazo: si Carla dice que no, su tarjeta sigue en `propuesta`; Ana sí ve `rechazada`. Carla (y cualquiera que no esté en la presentación) recibe 404 en las acciones mientras Ana no haya presentado; un participante con otro papel recibe 403. `quedada_id` solo lo ven Bruno y Carla. Las propuestas del café directo llevan `evento = "presentacion"` en la base y no cuentan en las 3 semanales; el tap de un café directo contra una persona del kit conecta solo. En esa quedada `otro.rol` va vacío (el puesto no se ve antes del café).
- **Demo de presentaciones (v1.4).** Dos iPhone (Ana y Bruno); Carla es una persona del kit que acepta sola a los 3 s, salvo que alguien la esté viendo desde un móvil ("Ver como Carla", token usado en los últimos 3 min): entonces decide quien la ve. Con `DEMO=1` `GET /api/red` de R031 (Ana en la demo; Bruno es R038 y Carla, R037) trae sus encuentros sembrados (335 en todo el kit) de `server/data/demo/red-sembrada.json` (todos ya pasados, no generan presentaciones) y el café de hace 2 h con la pareja, que es el que `POST /api/demo/adelantar` deja a 26 h. `CARLA_ACEPTA_MS` cambia los 3 s. En Yo hay un botón oculto "Ver como Carla" para enseñar su tarjeta. Basta un sentido: Ana presenta a Carla a Bruno.
- `/api/salud` añade `motor: "real" | "stub"` y `motivo`.
- **Gracias con rasgo (v1.5).** `Gracias = { id, conexion_id, de: PersonaRevelada, a: PersonaRevelada, rasgos: string[], texto?: string, reaccion?: "alegrado", creada: ISO }`. Solo existen después del tap, así que llevan a las dos personas reveladas. No hay estado de leído ni rachas: quien envía solo ve `reaccion` si la otra persona contesta "Me ha alegrado el día". Para el motor es la señal más fuerte (`registrarSenal` con `tipo: "gracias"`, +1,5). Demo (`DEMO=1`): si la otra persona es del kit, a los `GRACIAS_KIT_MS` (3 s) te devuelve unas gracias con un rasgo fijo por su id y sin texto.
