# Kith: pulido de la guía de marca (`marca.html`)

Dirección de marca, 12 dic 2026. Base: capturas de la guía entera en 1440 × 900 (27 tramos) y 390 × 844 con CDP en modo móvil (40 tramos), la landing actual en 1440, y lectura de `marca.html`, `marca.css`, `marca.js`, `marca-recorrido.js`, `objetos.css`, `tokens.css`, `voz.md`, `GUION.md`, `DIRECCION.md` §8 y §10 y los tres SVG. Capturas en `/private/tmp/claude-502/s/327187382777/scratchpad/guia/director/` (`d-*.png` escritorio, `m-*.png` móvil, `L-*.png` landing, `svgs.png` logo y símbolo a varios tamaños).

Lo que manda aquí: `GUION.md` para el producto y los objetos, `DIRECCION.md` §10 para los cambios de Antonio, `tokens.css` para los valores. Esta guía tiene que enseñar la marca que hoy sale en la landing, no la de la ronda 2.

---

## Diagnóstico

### Lo grave: la guía documenta otro producto

La landing ya es el recorrido de `GUION.md` (sobre blanco con el wordmark y el sello, carta con filas Día, Hora, Sitio y Con; mapa con pisadas; brújula «Aquí»; mesa con dos tazas y reloj; ficha «Café terminado. Era Eduardo»). La guía sigue en la ronda 2:

| En la guía | En la landing | Qué hacer |
|---|---|---|
| Sobre con ventanilla noche y el porqué en blanco (sección Objetos y ensayo «El sobre, ligado al scroll») | Sobre blanco con el wordmark y Poso de sello; el porqué va en la carta | Sustituir por el sobre de la landing |
| Ticket de la cita con ranura e «Otra cita» | No existe | Quitarlo, también «imprimir 520», «Hondo noche: ranura del ticket» y el botón «Otra cita» |
| No hay mapa | El dorso de la carta es el mapa, con 16 pisadas y metros | Añadirlo |
| No hay mesa | La brújula se hace mesa con dos Poso y un reloj de 60 min | Añadirla (es «la taza» del encargo) |
| Servilleta con dos tazas y «tapados hasta el fin del café» | Ficha blanca de radio 14 con nombre, empresa, filas de 44 px y barras tapadas | Una sola pieza: la servilleta es la ficha de la landing |
| Cabecera azul con barra y conmutador en pastilla | Cabecera sin barra; ES y EN son dos botones de texto con barra de 3 px que se desliza | Enseñar la de la landing |
| Lista de espera sobre azul | Sobre niebla, centrada | Enseñarla sobre niebla |
| «Dato de Nova» y chips de franjas | Los datos de Nova y la ficha de alta salieron de la landing (`GUION.md`, cabecera) | Fuera de Componentes |
| Poso «dónde va»: sello, tazas de la servilleta, éxito de la lista y la mesa del pie | Sello del sobre, destino del mapa, tazas de la mesa, éxito de la lista | Reescribir la lista |

Una guía que no coincide con la web pierde toda la autoridad en cuanto el jurado abre las dos.

### Lo que parece plantilla o IA

- **Todas las secciones tienen el mismo molde**: título grande pegado a la izquierda (sticky, col 1 a 4) y contenido a la derecha (col 6 a 12). Diez veces seguidas. Es el patrón de documentación genérica; Linear, Vercel Geist y Pentagram cambian de composición según lo que enseñan.
- **Los 12 pares de contraste en baldosas «Aa Kith»** con el veredicto tachado para los que no pasan. Es rejilla de tarjetas y el tachado como código de color es ruido. En móvil son 12 baldosas apiladas: la sección Color mide 5.163 px a 390.
- **Mucho texto de taller visible**: «Aquí viven en objetos.css y objetos.js; la landing lleva su propia copia», «(ver Movimiento)», «scroll(root) de 0 a 240 px», «view() del 30 al 55 %», «con mask», «Un details nativo», «Hasta aquí tiene hidden», y el pie «La web importa tokens.css. Los cuatro objetos se documentan aquí...». Una guía de estudio habla de marca; las notas para quien programa van en comentarios o en un desplegable «Para construirlo».
- **Fichas técnicas de 6 filas** (Medidas, Radio, Color, Texto, Trazo, Movimiento) en cada objeto. Se leen como un ticket de Jira, no como una lámina.
- **El banco de 13 barras de duración** y la tabla de 6 curvas con un deslizador en cada fila: mucha interfaz para poca información.
- **Botón «Rellenar la taza» en la portada**: un botón de demo en la portada de una guía. La taza ya es el objeto; que se pulse la taza.

### Lo que sobra

- Ticket, servilleta antigua, sobre antiguo, chips de franjas, Dato de Nova, el ensayo del sobre antiguo (repite lo que ya enseña el recorrido).
- La sección Rejilla como capítulo propio: 12 rectángulos de contorno y un gráfico de barras de espacios. La rejilla se enseña superpuesta a una composición de verdad (el botón «Ver rejilla» ya existe y es lo único que vale).
- La tabla de colores de 12 filas con columna «Origen y uso» en frase larga. Los secundarios caben en 6 filas cortas.
- La portada repite el wordmark gigante, el Logo lo repite y el pie también: bien, pero la portada no necesita además la nota de equipo partida bajo el pliegue.

### Lo que falta

- **Aplicaciones**: no hay ni una. Ni icono de app, ni pantalla de la app, ni OG (existe `landing/og.png`), ni cartel para el bar, ni tag para la sala. Es lo que separa una guía de un catálogo de tokens.
- **Esencia**: no hay una pieza que diga en 5 segundos qué es Kith. El bloque «Una taza que no dice quién eres» es texto en tres filas.
- **Construcción del logo de verdad**: el dibujo actual tiene tres líneas discontinuas y las cifras «80», «56», «0» sin decir qué son. Faltan el área de respeto dibujada, el diámetro de la taza, el grosor, las distancias entre letras y el tamaño mínimo en vivo.
- **Poso por estados**: hoy es una taza y un botón «Beber». Falta la tira de estados (llena, 0.72, 0.42, vacía con cara) y sus tamaños ópticos.
- **La escala tipográfica atada a los tokens**: la guía enseña la escala de `DIRECCION.md` §4 (titular de sección 36 a 64) pero `tokens.css` define `--k-text-h1` 36 a 60 y `--k-text-h2` 28 a 36. Ninguna fila dice qué token usa. No se sabe cuál manda.
- **Estado activo en el índice**: al bajar, la cabecera no marca en qué capítulo estás.

### Lo que está mal construido: logo (`logo.svg`)

Medido en su viewBox `0 6 198 94`, trazo 16:

- **La t se lee como una cruz.** El asta sube hasta 28, la misma altura que la K y la h, y el travesaño (101 a 129) sobresale 13 a la izquierda y 15 a la derecha del asta: casi simétrico. En la portada a 770 px se ve un «+». Una t geométrica baja el asta y alarga el travesaño hacia la derecha.
- **El peso de la taza no es de la familia.** Aro de 3.5 contra letras de 16 (relación 0.22). A 72 px de ancho el aro mide 1.3 px y la taza se queda en un punto con un pelo alrededor. Poso usa aro 6 sobre radio 36; el logo debería heredar esa proporción, no inventar otra.
- **El asa es un muñón.** `M88 22H92` con trazo 3.5: sobresale 3 unidades del aro. No se lee como asa ni a 900 px (ver `svgs.png`).
- **La taza no tiene fondo.** En `logo.svg` el interior entre café y aro es transparente: sobre azul se ve azul dentro de la taza. La guía lo arregla con `--taza:#FFFFFF` en su `<symbol>`, así que el archivo que se descarga y el que se enseña no son el mismo dibujo.
- **Espaciado.** Entre bordes de trazo: K a i 11, i a travesaño de t 10 (pero i a asta de t 23), t a h 11. Ópticamente el hueco K-i es el más grande por la cuña abierta de la K, y el i-t parece un hueco doble por debajo del travesaño. Ajuste fino abajo.
- **Margen del viewBox desigual**: 2 unidades arriba (la taza empieza en y 8) y 0 en los otros tres lados.
- **Tamaño mínimo contradictorio**: la guía dice 72 px de ancho mínimo, `GUION.md` pone el wordmark de la cabecera a 64 px en 390, y la propia cabecera de la guía en 390 lo pinta a unos 65 px.

### Lo que está mal construido: Poso (`simbolo.svg`) y favicon

- **El asa toca el plato.** Asa `M95 60H105` con trazo 11 y remate redondo: termina en x 110.5. El borde interior del plato (r 53, trazo 4) está en x 111. Medio punto de aire: a menos de 200 px se funden y Poso se lee como una diana o un botón de grabar con una pestaña (se ve en las tazas pequeñas de la servilleta y del sello).
- **El plato es demasiado fino.** Trazo 4 sobre 120: a 48 px mide 1.6 px y desaparece. Aro de taza 6, plato 4, asa 11, brillo 3: cuatro grosores sin regla.
- **El brillo de crema** (arco blanco al 35 %) sobre el café noche da un gris azulado que recuerda al reflejo de una lente. Suma a la lectura de «objetivo de cámara».
- **La cara es un emoticono.** Dos rayas y una sonrisa: es la carita genérica de cualquier app. En la portada, sobre la i, se ve un «:)» azul. Es lo más IA del sistema (propuesta de concepto al final, no aplicada).
- **Tres tazas distintas**: la del logo (aro 3.5, sin plato), la de Poso (aro 6, plato 4, brillo) y la del favicon (aro 4 sobre r 17, asa 7). Además la portada de la guía dibuja una cuarta (fondo blanco r 10.5, cara de trazo 1.7). Hace falta una construcción con tres tamaños ópticos.
- **Favicon descentrado**: taza en cx 30 con asa hasta x 56.5; el conjunto va de 11 a 56.5, centro en 33.75 sobre un lienzo de 64. Está 1.75 a la derecha.

### Lo que falla en 390

- **Cabecera de 100 px** (la portada empieza en y 100): dos filas, logo y ES/EN arriba, índice debajo. Es el 12 % de la pantalla para siempre.
- **El índice se sale**: los enlaces llegan a x 821 en una pantalla de 390 (medido: LI y A con borde derecho en 454, 578, 660, 713 y 821). Se corta en «Tipogr» con una máscara y no hay pista de que se desliza.
- **El escenario del recorrido tapa la tabla**: en Movimiento, el marco sticky se pone encima de las filas 30-58 %, 58-72 % y 72-86 % y se leen los números por detrás (`m-33.png`, `m-34.png`).
- **El sobre de Objetos en 390** queda a medio abrir con la solapa convertida en una raya negra y el sello flotando encima: parece roto.
- **Viuda en el lema**: «No sabrás con / quién. / Sabrás por qué.» con «quién.» solo en su línea.
- **Longitud**: 33.404 px en 390 (Color 5.163, Movimiento 7.095). En escritorio, 23.502 px. Nadie llega al final.

### Lo que está bien y se queda

- El azul a sangre con tinta noche y la regla «nada de blanco sobre azul»: firme y defendible (5.62:1 contra 3.16:1).
- El trío Gabarito, Onest, Martian Mono y la ausencia de mayúsculas, rótulos y cursiva.
- La miniatura del recorrido con deslizador: es la mejor pieza de la guía. Se queda como centro de Movimiento.
- El fin del café fotograma a fotograma con deslizador: se queda, actualizado a la ficha.
- Los ratios AA anotados, el foco visible, el `prefers-reduced-motion` y el ES/EN completo.
- La banda partida en tres campos para las versiones del logo.
- 0 resultados en `marca.html`, `marca.css`, `marca.js` y `marca-recorrido.js` de punto medio, guion largo, flechas, «ejemplo», `uppercase`, `italic`, `blur(` e `IntersectionObserver`.

---

## Estructura final de la guía

Nueve capítulos más portada y pie. Sin números en los títulos. Cada capítulo enseña primero la pieza y después dice dos o tres cosas de ella. Regla de texto: un capítulo no pasa de 120 palabras visibles fuera de tablas, y ninguna tabla pasa de 6 filas.

| Orden | Capítulo | Fondo | Composición |
|---|---|---|---|
| | Portada | Azul | Escenario |
| 1 | Esencia | Noche | A sangre |
| 2 | Logo | Blanco | A sangre + referencia |
| 3 | Poso | Azul | A sangre |
| 4 | Color | Blanco | Referencia |
| 5 | Tipografía | Noche | Referencia |
| 6 | Movimiento | Blanco | Escenario |
| 7a | Componentes: el camino (sobre y mapa) | Azul | Escenario |
| 7b | Componentes: el bar (brújula y taza) | Noche | Escenario |
| 7c | Componentes: la servilleta | Azul | Escenario |
| 7d | Componentes: interfaz (botones, campos, cabecera, avisos) | Blanco | Referencia |
| 8 | Voz | Noche | Referencia |
| 9 | Aplicaciones | Niebla | Mesa de trabajo |
| | Pie | Noche | |

Nunca dos fondos iguales seguidos. Azul 4 tramos, noche 5, blanco 4, niebla 1.

### Portada (azul)

- **Propósito**: que en 3 segundos se vea la marca entera: azul, wordmark, la taza viva y el lema.
- **Cómo**: wordmark a todo el ancho de la rejilla (col 1 a 12 en 1440, 100 % en 390). La taza de la i bebe sola a los 1.100 ms y asoma la cara; pulsar la taza la rellena (es un botón de 44 px como mínimo, con `aria-label` «Rellenar la taza»). Debajo, el lema en `--k-text-h1` a la izquierda (col 1 a 8) y una línea de Onest a la derecha (col 9 a 12). Al pie de la portada, dentro de los 900 px: «Guía de marca. laaabs., hackathon Claude Community × Nova, Madrid, 11 a 13 dic 2026.» en Onest 500 14.
- **Fuera**: el botón «Rellenar la taza».

### Esencia (noche)

- **Propósito**: qué es Kith en una frase y el producto contado con sus cinco objetos.
- **Cómo**: una frase grande en `--k-text-h1` blanco: «Un café de una hora con alguien que puede ayudarte. Sabrás por qué; con quién, al acabar.» Debajo, **la tira de los cinco objetos** sobre una sola línea de mesa (un trazo hielo de 2 px a todo el ancho, nada de tarjetas): sobre cerrado, mapa, brújula, mesa con dos tazas, servilleta doblada, a la misma altura óptica (unos 160 px en 1440, en carrusel horizontal con `scroll-snap` en 390 y los cinco a la vista en 1440). Bajo cada objeto, solo el dato que lleva, en Martian Mono 13 cielo: «jue 17 dic, 18:30», «350 m», «4 m», «60 min», «Café terminado». Nada más de texto.
- **Debajo**, tres definiciones en filas a lo ancho (lo que hoy es «Una taza que no dice quién eres», recortado a dos líneas cada una): Kith (la palabra), Poso (los posos del café), Azul (el de Nova, porque el café ocurre en su casa).

### Logo y construcción (blanco)

- **Propósito**: que cualquiera pueda reproducirlo y no romperlo.
- **Cómo**:
  1. Dibujo de construcción a 1:1 del viewBox × 5 (990 px de ancho en 1440, 100 % en 390) con cotas de verdad: líneas finas azul-700 de 1 px y cifras en Martian Mono 13. Cotas: trazo 16, altura de x 56, altura de mayúscula 80, taza Ø 28, aire entre taza e i 8, distancias entre letras. Área de respeto dibujada como un rectángulo discontinuo a 28 unidades (una taza) alrededor.
  2. Banda partida en tres campos (azul, blanco, noche), sin marcos: se queda.
  3. **Tamaños mínimos en vivo**: el wordmark a 72 px y a 96 px, y el favicon a 16, 32 y 64, uno al lado del otro sobre blanco, con su cifra debajo. Si el mínimo es 72, la cabecera de 390 pasa a 72 (avisar a la landing) o el mínimo baja a 64 y se demuestra que aguanta.
  4. Reglas como tabla de 4 filas (valor en Gabarito 700 24 a la izquierda): se queda. Las prohibiciones en una línea de texto: se queda.

### Poso (azul)

- **Propósito**: el concepto en un dibujo. Es el capítulo con más aire de la guía.
- **Cómo**: Poso a 320 px centrado (240 en 390) sobre el azul. Pulsarlo lo bebe; volver a pulsar lo rellena. Debajo, **tira de cuatro estados a 96 px**, alineados en una línea, sin cajas: llena, 0.72, 0.42, vacía con cara. Bajo cada uno, una palabra en Onest 500 16 y su tiempo en Martian Mono 13 («Llena», «Primer sorbo 400 ms», «Segundo sorbo 400 ms», «Asoma 420 ms»).
- **Construcción** a la derecha en 1440 (debajo en 390): el dibujo de Poso con sus círculos y radios acotados (plato r 55, taza r 36, café r 27, asa) y la regla de grosores.
- **Tamaños ópticos**: Poso de 120 (con plato), de 48 (sin brillo) y de 24 (sin plato: taza, café y asa, el mismo dibujo que el favicon y que la i del logo). Una fila, con su uso: sello del sobre, destino del mapa, tazas de la mesa, éxito de la lista de espera.

### Color (blanco)

- **Propósito**: la paleta y qué tinta va sobre qué fondo, sin tener que leer.
- **Cómo**:
  1. **Cuatro bandas verticales** a lo ancho de la rejilla, de 360 px de alto en 1440 (220 en 390, en rejilla de 2 × 2), con anchura proporcional a su peso en la web: azul 45, noche 25, blanco 20, niebla 10. Dentro de cada banda, en la esquina inferior y en su tinta correcta: nombre en Gabarito 700 24, hex, RGB y token en Martian Mono 13, y «Nova blue-500» donde aplique. Las bandas blanco y niebla con un filo hielo de 2 px.
  2. **Secundarios** en una tabla de 6 filas (azul 700, azul 900, cielo, hielo, pizarra, bruma) y una fila más para línea fuerte: muestra de 24 px, nombre, hex, un uso de 5 palabras. «Hondo noche» sale de aquí (es sombra, va a Componentes).
  3. **Matriz de contraste** en lugar de las 12 baldosas: filas = tintas (noche, blanco, azul, azul 700, cielo, pizarra, bruma), columnas = fondos (azul, noche, blanco, niebla, hielo). Cada celda pinta «Aa» en esa combinación con el ratio debajo en Martian Mono 13. Si no pasa AA para texto normal, la celda se queda vacía con el ratio en pizarra y nada más; sin tachados. Una celda vale más que una baldosa: 35 combinaciones en 480 px de alto.
  4. **Estados**: tres líneas de texto en su color sobre blanco (ok, aviso, error) con hex y ratio. Sin los puntos de 10 px (DIRECCION §8 los quita; si `tokens.css` los mantiene en `.k-aviso`, en la guía se apagan con `--g-` y se avisa al dueño de tokens).
- **Objetivo**: el capítulo pasa de 2.679 a unos 1.500 px en 1440 y de 5.163 a unos 2.400 en 390.

### Tipografía (noche)

- **Propósito**: las tres familias y la escala tal como se usa en la landing, con su token.
- **Cómo**:
  1. Tres familias en tres filas a lo ancho: nombre de la familia a 120 px en su propia letra (Gabarito 800, Onest 400, Martian Mono 400), y al lado pesos y trabajo en una línea. Se queda casi como está.
  2. **Escala con token**: una fila por rol con la muestra a tamaño 1:1 y, a la derecha, en Martian Mono 13: token (`--k-text-hero`), valor a 390 y a 1440, interlineado y tracking. Los roles salen de lo que pinta la landing hoy (medido con `getComputedStyle` en 390 y 1440), no de `DIRECCION.md` §4. Si la landing usa un tamaño que `tokens.css` no tiene (titular de sección 36 a 64 contra `--k-text-h1` 36 a 60), la fila lo marca en cielo y se lista en el informe para quien mantiene tokens. No se toca `tokens.css`.
  3. **En uso**: una composición solo tipográfica, la servilleta en grande (nombre en Gabarito 800, empresa en Onest 500, filas en Martian Mono) con las capas acotadas. Enseña la jerarquía sin explicarla.

### Movimiento (blanco)

- **Propósito**: la coreografía del recorrido en miniatura y las reglas de la goma.
- **Cómo**:
  1. **Centro**: la miniatura del recorrido (lo que hoy es «El recorrido, ligado al scroll») a 390 × 664 en un marco de radio 32, centrada en 1440 con el texto a la izquierda. El deslizador hace de scroll. Debajo del marco, **una regla horizontal de 0 a 100 %** con las seis escenas como tramos (Llegada, El sobre, El camino, El bar, El café, Fin del café) y su golpe marcado; el tramo activo se rellena en noche. Esto sustituye a la tabla de 6 filas. En 390 el marco no es sticky: va arriba y la regla debajo.
  2. **El fin del café fotograma a fotograma**: se queda con su deslizador de 0 a 2.400 ms, pero con la ficha de la landing (no la servilleta con tazas) y la tabla de 10 filas convertida en otra regla con marcas.
  3. **Curvas**: seis dibujos de curva de 96 px en una fila (dos filas de tres en 390), cada uno con su nombre y su cúbica en Martian Mono. Pasar o enfocar una curva mueve un punto por ella con su tiempo. Sin un deslizador por curva.
  4. **Duraciones**: una sola regla de 0 a 700 ms con una marca por duración (90 aplastar, 160 color, 280 dígito, 400 sorbo, 420 rebote, 480 onda, 520 solapa, 560 desplegar, 620 carta, 640 caer). Sustituye a las 13 barras.
  5. **Reglas en tres líneas**: solo transform y opacity; un único bucle (el parpadeo de Poso); con movimiento reducido todo está en su estado final.
- **Fuera**: el ensayo del sobre antiguo y la tabla de microinteracciones como capítulo (pasa a cada componente).

### Componentes (azul, noche, azul, blanco)

- **Propósito**: cada pieza del producto, viva y funcionando, idéntica a la de la landing.
- **Regla**: el marcado y el CSS de los objetos se copian de `landing/` a `kith/guia/objetos-guia.css` y `kith/guia/objetos-guia.js` (no se toca la landing). Cada objeto con un comentario arriba que diga de qué archivo y línea de la landing sale. Las piezas de `objetos.css` y `objetos.js` que ya no usa la landing (ticket, servilleta con tazas, sobre con ventanilla) dejan de cargarse en la guía.
- **Ficha por objeto**: 3 filas como mucho, en Onest 500 14 con valores en Martian Mono 13: Medida (en 1440 y 390), Color (superficie y tinta), Movimiento (token y curva). Lo demás, en un `details` «Para construirlo» cerrado.

| Bloque | Fondo | Objetos y qué se puede hacer |
|---|---|---|
| El camino | Azul | **Sobre** cerrado a la izquierda y abierto a la derecha (no ligado al scroll: dos estados quietos y un botón «Abrir» que reproduce 520 + 620 ms). **Mapa** al lado, con «Caminar» que pinta las 16 pisadas y baja los metros de 350 a 0 |
| El bar | Noche | **Brújula** con el juego del punto caliente (ya funciona) y «Acercarse» para teclado y dedo. **La taza**: la mesa de 420 px con dos Poso y el reloj; «Tomar el café» hace los tres sorbos, las caras y el brindis |
| La servilleta | Azul | La ficha de la landing con «Fin del café» desactivado hasta que el reloj llega a 60 y «Otro café». Revela a alguien del jurado con los mismos datos y enlaces que la landing; teléfono y correo tapados |
| Interfaz | Blanco | **Botones**: primario, secundario, claro sobre una franja noche, desactivado y pulsado (estado congelado para verlo). **Campos**: reposo, encima, foco, error con su mensaje, éxito de la lista con Poso cayendo. **Pastilla de la lista de espera** sobre una franja niebla. **Cabecera** de la landing (sin barra, ES y EN con barra de 3 px). **Avisos** en la bandeja. **Sombra de contacto** en reposo y elevada. Pregunta desplegable: se queda |

### Voz (noche)

- **Propósito**: cómo suena Kith en pantalla, con pares sí y no.
- **Cómo**:
  1. Los tres rasgos en tres líneas a `--k-text-h2` (se queda: «Discreta: guarda el secreto hasta el final.»).
  2. **Sí y no en dos columnas**, 6 pares de líneas de interfaz, la buena en blanco y la mala en bruma con «No» delante en Onest 600:
     - «Aceptar el café» / «Continuar»
     - «Está a 4 m, un poco a tu derecha.» / «Tu match está cerca»
     - «Alguien quiere conocerte.» / «Una directora de startup quiere conocerte»
     - «Faltan 12 minutos para poder terminar el café.» / «Espera un poco más»
     - «Ese correo no está completo. Revisa lo que va después de la @.» / «Lo sentimos, ha ocurrido un error»
     - «Aún no tienes kith. Tu primer café lo cambia.» / «No hay conexiones todavía»
  3. Palabras: dos columnas «Decimos» y «No decimos», se queda.
  4. La tabla de frases por escena (ES y EN) pasa a 6 filas: las de la landing.

### Aplicaciones (niebla)

- **Propósito**: demostrar que la marca vive fuera de la web. Es lo que más nota el jurado.
- **Composición**: mesa de trabajo sobre niebla; cada pieza a su escala relativa, sin tarjetas alrededor, con su nombre y medida en una línea debajo. Todo dibujado en HTML, CSS y SVG en `kith/guia/` (sin imágenes generadas ni de stock). En 390, una pieza por fila.

| Pieza | Formato | Qué lleva |
|---|---|---|
| **Icono de app** | 1024 × 1024, esquina tipo iOS | Fondo azul, la taza de Poso sin plato (dibujo del favicon) en noche y blanco, centrada ópticamente (1.5 % a la izquierda por el asa). Se enseña a 240 px, a 60 (pantalla de inicio) y a 29 (Ajustes), más la variante oscura (fondo noche, taza blanca, café azul) y la tintada en un solo tono. En la pantalla de inicio, a su lado, tres huecos vacíos en hielo (nada de apps inventadas) |
| **Pantalla de la app** | Dos marcos de iPhone de 390 × 844 dibujados en CSS (radio 55, sin foto de dispositivo) | 1) «Te ha tocado un café.» con el sobre abierto, el porqué, día, hora y «Cerca de Nova House», y los botones «Aceptar el café» y «Ahora no». 2) La brújula en noche: «Está a 4 m, un poco a tu derecha.» y la cifra en Martian Mono |
| **OG** | 1200 × 630 | `../landing/og.png` a 600 px de ancho, con su medida. Si no coincide con la guía (wordmark, colores), se anota para la landing |
| **Cartel para el bar** | A3 vertical, 297 × 420 mm, enseñado a 420 px de alto | Azul a sangre, Poso de 40 % del ancho arriba, «En esta mesa se toman cafés a ciegas.» en Gabarito 800 noche, debajo «Si alguien te busca con el móvil, es tu café de Kith.» en Onest, wordmark abajo y «Nova House, Calle Aranjuez 2» en Martian Mono. Ningún bar inventado |
| **Tag de mesa** | Tarjeta doblada en tienda, A6 | Cara azul: «Mesa reservada para un café de Kith.» y la hora en Martian Mono «18:30». Cara blanca: Poso y el wordmark |
| **Pegatina para la sala** | Etiqueta de nombre de 90 × 55 mm, blanca, radio 14 | «Hola, soy» y debajo una barra noche tapando el nombre, como en la servilleta; abajo «Te lo cuento al acabar el café.» y Poso de sello. Es el producto en una pegatina para la sala del hackathon |

### Pie (noche)

- Wordmark blanco con el café azul. Descargas en una lista de 5 filas: archivo en Martian Mono, para qué sirve en 4 palabras y peso del archivo (`logo.svg`, `simbolo.svg`, `favicon.svg`, `tokens.css`, `voz.md`). Una línea: «laaabs. (Antonio, Álvaro y Ángel), hackathon Claude Community × Nova, Madrid, 11 a 13 dic 2026. Del jurado solo salen datos públicos; su teléfono y su correo no se publican.» Fuera la frase sobre `objetos.css`.

---

## Sistema de la página

### Rejilla

- **1440**: 12 columnas, contenido máximo 1.280, margen 80, medianil 32, columna 77.3 (los tokens `--k-rejilla-max`, `--k-margen` y `--k-medianil` ya lo dan).
- **390**: 4 columnas, margen 20, medianil 12. Todo apilado: título, texto, pieza.
- **Tres composiciones**, no una:
  - **Referencia** (Color, Tipografía, Interfaz, Voz): título y entradilla en col 1 a 4, sticky a 96 px; contenido en col 6 a 12.
  - **A sangre** (Esencia, Logo, Poso): título arriba a todo lo ancho (col 1 a 8), pieza grande centrada debajo, notas en dos columnas al pie (col 1 a 6 y 7 a 12).
  - **Escenario** (Portada, Movimiento, Componentes): la pieza manda en col 5 a 12 o centrada; el texto en col 1 a 4, sin sticky.
- Rejilla superpuesta con «Ver rejilla» en la cabecera (no en un capítulo): columnas en azul al 12 % sobre blanco y niebla, en cielo al 16 % sobre noche y en noche al 12 % sobre azul.

### Escala tipográfica de la guía

Solo tokens de `tokens.css`; si hace falta uno nuevo, en `marca.css` con `--g-`.

| Rol en la guía | Valor | Token |
|---|---|---|
| Título de capítulo | Gabarito 800, 48 a 120, interlineado 0.95, -0.04em | `--k-text-hero` |
| Frase de esencia y lema | Gabarito 800, 36 a 60, 1.02, -0.03em | `--k-text-h1` |
| Bloque dentro de capítulo | Gabarito 700, 28 a 36, -0.02em | `--k-text-h2` |
| Nombre de pieza | Gabarito 700, 24 | `--k-text-h3` |
| Entradilla | Onest 400, 21, 1.45 | `--k-text-entrada` |
| Texto | Onest 400, 17, 1.6, máximo 52ch | `--k-text-cuerpo` |
| Ficha y pie de pieza | Onest 500, 14, 1.45 | `--k-text-pequeno` |
| Cota, hex, token, ms | Martian Mono 400, 13, `tabular-nums` | `--k-text-dato` |

Títulos de capítulo a 120 px en 1440 (hoy rondan 64): es lo que da el aire de estudio. Ningún rótulo pequeño encima; la jerarquía sale del salto 120 / 21 / 17.

### Ritmo vertical

- Capítulo: 160 arriba y abajo en 1440, 88 en 390 (se queda).
- Título de capítulo a entradilla 24; entradilla a pieza 64 (40 en 390); entre bloques de un capítulo 96 (64 en 390); pieza a su ficha 24; filas de ficha 12.
- Todo en múltiplos de 8 salvo el 12 de las fichas.
- Objetivo de longitud: escritorio de 23.502 a unos 16.000 px; 390 de 33.404 a unos 22.000.

### Fondos

- Azul para lo que es marca y camino (portada, Poso, sobre y mapa, servilleta). Noche para el bar y para leer en grande (esencia, tipografía, brújula y taza, voz, pie). Blanco para la referencia exacta (logo, color, movimiento, interfaz). Niebla solo para Aplicaciones.
- Dentro de un fondo, las superficies son blancas; sobre blanco, las superficies son noche o hielo. Nunca un objeto blanco sobre blanco sin filo hielo de 2 px.
- Sobre azul, toda tinta en noche.

### Navegación

- **1440**: cabecera de 64 px fija, sin barra: toma el color del capítulo que tiene debajo (azul, noche, blanco o niebla, cambio de 160 ms) y su tinta (noche o blanco). Wordmark a la izquierda (72 px), 9 enlaces, «Ver rejilla» y ES/EN como en la landing (dos botones de 44 × 44, barra de 3 px que se desliza con 420 muelle). El capítulo actual lleva `aria-current="true"` y la misma barra de 3 px debajo.
- **390**: cabecera de 56 px en una fila: wordmark (72 px), ES/EN y un botón «Índice» de 44 px. «Índice» abre una hoja noche a pantalla completa con los 9 capítulos en Gabarito 800 32, uno por fila de 56 px, y el actual en cielo. Se cierra con el botón, con Escape y al elegir. Foco atrapado dentro mientras está abierta.
- El primer enfocable sigue siendo «Saltar al contenido».

---

## Afinado de los SVG (mismo concepto, mismo viewBox, mismos colores)

Para quien toque `logo.svg`, `simbolo.svg` y `favicon.svg`, y los `<symbol>` de `marca.html` que los copian. Cifras de partida; se cierran mirando a 900 px y a 72 px.

**`logo.svg`** (viewBox `0 6 198 94`):
- t: asta desde y 34 en lugar de 28 (`M114 34V75...`), para que quede por debajo de la K y la h; travesaño `M102 52H132` (sobresale 12 a la izquierda y 18 a la derecha) y cola hasta x 132 para alinear con el travesaño.
- K: pierna baja hasta (50, 92) en lugar de (48, 92), cierra 2 unidades el hueco óptico con la i sin tocar el brazo de arriba (que guarda 7 de aire con la taza).
- Taza: aro de trazo 5 en r 11.5 (el borde exterior sigue en r 14), café r 7, fondo blanco `#FFFFFF` r 9 debajo del café para que la taza se lea igual sobre azul, blanco y noche. Asa `M88 22H93` con trazo 5 y remate redondo.
- viewBox: se queda `0 6 198 94` como pide el encargo; con la taza empezando en y 8 hay 2 de aire arriba. Anotarlo en la guía como «la taza sobresale 12 por encima de la mayúscula».

**`simbolo.svg`** (viewBox `0 0 120 120`):
- Plato r 55 y trazo 5 (exterior en 57.5, 2.5 de margen).
- Asa `M96 60H102` con trazo 12: termina en 108; aire con el plato de 4.5.
- Aro de taza 6 (se queda). Regla escrita: aro y plato del mismo orden (5 y 6), asa el doble del aro.
- Brillo de crema: fuera, o como un arco hielo opaco de trazo 3; nada de blanco al 35 %.

**`favicon.svg`** (viewBox `0 0 64 64`):
- Taza en cx 28.25 en lugar de 30 para centrar el conjunto con el asa (centro en 32). Asa `M45.25 32H51.25`. Resto igual.

---

## Lista priorizada de cambios

**P0, sin esto la guía no vale**

1. Sustituir los objetos por los de la landing: sobre blanco con wordmark y sello, carta, mapa, brújula, mesa con dos tazas y reloj, ficha de fin del café. Copiar marcado y CSS a `kith/guia/` y dejar de cargar ticket, servilleta antigua y sobre con ventanilla.
2. Quitar todo rastro del ticket: objeto, «Otra cita», «imprimir 520», «Hondo noche: ranura del ticket», la palabra en la lista de Poso.
3. Arreglar 390: cabecera de 56 px con «Índice» (hoy 100 px y enlaces hasta x 821), escenario del recorrido no sticky (hoy tapa la tabla), sobre que no se queda a medio abrir.
4. Quitar el texto de taller visible (objetos.css, objetos.js, scroll(root), view(), mask, details nativo, hidden, «ver Movimiento», la frase del pie). Lo técnico, a comentarios o a «Para construirlo».
5. Atar la escala tipográfica a `tokens.css`: cada fila con su token y su valor medido en la landing; listar las diferencias.
6. Componentes como en la landing: cabecera sin barra, ES/EN con barra de 3 px, lista de espera sobre niebla. Fuera chips de franjas y Dato de Nova.
7. Lema sin viuda en 390 (`text-wrap: balance` y espacio duro en «con quién»).

**P1, lo que la sube a guía de estudio**

8. Capítulo Aplicaciones con las seis piezas (icono en 3 tamaños y 2 variantes, dos pantallas, OG, cartel A3, tag de mesa, pegatina de nombre).
9. Capítulo Esencia con la tira de los cinco objetos y su dato.
10. Color: cuatro bandas proporcionales, secundarios en 7 filas, matriz de contraste de 7 × 5 sin tachados, estados como texto.
11. Logo: dibujo de construcción con cotas, área de respeto y tamaños mínimos en vivo; resolver 72 contra 64.
12. Poso: tira de cuatro estados, construcción acotada, tres tamaños ópticos, se bebe pulsando la taza.
13. Movimiento: regla de escenas bajo la miniatura, fin del café con la ficha, curvas en fila de seis, duraciones en una regla. Fuera el ensayo del sobre antiguo.
14. Navegación: cabecera que toma el color del capítulo y marca el actual; «Ver rejilla» en la cabecera.
15. Tres composiciones (referencia, a sangre, escenario) en lugar de la misma diez veces; títulos de capítulo a 120 px.
16. Portada: la taza es el botón; fuera «Rellenar la taza».
17. Voz: seis pares sí y no.

**P2, acabado**

18. Afinado de `logo.svg`, `simbolo.svg` y `favicon.svg` según la sección anterior, y los mismos valores en los `<symbol>` de `marca.html`.
19. Fichas de objeto a 3 filas; el resto en `details`.
20. Pie con descargas descritas y su peso.
21. `voz.md`: actualizar «El bar» y «La ficha» a lo que dice la landing, quitar la mención a la servilleta antigua y dejar la tabla de escenas igual que en la guía.
22. Comprobación final: capturas 1440 y 390 sin desbordes (`scrollWidth` = 390), 0 resultados de los patrones vetados, AA calculado sobre cada par de la matriz, `prefers-reduced-motion` dejando cada objeto en su estado final, ES y EN completos, y antes de «Fin del café» ningún nombre del jurado en `document.body.innerText` ni en el árbol de accesibilidad.

---

## Propuesta de concepto (no aplicada)

**La cara de Poso hecha de posos.** Hoy es una carita de dos rayas y una sonrisa: la de cualquier app. Propuesta: que la cara la dibujen los restos del café en el fondo blanco de la taza. Dos manchas noche irregulares por ojos y una curva hecha de 5 o 6 puntos de distinto tamaño por boca, todo en noche (17.76:1 sobre blanco, mejor que el azul a 3.16:1). Es el nombre hecho dibujo («el futuro se lee en los posos»), cada café deja una cara distinta sin parecer un emoticono, y a 24 px sigue leyéndose como una cara. Afecta a `simbolo.svg`, a la i del logo en la portada, a las tazas de la mesa y al generador de caras de `marca.js`. Necesita el OK de Antonio y de Ángel antes de tocar nada.
