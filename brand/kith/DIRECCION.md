# Kith: dirección de arte de la fusión (landing 1a + kit 3 Butano)

> Ronda 2, histórico. Color (butano), estructura de landing y movimiento los sustituye `GUION.md` (azul Nova, recorrido en scroll). Solo la sección 10 sigue vigente. Las menciones a butano y espresso de este documento ya no son marca.

Documento para quien construye. Manda sobre los kits de origen. Todo lo que no se diga aquí sale de `kith/tokens.css` (kit 3).

## 0. Punto de partida y diagnóstico

- **La landing de `kith/landing/` ahora mismo se ve rota.** Su `estilos.css` y su `og.html` usan 42 variables `--kith-*` del kit 1 que `kith/tokens.css` (kit 3, prefijo `--k-*`) no define: sale en Times, sin fondos, el sobre en negro y los botones sin forma (captura en `/private/tmp/claude-502/s/327187382777/scratchpad/fusion/director/r-k-top.png`). Hay que reescribir `estilos.css` entero sobre `--k-*`; no vale un alias de variables, porque cambia el lenguaje.
- Falta `kith/landing/og.png` (solo está `og.html`).
- En el HTML de la 1a, el `<symbol id="kith-logo">` es el wordmark serif del kit 1. Se sustituye por el wordmark monolínea del kit 3 (el `<symbol id="k-logo">` de `marca.html`, con la taza en la i).
- De la 1a se queda **la estructura y el guion**: catálogo de objetos, un objeto por sección, texto a un lado y objeto al otro, la demo en el propio objeto. Del kit 3 se queda **todo el lenguaje**: color a sangre, Gabarito, Onest y Martian Mono, Poso y la goma con peso.
- Se va de la 1a: papel azulado, serif, tinta azul, rotaciones de papel, sombras de estampa, cursivas, ticket de bordes dentados con degradado radial, pliegues de servilleta con `linear-gradient`, trazos que se dibujan (`stroke-dashoffset`) y el vapor en bucle. El kit 3 prohíbe las líneas que se dibujan, así que el subrayado y el hilo se sustituyen por movimiento de goma.

## 1. Principio de traducción

**Los objetos dejan de ser dibujos de línea y pasan a ser superficies planas recortadas**, sin contorno exterior, con un solo grosor de trazo interior y una regla de color fija por fondo:

| Fondo de la sección | Superficie del objeto | Texto en el objeto | Detalle interior |
|---|---|---|---|
| Butano `#FF5A1F` | Blanco | Espresso | Pliegues en `--k-linea` `#F0D6C8`, 3 px |
| Blanco | Espresso o butano | Blanco sobre espresso, espresso sobre butano | Divisores `rgba(42,18,10,.28)` sobre butano, `rgba(255,255,255,.2)` sobre espresso |
| Espresso `#2A120A` | Blanco | Espresso | Divisores `#F0D6C8`, 2 px |

- **Poso es el sello y la taza de la marca dentro de los objetos.** Aparece en el sobre (sello), en la servilleta (las dos tazas), en el éxito de la lista (sello «Anotado») y en el pie (la mesa). En ningún otro sitio.
- Nada de contorno negro alrededor de las superficies: el borde lo hace el cambio de color. Las superficies en reposo no tienen sombra.
- En reposo, algunos objetos van girados un poco (como algo dejado en la mesa) y se enderezan al pasar por encima con muelle: sobre −2°, ticket 2°, servilleta −1.5°. Ficha, brújula y formulario van rectos.

## 2. Los cinco objetos, traducidos

### 2.1 El sobre del porqué (hero, sobre butano)

- **Cuerpo:** rectángulo blanco 560 × 360 (ratio 14:9), radio 20 px, sin contorno. En 390 px: ancho 100 % del contenedor (350 px) y alto proporcional (225 px).
- **Pliegues del frente:** dos diagonales inferiores (de las esquinas de abajo hacia el 38 % y el 62 % del ancho a media altura), trazo 3 px `#F0D6C8`, remate redondo, `vector-effect: non-scaling-stroke`.
- **Solapa:** triángulo blanco con la punta al 56 % del alto, separado del cuerpo por una línea de 3 px `#F0D6C8`. Tiene dos caras (`backface-visibility: hidden`): la de fuera blanca y la de dentro **espresso** (el forro). El forro espresso solo se ve al abrir: es el detalle premium del objeto.
- **Ventanilla del porqué:** rectángulo espresso, radio 14 px, insets 8 % laterales y arriba al 40 %. Texto blanco Gabarito 700, `clamp(1rem, 0.7rem + 1.2vw, 1.375rem)`, interlineado 1.3, tracking −0.01em, máx. 3 líneas (contraste 17.66:1). Debajo de la ventanilla, fuera de ella, el pie «Porqué de ejemplo» en Onest 500 13 px espresso. Es un pie de figura, no un rótulo sobre un título.
- **Sello:** Poso lleno de 72 px (56 px en 390), centrado en la punta de la solapa. Sustituye al sello de texto «Se abre después del café».
- **Carta (dentro):** blanca, radio 14 px, insets 6 % y altura 130 % del sobre. Filas en rejilla de 2 columnas (`5.5em 1fr`), alto mínimo 44 px, divisor 2 px `#F0D6C8`:
  - Etiquetas «Día», «Hora», «Sitio», «Con» en Onest 500 14 px `--k-poso` (6.48:1).
  - Valores en Gabarito 700 22 px espresso; la hora en Martian Mono 500 20 px con `tabular-nums`.
  - «Con»: una barra espresso de 62 % de ancho, 14 px de alto y radio pill (el «tachado» del kit 3). Lleva `aria-hidden="true"` y al lado un texto solo para lectores: «Se sabe al acabar el café». El nombre no existe en el DOM visible ni accesible del hero: el hero ya no revela nada.
  - Debajo de las filas, un enlace en texto «Qué pasa al acabar el café» a `#servilleta`.
- **Botones debajo:** solo uno, «Abrir el sobre» (primario). Al abrir cambia a «Cerrar el sobre» (secundario). Se quita «Fin del café» del hero: la revelación vive en la servilleta, una sola vez en toda la página.
- Pie de figura: «Sobre de ejemplo, escrito por nosotros.» Onest 400 14 px espresso, centrado, 12 px debajo de los botones.

### 2.2 La ficha de alta (sobre blanco)

- **Superficie butano**, radio 28 px, ancho máx. 480 px, padding 32 px (24 en 390). Sin agujeros de archivador.
- Título del objeto «Ficha de alta» Gabarito 700 24 px espresso, con 16 px de aire debajo y una línea de 2 px `rgba(42,18,10,.28)`.
- Siete filas sin numerar. Cada fila: pregunta en Onest 500 14 px espresso (5.66:1 sobre butano), 8 px, y la respuesta como **chip blanco** (`.k-chip`, alto 44, Onest 500 15 px espresso, radio pill). Separación entre filas 16 px.
- **Demo:** cada chip, al pulsarlo, pasa a la siguiente de 3 respuestas de ejemplo de esa pregunta (ES y EN escritas). Se ve que el alta es tocar, no escribir.
- Pie de figura: «Respuestas de ejemplo, escritas por nosotros.»

### 2.3 El ticket de la cita (sobre espresso)

- **Superficie blanca** de 340 × 420 px (100 % hasta 340 en 390), radio 22 px. Dos muescas semicirculares de 14 px de radio a los lados, a la altura del 64 %, hechas con `mask` (no con capas de color), y entre ellas una línea discontinua de 2 px `#F0D6C8` (guion 6, hueco 6).
- Arriba, por encima del ticket y fuera de él, la **ranura de la impresora**: barra de 380 × 10 px, radio pill, color `#170803` (espresso hondo). El ticket sale de debajo de la ranura: el contenedor tiene `overflow: clip` justo en el borde de la ranura.
- Contenido: «Cita para dos» Gabarito 700 24 px; filas Día, Hora, Sitio (etiqueta Onest 500 14 px `--k-poso`, valor Martian Mono 500 18 px espresso, alineado a la derecha). Bajo la línea discontinua: una pastilla butano «Bar destacado de ejemplo» (Onest 600 13 px espresso, alto 32, radio pill) y «Con quién: lo sabrás al acabar el café.» Onest 400 14 px `--k-poso`.
- Sitio de ejemplo unificado en toda la marca: **«Café Lumbre (bar de ejemplo)»**. Las citas que rota el botón: jueves 18:30, martes 09:00 y viernes 13:30.
- Botón debajo: «Otra cita de ejemplo» en variante clara (`.k-btn--claro`, blanco con texto espresso).

### 2.4 La brújula (sobre blanco)

- **Disco espresso** de 320 px (280 en 390). Dentro:
  - 36 marcas cada 10°, de 2 × 10 px, blancas al 35 % (decorativas).
  - Aro interior de 2 px `rgba(255,255,255,.2)` a 64 % del radio.
  - **Flecha butano**: punta de 88 px de largo, forma del kit 3 (`M32 6 50 54 32 44 14 54Z` escalada), remate redondo, centrada.
  - El punto de la otra persona: círculo blanco de 14 px sobre el aro exterior, girando con la flecha.
- Debajo del disco: la distancia en Martian Mono 500 `clamp(3.5rem, 2.5rem + 3vw, 4.5rem)` espresso con `tabular-nums`, la unidad «m» en Martian 400 24 px. Debajo, la pista en Onest 400 16 px `--k-poso`: «Está a 12 m, un poco a tu izquierda.»
- Botón primario «Acercar los móviles».
- Estado final «Aquí»: la palabra en Gabarito 800 al mismo tamaño que la cifra, y la pista «Es esa persona. Levanta la vista.»

### 2.5 La servilleta del fin del café (sobre butano)

- **Servilleta blanca** de 440 × 440 px (100 % en 390, máx. 350), radio 12 px, doblada por la mitad horizontal: se ve la mitad de arriba en reposo (440 × 220) con la doblez de 3 px `#F0D6C8` como borde inferior.
- **En la mitad visible:** dos Poso de 88 px (72 en 390) separados 120 px, y entre ellos el texto «Nombre, foto, empresa y cargo: tapados hasta el fin del café.» en Gabarito 700 20 px espresso, centrado, máx. 24ch.
- **Debajo de la servilleta, el reloj del café:** etiqueta «Tiempo de café» Onest 500 14 px y valor en Martian Mono 500 20 px («48 min»); un `input type="range"` de 0 a 60, pista de 6 px espresso al 25 %, relleno espresso, pulgar de 28 px blanco con borde 3 px espresso y área táctil de 44 px. Empieza en **48 min**.
- Botón primario «Fin del café», desactivado (40 %) hasta 60 min. Debajo, en vivo: «Faltan 12 minutos para poder terminar el café.» (se recalcula). Y una línea fija: «Solo si los dos estáis en el bar.»
- **La mitad de abajo (se despliega):** el nombre «Elena, persona de ejemplo» en Gabarito 800 `clamp(2rem, 1.5rem + 2vw, 2.75rem)`, «Directora de logística de una empresa de ejemplo.» Onest 400 17 px, y «Os habéis visto, así que ya podéis escribiros.» Onest 500 15 px `--k-poso`. Todo con `hidden` hasta el fin del café: no lo ven ni la pantalla ni los lectores.
- Botón tras revelar: «Doblar la servilleta» (secundario).
- Las tazas de Poso siguen el reloj: el café (`.k-poso__cafe`) escala de 1 (0 min) a 0.25 (60 min) mientras arrastras, transición 160 ms `--k-ease-out`.

## 3. Ritmo de la página

Tres fondos que se turnan, nunca dos iguales seguidos. En la landing, un tercio cada uno (en la app sigue la regla 50/30/20 de la guía).

| # | Sección | Fondo | Alto en 1440 (aprox.) | Padding vertical 1440 / 390 | Rejilla 1440 |
|---|---|---|---|---|---|
| 1 | Hero: el sobre | Butano | `max(100svh, 860px)`, tope 960 | 1440: 152 arriba (72 de cabecera + 80), 96 abajo; 390: 84 y 72 | h1 col 1-9; entradilla y lista col 1-5; sobre col 7-12 |
| 2 | La ficha de alta | Blanco | 940 | 160 / 88 | texto col 1-5; ficha col 7-11 |
| 3 | La cita | Espresso | 820 | 160 / 88 | ticket col 2-5; texto col 7-11 |
| 4 | La brújula | Blanco | 860 | 160 / 88 | texto col 1-5; disco col 7-11 centrado |
| 5 | Fin del café | Butano | 980 | 160 / 88 | servilleta col 1-6; texto col 8-12 |
| 6 | Datos de Nova | Espresso | 1100 | 160 / 88 | h2 col 1-6; dato a col 1-8, b col 3-10, c col 5-12; notas col 1-7 |
| 7 | Preguntas | Blanco | 760 | 160 / 88 | h2 col 1-4 (sticky a 120 px); lista col 6-12 |
| 8 | Lista de espera | Butano | 720 | 160 / 88 | texto col 1-5; formulario col 7-11 |
| | Pie | Espresso | 520 | 96 arriba, 48 abajo / 72, 40 | mesa col 1-2; texto col 3-8; wordmark col 1-12 |

Suma aprox.: butano 2600, blanco 2560, espresso 2440 px.

En la cita (3), el texto incluye «Quiero que mi local salga» como enlace en texto `--k-butano-claro` (7.60:1) que marca «Tengo un bar o restaurante» en el formulario.

### Rejilla

- **1440:** 12 columnas, contenido máx. 1280 px, márgenes `clamp(20px, 5.5vw, 80px)`, medianil `clamp(12px, 2.2vw, 32px)`. A 1440: margen 80, medianil 32, columna 77.3 px.
- **De 390 a 899:** 4 columnas, margen 20, medianil 12. Todo apilado: texto arriba, objeto debajo, 40 px entre los dos. Los objetos a ancho completo de contenido, con sus máximos.
- **Desde 900:** 12 columnas con las posiciones de la tabla.
- Tokens nuevos para `tokens.css`: `--k-rejilla-max: 1280px; --k-margen: clamp(20px, 5.5vw, 80px); --k-medianil: clamp(12px, 2.2vw, 32px);`.

### Espacio vertical dentro de una sección

- h2 a primer párrafo: 24 px. Párrafo a párrafo: 16 px. Último párrafo a enlace o botón: 32 px.
- Objeto a sus botones: 24 px. Botones a pie de figura: 12 px. Botones entre sí: 12 px.
- Medida: entradilla máx. 34ch, texto máx. 52ch.

## 4. Escala tipográfica exacta

Solo tres familias. Gabarito para titulares y valores; Onest para leer y para la interfaz; Martian Mono solo para datos que se leen como datos (horas, metros, minutos, hex). **Nunca mayúsculas con tracking, nunca rótulos pequeños sobre los títulos, nunca cursiva.**

| Rol | Familia y peso | Tamaño | Interlineado | Tracking |
|---|---|---|---|---|
| Hero h1 | Gabarito 800 | `clamp(3rem, 1.2rem + 6.2vw, 6rem)` (48 a 96) | 0.96 | −0.04em |
| h2 de sección | Gabarito 800 | `clamp(2.25rem, 1.4rem + 3.4vw, 4rem)` (36 a 64) | 1.0 | −0.035em |
| Cifra de dato (Nova) | Gabarito 800 | `clamp(3.5rem, 1.6rem + 7vw, 7.5rem)` (56 a 120) | 0.9 | −0.045em |
| Frase del dato | Gabarito 700 | `clamp(1.5rem, 1.1rem + 1.4vw, 2.25rem)` (24 a 36) | 1.15 | −0.02em |
| Título de objeto (h3) | Gabarito 700 | 24 px | 1.15 | −0.015em |
| Pregunta (FAQ) | Gabarito 700 | `clamp(1.25rem, 1.1rem + 0.5vw, 1.5rem)` | 1.25 | −0.01em |
| Entradilla | Onest 400 | `clamp(1.1875rem, 1rem + 0.6vw, 1.5rem)` (19 a 24) | 1.4 | −0.01em |
| Texto | Onest 400 | 17 px | 1.6 | 0 |
| Interfaz (botón, campo, nav) | Onest 500 / 600 en botón | 16 px (nav 15 px) | 1 | 0 |
| Pequeño | Onest 500 | 14 px | 1.45 | 0.005em |
| Dato | Martian Mono 400 / 500 | 13 a 20 px según objeto | 1.3 | 0.02em, `tabular-nums` |

- El h1 es la frase de marca: **«No sabrás con quién. Sabrás por qué.»** (EN «You won't know who. You'll know why.»), con `<br>` entre las dos frases. El titular de la 1a pasa a ser el arranque de la entradilla: «Un café con alguien que no conoces, y una razón para ir. Kith junta a dos profesionales que pueden ayudarse y les reserva mesa en un bar.»
- En 1440, «No sabrás con quién.» tiene que caber en una línea en col 1-9 (1032 px). Si en la captura parte en dos, bajar el tope a 88 px; no tocar el tracking.
- Sobre butano el texto siempre es espresso (5.66:1). Blanco sobre butano solo en titulares de 24 px o más, y en esta landing no se usa.

## 5. El hero: composición exacta

### 1440 × 900

- Cabecera de 72 px, fondo butano, sin línea: wordmark espresso de 72 px de ancho a la izquierda (x 80); a la derecha la nav («Cómo funciona», «Para bares», «Datos», «Preguntas») en Onest 500 15 px con 32 px entre enlaces; el conmutador ES/EN (pastilla espresso que se desliza) y el botón «Apuntarme» primario, alto 44.
- h1 desde y = 152, col 1-9, dos líneas de 96 px (alto ~185 px).
- Entradilla: y ≈ 376, col 1-5, máx. 34ch.
- Lista de espera: 32 px debajo de la entradilla. Una sola pastilla blanca de 60 px de alto y 480 px de ancho, con el campo a la izquierda (Onest 400 17 px, padding 24) y el botón espresso «Apuntarme» dentro, a 6 px del borde (alto 48). Sin borde; foco: anillo 3 px espresso a 3 px. Error y éxito debajo, en Onest 500 14 px espresso.
- Nota: «App de iOS. Empezamos en Madrid, sin fecha todavía.» Onest 400 14 px, 16 px debajo.
- Sobre: col 7-12, ancho 600 px, arriba en y ≈ 330 (pisa en vertical la altura de la segunda línea del h1 pero no la toca en horizontal), girado −2°. Botón y pie de figura centrados debajo del sobre, botón en y ≈ 740.
- Todo el sobre y su botón dentro de los 900 px.

### 390 × 844

- Cabecera de 60 px: wordmark 64 px, ES/EN y botón de menú de 44 × 44 (dos barras de 2 px que se cruzan).
- h1 desde y = 84, 48 px, 3 o 4 líneas (alto ~190).
- Entradilla 19 px, 20 px debajo. Lista de espera: misma pastilla a ancho completo (350 px), alto 56, botón interior alto 44. Nota debajo.
- Sobre a ancho completo, 40 px debajo de la nota, girado −2°, sello de 56 px. Botón «Abrir el sobre» a ancho completo debajo.
- En 844 px de alto se ve por lo menos el sobre entero; el botón puede quedar justo bajo el pliegue.

## 6. Coreografía de movimiento

### Curvas y tiempos

Las del kit 3 se quedan tal cual: `--k-ease-muelle (0.34, 1.56, 0.64, 1)`, `--k-ease-caida (0.55, 0, 1, 0.45)`, `--k-ease-aplastar (0.3, 0, 0.4, 1)`, `--k-ease-sorbo (0.55, 0, 0.35, 1)`, `--k-ease-out (0.22, 0.61, 0.36, 1)` solo para color. Duraciones existentes: aplastar 90, rebote 420, caída 360 + bote 280 (caer 640), sorbo 400, pausa 250 (beber 1700), rellenar 700, parpadeo 200, rápida 160, base 240, escalón 50.

Tokens nuevos (todos a 0 con `prefers-reduced-motion`):

| Token | Valor | Uso |
|---|---|---|
| `--k-ease-bisagra` | `cubic-bezier(0.45, 0, 0.15, 1.25)` | solapa y servilleta: gira, se pasa ~4 % y asienta |
| `--k-dur-solapa` | 520ms | abrir o cerrar la solapa |
| `--k-dur-carta` | 620ms | la carta sube con muelle |
| `--k-dur-imprimir` | 520ms | el ticket nuevo sale de la ranura |
| `--k-dur-paso` | 640ms | cada paso de la brújula |
| `--k-dur-digito` | 280ms | una cifra rueda a la siguiente |
| `--k-dur-desplegar` | 560ms | la servilleta se despliega |
| `--k-dur-onda` | 480ms | onda única al llegar («Aquí») |
| `--k-elevar` | −6px | lo que levantas al pasar por encima |

Reglas: en lo continuo solo `transform` y `opacity`. Nada empieza en `opacity: 0` esperando a nada: las entradas solo desplazan. Nada se dispara con el scroll. Único bucle: el parpadeo de Poso con la cara a la vista, cada 6 s. `will-change: transform` solo durante la animación (se pone y se quita desde JS). Los hovers solo con `@media (hover: hover) and (pointer: fine)`. El JS lee las duraciones de los tokens (como hace `marca.js` con `ms()`), así que con movimiento reducido todo salta a su estado final.

### Al cargar (solo el hero; el resto de la página está quieta)

| t (ms) | Qué pasa |
|---|---|
| 80 | Línea 1 del h1 sube de 24 px a 0, muelle 420 |
| 130 | Línea 2 igual (escalón 50) |
| 180 | Entradilla igual |
| 230 | Pastilla de la lista y nota igual |
| 200 | El sobre cae 40 px acelerando (360), se aplasta `scale(1.06, 0.9)` al tocar y bota una vez (280). Su sombra de contacto aparece escalada de 0.6 a 1 a la vez |
| 1100 | Poso del sello parpadea una vez (70 cierra, 130 abre) |

### Microinteracciones comunes

- **Botón:** hover fondo `#4A2416` en 160 ms; pulsar `scale(0.94, 1.04)` en 90 ms `aplastar`; soltar vuelve en 420 ms muelle. Con teclado, la clase `.es-pulsado` de `marca.js`.
- **Elevar un objeto (hover):** `translateY(-6px) rotate(0)` en 420 ms muelle desde su giro de reposo, y aparece debajo su sombra de contacto (ver §7).
- **Conmutador ES/EN:** la pastilla espresso se desliza con `translateX` en 420 ms muelle; el texto cambia de color en 160 ms.
- **Menú móvil:** el panel baja de −8 px a 0 en 280 ms muelle, con opacity de 0 a 1 en 160 ms (es un panel, no contenido de página).
- **Error en un campo:** sacudida horizontal 0, −6, 5, −3, 0 px en 320 ms `aplastar`; el mensaje llega con `k-llegar`.

### Estrella 1: el sobre que se abre (fotograma a fotograma)

Abrir, al pulsar «Abrir el sobre» o el propio sobre con el puntero:

| t (ms) | Fotograma |
|---|---|
| 0 | El botón se aplasta (90). El sobre deja su giro de −2° hacia 0° (420 muelle) |
| 40 | Poso del sello se encoge a 0.9 (90 `aplastar`): lo has apretado |
| 130 | El sello salta: sube 28 px y gira 14° mientras se separa (200 `out` en transform), y cae a la mesa a la derecha del sobre, abajo, con `k-caer` (640): aplasta y bota. Queda ahí, girado 14° |
| 160 | La solapa gira `rotateX(0deg)` a `rotateX(180deg)` desde su borde de arriba, `perspective: 1200px`, 520 `bisagra`. Pasado 90° se ve el forro espresso |
| 520 | La carta sube de 0 a −58 % de su alto con 620 muelle: llega un 6 % más arriba y vuelve. Las filas no se mueven aparte: la carta es un solo objeto |
| 1140 | La carta está quieta. La barra de «Con» hace un solo meneo `scaleX(1)`, `0.94` y `1` en 280 muelle |
| 1180 | El botón pasa a «Cerrar el sobre» (secundario). El aviso para lectores dice: «Sobre abierto: jueves, 18:30, Café Lumbre, bar de ejemplo. Con quién se sabe al acabar el café.» |

Cerrar: la carta baja a 0 con `caída` 360; a los 200 ms la solapa vuelve a 0° en 360 `aplastar`; a los 480 ms el sello vuelve a la punta con un arco (`translate` en 420 muelle) y se aplasta `scale(1.1, 0.9)` al posarse.

Hover sin abrir: el sobre se eleva 6 px y la solapa se entreabre `rotateX(14deg)` en 420 muelle: invita a abrir. Cursor `pointer` en el sobre.

### Estrella 2: el fin del café (fotograma a fotograma)

Antes: arrastrar el reloj hasta 60 min vacía las tazas hasta 0.25 y habilita «Fin del café» (el botón llega de 40 % a 100 % de opacidad en 160 ms y hace un bote `scale(1.06)` y vuelta a 1 en 420 muelle, una vez). Al pulsar:

| t (ms) | Fotograma |
|---|---|
| 0 | El botón se aplasta (90) y queda desactivado mientras dura |
| 60 | Taza izquierda: el último sorbo, café de 0.25 a 0 en 400 `sorbo` |
| 180 | Taza derecha, el mismo sorbo (120 ms después: son dos personas) |
| 460 | Cara izquierda asoma (`k-asomar`, 420 muelle) |
| 580 | Cara derecha asoma |
| 700 | Las dos tazas se acercan 24 px cada una (`translateX`, 420 muelle) |
| 1000 | Brindis: giran ±5° hacia dentro en 90 `aplastar` y vuelven en 280 muelle |
| 1120 | La servilleta pierde su giro de −1.5° (420 muelle) y la mitad de abajo se despliega: `rotateX(-180deg)` a `rotateX(0)` desde la doblez, `perspective: 1400px`, 560 `bisagra`. La cara de dentro está en blanco: no hay nada escrito hasta que se pose |
| 1680 | El nombre cae 40 px con `k-caer` (640): acelera, aplasta y bota. Se quita el `hidden` en este fotograma, nunca antes |
| 1730 | El cargo llega con `k-llegar` (420 muelle), 50 después la línea «Os habéis visto...» |
| 2400 | Fin. Las caras parpadean cada 6 s desde aquí. El aviso para lectores: «Fin del café. Era Elena, persona de ejemplo, directora de logística de una empresa de ejemplo.» El foco va a «Doblar la servilleta» |

Doblar: el contenido revelado recibe `hidden` en el primer fotograma, la mitad de abajo se dobla en 360 `aplastar`, las tazas se separan (420 muelle) y se rellenan hasta el valor del reloj (700 muelle). El reloj vuelve a 48 min.

### Los demás objetos

| Objeto | Al cargar | Al pasar por encima | Al pulsar |
|---|---|---|---|
| Ficha | Nada | El chip se oscurece a espresso con texto blanco (160) y sube 2 px (420 muelle) | Aplastar; el texto viejo sale hacia arriba (`translateY(-100%)`, 200 `caída`) y el nuevo entra desde abajo (280 muelle). El chip cambia de ancho sin animar el ancho: el texto nuevo ya está medido |
| Ticket | Nada | Se endereza de 2° a 0° y se eleva 6 px | «Otra cita»: el ticket actual baja 40 px con `caída` 360 (opacity a 0 en los últimos 120) y a los 380 el nuevo sale de la ranura de −105 % a 0 en 520 muelle. Aviso para lectores con la cita nueva |
| Brújula | Nada | La flecha mira hacia el puntero, limitada a ±25° de su rumbo, con transición 420 muelle actualizada por `requestAnimationFrame` | Cinco pasos cada 640: 12, 9, 6, 4, 2 m. En cada paso la flecha gira con 420 muelle y la cifra rueda (vieja a −100 %, nueva desde 100 %, 280 muelle). En «Aquí»: el disco se aplasta `scale(1.06, 0.94)` y vuelve (420 muelle) y sale una sola onda: aro de 2 px butano de 1 a 1.35 de escala y opacity de 0.6 a 0 en 480 `out`. No se repite |
| Servilleta | Nada | La mitad doblada se entreabre `rotateX(-12deg)` (420 muelle) | Ver la estrella 2 |
| Lista de espera | Nada | Nada (es un formulario) | Error: sacudida. Éxito: el formulario se sustituye por Poso de 64 px que cae con `k-caer` y queda girado −6°, «Anotado» en Gabarito 800 32 px y «Estás en la lista. Guardado en este navegador.» con `k-llegar`. «Usar otro correo» como enlace en texto |
| Preguntas | Nada | La línea de la pregunta pasa de `#F0D6C8` a espresso (160) | El «+» (dos barras de 2 × 16 px en un hueco de 44) gira 45° con 420 muelle; la respuesta llega con `k-llegar` |
| Pie: la mesa | Nada | La mesa se eleva 4 px | «Servir otro café»: las dos tazas se rellenan (700 muelle), la segunda 120 después |
| Wordmark del pie | Nada | Nada | Pulsar el punto de la i: Poso bebe y asoma una cara (como en la portada de la guía) |

## 7. Acabado premium

- **Sombras:** ninguna en reposo. Solo existe la **sombra de contacto**, sólida y sin desenfoque: un pseudoelemento con la misma forma y radio del objeto, desplazado 10 px hacia abajo, del color «hondo» del fondo: `--k-hondo-butano: #DB4614`, `--k-hondo-blanco: #F0D6C8` (la línea), `--k-hondo-espresso: #170803`. Aparece (opacity de 0 a 1 y `scaleX` de 0.92 a 1) solo cuando el objeto se eleva o cae. Se retiran del uso `--k-sombra-2` y `--k-sombra-butano` (tienen 40 y 56 px de desenfoque) y la sombra de `.k-aviso`.
- **Radios:** sobre 20, carta y ventanilla 14, ficha 28, ticket 22 (muescas 14), servilleta 12, formulario 28, campo 14, chip y botón pill, disco círculo. Nada de 4 ni de 6.
- **Trazo:** un solo grosor interior por objeto: 3 px para pliegues y dobleces, 2 px para divisores, 1.5 px solo en tablas de datos de la guía. Remate siempre redondo. Wordmark: 16 en su viewBox, intocable.
- **Foco:** `outline: 3px solid` a 3 px de distancia: espresso sobre butano y blanco; `--k-butano-claro` sobre espresso. Nunca se quita.
- **Pulsado:** el aplastamiento de goma de §6 en todo lo pulsable (botón, chip, sobre, mesa).
- **Cursor:** el del sistema. `pointer` en todo lo pulsable (incluido el sobre), `grab` y `grabbing` en el pulgar del reloj. Sin cursor propio.
- **Selección:** en blanco y espresso, fondo butano y texto espresso; dentro de secciones butano, fondo espresso y texto blanco.
- **Scrollbar:** `scrollbar-color: #2A120A #FFFFFF` en `html`; en WebKit, 12 px, pulgar espresso radio pill con 3 px de borde blanco.
- **Táctil:** `-webkit-tap-highlight-color: transparent; touch-action: manipulation` en lo pulsable. Todo a 44 px o más.
- **Cifras:** `font-variant-numeric: tabular-nums` en horas, metros y minutos.
- **Favicon:** `kith/favicon.svg` (Poso sobre butano), `theme-color #FF5A1F`.
- **og.png 1200 × 630:** rehacer `og.html` sobre butano a sangre: wordmark espresso de 160 px arriba a la izquierda (72, 56), h1 «No sabrás con quién. Sabrás por qué.» Gabarito 800 76 px en dos líneas a la izquierda, y a la derecha el sobre cerrado (480 × 309, −2°, ventanilla espresso con el porqué, sello Poso). Renderizar con Chrome headless a `kith/landing/og.png`.
- **Fondos:** solo los tres. Sin crema, sin degradados, sin texturas.

## 8. La guía de marca (`marca.html`) como guía de esta marca

Quitar:
- «Kit 3: Butano», «Kit 3 de 5» y «dirección Butano» de título, portada, `<title>` y pie. Es la guía de Kith.
- **«Así no se usa»**: las 6 láminas en rejilla. Sus reglas pasan a texto en la lista de reglas del logo: no se estira, no se gira, la taza nunca se cambia por un punto, nunca en azul de red social, nunca en contorno, nunca sin contraste.
- Las **3 láminas de versiones** del logo: se sustituyen por una sola banda partida en tres campos (butano, blanco, espresso) con el wordmark en cada uno, sin marcos ni radios entre campos.
- Los chips mono de las reglas («16», «x», «72 px», «3»): pasan a filas de tabla, valor en Gabarito 700 24 px a la izquierda y regla a la derecha.
- El concepto en 4 piezas en rejilla de 2 y el lema dentro de una tarjeta espresso: pasa a tres filas a lo ancho (Kith, Poso, Butano), nombre en Gabarito 800 48 px y texto al lado. El lema ya está en la portada; aquí no se repite.
- La lámina butano detrás de Poso: la sección de Poso pasa a **fondo butano** (Poso tiene trazo espresso y sobre espresso no se ve) y Poso va directo sobre el color, a 240 px.
- Las muestras de color en tarjetas y la «Proporción en pantalla» aparte: se funden en **un solo objeto**, una barra de 120 px de alto con los tres colores principales a su proporción (blanco 50, butano 30, espresso 20) y debajo de cada tramo hex y ratio en Martian Mono 13. Los secundarios (tueste, poso, línea, butano claro, leche) van en una tabla de una línea por color.
- El punto de color de los avisos (`.k-aviso::before`): fuera. El estado lo dicen el texto y el fondo.
- Los tres rasgos de voz en columnas con título: pasan a tres líneas apiladas «Discreta: guarda el secreto hasta el final.»
- La columna «#» de la tabla de frases en `voz.md`.
- Toda sombra con desenfoque (`--k-sombra-2`, `--k-sombra-butano`).
- El banco de movimiento en tres cajas: se sustituye por la sección nueva de coreografía (abajo).

Añadir:
- **Sección «Objetos»** (nueva, en el índice entre Componentes y Voz): los cinco objetos de la landing como componentes de marca, en vivo y funcionando, uno por fila a lo ancho, alternando lado. Junto a cada uno, su ficha técnica en una tabla corta: medidas, radio, colores, tipografía, trazo, sombra de contacto y movimiento con sus tokens. El código de los objetos es el mismo de la landing (mismas clases), para que la guía no se desincronice.
- **Coreografía en vivo**: para el sobre y el fin del café, el objeto a 1:1 con un botón «Reproducir» y un `input type="range"` de 0 a 2400 ms que congela la animación en ese instante (`animation-play-state: paused` y `animation-delay` negativo igual al valor), y la tabla de fotogramas de §6 al lado, con la fila del instante actual resaltada en butano. Con movimiento reducido, el deslizador sigue funcionando (es un control, no una animación).
- Las curvas nuevas (`bisagra`) en la tabla de curvas, con su dibujo.
- La sombra de contacto como componente: un objeto en reposo y el mismo elevado, uno al lado del otro.
- La escala tipográfica de §4 en vivo a tamaño 1:1, una fila por rol.
- La rejilla de 12 columnas superpuesta con un botón «Ver rejilla» (columnas butano al 12 %).
- En la portada de la guía, quitar «Conocer a Poso»: queda solo «Otro café».

Unificar en guía, landing y `voz.md`: persona de ejemplo **«Elena, persona de ejemplo»** (fuera «Marta G.»), bar **«Café Lumbre (bar de ejemplo)»**, botón final «Fin del café» y aviso «Café terminado».

## 9. Comprobación al terminar (medible)

- Captura 1440 × 900: sobre entero y su botón visibles; h1 en 2 líneas.
- Captura 390: sobre entero dentro de los primeros 844 px.
- Captura de página entera: el orden de fondos es butano, blanco, espresso, blanco, butano, espresso, blanco, butano, espresso; nunca dos iguales seguidos.
- `grep` en `kith/` (sin contar este DIRECCION.md): 0 resultados de `--kith-`, `Instrument`, `italic`, `uppercase`, el punto medio, el guion largo, flechas, `blur(`, `IntersectionObserver` y las tres palabras vetadas de `voz.md`.
- `box-shadow` solo sin desenfoque (tercer valor 0) o ninguno.
- Con `prefers-reduced-motion: reduce`, abrir el sobre y terminar el café dejan el estado final en el primer fotograma.
- Antes del fin del café, `document.body.innerText` y el árbol de accesibilidad no contienen «Elena» ni «Directora».
- ES y EN completos, incluidas las 21 respuestas de ejemplo de la ficha y los avisos de estado.
- Contraste: texto sobre butano solo espresso (5.66:1); blanco sobre espresso 17.66:1; butano claro sobre espresso 7.60:1; poso sobre blanco 6.48:1.

## Relacionado

- `kith/tokens.css`, `kith/marca.html`, `kith/voz.md`, `kith/landing/`
- `brand/BRIEF.md`, `brand/referencia-angel.md`

## 10. Cambios de Antonio (12 dic, mañana). MANDAN SOBRE TODO LO ANTERIOR

1. **Sin "de ejemplo".** La palabra "ejemplo" no aparece en ningún texto visible (ES ni EN: nada de "example", "sample", "porqué de ejemplo", "bar de ejemplo"). Los ejemplos se cuentan como casos del hackathon.
2. **Ejemplos con las empresas del hackathon.** Solo con lo que es público y cierto de cada una:
   - **Nova:** red de profesionales seleccionados (más de 25.000 miembros) y Nova Recruiter. Organiza el hackathon. Sede: Nova House, Calle Aranjuez 2, Madrid.
   - **Karumi:** patrocinador; hace agentes que dan demos de producto.
   - **Prosper:** patrocinador; agentes de voz para sanidad en EE. UU.
   - **Claude Community Madrid:** comunidad de builders con Claude, coorganiza.
   - **Shakers:** empresa de Madrid de talento independiente (freelance).
   Los porqués hablan de empresas y de necesidades, sin atribuir a nadie logros que no sabemos. Ejemplo de tono: "Tú montas agentes de voz para clínicas. Esta persona enseña productos con agentes en Karumi y busca a quien haya vendido a sanidad." El sitio del café puede ser Nova House (Calle Aranjuez 2) o "un bar cerca de Nova House". Nada de inventar nombres de bares.
3. **El sobre se abre con el scroll, sutil.** Sin botón "Abrir el sobre". En reposo, el sobre se ve cerrado con el porqué legible por la ventanilla (la captura estática lo enseña todo). Al bajar los primeros 30-50 % de la altura del hero, la solapa se levanta y la carta sube unos 24-40 px, ligada al scroll (animation-timeline: scroll() o view() con @supports, y fallback JS con requestAnimationFrame leyendo scrollY). Movimiento pequeño, sin rebotes grandes. Con prefers-reduced-motion, quieto y cerrado.
4. **Fuera la sección de las siete preguntas (la ficha de alta).** Se borra entera, también de la navegación y del texto. No se menciona el cuestionario de siete preguntas en ninguna parte.
5. **La brújula sigue al ratón y busca un punto caliente.**
   - Al cargar, un aleatorizador elige un punto caliente invisible en la página (coordenadas de documento dentro de la sección de la brújula o en toda la página visible, evitando el texto y los botones).
   - La aguja de la brújula apunta siempre desde su centro hacia el punto caliente, pero su "temperatura" depende de la distancia del ratón a ese punto: la cifra en metros baja a medida que el ratón se acerca (mapear píxeles a metros, de 40 m a 0 m) y la brújula da un pulso más rápido cuanto más cerca.
   - Mejor: la aguja apunta del RATÓN al punto caliente (como Buscar de Apple: te dice hacia dónde moverte). Un pequeño indicador sigue al cursor dentro de la sección.
   - Al llegar (menos de ~32 px), animación de llegada con la goma del kit: la brújula se llena de butano, aparece "Estáis en la misma mesa", vibración visual corta, y el punto caliente se muestra un instante. Botón "Otra vez" que elige otro punto al azar.
   - Móvil y teclado: con el dedo (pointermove/touchmove arrastrando dentro de la sección) y un botón "Acercarse" que avanza por pasos para quien no puede usar el puntero. Todo accesible con aria-live para la distancia (sin anunciar cada píxel: solo cambios de 5 m y la llegada).
   - Con prefers-reduced-motion: la cifra cambia sin animación y la llegada es un cambio de estado sin rebote.
6. **El fin del café revela a alguien del jurado.**
   - Jurado oficial (PDF del hackathon): Javier Vadillo (Karumi), Ramón (Nova), Eduardo (Claude Community Madrid) y Cristian (Nova, CPO). Al pulsar "Fin del café" se elige uno al azar (y "Otro café" cambia a otro).
   - La servilleta revela: nombre tal como sale en el PDF (no inventar apellidos), empresa y papel en el hackathon, y el porqué de su café con un caso del punto 2.
   - **Enlaces:** solo los que sean verificables. LinkedIn como búsqueda: `https://www.linkedin.com/search/results/people/?keywords=<nombre>%20<empresa>` (abre en pestaña nueva, rel="noopener"), y la web de su empresa (novatalent.com, karumi.ai si el agente no puede comprobarlo, pon solo el nombre de la empresa sin enlace; claude.com/community para Claude Community). Nada de URLs de perfil inventadas.
   - **Teléfono y correo:** NO se publica el teléfono ni el correo de una persona del jurado en una web pública. La servilleta muestra los dos campos con el valor tapado (por ejemplo una barra, no números falsos) y la frase: "Teléfono y correo: en la app, solo si esa persona los ha querido compartir." Esto refuerza el producto: cada uno decide qué entrega al fin del café.
   - La animación: la servilleta se desdobla con la goma del kit, los datos se "escriben" campo a campo (60-90 ms entre campos), y el nombre llega el último con el overshoot.
7. Se mantiene todo lo demás: ningún texto escondido hasta hacer scroll (salvo que el estado de reposo ya lo enseñe), identidades ocultas antes del fin del café también para lectores de pantalla, ES/EN sincronizados, 44 px, AA.
