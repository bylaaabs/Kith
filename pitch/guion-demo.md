# Guion de la demo (5 minutos)

Fuente de producto: `docs/giro-comunidades.md` (rama `55-giro-comunidades`) y `docs/plan-giro-comunidades.md` (Tasks 13, 14 y 16). Criterios del jurado: 50 % MVP, 25 % negocio, 25 % pitch. Demo en vivo, no vídeo.

## Reparto

| Quién | Qué hace |
|---|---|
| **Antonio** | Habla: problema, negocio y cierre. Lleva el hilo del pitch |
| **Álvaro** | iPhone A (hace de Ana). Cuenta lo que ve el miembro y el motor |
| **Ángel** | iPhone B (hace de Bruno). Pulsa, enseña la pantalla y vigila el reloj |

Suposición: reparto por defecto, cambiarlo si el equipo lo ve distinto. Los tres papeles de las presentaciones: Ana (`presentas`, tiene el contacto), Bruno (`recibes`, le interesa), Carla (`te_presentan`, la presentada).

## Antes de salir al escenario

- Servidor en modo demo (`DEMO=1`), base limpia (`npm run reset`), `/api/salud` en `demo: true`.
- Los dos iPhone con permisos ya aceptados (ver `docs/prueba-dos-iphone.md`). Nunca aceptarlos delante del jurado.
- Pantalla de Álvaro y Ángel en el proyector (los dos iPhone espejados, o uno y luego el otro si solo cabe uno).
- Diapositivas 1 y 2 abiertas. La 3 (producto) queda como respaldo.
- Wi-Fi: la contraseña está en BuilderBase. El móvil apenas tiene cobertura dentro, usar llamadas por Wi-Fi.
- Vídeo de 1 minuto cargado en el portátil de Antonio, por si todo falla.

## Minuto a minuto

| Tiempo | Pantalla | Qué se dice | Quién |
|---|---|---|---|
| 0:00 a 0:30 | Diapositiva 1, problema | "Las comunidades juntan a miles de personas valiosas y casi ninguna llega a conocerse. En el dataset de Nova, la red media puntúa 2,5 de 5 y da 3,1 conexiones útiles en 3 meses. Los gestores miden asistentes, no relaciones." | Antonio |
| 0:30 a 0:50 | Diapositiva 2, usuario | "Hay dos usuarios. El miembro, que quiere conocer a la persona correcta y no se atreve a pedirlo. Y el gestor de la comunidad, que paga y quiere demostrar que sus miembros se conocen. Hoy vamos con el miembro." | Antonio |
| 0:50 a 1:20 | iPhone A: alta. Entrar como persona de demo, comunidad Nova, últimos pasos con nombre y correo | "Entras por tu comunidad. Aquí, Nova: los 200 del dataset. Preguntas fijas, y al final nombre y correo." | Álvaro |
| 1:20 a 1:50 | iPhone A: Inicio con la propuesta a ciegas. Se ve la etiqueta "Nova", el porqué y la frase de la otra persona. No se ve nombre, foto ni puesto | "Kith no te enseña un perfil. Te dice por qué os conviene verlo y de qué comunidad viene. A ciegas." | Álvaro |
| 1:50 a 2:15 | iPhone A y B: los dos dicen sí. Kith propone sitio y hora. Los dos pulsan "He llegado" | "Hace falta el sí de los dos. Kith propone sitio y hora. No hay chat." | Ángel |
| 2:15 a 2:50 | iPhone A y B: pantalla Buscar con flecha y distancia que baja. Se juntan los móviles. Revelado: nombre, foto y puesto | "Hasta aquí no sabíais quién era. La flecha os junta. Con el tap, los dos iPhone pegados, se revela todo. Esa conexión solo existe porque os habéis visto. Es nuestra métrica: encuentros verificados." | Álvaro y Ángel |
| 2:50 a 3:00 | iPhone A: Yo, pulsación larga sobre la versión, botón "Adelantar 24 h" | "Pasan 24 horas. En la demo lo adelantamos con un botón." | Álvaro |
| 3:00 a 3:20 | iPhone A (Ana): Mi red, tarjeta "En tu red está Carla. Le puede interesar a Bruno", con porqué. Botones Presentar y Proponer un café entre los dos | "Ana conoce a Carla. Kith ve que Carla le interesa a Bruno. Elige como máximo 2 por encuentro y solo con un porqué verificado." | Álvaro |
| 3:20 a 3:35 | iPhone B (Bruno): "Ana conoce a alguien que te puede interesar", con porqué y sin nombre. Pulsa Pedírselo a Ana | "Bruno no ve el nombre. Ve el porqué y se lo pide a Ana." | Ángel |
| 3:35 a 3:50 | Carla: "Ana te quiere presentar a Bruno". Pulsa Aceptar. Luego Bruno ve ya a Carla | "Carla decide. Sin su sí no se comparte nada. Los tres papeles, con consentimiento." | Álvaro |
| 3:50 a 4:35 | Diapositiva 4, negocio | "Paga la comunidad. Gratis hasta 50 miembros activos; después, 149 euros al mes hasta 500 (hipótesis). El panel cuenta encuentros verificados. Empezamos por comunidades de talento y tech con eventos: Nova primero, Claude Community Madrid después." | Antonio |
| 4:35 a 5:00 | Diapositiva 5, siguientes pasos | "Web, panel del gestor y red entre comunidades hermanas: si en tu comunidad no está la persona, Kith la busca en otra. Cada comunidad nueva mejora a todas. Gracias." | Antonio |

Preguntas: 3 minutos, ver `pitch/preguntas-jurado.md`. Responde quien sepa: el negocio, Antonio; el motor y el tap, Álvaro; la app y el servidor, Ángel.

## Qué debe verse sí o sí

1. Alta con la comunidad.
2. Propuesta a ciegas con la etiqueta de comunidad.
3. Quedada.
4. Flecha y tap con revelado.
5. Adelantar 24 h.
6. Presentaciones de tu red en los tres papeles.

## Cruce con comunidad hermana (opcional)

Si las tareas de comunidad lo dejan listo (#58 y #59), en el minuto 1:20 la propuesta puede venir de otra comunidad, marcada "comunidad hermana". Se enseña en 10 segundos y se dice una frase: "Esto es la fase 2". Si no está, se salta sin avisar.

## Plan B

| Fallo | Qué se hace |
|---|---|
| Falla el Wi-Fi o el servidor | Modo demo sin red: la app corre con `DemoService` (datos locales, el mismo trío Ana, Bruno y Carla que `red-sembrada.json`). Se activa antes de salir: entrar como persona de demo con el servidor apagado. Se dice: "Sin red, la app sigue contando la historia" |
| El tap no salta en unos 5 s | "Estamos juntos" está siempre a la vista. Lo pulsa uno y el otro dispara solo por Multipeer |
| No hay flecha en un iPhone 14 o posterior | Mover un poco el iPhone (hace falta luz). Si no, guiarse por el número de la distancia |
| Un iPhone se cuelga | Seguir con el otro y contar el lado que falta. Vale la pasada de Ana y Bruno con un solo móvil |
| No hay tercer iPhone para Carla | Carla se enseña con el modo demo sin red en el mismo iPhone B, tras cambiar de persona. Por confirmar con las tareas #62 y #65 |
| Todo falla | Vídeo de 1 minuto, narrado por Antonio, y se sigue con las diapositivas 4 y 5 |

## Ensayo

- Cronometrar dos veces seguidas. Objetivo: 4:45, para dejar 15 s de margen.
- Una vez con red y una vez en modo demo sin red.
- Quien no habla, enseña la pantalla y no toca nada sin que el otro lo diga.
