# Prueba con dos iPhone reales (antes de la demo)

iPhone del equipo: 13 en adelante. El 13 tiene flecha con UWB directo; del 14 en adelante la flecha necesita la ayuda de cámara (moved el móvil un poco al abrir Buscar hasta que aparezca).

## Demo de dos personas desde cero (Álvaro y Ángel)

1. En el Mac: `npm run reset` y `npm run demo:dos`. Es el servidor real con atajos (`ATAJOS_DEMO=1`): `/api/salud` debe dar `demo: false` y `atajos: true`. Con `npm run demo` no vale, porque simula el encuentro con un solo móvil.
2. Cada uno hace el alta en su iPhone con su nombre y **el mismo número al final**: «Ángel Martín 1» y «Álvaro Carpintero 1». Para repetir sin borrar la base, usad otro número («… 2»).
3. En cuanto el segundo termina el alta, el servidor os empareja: sois la primera carta de la tirada de los dos, con el porqué del motor. Si el primero ya estaba en Hoy, la carta le aparece sola en unos 4 s.
4. Aceptáis los dos: match y quedada con el sitio y la hora que propone Kith. El primero que acepta va solo a Quedadas cuando acepta el segundo.
5. Los dos aceptáis la propuesta de Kith (o uno la cambia y el otro la confirma). Después, «He llegado» en los dos y los pasos 3 a 10 de abajo: juntar los iPhone, revelado y agitar en el evento.

## Demo de Antonio y Álvaro por TestFlight (sin Mac)

1. **Servidor con HTTPS** en modo `demo:dos`: `npm run reset` y `npm run demo:dos` (`ATAJOS_DEMO=1`, sin `DEMO`), con `ANTHROPIC_API_KEY` en el `.env` para que el porqué lo escriba Claude. `/api/salud` debe dar `demo: false` y `atajos: true`. Mientras laaabs-2 no responda, sirve el de Antonio (`https://kith.antonioriveroto.com`) actualizado a esta rama.
2. **Build:** `SERVER_URL=https://kith.antonioriveroto.com ios/scripts/testflight.sh`. El script comprueba antes que ese servidor responde y lo graba en la build, sin tocar ningún archivo.
3. **Equipo:** en el `.env` del servidor, `DEMO_EQUIPO=` con los correos que cada uno pone en el alta, separados por comas. Cada uno entra con «Entrar con la demo» y su correo. A cada uno le salen los demás del equipo como primeras cartas, a ciegas y con su porqué. Sin `DEMO_EQUIPO`, valen los nombres `angel1`, `antonio1` y `alvaro1`. **Para repetir:** Yo › Demo › **Empezar la demo otra vez**. Borra la carta, la quedada y la conexión entre vosotros y os pone otra carta. Vale también con cuentas ya creadas, sin `npm run reset`.
4. **Aceptáis los dos** y luego la quedada que propone Kith. **He llegado** no tiene ventana de hora con los atajos. Buscar, juntar los iPhone, revelado y Tus kith. El tap funciona como AirDrop: si abrís Buscar con los iPhone ya juntos, separadlos un palmo y volved a juntarlos.
5. **Evento:** con un servidor de demo, «Estoy en el sitio» viene activado la primera vez (Yo › Demo). El check-in no mira dónde estáis. Agitad a la vez (± 3 s) y os encontráis.
6. Recorrido cubierto por `server/api/demo-pareja-recorrido.test.ts`.

## Prueba completa

1. **Preparación**
   - Mac enchufado y awaaake activo. Borrar `server/data/kith.db` (o `npm run reset`) y arrancar el servidor de la demo.
   - `/api/salud` debe dar `demo: false`.
   - Los dos iPhone en el mismo Wi‑Fi que el Mac (o con la URL de `npm run tunel`), Bluetooth activo, hora automática.
   - En Yo › Servidor, poner la IP del Mac (`http://192.168.x.x:8787`) o la URL del túnel y pulsar **Probar**: debe decir "Conectado.". Mejor aún, compilar con `ios/Config/Server.local.xcconfig` (ver `ios/README.md`) para que venga puesta.
   - Ningún simulador con Kith abierto en la misma red.
2. **Permisos**: en cada iPhone, Yo › **Preparar este iPhone para la demo** y aceptar todo (red local, dispositivos cercanos, cámara, ubicación). Cerrar y abrir la app. Nunca aceptarlos delante del jurado.
3. **Quedada**: los dos "He llegado". En Buscar la distancia baja en los dos y sale "Conectado con el otro iPhone". Juntar la parte de arriba de los móviles: los dos llegan al revelado con la persona correcta.
4. **Repetir** el paso 3 con la misma pareja sin borrar la base: los dos deben conectar otra vez.
5. **Cerrar y abrir** Buscar en uno: la distancia vuelve.
6. **Bloqueo**: 60 s sin tocar en Buscar: la pantalla no se apaga y siguen conectados.
7. **Red caída**: quitar el Wi‑Fi del Mac 10 s durante Buscar: la app reintenta y nunca revela a una persona inventada.
8. **Agitar**: check-in en los dos y agitar a la vez: los dos ven al otro. Con 4 s de diferencia: "Nadie ha agitado", nunca una persona del dataset. Un golpe en la mesa o andar con el móvil no debe dispararlo. Tras un tap en el evento, volver a agitar funciona.
9. **Plan B**: si el tap no salta en ~5 s, "Estamos juntos" está siempre a la vista; basta con que lo pulse uno (el otro dispara solo por Multipeer).
10. **Flecha**: en el 13 aparece sola; en el 14+ sale "Mueve un poco el iPhone para orientar la flecha" hasta que la cámara converge (hace falta luz). Si no hay flecha, la distancia sigue bajando: guiaos por el número.

11. **Presentaciones (Ana, Bruno y Carla)**. El servidor tiene que tener los atajos activos: `DEMO=1`, o `ATAJOS_DEMO=1` en un servidor real (#94; `/api/salud` debe dar `atajos: true`).
    - iPhone A: Yo › sección de demo › **Entrar como Ana (R031)**. iPhone B: **Entrar como Bruno (R038)**. Los dos caen en Tus kith y se ven en Mi red (café sembrado de hace 2 h).
    - En A, **Adelantar 24 h**: Ana ve la tarjeta para presentarle a Carla (R037, private equity) a Bruno, con el porqué «Pasar de banca de inversión a un fondo de private equity».
    - Bruno ve el porqué sin el nombre. Probad **Pedírselo a Ana** en B: a Ana le sale «pedida».
    - Ana presenta. A los ~3 s Carla acepta sola (`CARLA_ACEPTA_MS`) y Bruno ya ve a Carla.
    - **Ver como Carla** en A enseña su tarjeta con quién la presenta (Ana, #95), sin puesto ni empresa. **Volver** devuelve la sesión de Ana.
    - Para repetir: `npm run reset` y reiniciar el servidor; la red se vuelve a sembrar.
12. **Antes del jurado**: quitar `ATAJOS_DEMO` del servidor público si no se va a enseñar en directo (deja entrar como cualquier persona del kit).

Origen: revisión del código del tap y del agitar (sábado 12, madrugada). Los 16 arreglos están aplicados; esta lista es lo que solo se puede comprobar con dos iPhone.
