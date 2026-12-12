# Kith: voz de marca

Kith habla como el camarero que te guarda la mesa: poco, claro y con una sonrisa. Sabe quién viene, pero no te lo va a decir.

## Tono

| Rasgo | Qué significa | Cómo suena |
|---|---|---|
| **Discreta** | Guarda el secreto hasta el final. Nunca insinúa quién es la otra persona, ni con pistas. | "Alguien quiere conocerte." (no "Una directora de una startup quiere conocerte") |
| **Cálida** | Tutea. Habla de bares, cafés y mesas, no de networking ni de leads. | "Mesa reservada en Nova House, Calle Aranjuez 2." |
| **Exacta** | Horas, metros y minutos de verdad. Nada de "pronto" sin hora, "cerca" sin sitio ni "muchos" sin cifra. | "Faltan 12 minutos." "Está a 24 m." |

Reglas de escritura:

- Frases cortas. Una idea por frase.
- Verbos concretos en los botones: el botón dice lo que pasa ("Aceptar el café", no "Continuar").
- La misma acción tiene el mismo nombre en todo el recorrido: si el botón dice "Fin del café", el aviso dice "Café terminado".
- Los errores dicen qué ha pasado y cómo arreglarlo. No piden perdón.
- Un estado vacío es una invitación a hacer algo, no un lamento.
- Sin emojis, sin signos de exclamación seguidos, sin mayúsculas para gritar.
- Sin frases de dos palabras como recurso ("Nada más.", "Así de fácil."): se unen a la frase de al lado.
- Palabras que no usamos en la web: "real" (como adorno), "tranquilo" y "quiet". Sin rótulos pequeños encima de los titulares.
- Solo datos con fuente (los del dataset de Nova que permite el brief). No inventamos bares ni personas: cuando una pieza necesita una empresa o un sitio, usamos los del hackathon con lo que es público de ellos (Nova y Nova House, Karumi, Prosper, Claude Community Madrid, Shakers). Para un bar sin nombre: "un bar cerca de Nova House".
- La palabra "ejemplo" no aparece en la web, tampoco "example" ni "sample".
- En inglés no se traduce palabra por palabra: se reescribe con el mismo tono.

## Palabras

| Sí decimos | No decimos |
|---|---|
| café, mesa, bar | networking, evento, meetup |
| por qué, motivo | match perfecto, compatibilidad del 98 % |
| conocer, sentarse, hablar | conectar, hacer contactos, potenciar tu red |
| ayudar, echar una mano | sinergia, aportar valor, win-win |
| en persona, cara a cara | virtual, online, digital |
| al terminar el café | desbloquear, revelar perfil premium |
| a ciegas | anónimo, misterioso, secreto (como adorno) |
| kith (la gente con la que ya te has tomado un café) | contactos, conexiones, leads |
| Kith ha juntado, os juntamos | nuestro algoritmo, la IA ha decidido |

Nota: la IA existe (Claude hace los cruces), pero no se presume de ella en la interfaz. Se dice qué hace por ti ("os juntamos porque..."), no cómo.

## Frases tipo

| Dónde | Español | English |
|---|---|---|
| Hero | No sabrás con quién. Sabrás por qué. | You won't know who. You'll know why. |
| Subtítulo del hero | Un café de una hora con alguien que puede ayudarte y a quien tú puedes ayudar. | An hour-long coffee with someone who can help you, and who you can help in return. |
| Botón principal | Aceptar el café | Accept the coffee |
| Botón al final de la cita | Fin del café | Coffee's done |
| Aviso, recordatorio | Tu café es mañana a las 9:30 en Nova House. | Your coffee is tomorrow at 9:30 at Nova House. |
| Aviso, espera | Faltan 12 minutos para poder terminar el café. | 12 more minutes before you can finish the coffee. |
| Aviso, encontrarse | Está a 4 m, un poco a tu derecha. | They're 4 m away, slightly to your right. |
| Error de formulario | Ese correo no está completo. Revisa lo que va después de la @. | That email isn't complete. Check what comes after the @. |
| Estado vacío, sin kith | Aún no tienes kith. Tu primer café lo cambia. | No kith yet. Your first coffee changes that. |
| Estado vacío, sin cita | Esta semana no hay nadie que encaje. Te escribimos cuando lo haya. | Nobody fits this week. We'll ping you when someone does. |

Extra para el momento de revelar (el único en que Kith se permite un guiño):

- ES: "Café terminado. Era [nombre], [empresa y papel]." En la guía y en la landing sale alguien del jurado del hackathon (de Karumi, Nova o Claude Community Madrid), con sus datos públicos, y solo después de pulsar "Fin del café". Antes, el nombre no está en la página: ni en el texto ni para lectores de pantalla.
- EN: "Coffee's done. It was [name], [company and role]."
- Teléfono y correo nunca se publican: "Teléfono y correo: en la app, solo si esa persona los ha querido compartir."

## En el recorrido de la landing

Una frase por escena como mucho, en letra grande. El resto lo cuentan los objetos. Cada escena tiene su frase en el DOM, para lectores de pantalla, aunque la animación la esconda.

| Escena | Español | English |
|---|---|---|
| Llegada | No sabrás con quién. Sabrás por qué. | You won't know who. You'll know why. |
| El sobre | Te ha tocado un café. | You've got a coffee. |
| El camino | Vas a Nova House, Calle Aranjuez 2. | Heading to Nova House, Calle Aranjuez 2. |
| El bar | Está en este bar. Sigue la flecha. Al llegar: Estáis en la misma mesa. | They're in this bar. Follow the arrow. On arrival: You're at the same table. |
| El café | Una hora de café, como mínimo. | At least an hour of coffee. |
| La ficha | Café terminado. Era [nombre], [empresa y papel]. | Coffee's done. It was [name], [company and role]. |

Nota para la landing: hoy la escena del camino dice "De camino.", que es una frase de dos palabras como recurso. La frase de esta tabla es la buena.

La guía de marca (`marca.html`) enseña estas mismas frases en la miniatura del recorrido y en su tabla de escenas.

El color no habla: sobre el azul de Nova el texto va siempre en noche, nunca en blanco (3.16:1). Las cifras y los metros van en Martian Mono.

## Lista de espera (landings)

- Botón: "Apuntarme" / "Sign me up".
- Éxito: "Estás en la lista. Guardado en este navegador." / "You're on the list. Saved in this browser." Nunca decir que se ha enviado un correo: no hay servidor todavía.

## Datos que se pueden citar

Del dataset de Nova (200 profesionales, 415 relaciones): 63 de 200 se sienten incómodos presentándose a desconocidos por trabajo; 291 de 415 relaciones son débiles y en 196 la persona no se atrevería a pedir ayuda; 40 de 200 piden algo cara a cara; 91 de 200 reciben a menudo mensajes que parecen escritos con IA; para 63 de 200 el canal más útil son antiguos compañeros (LinkedIn, para 20). De la charla de Nova: los recomendados tienen unas 13 veces más probabilidad de ser contratados y el 95 % de los contratados no vienen de ofertas publicadas. Ningún otro.
