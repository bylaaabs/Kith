# Lluvia de ideas del equipo (vie 11, noche)

Contexto para los agentes: qué hemos hablado en persona. Esto **no es el plan**. El plan está en `docs/plan.md` y se cierra cuando acabemos la lluvia de ideas.

## Problemas que hemos vivido nosotros
1. **La primera interacción:** no sabes con quién hablar ni cómo entrarle a alguien.
2. **Sin recomendación no entras:** a un trabajo, a una empresa o a un evento. Los tres entramos aquí por un evento anterior o porque alguien nos recomendó.
3. **El círculo vicioso:** sin un perfil bueno no te invitan a eventos, y sin eventos no conoces a gente que mejore tu perfil. Si te rechazan en un hackathon, pierdes esa oportunidad entera.
4. **Conexiones basura:** tienes unas 1.000 en LinkedIn, conoces en persona a 200 y has vuelto a hablar con 50. El networking se ha vuelto cuestión de volumen, como los seguidores en Instagram, y ahora un agente te puede mandar 800.000 solicitudes.
5. **Faltan eventos para ti:** los que hay son para técnicos, o tienen demasiado nivel para que te acepten.
6. **La plataforma de Nova no ayuda a conectar:** no tiene ningún apartado pensado para conectar con gente, la sincronización con LinkedIn falla y te limita las solicitudes (unas 5 por semana o al mes).

## Lo que pensamos
- Lo presencial vale más que lo online: "conocer a la gente antes de poder hacer nada con ella".
- Cada usuario tiene **su agente**, que le facilita hablar con otras personas. Es lo central del producto.
- Que sea **independiente de Nova, pero integrable** en su plataforma.
- **No va de RR. HH.,** sino de conectar con gente. Las recomendaciones son una consecuencia, no el producto.
- **NFC:** ¿cómo llega a tener un tag la gente que no está en un evento? Se reparten al empezar los eventos, pero el producto no puede ser solo para eventos.

## Descartado
- **Clones de personas tipo Delphi:** no se sienten reales, y lo que la gente quiere son conexiones de verdad.
- **El clon como función secundaria del perfil:** si es secundaria, no merece la pena.

## Ideas sueltas
- Una bolsa con la gente rechazada en un hackathon para montar un micro-evento o una quedada aparte.
- Que cualquier miembro pueda **organizar eventos** pequeños.
- Para el pitch, un vídeo de apertura con participantes y jurado contando sus problemas de networking.

## Qué dice el dataset sobre estos problemas (de 200 personas, búsqueda por palabras: son aproximaciones)
- 80 de las 415 relaciones son "contacto online sin trato" y 291 son débiles. Es la tesis de las conexiones basura.
- 40 mencionan eventos o meetups en su mayor frustración (P12), por ejemplo "siempre los mismos" o "a las 19 h estoy currando". 44 los han probado (P13).
- 40 piden algo en persona (café, cara a cara, quedada) cuando describen su herramienta ideal (P17).
- 63 se sienten incómodos haciendo networking (P15 ≤ 2). Es el problema de la primera interacción.

## Feedback de un jurado (vie, noche)
- **Le gustó:** encontrar a la persona **como en "Buscar" de Apple**, dentro del evento, del bar o de donde sea.
- **Regla:** la conexión **solo existe si os veis en persona**. Si me encuentras en una red social, no puedes conectar conmigo hasta que nos veamos.
- **Matches a ciegas por valor:** no se enseña foto, nombre ni edad, para que nadie elija por el físico (alguien técnico persiguiendo a un perfil de artes "porque es guapa"). El match se acepta por **lo que te aporta** (qué busca y qué ofrece cada uno, P9-P11 y P22), y la identidad se revela al encontraros.

## Cómo encontrar a la persona: viabilidad técnica
- **Al estilo de Buscar (flecha y distancia en metros):** usa banda ultraancha (UWB), con el framework **NearbyInteraction** de iOS. Requisitos: app nativa, los dos con iPhone 11 o posterior, e intercambiar un "discovery token" por nuestro servidor. **Desde la web no se puede.** Para la demo no hace falta TestFlight: se instala desde Xcode en dos iPhones del equipo.
- **Alternativa web, el faro, para cualquier móvil:** cuando estáis cerca, las dos pantallas se ponen del mismo color y parpadean, con vibración. "Busca la pantalla naranja". Funciona con cualquier móvil y sin permisos.
- **"Estoy cerca" con GPS:** en interiores falla por decenas de metros. Sirve para decir "ya estáis en el mismo bar", no para encontraros.
