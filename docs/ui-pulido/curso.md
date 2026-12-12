# El curso: cómo se siente Kith, momento a momento

Síntesis de seis estudios (recompensa y dopamina, refuerzo y ética, autodeterminación, reconocimiento y apego, reciprocidad y gratitud, fluidez de interfaz). Complementa `pulido-visual.md` y `funcional.md`; no los repite.

**La regla madre:** Kith mide cafés que la gente se alegra de haber tomado, no aperturas. El *cuándo* es siempre seguro; solo el *quién* sorprende. Cada señal (push, isla, widget) apunta a un evento real y con fecha.

**Test de cada PR que toque engagement:** ¿lo usaríamos nosotros?, ¿sube cafés o gracias (no aperturas)? y ¿apoya autonomía, competencia o vínculo sin frustrar ninguna?

---

## 1. Abrir la app
- **Hacer:** una sola tarjeta con el siguiente paso, con verbo y objeto ("Elige hora", "Ve hacia el café", "Toca su iPhone"). Una línea de 5 puntos blancos: Propuesta · Aceptada · Quedada · Encuentro · Red.
- Si no hay nada pendiente: "Todo hecho esta semana. Nos vemos el lunes."
- Respuesta al toque en menos de 100 ms (escala 0,97 al pulsar, háptico al soltar). Spinner solo si la llamada pasa de 400 ms, y entonces visible al menos 500 ms.
- **Nunca:** badge rojo con número, punto de no leído, pull-to-refresh, feed, perfiles navegables.

## 2. Onboarding
- Pasos reales contados ("2 de 5"), sin progreso pre-rellenado.
- El usuario elige su hueco semanal (por defecto lunes 9:00) y su ritmo ("Una por semana" o "Cada dos semanas").
- Cierre como espejo honesto: cada línea marcada "Lo dijiste tú" o "Lo deducimos", editable, y "¿Te reconoces?" con "Sí, soy yo" / "Retocar". Sin superlativos ni cargos que no dijo.
- Cada permiso (ubicación, Bluetooth, avisos, Live Activity) va precedido de una hoja de cristal propia con el porqué: "Para guiarte hasta el café y avisarte cuando estéis cerca. Solo el día de la quedada."

## 3. La espera (antes del lunes)
- Tarjeta fija: "Tu próximo kith llega el lunes a las 9:00", con anillo de días estático. Widget opcional con la misma línea.
- Domingo por la noche, como mucho: "Mañana, tu kith", sin pista del contenido.
- **Nunca:** teasers parciales, "casi listo", alguien que te ha mirado, cuenta atrás en segundos.

## 4. La propuesta semanal
- Llega exactamente a su hora, siempre con la misma animación del sobre, el mismo háptico y el mismo título: "Tu kith de la semana". Si el motor falla, sale del caché demo; si se va a retrasar, se avisa antes ("Hoy vamos con calma: llega a las 12:00").
- Un solo push, con valor en el cuerpo: "Te puede ayudar con pricing; tú con hiring."
- Contenido: rol neutro, nivel, sector y dos porqués concretos del motor. Uno es "Lo que tú le aportas: has levantado una seed y ella está en ello", citando su propia respuesta. Chip de comunidad: "Los dos sois de Builderbase". Cada porqué lleva "No me sirve", que alimenta al motor.
- **Nadie encaja:** "Esta semana nadie encaja del todo. Prefiero no hacerte perder un café." con una acción útil (Presenta a dos de tus kith, o Ajusta lo que buscas).
- **Copy prohibido:** "match perfecto", "persona ideal", porcentajes, suerte, tirada, premio, desbloquea, gana.
- **Nunca:** "otra propuesta", re-roll, pagar por más personas o por "ver quién te aceptó". Sería una loot box. Lo que vendemos: "Kith vende comunidades que se conocen, no tiradas."

## 5. Aceptar (o pasar)
- Mismo peso visual: BotonBlancoKith "Quiero conocerle" y un botón de cristal blanco "Esta semana no", con la misma altura. Nunca un enlace gris pequeño.
- Aceptar: háptico de éxito y la carta vuela a la Dynamic Island en menos de 100 ms, antes de la red (spring 0.8, heredando la velocidad del dedo). Siempre la misma celebración, sin variantes "raras".
- Primer paso de la línea de 5 relleno: "Aceptado ✓".
- Copy sellado: "Tu sí está guardado. Solo lo verá si también dice que sí." Nunca se revela quién aceptó primero.
- La espera tiene fecha: "Esperando su sí · te lo decimos el miércoles a las 20:00", con "Pausar Kith una semana" al mismo nivel. Tarjeta quieta: sin puntos que laten, sin "está mirando tu perfil".
- Match: los dos reciben "Los dos habéis dicho que sí" en el mismo evento. Si no cuadra: "Esta semana no ha cuadrado. El lunes llega otra." Sin nombre, sin culpa.
- Pasar: háptico ligero, "Hecho. El lunes, otra persona.", chips opcionales de motivo con "Saltar" y toast Deshacer de 5 s. Sin "¿seguro?".

## 6. Los días antes
- Por defecto, la quedada a 1-4 días (al menos unas 20 h, salvo que ambos pidan "cuanto antes"): la anticipación también es valor.
- Se eligen 2-3 huecos y cafés ordenados por el motor, o "Otra opción"; cualquiera puede "Proponer otra hora" sin cancelar.
- La tarjeta de inicio: "Jueves 18:00 · Café Comercial · faltan 2 días". Días, luego horas y solo en la última hora minutos.
- El día antes a las 20:00: la pregunta ("Mañana pregúntale: …") entera en el aviso, con "Cómo llegar" precargado.
- Primer café: "Es normal que dé un poco de vértigo. Solo es un café de 30 min." y "Es un café, no una entrevista."

## 7. El día y la orientación
- La app se reduce a una pantalla: mapa MapKit en nuestro estilo, orientado con la brújula (`.userLocation(followsHeading: true)`), una flecha que apunta al café y la cuenta atrás. Todo dentro de Kith.
- Progreso real: "180 m · 2 min", y la barra se llena al acercarte. Tic háptico cada 50 m; la flecha se vuelve más blanca cuanto mejor alineada. Por debajo de 50 m pasa a NearbyFinder (cadencia de HapticsEncuentro).
- Base segura antes de salir: 2-3 caras de Tus kith ("Así empezaste con Marta y Luis"), o en el primer café "De Claude Community Madrid, como tú." Una sola frase al salir: "Vas bien. Empieza por «<pregunta>»."
- Botón "Ayuda" en cristal: "Llego 5 min tarde", "No encuentro el sitio" (recentra), "No puedo ir" (sin culpa).
- Chip visible "Compartiendo tu cercanía hasta las 18:30 · Parar". Ubicación solo en la ventana de la quedada.
- Si llegas primero: pantalla mínima "Estás en el sitio. Viene de camino · a 4 min" (solo si es real) y "Ver la pregunta".
- **No-show:** a los T+10 min, "Puede que venga con retraso. ¿Le avisamos?"; a los T+20 min, "Hoy no ha podido ser. No tiene que ver contigo." con "Me tomo el café igual" / "Volver a casa" y "Tu próxima propuesta llega primero."
- **Nunca:** modales o ventas durante la ruta, más de 2 avisos ese día, rojo, "plantado".

## 8. La revelación
- Tras el toque PeerLink: nombre, foto, puesto y empresa en 1,5-2,5 s. Se puede saltar, respeta Reducir movimiento (fundido de 150 ms) y baja a ~0,8 s a partir de la quinta.
- Entre 600 y 800 ms después, un extra verdadero y determinista: "Además: los dos venís de producto." Se rota la frase, nunca la probabilidad.
- "Hora de guardar el móvil" con un háptico ligero y un botón blanco: "Listo por hoy".

## 9. Después del café
- Una pregunta, un toque: "¿Te alegras de haberle conocido?" (Sí / Más o menos / No). Es la métrica norte.
- Si fue bajo: "Esta no la clavamos. ¿Qué faltó?" (Otro sector · Otro nivel · Más práctico) y la siguiente propuesta lo menciona: "Hemos tenido en cuenta que querías algo más práctico."
- Gracias: borrador en dos partes, quién es ("Fuiste muy generosa con tu tiempo") y qué te dio, con chips de rasgo (Generosa, Clara, Directa, Paciente, Me hizo pensar). Quien la recibe reacciona con un toque ("Me ha alegrado el día"), y quien la envió lo ve. Sin confirmación de lectura.
- Segunda menta: en algunos cafés, 2-3 h después, un único extra personal y real ("Bruno también conoce a alguien en Seed de tu sector. ¿Quieres que lo mire?"). Sin ninguna petición en 24 h.
- Cierre semanal: "Tu semana" el domingo por la noche, una vez y sin insistir.

## 10. Tus kith (la red)
- Cada kith es un momento recordado: "Café Comercial · jueves 12 dic · hablasteis de datos", con "¿Qué te llevas?" opcional y "La pregunta con la que empezasteis".
- Nace con matchedGeometryEffect desde la revelación.
- El total va pequeño y en segundo plano. Hitos reales: 1.º "Tu primer kith", 3.º "Ya puedes presentar a dos de tus kith", 5.º "Tu comunidad empieza a conocerte".
- Resumen privado: "Diciembre: 3 cafés, 2 presentaciones." Pulso comunitario anónimo: "Esta semana 24 personas de tu comunidad se han tomado un café."
- **Nunca:** rachas, rankings, contadores que se reinician, "quién te vio", seguidores.

## 11. Presentaciones
- Voluntarias, de una en una y de no más de 2 toques y 30 s: Claude redacta en primera persona como Ana, editable, y nunca se envía sola.
- Anclada a lo que la otra persona pidió, entre comillas: "Bruno busca «primeros clientes en salud»; Carla puede ayudar."
- "Presentar" / "Ahora no" al mismo tamaño. La tarjeta de Carla nunca dice "Bruno te lo ha pedido"; empieza con las palabras de Ana: "Ana pensó en ti: «…»."
- Plazo: `responde_antes` (72 h) y cierre amable: "Esta vez no ha salido. Ana pensó en ti, y eso se queda."
- Cerrar el bucle de quien presenta solo en hitos reales: "Carla ha dicho que sí", y después del toque "Bruno y Carla se han conocido gracias a ti" (momento A, una vez por presentación). Bruno recibe aparte: "Esto fue gracias a Ana. ¿Se lo dices?"
- Pasarlo hacia delante: "¿A quién de tu red le vendría bien Carla?" Nunca "devuélvele el favor".
- Agrupadas en "Tu momento de presentar", con ajuste en Yo: "Hasta 1 por semana" (por defecto), "Hasta 3", "Pausa este mes".

## 12. Avisos
- Yo → Avisos enumera cada aviso posible con su hora y su interruptor, dentro de la app: propuesta, resolución (miércoles 20:00), match, el día antes, hora de salir, gracias, presentación.
- Topes en código: 2 por semana fuera del día del café, 3 ese día; horas de silencio de 22:00 a 08:30. Cada aviso trae "Silenciar hasta el lunes". Se registra el recuento por usuario para auditarlo.
- Copy de hechos más una acción opcional: "Tu café es en 30 min · Ver ruta".
- "Pausar Kith" (1, 2 o 4 semanas, o "hasta que vuelva"): "Hecho. Volvemos cuando tú digas." Al volver: "Bienvenido de vuelta", sin déficit y sin perder prioridad.
- **Nunca:** "Te echamos de menos", "no te lo pierdas", "última oportunidad", "debes", "tienes que", escasez falsa, recordatorios de "¿sigues esperando?".

## 13. Dynamic Island y Live Activity
- Empieza solo con la quedada confirmada por ambos, como mucho 8 h antes. Si falta más, un aviso local unas 2 h antes ("Tu café es a las 18:00 · empieza tu cuenta atrás") o push-to-start.
- Compacta: a la izquierda KithArtwork de una sola tinta; a la derecha la cuenta atrás (mm:ss por debajo de 60 min), luego "a 120 m". Mínima: la marca de comunidad.
- Expandida: café, minutos andando, flecha hacia el café o la persona, la pregunta (truncada) y "Cómo llegar", que abre la ruta dentro de la app.
- Solo dos actualizaciones con alerta: "10 min" y "Ya está aquí" (menos de 50 m). El resto en silencio.
- Termina en "conectados" con "Encontrados · ábrelo para ver quién es", y se cierra sola 15 min después.
- **Nunca:** nombre, foto o empresa antes del toque, promoción, rojo ni parpadeo, una actividad sin quedada real.

---

## Lista negra (resumen)
Recompensas aleatorias por abrir, tocar o agitar · re-roll o "otra persona" · pagar por azar · rachas y aversión a la pérdida · casi-aciertos ("casi te eligió") · actividad falsa · porcentajes de encaje · insignias por cantidad · feed infinito · insistencia en avisos o hápticos · revelar rechazos · confirmaciones de culpa · salir de la app hacia Maps, Safari o Ajustes.

## Prioridad para la demo
1. Propuesta a hora fija con dos porqués concretos y botones de igual peso.
2. Aceptar → carta a la isla → Live Activity con cuenta atrás y distancia.
3. Ruta en la app orientada con la brújula y la flecha → NearbyFinder → revelación con "Además".
4. "¿Te alegras de haberle conocido?" y Gracias con rasgo.
5. Presentación de dos toques con el bucle cerrado para quien presenta.
6. Yo → Avisos y Pausar Kith (para enseñar la línea ética en el pitch).
