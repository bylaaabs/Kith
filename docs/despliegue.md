# Despliegue en laaabs-2 (API de Kith y landing)

De un servidor vacío a `/api/salud` respondiendo. Todo corre en Docker: no hace falta Node en la máquina.

## Qué hay
- `Dockerfile`: imagen con Node 26, la API y las dependencias del motor (Claude) y de Nova.
- `compose.yaml`: el servicio `kith` (API de la app, puerto `PORT`), el servicio `landing` (web con alta, puerto `LANDING_PORT`; código en `web/landing/`) y, opcional, el túnel de Cloudflare (perfil `tunel`). No hay Workers ni D1: todo corre en laaabs-2.
- `./datos/` (se crea solo, no se versiona): base de datos de la app (`kith.db`), altas de la landing (`altas.db`), estado del motor y sesión de Nova. Es lo único que hay que conservar entre despliegues.
- `.env` (copia de `.env.example`, no se versiona): claves y ajustes.

## 1. Preparar (una vez)
Requisitos: Docker con el plugin `compose` y `git`.

```bash
git clone https://github.com/bylaaabs/Claude-x-Nova.git kith && cd kith
cp .env.example .env
nano .env    # ANTHROPIC_API_KEY, NOVA_API_KEY, PORT y, si hay túnel, TUNNEL_TOKEN
```

Sesión de Nova: el login abre un navegador, así que se hace en un portátil (`cd server/nova && node login.ts`) y se copia el archivo al servidor:

```bash
mkdir -p datos
scp server/nova/.nova-auth.json laaabs-2:~/kith/datos/nova-auth.json
```

Sin ese archivo el servidor arranca igual y usa la caché de Nova versionada.

## 2. Arrancar
Hay tres formas. **Para la app de TestFlight y la demo, la C** (iOS exige https y la C no depende de Cloudflare).

**A. Puerto abierto (http, para probar)**
```bash
docker compose up -d --build
curl http://IP:PUERTO/api/salud     # {"ok":true,...}
```
Abre `PORT` en el firewall. Con http, la app de iOS solo llega si se desactiva ATS: no lo uses para TestFlight.

**B. Túnel de Cloudflare (descartada)**
Sin subdominio `api` la landing y la app comparten `kithbynova.com`, y las dos tienen `/api/alta`: el túnel no puede repartirlas (Caddy sí, por la cabecera Origin). Además, en España el túnel se bloquea en horario de LaLiga. Usa la C.

**C. HTTPS directo con Caddy (recomendado para la demo, sin Cloudflare)**
En España, en horario de LaLiga, se bloquean IPs de Cloudflare: el túnel (B) y cualquier web tras su proxy pueden dejar de cargar justo durante la demo. Con Caddy no hay Cloudflare de por medio: el dominio apunta directamente a laaabs-2 y Caddy saca solo los certificados de Let's Encrypt.
1. En Nominalia (lo hace Antonio, sin cambiar los nameservers ni tocar MX, SPF y DMARC): registros A de `kithbynova.com` y `www` hacia la IP pública de laaabs-2. **No hay subdominio `api`**: la app y la landing van por el mismo dominio y Caddy reparte las rutas (ver el `Caddyfile`).
2. En laaabs-2, los puertos 80 y 443 abiertos (TCP; 443 también UDP para HTTP/3).
3. En el `.env`: `KITH_DOMINIO=kithbynova.com`, `BIND=127.0.0.1` y `KITH_PROXY_RED_PRIVADA=1`, para que la API vea la IP real de cada persona que le pasa Caddy.
4. Arranca y comprueba:
```bash
docker compose --profile https up -d --build
curl https://kithbynova.com/api/salud      # servidor de la app
curl https://kithbynova.com/api/stats      # landing
```
Los certificados se guardan en `./datos/caddy`. Probado en local con `KITH_DOMINIO=localhost`: la API, la landing y el alta funcionan por https, y http redirige a https.

## 3. Apuntar la app (build de TestFlight)
Ya está en `ios/Config/Kith.xcconfig`: la configuración **Release** (la de TestFlight) usa `https://kithbynova.com`; **Debug** sigue en `localhost` o en lo que ponga tu `Server.local.xcconfig`. Con https no hace falta ninguna excepción de ATS (las IPs no se pueden poner como excepción: por eso hace falta un dominio). Antes de subir la build, ejecuta `scripts/comprobar-servidor-release.sh`: lee la URL de Release del xcconfig, comprueba que tiene DNS y que `/api/salud` responde, y sale con error si no (sin eso, todos los iPhone de TestFlight abren en «Sin conexión con Kith»).

## 4. Actualizar
```bash
git pull
docker compose --profile https up -d --build    # --profile tunel con la opción B; sin perfil con la A
```
`./datos` no se toca: los usuarios y las quedadas siguen ahí.

## 5. Logs y estado
```bash
docker compose ps                     # "healthy" cuando /api/salud responde
docker compose logs -f kith           # API
docker compose logs -f landing        # landing
docker compose logs -f tunel          # túnel
```

## Modo demo
`DEMO=1` en el `.env` y `docker compose up -d`: sin Claude ni Nova, con las personas del kit. Sirve de plan B si falla la red o las APIs.

**Atajos de demo con el motor real (`ATAJOS_DEMO=1`)**: Claude y Nova siguen funcionando, pero se abren las rutas de demo: entrar como una persona del kit (`/api/demo/entrar`, por ejemplo Ana = R031 y Bruno = R038), emparejar a dos del kit (`/api/demo/pareja`) y adelantar 24 h (`/api/demo/adelantar`). Sin él, esas rutas dan 404 o 403 en el servidor público.
- **Cuidado:** con `ATAJOS_DEMO=1`, cualquiera que tenga la URL puede entrar como cualquier persona del kit. No hay token ni lista de IPs.
- Úsalo solo mientras dure el hackathon (ensayos y demo en directo). Después, quítalo del `.env` y aplica con `docker compose up -d`.

## Altas en el evento
- **Sign in with Apple** se comprueba siempre fuera de `DEMO=1` (firma de Apple y bundle id). Solo para pruebas: `KITH_APPLE_VERIFICAR=0`.
- **Límite de altas por IP**: 200 por hora (en una sala todos salen por la misma wifi). Con `DEMO=1` no se aplica y solo queda el tope global (`KITH_LIMITE_ALTAS_GLOBAL_HORA`, 300 por hora). Para subirlo: `KITH_LIMITE_ALTAS_IP_HORA=500` en el `.env`.

Para empezar de cero: `docker compose down && rm -rf datos` (borra todos los usuarios).

## Desplegar en un comando (laaabs-2, en marcha desde el 13 dic)

`https://kithbynova.com` sirve la landing y la API (`/api/…`) desde laaabs-2, con Caddy y Let's Encrypt.

- **Redesplegar main:** `scripts/desplegar-laaabs2`, desde tu Mac. Con una rama o un SHA: `scripts/desplegar-laaabs2 <ref>`.
- **Requisitos:**
  - Tailscale;
  - la clave de laaabs cargada en el agente: `ssh-add --apple-use-keychain ~/.ssh/laaabs_ed25519`.
- **Qué hace:** copia el código con `git archive`, sin credenciales en el servidor. Conserva `~/kith/.env` y `~/kith/datos`, hace `docker compose --profile https up -d --build` y comprueba `/api/salud` desde fuera.
- **Claves:** solo en `~/kith/.env` del servidor. Para cambiarlas: `ssh -t laaabs-2 'nano ~/kith/.env && cd ~/kith && sudo docker compose --profile https up -d'`.
- **Después del hackathon:** quita `ATAJOS_DEMO=1` del `.env` y aplícalo con el mismo comando.
