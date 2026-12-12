# Contrato app iOS ↔ servidor ↔ motor (v1)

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
  estado: "eligiendo" | "propuesta" | "confirmada" | "llegado" | "conectados" | "cancelada"
  yo_llegado: boolean, otro_llegado: boolean
  otro_ni_token?: string              // base64 del NIDiscoveryToken del otro, solo cuando los dos han llegado
  pregunta: string
}
type PersonaRevelada = { id: string, nombre: string, foto_url?: string, puesto: string, empresa: string, ciudad: string }
type Conexion = { id: string, otra: PersonaRevelada, donde: string, cuando: string,
                  pregunta?: string, servido?: boolean, origen: "quedada" | "evento" | "encuentro" }
type Usuario = { id: string, nombre: string, puesto: string, empresa: string, ciudad: string,
                 foto_url?: string, busca: string[], ofrece: string[], regla?: string, nova_importado: boolean }
```

## Endpoints

| Método y ruta | Entrada | Salida |
|---|---|---|
| `GET /api/salud` | | `{ ok, demo, version }` |
| `POST /api/demo/entrar` | `{ persona_id: "R007" }` | `{ token, usuario: Usuario }` |
| `POST /api/alta` | `{ apple_user: string, nombre: string, email?: string, nova_perfil?: string }` (`nova_perfil`: URL o texto para buscar en Nova Recruiter) | `{ token, usuario: Usuario }` con el perfil importado de Nova si lo hay |
| `POST /api/entrevista/turno` | `{ historial: {quien:"agente"\|"yo", texto}[] }` (la voz se transcribe en el iPhone) | `{ pregunta?: string, terminado: boolean, usuario?: Usuario }` (al terminar guarda busca/ofrece/regla) |
| `GET /api/yo` | | `Usuario` |
| `POST /api/repaso` | `{ texto }` (repaso semanal de 30 s) | `Usuario` |
| `GET /api/propuestas` | | `{ semana, propuestas: Propuesta[], nadie_encaja: boolean }` |
| `POST /api/propuestas/:id/responder` | `{ acepta: boolean }` | `Propuesta` (si el otro ya aceptó → `match` y `quedada_id`) |
| `GET /api/quedadas` | | `Quedada[]` |
| `GET /api/quedadas/:id` | | `Quedada` (la app la consulta cada 2 s en Buscar) |
| `POST /api/quedadas/:id/proponer` | `{ local_id, hora }` | `Quedada` |
| `POST /api/quedadas/:id/confirmar` | | `Quedada` |
| `POST /api/quedadas/:id/llegado` | `{ ni_token?: string }` | `Quedada` |
| `POST /api/tap` | `{ con: string }`: id del otro (recibido por MultipeerConnectivity) o id de la quedada `Q…` (demo con un solo iPhone, el otro es del kit) | `{ estado: "esperando" \| "conectados", conexion?: Conexion }`. Conecta solo si los dos lo envían en menos de 30 s |
| `GET /api/red` | | `Conexion[]` |
| `POST /api/conexiones/:id/valoracion` | `{ servido: boolean }` | `Conexion` |
| `GET /api/eventos/actual` | | `{ id, nombre, lugar, asistentes, lat, lon, radio_m }` o `null` (geocerca del evento: centro y radio en metros) |
| `POST /api/eventos/:id/checkin` | | `{ ok }` |
| `GET /api/eventos/:id/sala` | | `{ propuestas: Propuesta[] }` (quién te conviene en la sala, a ciegas) |
| `POST /api/eventos/:id/agitar` | `{ en: string }` (ISO del agitado) | `{ otro?: Ficha, propuesta?: Propuesta }` si otra persona agitó en ±3 s |
| `POST /api/demo/pareja` | `{ a, b, match? }` | `{ propuesta_id, quedada_id? }` (prueba con dos iPhone) |
| `GET /api/locales` | `?quedada=Q…` | `Local[]` (patrocinados primero, dentro de la distancia máxima) |

`MultipeerConnectivity`: servicio `kith-tap`; cada iPhone anuncia `{ id, nombre }` y el NI token. El tap se detecta cuando NearbyInteraction da < 0,1 m (o, sin UWB, al pulsar "estamos juntos" con los dos conectados por Multipeer).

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
- Si tú aceptas y el otro pasa, sigues viendo `aceptada` (no se revela el rechazo) hasta que caduca.
- `PerfilTexto` = los campos de `Persona` en `server/agents/personas.ts` (puesto, empresa, ciudad y respuestas p09…p26).
- `/api/salud` añade `motor: "real" | "stub"` y `motivo`.
