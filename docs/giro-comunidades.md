# Giro: Kith para comunidades (sáb 12 dic, tras hablar con 2 mentores)

Sustituye a lo que digan `docs/plan.md` y `docs/decisiones-app.md` sobre **a quién servimos y quién paga**. El resto de la app (a ciegas, doble sí, quedada, tap) se queda igual.

## La decisión en una frase

Kith deja de ser una red social nueva y pasa a ser **la capa de encuentros en persona de comunidades que ya existen**. Paga la comunidad (B2B). En la demo, la comunidad es **Nova** (los 200 del dataset). Para crecer: Claude Community Madrid, alumni de la Carlos III, alumni de Harvard, aceleradoras, asociaciones profesionales.

Después, con muchas comunidades dentro, **la red entre comunidades**: si en la tuya no está la persona que necesitas, Kith la busca en una comunidad hermana.

## Por qué

- **Construir otra red social es muy difícil** (Ramón, viernes; y los 2 mentores de hoy). Hay que ir a nicho.
- **Arranque en frío resuelto.** La comunidad trae a la gente, la confianza (ya tiene filtro de entrada) y los datos. Es la respuesta a por qué murió Lunchclub: la calidad viene de serie.
- **El dolor es del gestor de la comunidad y tiene presupuesto.** Sostener la participación es el primer reto para el 63 % de 1.000 comunidades (encuesta de Hivebrite, que es proveedor). Y casi ninguna puede demostrar que sus miembros se han conocido: miden asistentes a eventos, no relaciones.
- **Ya se paga por esto, pero sin lo nuestro.** Hivebrite (plataforma de alumni) desde unos 8.000 $/año. Donut (cafés al azar en Slack) desde 59-74 $/mes. Grip y Brella cobran al organizador del evento. Ninguno empareja con un porqué comprobable ni demuestra que el encuentro pasó.

## Lo que compra la comunidad

**"Encuentros verificados entre tus miembros."** Solo Kith puede dar esa cifra, porque la conexión solo existe con el tap (los dos iPhone juntos en 30 s).

Panel del gestor (una página):
- Miembros activos este mes y altas nuevas.
- Propuestas → doble sí → quedadas → **encuentros verificados** (embudo).
- Valoración media de 2 toques ("¿os ha servido?").
- Conexiones que no habrían pasado solas: entre promociones, ciudades o sectores distintos.
- Informe mensual exportable para la junta, el patrocinador o el rector.

## Para quién primero (la cuña)

| Segmento | Ejemplo | Quién decide | Presupuesto | Ciclo de venta | Encaje |
|---|---|---|---|---|---|
| **Comunidades de talento y tech con eventos** | Nova, Claude Community Madrid, BuilderBase, aceleradoras | Fundador o community lead | Bajo-medio, a veces con patrocinador | Días o semanas | **Alto**: eventos mensuales (modo evento) + miembros con perfil profesional |
| Alumni de universidades y escuelas | Carlos III, Harvard, IE | Oficina de alumni | Alto (ya pagan Hivebrite, Gravyty, PeopleGrove) | Meses | Alto, pero lento |
| Asociaciones y colegios profesionales | Colegios, cámaras | Junta | Medio | Meses | Medio |
| Empresas grandes | Grupos internos, onboarding | RR. HH. | Alto | Meses | Medio (ya está Donut) |

**Recomendación: empezar por comunidades de talento y tech con eventos** (500 a 30.000 miembros). Nova es el cliente 1 y la sala del hackathon (Claude Community Madrid) el cliente 2, que encima nos está viendo. Alumni, segunda ola: más dinero, ciclo más largo, se entra con un caso ya demostrado.

## Modelo de negocio (hipótesis, a validar)

- **Suscripción de la comunidad por miembros activos.** Gratis hasta 50 activos (el primer sí tiene que ser pequeño). Después, unos 149 €/mes hasta 500 activos y 0,30 € por activo a partir de ahí. Alumni y empresas: de 6.000 a 15.000 €/año.
- **Ingresos secundarios:** locales patrocinados (ya en el servidor, #9), que pasan a ser "sitios de la comunidad", y patrocinadores de la comunidad que quieren estar en las quedadas (contratación).
- **Coste:** el de Claude por alta y por match (#44). La ronda semanal no llama a Claude.
- **Fase 2 (red entre comunidades):** el cruce entre comunidades va en el plan alto o se cobra por encuentro verificado fuera de tu comunidad.

## Fase 2: la red entre comunidades

1. Cada comunidad activa "comunidades hermanas" (las dos tienen que aceptar).
2. Si dentro de tu comunidad nadie encaja, el motor busca en las hermanas, igual que hoy Nova busca fuera a la persona que falta.
3. Antes del café solo cruza la frase con el porqué y la etiqueta de su comunidad ("de Claude Community Madrid"). La identidad se revela con el tap, como ahora.
4. **Efecto red:** cada comunidad nueva mejora los matches de todas las demás. Ese es el foso, no la app.

## Qué cambia en el producto

### Para el domingo (mínimo, sin romper lo que hay)

1. **Comunidad como entidad** (servidor y motor): cada persona tiene `comunidades: []`; los 200 del dataset son la comunidad "Nova". El motor solo propone dentro de tu comunidad, salvo que haya hermanas.
2. **Alta con enlace o QR de comunidad:** el QR de la sala da de alta en "Claude Community Madrid" (#24). En la demo hay 2 comunidades vivas: Nova (dataset) y la sala (gente real).
3. **Panel del gestor** (web, una página): el embudo de arriba con `/api/stats` (#24) y el informe para organizadores (#45).
4. **App:** etiqueta de comunidad en la tarjeta y en Mi red. Nada más.
5. **Un cruce en la demo:** alguien de la sala recibe un match de la comunidad Nova marcado "comunidad hermana". Enseña la fase 2 en 10 segundos.
6. **Pitch:** diapositivas de problema, negocio y siguientes pasos rehechas con este enfoque.

### Después del hackathon

Importar miembros (CSV, Luma, Slack, Circle, Nova), acceso con el correo de la universidad, marca de cada comunidad en la app, cobro y comunidades hermanas de verdad.

## Qué se queda igual

A ciegas · doble sí · Kith propone la quedada · tap como única forma de conectar · motor con porqué y citas verificadas · Nova Recruiter en el alta · modo evento con agitar.

## Qué baja o se cae

- **Alta suelta de cualquiera** → fuera. Se entra siempre por una comunidad.
- **Locales como ingreso principal (#10)** → secundario.
- **#23 (validar con 5 bares)** → se cambia por validar con 3 a 5 gestores de comunidad.

## Validar hoy y mañana (para el 25 % de negocio)

- **Geoffrey Rolin** (Claude Community Madrid, host): ¿lo usaría en el próximo meetup? Objetivo: un piloto en enero por escrito.
- **Equipo de Nova:** ¿lo ofrecería a sus miembros?
- **Una comunidad universitaria** (Carlos III u otra) si alguien tiene contacto.
- **Altas por el QR de la sala**, contadas en el panel.

## Pitch en dos frases

"Las comunidades juntan a miles de personas valiosas y casi ninguna llega a conocerse. Kith convierte a los miembros de tu comunidad en cafés que de verdad pasan, y te lo demuestra."

## Para decidir entre los tres

1. Cuña: ¿comunidades de talento y tech con eventos? (propuesta: sí)
2. Precio de salida.
3. Nombre de cara a las comunidades ("Kith para comunidades" o similar).
4. #10 locales: propuesta, solo pujan los locales que ya encajan por distancia y horario (protege la confianza, que es lo que vende la comunidad).
5. #20 revelado: sigue abierto.

## Fuentes

- Donut, precios: https://www.donut.com/pricing
- Hivebrite, precio de entrada: https://www.softwareadvice.com/za/community/hivebrite-profile/
- Hivebrite, tendencias 2026 (63,3 %): https://hivebrite.io/downloads/5-community-management-trends-reshaping-2026/
- CMX 2025: https://start.bevy.com/hubfs/2025%20CMX%20Community%20Industry%20Report-1.pdf
- PeopleGrove: https://www.softwareadvice.com/mentoring/peoplegrove-profile/
- Competencia de consumo (Timeleft, Boardy, Lunchclub, NoChat): `docs/competencia.md`
