# Prueba con dos iPhone reales (antes de la demo)

iPhone del equipo: 13 en adelante. El 13 tiene flecha con UWB directo; del 14 en adelante la flecha necesita la ayuda de cámara (moved el móvil un poco al abrir Buscar hasta que aparezca).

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

Origen: revisión del código del tap y del agitar (sábado 12, madrugada). Los 16 arreglos están aplicados; esta lista es lo que solo se puede comprobar con dos iPhone.
