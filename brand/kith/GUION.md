# Kith: guion de la landing en scroll (ronda 3, azul Nova)

Documento para quien construye la landing nueva. Manda sobre `DIRECCION.md` en estructura, color y movimiento. La sección 10 de `DIRECCION.md` (cambios de Antonio) sigue vigente salvo donde este guion diga otra cosa, y lo dice en tres sitios: la brújula ya no tiene arrastre con el dedo, la ficha de alta no vuelve y los datos de Nova salen de la landing.

La idea en una línea: **la web entera es un solo recorrido**. Un sobre en el centro de la pantalla te lleva de la mano: se abre, se convierte en el camino, te mete en el bar, os tomáis el café y vuelve como la ficha de la persona. Una frase por escena como mucho, letra grande; lo demás lo cuentan los objetos.

## 1. Paleta azul Nova

El butano sale de la marca. Valores sacados del CSS de Nova; ratios WCAG 2.x calculados sobre los hex exactos (están también en `tokens.css`).

| Token | Hex | Origen | Uso |
|---|---|---|---|
| `--k-azul` | `#1193FF` | Nova blue-500 | Color de marca y fondo a sangre de las escenas del sobre y del camino |
| `--k-azul-700` | `#066ABD` | Nova blue-700 | Enlaces sobre blanco; sombra de contacto sobre azul |
| `--k-azul-900` | `#003B6C` | Nova blue-900 | Texto sobre blanco o cielo si hace falta un segundo azul. Nunca sobre azul |
| `--k-noche` | `#03192E` | nuestro | Tinta, botones, café de Poso y fondo del bar |
| `--k-cielo` | `#AAD8FF` | Nova blue-100 | Texto de acento y enlaces sobre noche; pliegues y marcas decorativas |
| `--k-hielo` | `#E4F0FB` | Nova blue-50 | Manzanas del mapa, divisores, contacto sobre blanco |
| `--k-niebla` | `#F6F8FB` | fondo de Nova | Fondo de la lista de espera |
| `--k-blanco` | `#FFFFFF` | | Todas las superficies: sobre, carta, mapa, disco, mesa, taza, ficha, campos |
| `--k-pizarra` | `#4A5F75` | nuestro | Texto secundario sobre blanco, niebla o hielo |
| `--k-bruma` | `#B4C6D9` | nuestro | Texto secundario sobre noche |
| `--k-linea-fuerte` | `#7A8EA3` | nuestro | Borde de campos y controles sobre blanco |

### Ratios (AA texto normal 4.5, texto grande y gráficos 3)

| Texto o pieza | Fondo | Ratio | Veredicto |
|---|---|---|---|
| noche | azul | **5.62** | AA texto normal. Es la única tinta sobre azul |
| blanco | azul | 3.16 | Solo vale para gráficos. **Ningún texto blanco sobre azul**, ni titulares |
| blue-900 `#003B6C` | azul | 3.61 | NO vale para texto normal: por eso la tinta es noche y no blue-900 |
| noche | blanco | 17.76 | AA |
| noche | niebla | 16.69 | AA |
| noche | hielo | 15.36 | AA |
| noche | cielo | 11.82 | AA |
| blanco | noche | 17.76 | AA (botón principal) |
| cielo | noche | 11.82 | AA (enlaces y acentos en el bar y el pie) |
| bruma | noche | 10.17 | AA (secundario en el bar) |
| azul | noche | 5.62 | AA (vale también como acento de texto en el bar) |
| azul-700 | blanco | 5.52 | AA (enlaces en la ficha) |
| azul-700 | niebla | 5.19 | AA |
| pizarra | blanco | 6.59 | AA |
| pizarra | niebla | 6.20 | AA |
| blanco | hover `#0D3456` | 12.78 | AA |
| linea-fuerte | blanco | 3.37 | 3:1 de componentes (borde de campo) |
| azul (aguja, pisadas, cara de Poso) | blanco | 3.16 | 3:1 de gráficos |

Los nombres viejos (`--k-butano`, `--k-espresso`, `--k-tueste`, `--k-poso`, `--k-linea`, `--k-butano-claro`, `--k-leche`, `--k-hondo-*`) siguen existiendo como alias de la paleta azul para que `marca.css` y `objetos.css` no pinten naranja. Pero quedan hex escritos a mano que hay que barrer: `marca.html` 35, `landing/index.html` 23 (se rehace), `marca.css` 4, `objetos.css` 2, `landing/estilos.css` 4, `landing/og.html` 4 (`#FF5A1F`, `#2A120A`, `#F0D6C8`, `#DB4614`, `#FF8A5C`, `rgba(42,18,10,…)`). `logo.svg`, `simbolo.svg` y `favicon.svg` ya están en azul y noche. `theme-color` pasa a `#1193FF`.

### Las piezas en azul

| Pieza | Superficie | Detalle | Texto |
|---|---|---|---|
| Sobre | Blanco sobre azul, radio 20, sin contorno | Pliegues 3 px cielo; forro de la solapa **noche**; sello Poso (taza blanca, café noche, cara azul) | Wordmark Kith noche impreso en el cuerpo |
| Carta | Blanco, radio 14 | Divisores 2 px hielo | Porqué noche; etiquetas pizarra; valores noche; hora en Martian Mono; «Con» es una barra noche tapada |
| Mapa (dorso de la carta) | Blanco, radio 14 | Manzanas hielo radio 18, calles en blanco; pisadas azul 10 px; tú: punto noche con aro blanco de 4 px; destino: Poso de 44 px | «Nova House» noche Gabarito 700 |
| Metros | Sobre azul | Odómetro | Martian Mono 500 noche (5.62) |
| Brújula | Disco blanco sobre noche | 36 marcas cielo; aro hielo 2 px; aguja azul; el otro, punto noche; al llegar se llena de azul | Cifra blanca sobre noche (17.76); «Aquí» noche sobre azul (5.62) |
| Indicador del ratón | Círculo blanco de 40 px | Mini aguja azul | |
| Punto caliente | | Aro azul 3 px, solo se ve al llegar | |
| Mesa y tazas | Mesa blanca sobre noche | Poso: plato y taza en trazo noche, taza blanca, café noche, cara azul | |
| Reloj | Sobre noche | Aro blanco al 20 %, manecilla cielo | Minutos en Martian Mono blanco |
| Ficha de la persona (la servilleta) | Blanco sobre azul, radio 14 | Divisores hielo; teléfono y correo tapados con barra noche | Nombre noche; papel noche; porqué y nota pizarra; enlaces azul-700 |
| Botones | Noche con texto blanco sobre azul y niebla; blanco con texto noche sobre noche | Foco 3 px noche (cielo sobre noche) | |

Poso conserva su forma; solo cambian los colores: trazo y café noche, cara azul `#1193FF`. Un café casi negro sigue leyéndose como café.

## 2. Estructura

```
<header class="cabecera">           fija, transparente: wordmark, ES/EN, Apuntarme
<main>
  <div class="recorrido">           alto 800svh en modo vivo
    <div class="escenario">         sticky top 0, alto 100lvh, overflow clip
      <div class="escenario__fondo"> capas de color (azul, noche) que se tapan con un disco que crece
      <section class="escena escena--llegada">   texto en el DOM
      <section class="escena escena--sobre">
      <section class="escena escena--camino">
      <section class="escena escena--bar">
      <section class="escena escena--cafe">
      <section class="escena escena--ficha">
  <section class="lista">           flujo normal, niebla
<footer class="pie">                flujo normal, noche
```

- **Modo vivo** (JS y sin movimiento reducido): JS pone `class="vivo"` en `<html>`. Las seis escenas se apilan en absoluto dentro del escenario y el scroll las mueve.
- **Modo estático** (sin JS o con `prefers-reduced-motion: reduce`): no hay clase `vivo`. Las escenas van una debajo de otra, en flujo normal, cada una con su fondo y **en su estado final**. El CSS por defecto ES el estado final; el modo vivo lo sobreescribe con variables. Así una captura sin JS lo enseña todo.
- Los cambios de objeto entre escenas son **cortes por coincidencia**: el actor que sale y el que entra ocupan el mismo rectángulo en el mismo instante (la carta de la escena del sobre y el mapa del camino son la misma tarjeta con dos caras; el disco de la brújula y la mesa son el mismo círculo). Cada escena tiene sus propios nodos, así que funciona también apilada.
- El escenario mide `100lvh` (fallback `100vh`) para que el fondo cubra cuando se esconde la barra de Safari, y dentro un `.escenario__marco` de `100svh` alineado arriba coloca el contenido: nada se sale en 390 × 664.

## 3. Motor del scroll (reglas técnicas)

1. Medir en `load`, `resize` (con espera de 150 ms) y `document.fonts.ready`: `inicio = recorrido.offsetTop`, `largo = recorrido.offsetHeight - escenario.offsetHeight`. **En el bucle no se mide nada.**
2. `scroll` pasivo solo pide un `requestAnimationFrame`. En el frame: `p = clamp((scrollY - inicio) / largo, 0, 1)`.
3. **Peso:** el progreso pintado persigue al real, `pv += (p - pv) * (1 - 0.8 ** (dt / 16.7))`. Con eso todo tiene inercia de goma sin pelear con el scroll de iOS. El bucle se para cuando `|p - pv| < 0.0002`. Sin peso en modo estático.
4. Por escena, progreso local `q = clamp((pv - desde) / (hasta - desde))`, y por actor un tramo con curva: `tramo(pv, a, b, curva)`. Las curvas son las de `tokens.css`, leídas una vez con `getComputedStyle` y resueltas con un `cubic-bezier` en JS (15 líneas, sin librería). Así, si cambia un token, cambian el tiempo y el scroll a la vez.
5. Solo se escriben `transform` y `opacity`, como propiedades personalizadas en el propio actor (`el.style.setProperty('--solapa', v)`) con el CSS `transform: rotateX(calc(var(--solapa) * 180deg))`. Guardar el último valor y no escribir si no cambia (redondeo a 4 decimales).
6. Cifras que cambian con el scroll (metros, minutos) son **odómetros**: cada dígito es una tira 0-9 que se mueve con `translateY(calc(var(--d) * -1em))`. Nada de `textContent` en el bucle.
7. Las frases que cambian dentro de una escena son dos `<span>` apilados que se cruzan con `transform` y `opacity`.
8. `will-change: transform` solo en los actores de la escena activa (clase `.activa` cuando `pv` está entre `desde - 2 %` y `hasta + 2 %`). Las escenas lejanas llevan `visibility: hidden`.
9. **Golpes disparados:** los movimientos pequeños con rebote (sello, tazas que caen, llegada, nombre) no se arrastran: se disparan con la API de animaciones al cruzar su umbral hacia abajo, con las duraciones del kit. Si se cruza hacia arriba, vuelven a su estado previo sin animación. Nunca se disparan dos veces seguidas en el mismo sentido.
10. Curvas sobre el progreso: `--k-ease-muelle-largo` para recorridos grandes (se pasa un 3-4 %), `--k-ease-bisagra` para solapa y volteos, `--k-ease-caida` para lo que sale de cuadro, `--k-ease-sorbo` para el café. El muelle completo (`--k-ease-muelle`, se pasa un 10 %) solo en piezas pequeñas.
11. Sin snap. Las escenas tienen **mesetas** (tramos donde no se mueve nada) para leer; eso hace de parada natural sin pelear con el scroll.
12. La cabecera cambia de tinta (noche o blanco) en los umbrales 57 % y 88 % y al entrar en el pie, calculado en el mismo bucle con las posiciones medidas. Sin `IntersectionObserver`.

Alto del recorrido: **800svh** (700svh de scroll). Un 1 % de recorrido son unos 59 px a 844 de alto y 63 px a 900.

## 4. Storyboard

Composición general: todo centrado en el eje vertical de la pantalla. Frase de escena arriba, centrada, Gabarito 800 `clamp(2rem, 1.3rem + 2.6vw, 3.5rem)` (32 a 56), interlineado 1.02, tracking -0.03em, máximo 18ch. En 1440 empieza en y = 112; en 390, en y = 76. El objeto, en el centro del hueco que queda.

### Escena 1. Llegada (0-6 %), fondo azul

| | 1440 × 900 | 390 × 844 y 390 × 664 |
|---|---|---|
| Frase (h1) | «No sabrás con quién. Sabrás por qué.» en dos líneas, 56 px, desde y = 128 | Dos o tres líneas de 32 px desde y = 76 |
| Sobre | 600 × 386, centrado, girado -2°, su centro en y = 520 | 340 × 219, centrado, girado -2°, debajo de la frase con 32 px de aire |
| En el sobre | Solapa cerrada con el sello Poso de 72 px en la punta (al 56 % del alto); debajo, el wordmark Kith noche de 160 px de ancho impreso en el cuerpo | Sello 52 px, wordmark 96 px |
| Pista | «Baja para abrirlo», Onest 500 15 px noche, centrada a 32 px del borde inferior | Igual, a 24 px |
| Cabecera | Solo ES/EN y Apuntarme: el wordmark grande está en el sobre | Igual |

Al cargar (tiempo, no scroll): el sobre cae 40 px con `k-caer` a los 200 ms; el sello parpadea a los 1100 ms. A los 2400 ms, si nadie ha hecho scroll, la solapa se entreabre una sola vez 12° (420 muelle) y vuelve (360 caída): es la pista de verdad. No se repite.

| Tramo | Qué se mueve | Curva |
|---|---|---|
| 0-3 % | La pista sube 8 px y se va (opacity 1 a 0) | out |
| 2-6 % | El h1 sube 24 px y se va | sorbo |
| 2-6 % | El sobre se endereza de -2° a 0°, sube al centro exacto del marco y crece a 1.08 en 1440 (1.0 en 390) | muelle-largo |
| 3-6 % | El wordmark pequeño de la cabecera sube de 12 px a 0 y aparece | muelle-largo |

### Escena 2. El sobre se abre (6-30 %), fondo azul

Frase: «Te ha tocado un café.» / «You've got a coffee.» (entra en 10-13 %: sube 16 px y aparece).

La carta (dentro del sobre): blanca, proporción 6:7, 480 × 560 en 1440 y 288 × 336 en 390. Contenido de arriba abajo:
- El porqué de la persona elegida al azar (ver §6), Gabarito 700 `clamp(1.125rem, 0.9rem + 0.8vw, 1.5rem)`, noche, interlineado 1.3, máximo 5 líneas.
- Divisor 2 px hielo y tres filas de 40 px: «Día» Jueves, «Hora» 18:30 (Martian Mono 500), «Sitio» Nova House, Calle Aranjuez 2. Etiquetas Onest 500 14 px pizarra.
- «Con»: barra noche del 62 % de ancho, 14 px de alto, `aria-hidden`, y al lado solo para lectores «Se sabe al acabar el café».

| Tramo | Qué se mueve | Curva |
|---|---|---|
| 8 % (golpe) | El sello se aplasta a 0.9 (90 ms aplastar), salta 28 px girando 14° y cae a la derecha del sobre con `k-caer` (640). Queda girado 14°. Hacia arriba de 7.5 % vuelve a la punta | kit |
| 9-16 % | La solapa gira `rotateX` de 0 a 180° desde su borde de arriba, `perspective: 1200px`. Pasados 90° se ve el forro noche | bisagra |
| 14-24 % | La carta sube un 75 % de su alto (80 % en 390) | muelle-largo |
| 16-24 % | El cuerpo del sobre baja un 18 % de su alto para que carta y sobre queden centrados juntos | sorbo |
| 24 % (golpe) | La barra de «Con» hace un meneo `scaleX` 1, 0.94, 1 en 280 muelle | kit |
| 24-30 % | Meseta: nada se mueve. Se lee | |

### Escena 3. Hacia la cafetería (30-58 %), fondo azul

Frase: «Vas a Nova House, Calle Aranjuez 2.» / «Heading to Nova House, Calle Aranjuez 2.» (la del sobre sale en 30-33 %, esta entra en 37-40 %).

El dorso de la carta es el mapa (misma tarjeta, dos caras con `backface-visibility: hidden`). Mapa en `viewBox 0 0 600 700`: manzanas hielo de radio 18 entre calles blancas de 36; una calle rotulada «Calle Aranjuez» (Onest 500, 22 unidades, pizarra, decorativa). Ruta de calles en ángulo recto con tres giros: (90, 640), (90, 470), (300, 470), (300, 250), (430, 250), (430, 170). En (430, 170), Poso de 44 unidades como destino, y al lado «Nova House» Gabarito 700, 34 unidades. Debajo del mapa, fuera de él, los metros.

| | 1440 × 900 | 390 |
|---|---|---|
| Mapa | 480 × 560, escala 1 | 288 × 336 escalado a 1.15 (331 × 386) |
| Metros | Martian Mono 500 64 px noche, «m» 400 24 px, 24 px bajo el mapa | 44 px, 16 px bajo el mapa |

| Tramo | Qué se mueve | Curva |
|---|---|---|
| 30-34 % | El sobre se cae fuera de cuadro: `translateY` hasta 110svh y gira 6° | caída |
| 30-34 % | La carta se queda sola, baja al centro del marco | muelle-largo |
| 33-38 % | La carta gira `rotateY` de 0 a 180° y enseña el mapa | bisagra |
| 36-40 % | El mapa crece a su escala (1 en 1440, 1.15 en 390); los metros aparecen en 350 | muelle-largo |
| 40-52 % | 16 pisadas azules a la misma distancia sobre la ruta. Cada una nace (`scale` 0 a 1 en 0.6 % de recorrido, muelle-largo) cuando el punto «tú» pasa por encima. El punto «tú» avanza por la ruta: los puntos se calculan una vez con `getPointAtLength` al medir, nunca en el bucle. Los metros bajan de 350 a 0 en pasos de 10 | lineal (el peso lo pone la inercia) |
| 52 % (golpe) | Llegas: el Poso del destino se aplasta `scale(1.1, 0.9)` y vuelve (420 muelle) | kit |
| 52-54 % | Meseta | |
| 54-58 % | Entrar en el café: el mapa escala hacia el Poso del destino (`transform-origin` en el pin, de 1 a 3) y un disco noche de `150vmax` centrado en el pin crece de `scale(0.02)` a 1 y tapa todo. Estás dentro | caída |
| 57 % | La cabecera pasa a tinta blanca (160 ms out) | |

### Escena 4. Encontrarse en el bar (58-72 %), fondo noche

Frase: «Está en este bar. Sigue la flecha.» / «They're in this bar. Follow the arrow.» Al llegar cambia a «Estáis en la misma mesa.» / «You're at the same table.» Solo con ratón (`hover: hover` y `pointer: fine`), una línea debajo en Onest 500 16 px bruma: «Mueve el ratón: la flecha te lleva.» / «Move your mouse: the arrow leads the way.»

| | 1440 × 900 | 390 |
|---|---|---|
| Disco | 340 px, centrado | 260 px |
| Cifra | Martian Mono 500 64 px blanco bajo el disco, «m» 24 px | 44 px |

**Con scroll (siempre):**

| Tramo | Qué se mueve | Curva |
|---|---|---|
| 58-61 % | El disco llega: `scale` 0.6 a 1 | muelle-largo |
| 60-69 % | La aguja gira de 150° a 0° y el punto del otro gira con ella; la cifra baja de 12 a 0 m | muelle-largo (la aguja se pasa y vuelve) |
| 69 % (golpe) | Llegada, si no ha llegado antes con el ratón (ver abajo) | kit |
| 70-72 % | Meseta | |

**Con ratón (opcional, de la sección 10):** si el puntero se mueve dentro del escenario entre 58 y 72 %, manda el ratón.
- Al entrar en la escena por primera vez (y con «Otra vez») se elige un punto caliente al azar en coordenadas del escenario, a más de 220 px del centro del disco y fuera de los rectángulos de la frase, la cifra y la cabecera (medidos al medir, no en el bucle).
- Un indicador de 40 px (círculo blanco con mini aguja azul) sigue al cursor con `translate`. La aguja grande y la mini apuntan **del cursor al punto caliente** (`atan2`), como Buscar de Apple.
- Metros: `40 * distancia / distanciaMáxima`, redondeado, en el odómetro. El aro del disco late (`scale` 1 a 1.04 y vuelta, 280 muelle) cada `180 + distancia * 2` ms, solo mientras se juega.
- Si sales del escenario, la aguja vuelve al ángulo que marca el scroll con 420 muelle.
- **Llegada** (a menos de 32 px, o por scroll en el 69 %): un círculo azul dentro del disco crece de 0 a 1 (420 muelle) y en él aparece «Aquí» en noche Gabarito 800 al tamaño de la cifra; el disco tiembla `translateX` 0, -4, 4, -2, 0 px en 280 aplastar; con ratón, en el punto caliente sale una onda única (aro azul de 3 px, `scale` 0.6 a 1.4, opacity 0.8 a 0, 480 out). Con ratón aparece «Otra vez» (`k-btn--claro`, 44 px) bajo el disco: elige otro punto y reinicia el juego sin mover el scroll.
- Lectores: `aria-live="polite"` solo con cambios de 5 m y la llegada. Táctil: no hay arrastre (pelearía con el scroll); manda el scroll. Para dedo y teclado hay un botón «Acercarse» (44 px, misma casilla que «Otra vez»): empieza a 20 m y cada pulsación acerca 5 m, con aviso por aria-live; en 0, la llegada. Se esconde al llegar y se reinicia al salir de la escena.

### Escena 5. El café (72-86 %), fondo noche

Frase: «Una hora de café, como mínimo.» / «At least an hour of coffee.»

| | 1440 × 900 | 390 |
|---|---|---|
| Mesa | El disco de la brújula se convierte en la mesa: círculo blanco de 420 px | 280 px |
| Tazas | Dos Poso de 140 px en diagonal sobre la mesa, asas hacia fuera | 96 px |
| Reloj | A la derecha de la mesa (centro de la mesa + 340 px): aro de 120 px, minutos debajo en Martian Mono 500 32 px | Encima de la mesa, aro de 64 px y minutos al lado, 24 px |

| Tramo | Qué se mueve | Curva |
|---|---|---|
| 72-74 % | La aguja, las marcas, la cifra y el «Aquí» se encogen a 0.6 y se van; el círculo azul se encoge a 0 | caída |
| 72-75 % | El disco crece hasta ser la mesa | muelle-largo |
| 74 % y 74.4 % (golpes) | Cae la taza A con `k-caer` (640) y luego la B | kit |
| 75-84 % | La manecilla da una vuelta (0 a 360°) y los minutos suben de 0 a 60 | lineal |
| 75-84 % | El café de las dos tazas baja en tres sorbos con mesetas, como `k-sorbos`: 75-77.5 de 1 a 0.72, 77.5-78.5 quieto, 78.5-81 a 0.42, 81-82 quieto, 82-84 a 0. La taza B va 0.4 % por detrás: son dos personas | sorbo en cada sorbo |
| 84 % (golpe) | Asoman las caras (`k-asomar`, 420 muelle), la B 120 ms después. A 84.6 % las tazas se acercan 24 px y brindan (±5°, 90 aplastar y 280 muelle) | kit |
| 84 % | Aparece bajo la mesa el botón «Fin del café» (`k-btn--claro`, sale de 12 px con 420 muelle). Al pulsarlo hace scroll hasta el 97 % (suave; instantáneo con movimiento reducido) | |
| 84-86 % | Meseta | |

### Escena 6. Fin del café: vuelve el sobre (86-100 %), fondo azul

Sin frase de escena: la ficha empieza con «Café terminado. Era» (Onest 500 16 px pizarra) y debajo el nombre.

La ficha (es la servilleta de antes, ahora como carta del segundo sobre): blanca, radio 14, 520 de ancho en 1440 y 350 en 390, alto según contenido (unos 470 en 390, que caben en el marco de 608 de 390 × 664). De arriba abajo:
- «Café terminado. Era»
- Nombre, Gabarito 800 `clamp(2.25rem, 1.6rem + 2.4vw, 3.5rem)` noche, tal como sale en el PDF del jurado.
- Empresa y papel, Onest 500 17 px noche («Karumi, jurado del hackathon»).
- El mismo porqué del primer sobre, Onest 400 16 px pizarra.
- Filas de 44 px con divisor hielo: LinkedIn «Buscar en LinkedIn» (búsqueda, pestaña nueva, `rel="noopener"`), Web (dominio de la empresa como enlace azul-700), Teléfono (barra noche del 44 %), Correo (barra noche del 62 %). Las barras son `role="img"` con `aria-label="Tapado"`.
- Nota Onest 400 14 px pizarra: «Teléfono y correo: en la app, solo si esa persona los ha querido compartir.»
- Debajo de la ficha, fuera de ella: botón «Otro café» (`k-btn`, noche).

| Tramo | Qué se mueve | Curva |
|---|---|---|
| 86-89 % | Las tazas salen a los lados (`translateX` ±60vw) y la mesa baja fuera de cuadro; un disco azul crece desde el centro (`scale` 0.02 a 1) y tapa la noche | caída para lo que sale, sorbo para el disco |
| 88 % | La cabecera vuelve a tinta noche | |
| 89 % (golpe) | El segundo sobre cae al centro con `k-caer` (640) y su sello parpadea | kit |
| 90-94 % | La solapa se abre (0 a 180°) | bisagra |
| 91-96 % | La ficha sube y sale entera | muelle-largo |
| 93-96 % | El cuerpo del sobre baja y sale por abajo: la ficha queda sola y centrada | caída |
| 93-96.6 % | Los campos se escriben uno a uno: empresa y papel en 93.0, porqué 93.6, LinkedIn 94.2, Web 94.8, Teléfono 95.4, Correo 96.0, nota 96.6. Cada uno sube de 10 px a 0 y aparece en 0.5 % de recorrido. Todos reservan su sitio (`visibility`), nada empuja | muelle-largo |
| 97 % (golpe) | El nombre llega el último: cae 40 px con `k-caer`, aplasta y bota | kit |
| 97-100 % | Meseta con el botón «Otro café» | |

**Identidad oculta:** el contenedor de la ficha lleva `inert` y `aria-hidden="true"` hasta el 97 %. Al cruzarlo se quitan y un `aria-live="polite"` dice «Café terminado. Era Javier Vadillo, de Karumi, jurado del hackathon.». Si vuelves por encima del 93 %, se vuelven a poner. **«Otro café»:** la ficha se pliega (`rotateX` 0 a -90°, 200 aplastar), cambia a otra persona del jurado (nunca la misma), se despliega (420 bisagra) y el nombre cae con `k-caer`; se anuncia y también cambia el porqué del primer sobre, para que el recorrido siga siendo coherente.

### Después del recorrido (flujo normal)

**Lista de espera**, fondo niebla, centrada, padding 160 / 96:
- h2 «Reserva tu primer café.» / «Save your first coffee.» Gabarito 800 36 a 64 px noche.
- Una pastilla de campo de 480 × 60 (ancho completo en 390, alto 56) blanca con borde 2 px linea-fuerte: campo a la izquierda y botón noche «Apuntarme» / «Sign me up» dentro. Errores y éxito debajo, Onest 500 14 px noche. Éxito: Poso de 64 px cae con `k-caer` y queda girado -6°, «Estás en la lista. Guardado en este navegador.» y «Usar otro correo» como enlace. Guarda en `localStorage`; nunca dice que se ha enviado un correo.
- Nota: «Te escribimos cuando abra Madrid. Tu correo se queda en este navegador.»
- Bares, una línea: «¿Tienes un bar? Paga por salir destacado como sitio de la cita, no por visita.» y el enlace «Apuntar mi bar», que marca el rol bar del formulario, lleva el foco al campo y cambia el botón a «Apuntar mi bar».

**Pie**, fondo noche: wordmark blanco de 120 px; «Prototipo del hackathon Claude Community × Nova, Madrid, 11 a 13 de diciembre de 2026. Equipo laaabs.» y «Los porqués los hemos escrito nosotros con las empresas del hackathon. Del jurado solo salen datos públicos.» en bruma; «Guía de marca» en cielo, a `../marca.html`.

**Cabecera** (fija en toda la página, sin barra de fondo): wordmark de 72 px (64 en 390) a la izquierda; a la derecha ES/EN (dos botones de texto de 44 × 44, el activo en Onest 600 con una barra de 3 px debajo que se desliza con `translateX`, 420 muelle) y «Apuntarme» (`k-btn`) que lleva a la lista. Primer elemento enfocable: enlace «Saltar a la lista de espera».

Fuera de esta landing: la sección de datos de Nova (texto mínimo) y la ficha de alta (sección 10).

## 5. Versión estática apilada

Sin JS o con `prefers-reduced-motion: reduce`. Cada escena es un bloque con su fondo, padding 96 / 64, objeto centrado, en su estado final y legible entera:

| Escena | Fondo | Qué se ve |
|---|---|---|
| Llegada | azul | h1 y sobre cerrado, recto, sin pista |
| El sobre | azul | Frase, sobre abierto (solapa a 180° con el forro noche) y la carta fuera un 75 % con porqué, día, hora y sitio; el sello en la mesa, girado 14° |
| Camino | azul | Frase, mapa con las 16 pisadas, el punto «tú» encima del Poso de Nova House y «0 m» |
| Bar | noche | Frase de llegada «Estáis en la misma mesa.», disco lleno de azul con «Aquí». Sin indicador ni juego |
| Café | noche | Frase, mesa con las dos tazas vacías, las caras a la vista (sin parpadeo), reloj en 60 min y el botón «Fin del café», que lleva a la ficha con un ancla |
| Ficha | azul | La ficha completa sin sobre, con el botón «Otro café» si hay JS |

Sin JS sale la persona escrita en el HTML (Javier Vadillo) en el sobre y en la ficha. Con JS y movimiento reducido, JS elige al azar y rellena las dos. En estático la ficha no lleva `inert`: es la última escena y el orden del documento ya la deja al final. Las capturas estáticas se hacen con `Emulation.setEmulatedMedia` y `prefers-reduced-motion: reduce`.

## 6. Textos (ES y EN)

| Dónde | ES | EN |
|---|---|---|
| h1 | No sabrás con quién. Sabrás por qué. | You won't know who. You'll know why. |
| Pista | Baja para abrirlo | Scroll to open it |
| Escena 2 | Te ha tocado un café. | You've got a coffee. |
| Carta | Día: Jueves. Hora: 18:30. Sitio: Nova House, Calle Aranjuez 2. Con: (tapado) | Day: Thursday. Time: 18:30. Place: Nova House, Calle Aranjuez 2. With: (hidden) |
| Solo lectores | Se sabe al acabar el café | You'll know once the coffee's done |
| Escena 3 | Vas a Nova House, Calle Aranjuez 2. | Heading to Nova House, Calle Aranjuez 2. |
| Escena 4 | Está en este bar. Sigue la flecha. | They're in this bar. Follow the arrow. |
| Escena 4, ratón | Mueve el ratón: la flecha te lleva. | Move your mouse: the arrow leads the way. |
| Escena 4, llegada | Estáis en la misma mesa. | You're at the same table. |
| Escena 4, aviso | A 10 m. / Aquí. | 10 m away. / Here. |
| Escena 5 | Una hora de café, como mínimo. | At least an hour of coffee. |
| Botón | Fin del café | Coffee's done |
| Ficha | Café terminado. Era | Coffee's done. It was |
| Nota | Teléfono y correo: en la app, solo si esa persona los ha querido compartir. | Phone and email: in the app, only if this person chose to share them. |
| Botón | Otro café | Another coffee |
| Lista | Reserva tu primer café. | Save your first coffee. |
| Bares | ¿Tienes un bar? Paga por salir destacado como sitio de la cita, no por visita. | Own a bar? Pay to be the featured meeting spot, not per visit. |

El jurado (cuatro personas del PDF; nombres tal como salen, sin inventar apellidos). El porqué es el mismo en el sobre y en la ficha y nunca dice el nombre:

| Nombre | Empresa y papel | Web | Porqué ES | Porqué EN |
|---|---|---|---|---|
| Javier Vadillo | Karumi, jurado del hackathon | karumi.ai | Tú montas agentes de voz para clínicas. Esta persona hace en Karumi agentes que enseñan producto. | You build voice agents for clinics. This person builds agents that demo products, at Karumi. |
| Ramón | Nova, jurado del hackathon | novatalent.com | Vas a contratar a tu primera persona. Esta persona está en Nova, una red de más de 25.000 profesionales seleccionados. | You're about to make your first hire. This person is at Nova, a network of 25,000+ selected professionals. |
| Eduardo | Claude Community Madrid, jurado del hackathon | claude.com/community | Construyes con Claude y no conoces a nadie más que lo haga. Esta persona está en Claude Community Madrid. | You build with Claude and don't know anyone else who does. This person is part of Claude Community Madrid. |
| Cristian | CPO de Nova, jurado del hackathon | novatalent.com | Haces producto para equipos de selección. Esta persona lleva el producto de Nova, que incluye Nova Recruiter. | You build product for hiring teams. This person runs product at Nova, home of Nova Recruiter. |

LinkedIn siempre como búsqueda: `https://www.linkedin.com/search/results/people/?keywords=<nombre>%20<empresa>`. Ni teléfono ni correo de nadie.

## 7. og.png (1200 × 630)

Rehacer `landing/og.html` sobre azul a sangre: wordmark noche de 150 px arriba a la izquierda (72, 56); h1 «No sabrás con quién. Sabrás por qué.» Gabarito 800 72 px noche en dos líneas a la izquierda; a la derecha el sobre cerrado blanco de 480 × 309, girado -2°, con el sello Poso y el wordmark impreso en el cuerpo. Renderizar con Chrome headless a `landing/og.png`.

## 8. Comprobación al terminar

- Capturas con CDP a 0, 10, 20... 100 % en 1440 × 900, 390 × 844 y 390 × 664: en cada una el objeto de la escena entero dentro del marco, la frase sin cortar y nada fuera de la pantalla.
- Captura estática (movimiento reducido) de página entera: seis escenas en su estado final y la lista.
- Rendimiento: en un perfil de 5 s de scroll continuo, 0 eventos de layout dentro del frame de scroll (solo recálculo de estilo y composición) y sin frames largos de más de 16 ms en 1440.
- Antes del 97 %, `document.body.innerText` visible y el árbol de accesibilidad no contienen el nombre del jurado.
- El ratón hacia el punto caliente lleva la cifra a 0 y dispara la llegada; «Otra vez» elige otro punto.
- `grep` en `kith/landing/`: 0 resultados de `#FF5A1F`, `#2A120A`, `#F0D6C8`, `ejemplo`, `example`, `sample`, `real`, el punto medio, el guion largo, flechas, `blur(`, `IntersectionObserver`, `uppercase`, `italic`.
- ES y EN completos; lista de espera con `localStorage` y mensaje visible; botones de 44 px; consola sin errores.

## Relacionado

- `kith/tokens.css` (paleta azul con ratios), `kith/DIRECCION.md` (sección 10), `kith/voz.md`, `brand/BRIEF.md`
- Landing anterior: `kith/landing/` (commit 2fc9e47)
