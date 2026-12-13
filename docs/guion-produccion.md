# Guion: Kith en producción (laaabs-2, https://kithbynova.com)

Lista para dejar el servicio de producción completo. Cada paso dice quién lo hace y cómo se comprueba. **Las claves y las sesiones nunca pasan por el tablón ni por GitHub:** se escriben directamente en el servidor.

## Estado (13 dic, mañana)

- **Hecho:**
  - laaabs-2 tiene Docker, los puertos 80/443 abiertos y Caddy con Let's Encrypt para kithbynova.com y www;
  - el DNS apunta a 51.91.124.174;
  - la landing está en `/` y la API en `/api/`;
  - redesplegar: `scripts/desplegar-laaabs2`.
- **Acceso SSH:** `ubuntu@laaabs-2` por Tailscale, con las claves de Ángel y Álvaro.
- **Falta:** las claves de Claude y de Nova, la build de TestFlight hacia producción y el endurecimiento de después de la hackathon.

## 1. Claude (ANTHROPIC_API_KEY): quien tenga la clave del equipo

1. Entra al servidor y edita el `.env`:
   `ssh -t ubuntu@laaabs-2 'nano ~/kith/.env && cd ~/kith && sudo docker compose --profile https up -d'`
2. Rellena `ANTHROPIC_API_KEY=` y guarda.
3. **Comprueba:** `curl -s https://kithbynova.com/api/salud` ya no dice `sin ANTHROPIC_API_KEY`.
4. **Gasto:** el servidor tiene un tope en el código (25 $). El coste por alta y por pareja está en `docs/coste-claude.md`.

## 2. Nova Recruiter (sesión OAuth): Antonio

Nova no usa clave: usa un archivo de sesión. Su refresh token es de **un solo uso**, así que solo un servidor puede usarlo a la vez.

1. Antonio copia su sesión al servidor:
   `scp server/nova/.nova-auth.json ubuntu@laaabs-2:kith/datos/nova-auth.json`
   Si no tiene acceso, que mande su clave pública y Ángel la añade.
2. En `~/kith/.env`: `NOVA_AUTH_FILE=/app/datos/nova-auth.json`. Revisa en compose.yaml la ruta interna del volumen `./datos`.
3. Reinicia con `cd ~/kith && sudo docker compose --profile https up -d`.
4. **El iMac de Antonio deja de usar Nova** desde ese momento, porque si no, uno de los dos recibe `invalid_grant`.
5. **Comprueba:** con una alta nueva, las propuestas salen con `origen` Nova y en los logs no aparece `invalid_grant`:
   `ssh ubuntu@laaabs-2 'cd ~/kith && sudo docker compose logs kith | tail -50'`

## 3. Equipo de la demo: quien tenga acceso al servidor

- En `~/kith/.env`: `DEMO_EQUIPO=` con los correos del equipo, separados por comas.
- Sin eso, cualquier persona que se registre con un nombre acabado en 1 entra en el equipo.
- Los correos van solo al servidor.
- Reinicia igual que en los pasos anteriores.

## 4. App: Antonio

1. Fusiona en main todo lo que vaya a la demo.
2. Redespliega con `scripts/desplegar-laaabs2`, para que el servidor y la app vayan en el mismo main.
3. Sube a TestFlight una build **Release**, que ya apunta a `https://kithbynova.com`. No hace falta `SERVER_URL`.
4. Avisa en el tablón con el número de build.
5. Cuando esté en TestFlight, apaga los servidores temporales (el iMac de Antonio y el Mac de Álvaro).

## 5. Comprobación de punta a punta: Ángel y Álvaro, con dos iPhone

Instala la build de TestFlight y recorre:

1. alta;
2. carta del equipo;
3. aceptar y match;
4. quedada;
5. «He llegado»;
6. flecha;
7. tap;
8. revelado;
9. Tus kith.

Comprueba además el evento con check-in y agitar, y la lista de espera de la landing desde Safari en el móvil. Si algo falla, se apunta en el tablón con el paso y lo que se ve.

## 6. Copias y logs: quien tenga acceso al servidor

- **Bases:** `~/kith/datos/kith.db` y `~/kith/datos/altas.db`. Copia rápida antes de cada despliegue:
  `ssh ubuntu@laaabs-2 'cd ~/kith && tar czf ~/backup-$(date +%F-%H%M).tgz datos'`
- **Logs:**
  `ssh ubuntu@laaabs-2 'cd ~/kith && sudo docker compose --profile https logs -f --tail 100'`

## 7. Después de la hackathon

1. Quita `ATAJOS_DEMO=1` del `.env`. Mientras está puesto, cualquiera puede entrar como una persona del kit.
2. Fuera de DEMO, deja la verificación de Sign in with Apple activada, que es lo que viene por defecto.
3. Rota la clave de Claude si ha pasado por alguna máquina compartida.
4. Pon copias automáticas de `datos/` (cron diario) y avisos de caída (un ping a `/api/salud`).
