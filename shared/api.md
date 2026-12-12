# Contrato app iOS ↔ servidor ↔ motor (v1.2)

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
  distancia_km?: number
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
  pregunta: string
}
type PersonaRevelada = { id: string, nombre: string, foto_url?: string, puesto: string, empresa: string, ciudad: string }
type Conexion = { id: string, otra: PersonaRevelada, donde: string, cuando: string,
                  pregunta?: string, servido?: boolean, origen: "quedada" | "evento" | "encuentro" }
type Usuario = { id: string, nombre: string, puesto: string, empresa: string, ciudad: string,
                 foto_url?: string, busca: string[], ofrece: string[], regla?: string, nova_importado: boolean,
                 disponibilidad: Franja[],    // v1.2
                 demo?: true }                // solo si la cuenta se creó con "Entrar con la demo" (persona del kit). La app pinta los sellos de verificación únicamente en ese modo
// v1.2. Entre semana (lab) o fin de semana (fin) × mañana 9-12 / comida 13-16 / tarde 17-20, hora de Madrid.
type Franja = "lab-manana" | "lab-comida" | "lab-tarde" | "fin-manana" | "fin-comida" | "fin-tarde"
```

## Endpoints

| Método y ruta | Entrada | Salida |
|---|---|---|
| `GET /api/salud` | | `{ ok, demo, version, motor, motivo, motor_degradado }`. `demo` es `true` solo si el servidor arrancó con `DEMO=1`; que el motor real falle o sea el stub va aparte en `motor_degradado` (la app no simula nada por eso) |
| `POST /api/demo/entrar` | `{ persona_id: "R007" }` | `{ token, usuario: Usuario }` |
| `POST /api/alta` | `{ apple_user: string, nombre: string, email?: string, nova_perfil?: string, disponibilidad?: Franja[], identity_token?: string }` (`nova_perfil`: URL o texto para buscar en Nova Recruiter; `identity_token`: el `identityToken` de Apple en texto, ver "Sign in with Apple") | `{ token, usuario: Usuario }` con el perfil importado de Nova si lo hay. `401` si el token de Apple no vale; `409` si esa cuenta ya existe y no llega su token |
| `POST /api/entrevista/turno` | `{ historial: {quien:"agente"\|"yo", texto}[] }` (la voz se transcribe en el iPhone) | `{ pregunta?: string, terminado: boolean, usuario?: Usuario }` (al terminar guarda busca/ofrece/regla) |
| `POST /api/perfil` | `{ rol: string, ciudad: string, busca: string[], ofrece: string[], regla?: string }` (alta sin chat, todo de una vez) | `{ usuario: Usuario, candidatos: number }` (candidatos = personas del dataset y de Nova entre las que se busca). 400 si busca u ofrece quedan vacíos tras quitar datos personales. Lanza la búsqueda en Nova en segundo plano |
| `GET /api/yo` | | `Usuario` |
| `PUT /api/yo` | `{ disponibilidad: Franja[] }` (v1.2; ids desconocidos se ignoran) | `Usuario` |
| `POST /api/repaso` | `{ texto }` (repaso semanal de 30 s). Se guarda sin URL, email, teléfono, edad, nombre ni empresa y con máximo 300 caracteres; si no queda nada, 400 | `Usuario` |
| `GET /api/propuestas` | | `{ semana, propuestas: Propuesta[], nadie_encaja: boolean }` |
| `POST /api/propuestas/:id/responder` | `{ acepta: boolean }` | `Propuesta` (si el otro ya aceptó → `match` y `quedada_id`; la quedada nace ya propuesta por Kith, ver Notas). **409** si la propuesta está `caducada` (de otra semana): no crea nada |
| `GET /api/quedadas` | | `Quedada[]` |
| `GET /api/quedadas/:id` | | `Quedada` (la app la consulta cada 2 s en Buscar) |
| `POST /api/quedadas/:id/proponer` | `{ local_id, hora }` | `Quedada` ("Cambiar": también sobre la propuesta de Kith; pasa a `propuesta_por: "yo"` y la confirma el otro). `local_id` tiene que ser uno de `GET /api/locales?quedada=:id`; `hora`, ISO 8601 futura (máximo 30 días) dentro de 9-12, 13-16 o 17-20 hora de Madrid. Si no, `400` |
| `POST /api/quedadas/:id/confirmar` | | `Quedada`. Si `propuesta_por = "kith"`, marca `yo_acepto` y pasa a `confirmada` cuando han aceptado los dos. Si la propuso una persona, la confirma la otra (409 si la confirma quien la propuso) |
| `POST /api/quedadas/:id/llegado` | `{ ni_token?: string }` | `Quedada` |
| `POST /api/quedadas/:id/cancelar` | | `Quedada` con `estado: "cancelada"`. La puede cancelar cualquiera de los dos mientras no estén `conectados` (409 si ya lo están). Los dos ven solo "cancelada": no se dice quién, y se borran llegadas y tokens de NearbyInteraction. Cancelar otra vez es inocuo. La propuesta sigue en `match`, pero el par puede volver a quedar con otro match |
| `POST /api/tap` | `{ con: string }`: id del otro (recibido por MultipeerConnectivity) o id de la quedada `Q…` (demo con un solo iPhone, el otro es del kit) | `{ estado: "esperando" \| "conectados", conexion?: Conexion }`. Conecta solo si los dos lo envían en menos de 30 s. Durante esos 30 s, cualquier tap del par (también de una pareja ya conectada en un ensayo) devuelve `conectados` con la misma conexión. En una quedada (también la del agitar) la app manda siempre el id de la quedada |
| `GET /api/red` | | `Conexion[]` |
| `POST /api/conexiones/:id/valoracion` | `{ servido: boolean }` | `Conexion` |
| `GET /api/eventos/actual` | | `{ id, nombre, lugar, asistentes, lat, lon, radio_m }` o `null` (geocerca del evento: centro y radio en metros) |
| `POST /api/eventos/:id/checkin` | | `{ ok }` |
| `GET /api/eventos/:id/sala` | | `{ propuestas: Propuesta[] }` (quién te conviene en la sala, a ciegas) |
| `POST /api/eventos/:id/agitar` | `{ en: string }` (ISO del agitado) | `{ otro?: Ficha, propuesta?: Propuesta }` si otra persona agitó en ±3 s (la propuesta trae `quedada_id`: el tap va en modo quedada). El servidor espera hasta 6 s a que llegue el otro y otros 6 s a la propuesta (timeout del cliente: 16 s). Si nadie llega devuelve `{}` y cierra el agitado: uno que llegue después no se empareja con él. Solo con `DEMO=1` (o `KIT_AGITA=1`) empareja con alguien del kit si no agita nadie más |
| `POST /api/demo/pareja` | `{ a, b, match? }` | `{ propuesta_id, quedada_id? }` (prueba con dos iPhone) |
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
- **Anonimato antes del revelado.** Todo lo que el servidor devuelve sobre la otra persona (`GET /api/propuestas`, `/api/quedadas*`, `/api/eventos/*/sala`, `agitar`, errores) sale por un único filtro (`server/agents/anonimato.ts`), venga la persona del kit, de Nova o sea un usuario real. Solo puede salir: rol neutro, nivel, ciudad, sector, distancia, porqués y pregunta. Nunca id de persona, nombre, inicial, empresa, universidad, URL, email, teléfono, edad, género ni pistas como "coincidisteis en X" o "trabaja en una de tus empresas objetivo". Los porqués y la pregunta se redactan en segunda persona y sin marcas de género ("esta persona", no "ella"); lo que no pasa el filtro se descarta o se sustituye por un texto neutro. Las citas se devuelven como `{ campo, texto }`. El texto libre de usuarios reales (busca/ofrece/regla/repaso) se limpia al guardarlo.
- **Quedada propuesta por Kith (v1.2).** Al hacer match el servidor crea la quedada en `propuesta` con `propuesta_por: "kith"`: hora = primera franja común de los dos en los próximos 7 días (al menos 1 h después; mañana 10:00, comida 13:30, tarde 18:00, hora de Madrid); si no hay común, la primera de cualquiera de los dos; si ninguno tiene, mañana a las 18:00. Local = el primero de `ordenarLocales` (patrocinados primero dentro de la distancia máxima). La app enseña "Kith os propone: jueves 18:00 en <local>" con **Aceptar** (`/confirmar`) y **Cambiar** (`/proponer`). Las personas del kit tienen una disponibilidad fija por su id y aceptan solas. Las quedadas del agitar siguen naciendo `confirmada` en Nova House.
- **Una quedada viva por par.** Si dos personas ya tienen una quedada que no está `cancelada` ni `conectados`, otro match entre ellas reutiliza esa misma (`quedada_id` igual), no crea otra.
- **Límites de ritmo** (en memoria, por IP y por usuario; la IP sale de `CF-Connecting-IP` o `X-Forwarded-For` solo si la petición llega del propio iMac). Valores por defecto y variable para cambiarlos:

  | Qué | Por defecto | Variable `KITH_LIMITE_…` |
  |---|---|---|
  | `POST /api/alta`, por IP | 10 / hora | `ALTAS_IP_HORA` |
  | `POST /api/alta`, todo el servidor | 300 / hora | `ALTAS_GLOBAL_HORA` |
  | `POST /api/demo/entrar`, por IP | 60 / hora | `DEMO_IP_HORA` |
  | `POST /api/perfil`, por usuario | 6 / hora | `PERFIL_HORA` |
  | Entrevistas nuevas (`historial` vacío), por usuario | 6 / hora | `ENTREVISTA_HORA` |
  | Turnos de entrevista, por usuario | 80 / hora | `TURNOS_HORA` |
  | `GET /api/propuestas` y `/eventos/:id/sala`, por usuario | 60 / hora | `PROPUESTAS_HORA` |
  | `POST /api/eventos/:id/agitar`, por usuario | 30 / hora | `AGITAR_HORA` |
  | `POST /api/demo/pareja`, por usuario | 20 / hora | `PAREJA_HORA` |
  | Cualquier ruta, por usuario | 240 / minuto | `USUARIO_MIN` |
  | Cualquier ruta, por IP | 900 / minuto | `IP_MIN` |

  `KITH_LIMITES=0` los apaga. Los tests los tienen apagados salvo en `abuso.test.ts`.
  La IP del cliente sale de `CF-Connecting-IP` / `X-Forwarded-For` solo si la conexión llega del proxy: 127.0.0.1, o también la red privada (10/8, 172.16/12, 192.168/16) con `KITH_PROXY_RED_PRIVADA=1`, que es el caso del nginx en Docker del iMac. Usarla solo si el puerto del servidor no está publicado fuera de esa red.
- **Presupuesto de Claude por persona.** Además del tope total (`KITH_PRESUPUESTO_USD`, 25 $), cada persona puede gastar como máximo `KITH_PRESUPUESTO_USUARIO_USD` (0,10 $) al día (UTC). Pasado ese tope, sus propuestas y su entrevista salen del motor sin IA (la plantilla): no hay error, solo menos finura. Lo gastado se mide mirando cuánto sube `server/agents/estado/gasto.json` durante cada llamada, así que con muchas personas a la vez el reparto es aproximado.
- **Sign in with Apple.** La app puede mandar `identity_token` (el `identityToken` de `ASAuthorizationAppleIDCredential`, en UTF-8). El servidor lo comprueba con las claves de `https://appleid.apple.com/auth/keys` (RS256, `iss` = `https://appleid.apple.com`, `aud` = `com.antonioriveroto.kith` o `com.laaabs.kith` —`KITH_APPLE_AUDIENCIAS` lo cambia—, no caducado, `sub` = `apple_user`). Con `KITH_APPLE_VERIFICAR=1` es obligatorio (salvo cuentas `demo-…`). Sin la variable es opcional, pero un `apple_user` que ya tiene cuenta no entra sin token válido (409). Las cuentas `demo-…` son siempre nuevas: el servidor les añade un sufijo aleatorio.
- Si tú aceptas y el otro pasa, sigues viendo `aceptada` (no se revela el rechazo) hasta que caduca.
- `PerfilTexto` = los campos de `Persona` en `server/agents/personas.ts` (puesto, empresa, ciudad y respuestas p09…p26).
- `/api/salud` añade `motor: "real" | "stub"` y `motivo`.
