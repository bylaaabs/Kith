# Investigación: cómo hacen matching los mejores y qué algoritmo construimos

Fecha: 12 dic 2026. Leyenda: **[F]** = con fuente (URL al lado); **[I]** = inferencia nuestra o conocimiento general sin verificar en esta búsqueda. Muchas fuentes de apps de citas son blogs de terceros; donde solo hay eso, se indica.

## 1. Apps de citas

**Tinder**
- [F] Tinder dice que dejó de usar Elo en marzo de 2019: "un sistema dinámico que tiene en cuenta cómo interactúas (Likes, Nopes) y lo que hay en los perfiles". https://www.capitalfm.com/lifestyle/tinder-elo-score/ · https://roast.dating/blog/tinder-elo
- [F, débil] Que "TinVec" (embeddings de usuarios aprendidos de los swipes, estilo word2vec) sustituyó a Elo solo lo dicen blogs (https://www.swipestats.io/blog/tinder-hacks). [I] TinVec se presentó en 2017 (MLconf), antes del anuncio de Elo, así que conviven más que sustituirse.
- Lección [I]: Elo mide deseabilidad global, que es justo lo que crea el problema de las "superestrellas". Los embeddings de comportamiento necesitan millones de swipes: no nos sirven con 200 perfiles.

**Hinge "Most Compatible"**
- [F] Lanzado en julio de 2018: una sugerencia cada 24 h, que aparece **a la vez a los dos** y caduca en 24 h; usa Gale-Shapley ("stable marriage") sobre preferencias estimadas de los likes enviados y recibidos. Hinge dijo que esas parejas tenían 8 veces más probabilidad de acabar en cita (dato propio, sin auditar). https://www.bustle.com/p/hinge-rolls-out-most-compatible-feature-to-get-you-off-the-app-on-a-date-asap-9687930 · https://thehustle.co/hinge-machine-learning-algorithm · https://9to5mac.com/2018/07/12/ai-dating-app-hinge/
- [F] "Designed to be deleted": portavoz de Hinge a Gizmodo, "queremos que nuestros usuarios conecten con gente compatible y borren la app". https://gizmodo.com/hinge-dating-app-algorithm-1850744140
- [F] El conflicto con el negocio: en 2024 hubo una demanda contra Match Group por diseño adictivo de Tinder y Hinge; un análisis del APK encontró decenas de puntos de cobro y un experimento llamado "Struggler" (el código prueba que existe, no cómo se usa). Hinge dice desde 2025 que usa deep learning, no solo Gale-Shapley. https://berispills.substack.com/p/i-decompiled-hinge-the-princess-is-behind-a-paywall
- Lección [I]: si cobras por uso, emparejar bien te hace perder clientes. Nuestro modelo (el local cobra el café) gana cuando el encuentro **ocurre**, así que el incentivo está alineado. Esto es un buen argumento para el pitch.

**Coffee Meets Bagel**
- [F] Un número limitado de "bagels" al día (a mediodía), elegidos según tus preferencias y tu historial de likes y descartes; caducan a los 7 días. https://www.swipestats.io/blog/coffee-meets-bagel-review · https://bstrategyhub.com/how-does-coffee-meet-bagel-work/
- [F, crítica de competidor] "Menos propuestas algorítmicas, no mejores". Lección [I]: limitar no basta; el límite solo vale si cada propuesta es buena, y hay que atreverse a proponer 0 si no hay nada bueno.

**OkCupid**
- [F] Por cada pregunta: tu respuesta, qué respuesta aceptas del otro y cuánto te importa (0/1/10/50 o 250 según la fuente). Satisfacción en cada sentido = puntos de importancia que el otro cumple / total. Se combinan con la **media geométrica** "porque el afecto tiene que ser mutuo": 50 % y 50 % es mejor pareja que 0 % y 100 %. Se resta un margen de error ~1/n con pocas preguntas. https://www.mathscareers.org.uk/the-maths-of-online-dating/ · https://illumin.usc.edu/the-computation-of-love-finding-your-soul-mate-online/
- Lección [I]: es el modelo más parecido a nuestros datos (encuesta estructurada). Copiamos dos ideas: pesos de importancia por campo y penalizar la confianza cuando hay pocos datos.

**Bumble** [I]: no encontré documentación técnica fiable; su diferencia es de producto (inicia ella), no de algoritmo. No aporta al motor.

## 2. Recomendadores recíprocos (academia)

- [F] **RECON** (Pizzato et al., RecSys 2010): primer recomendador recíproco. Estima preferencias en cada sentido, P(A→B) y P(B→A), y las combina con la **media armónica**; con reciprocidad, la tasa de éxito sube (45,2 % en su dataset). En la versión de 2013 eligen la armónica porque dio el mejor resultado y "no da puntuación alta a una pareja si las preferencias de uno no encajan con el otro". https://dl.acm.org/doi/abs/10.1145/1864708.1864747 · https://link.springer.com/article/10.1007/s11257-012-9125-0 · https://www.researchgate.net/publication/257671598
- [F] La media armónica es la combinación habitual en sistemas recíprocos (se compara con la aritmética, la geométrica y la uninorma); los ceros se sustituyen por un valor pequeño (0,001). https://repositum.tuwien.at/bitstream/20.500.12708/177387/1/Bugl%20Daniel%20-%202023%20-%20A%20Recommender%20System%20for%20the%20Matchmaking%20of%20Event...pdf · https://arxiv.org/html/1707.00331.pdf
- [F] **CCR** (IJCAI 2011): híbrido de contenido y filtrado colaborativo para el arranque en frío. https://www.ijcai.org/Proceedings/11/Papers/367.pdf
- [F] **Congestión / superestrellas**: los recomendadores de citas concentran las propuestas en unos pocos usuarios populares; eso es ineficiente (no pueden responder a todos) y echa a los nuevos. Hsieh et al. proponen ML más asignación de mercado para repartir. https://economics.ucr.edu/wp-content/uploads/2019/10/Hseih-paper-for-4-3-19-seminar-title-2.pdf
- [F] **Equidad**: hay un compromiso entre bienestar total y reparto justo cuando la popularidad varía. Maximizar el **bienestar social de Nash** (suma de log de utilidades) redujo los usuarios "envidiosos" de 434 a 31 en un dataset japonés. https://arxiv.org/html/2409.00720 · https://doi.org/10.1145/3793538
- [F] Reducir la congestión en exceso también empeora: la gente recibe propuestas menos atractivas (MODE, 2026). https://arxiv.org/html/2608.01731
- [F] Emparejamiento con utilidad transferible para recomendación recíproca (Tomita et al., RecSys 2023). https://dl.acm.org/doi/fullHtml/10.1145/3604915.3608774
- [I, teoría conocida] **Gale-Shapley no encaja tal cual con nosotros.** Funciona en mercados bipartitos (hombres/mujeres, residentes/hospitales). El networking es un grafo **no bipartito** (cualquiera con cualquiera): es el "stable roommates problem", donde un emparejamiento estable puede no existir (algoritmo de Irving). Por eso proponemos emparejamiento de peso máximo, no estable.
- [I] **Exploración y explotación**: con 200 perfiles y sin historial, reservar una parte de las propuestas para explorar (épsilon-greedy o Thompson sampling sobre categorías) es la forma estándar de aprender sin quedar atrapado en lo obvio.

## 3. Matching profesional

- **Lunchclub** [F]: emparejaba 1:1 por objetivos para café o videollamada; levantó ~28,7 M$. Según Fortune (nov. 2025, citado por un competidor), el crecimiento se estancó en 2022 y el equipo pivotó a un exchange cripto (Lighter). La app no se actualiza desde 2022. Quejas de usuarios: emparejamientos malos **sin forma de dar feedback** y muchas ausencias, porque la plataforma no dejaba crear confianza antes de verse. https://www.articuler.ai/resources/compare/lunchclub-alternatives/ · https://www.trustpilot.com/review/lunchclub.ai
  - Lección [I]: sus fallos (sin bucle de feedback, sin prueba de que el encuentro ocurre, valor que acaba en la reunión) son justo lo que nuestro diseño ataca: valoración en 2 toques, toque NFC y conexión que queda después.
- **Boardy** [F]: "superconector" con IA; te llama por voz, aprende qué buscas y **presenta a cada uno al otro por separado**; la presentación solo se hace si los dos aceptan (doble opt-in). Limita las presentaciones nuevas por día (una reseña dice 3) y **dice que no hay nadie antes que forzar un mal encaje**. Solo empareja a gente registrada. Más de 300.000 presentaciones (web, nov. 2026). Se financia cobrando a eventos. https://www.boardy.ai/faq · https://nehamundra.substack.com/p/the-introduction-loop-how-boardy
- **LinkedIn PYMK** [F]: clasificador "¿se conocen A y B?". Genera candidatos cerrando triángulos (amigos de amigos), compañeros de trabajo y PageRank personalizado; puntúa con número de contactos en común, organización o escuela compartida y distancia geográfica. Construye más del 50 % del grafo de LinkedIn. https://engineering.linkedin.com/teams/data/artificial-intelligence/people-you-may-know · https://www.linkedin.com/pulse/reinventing-people-you-may-know-linkedin-mitul-tiwari
  - Lección [I]: PYMK busca a quien **ya conoces**; nosotros queremos a quien **no conoces pero te pueden avalar**. Usamos el cierre de triángulos al revés: un camino de confianza de 2 saltos es una señal positiva (aval), una arista directa es un filtro (ya os conocéis).
- **Brella / Grip** (eventos) [F]: Brella combina intención, intereses y comportamiento; los intereses se etiquetan como "comprar / vender / explorar" (lado de la oferta y de la demanda) y cruza **disponibilidad mutua**. Grip mezcla lo declarado con filtrado colaborativo. Cifras sin auditar: 85 % de reuniones sugeridas aceptadas (Brella). https://www.brella.io/event-matchmaking · https://www.gevme.com/en/blog/swapcard-alternatives-ai-matchmaking/
  - Lección [I]: etiquetar cada interés como "busco" u "ofrezco" es exactamente nuestro P9-P11 frente a P22.
- **ADPList / mentoría** [F]: no hay documentación de su algoritmo; el problema conocido es que los mentores populares se saturan (unas 2 reservas al día; huecos llenos). Lo que se recomienda en mentoría es modelar la **capacidad máxima por mentor** como restricción dura. https://chronus.com/blog/top-mentoring-platforms · https://medium.com/design-bootcamp/case-study-enabling-users-to-build-long-term-mentoring-relationships-on-adplist-4e50df544568 · https://matthewcrews.com/blog/2020/12/2020-12-03/
- **Timeleft** [F]: test de personalidad, edad e idioma; forma mesas de 4-6 entre quienes reservan la misma noche, busca una mesa **variada**, no clones, y aprende de la valoración de compatibilidad que dejan tras la cena. Elige el restaurante según el grupo. https://timeleft.com/blog/how-does-timeleft-work/
  - Lección [I]: es el modelo de ronda semanal en lote más un local asociado, como el nuestro; confirma que la valoración tras el encuentro es la señal de aprendizaje.

## 4. Matching con LLM (2025-2026)

- [F] El patrón dominante en emparejar personas con trabajos: recuperar candidatos (embeddings o reglas) y **reordenar con un LLM**. ConFit v3 reordena con LLM y compara con GPT-5 y Claude Opus 4.5 como jueces. https://arxiv.org/html/2605.09760v1
- [F] Puntuar con un LLM como juez y destilar a un modelo pequeño calibrado (RecSysHR 2025). https://recsyshr.aau.dk/wp-content/uploads/2025/09/RecSysHR2025-paper_1.pdf
- [F] Riesgos conocidos del LLM como juez: **sesgo de posición** ("Judging the judges", IJCNLP-AACL 2025) y sesgos demográficos al evaluar CVs (FAIRE 2025), citados en https://arxiv.org/pdf/2609.18188 y https://arxiv.org/pdf/2609.04286
- [F] No encontré trabajo publicado que use un LLM para juzgar el encaje **en los dos sentidos**; todo es de un solo sentido (candidato → puesto). [I] Hacerlo es un hueco real y un buen argumento ante el jurado.
- [I] Cómo evitar razones inventadas: (1) el LLM solo puede citar campos con ID (`A.P9`, `B.P22[2]`) y copiar el texto literal; (2) un verificador determinista comprueba que la cita existe y está en la persona y el sentido correctos; (3) puntuación por parejas (no listas) y con el orden A/B invertido en una segunda pasada, para el sesgo de posición; (4) si falla, se usa una razón de plantilla generada por las reglas o se descarta la pareja.

## 5. Algoritmo propuesto (unas 24 h de trabajo)

Ronda semanal en lote, como Hinge o Timeleft: todas las propuestas se calculan a la vez y se envían a los dos lados a la vez. Todo es [I] salvo lo marcado.

**Paso 0. Normalizar perfiles (1 vez por perfil, cacheado).** Claude convierte cada perfil (encuesta, alta real o importación de Nova) en JSON: `busca[]` y `ofrece[]` sobre una **taxonomía fija de ~40 etiquetas** (inversión, primer cliente, contratar, mentoría en X, empleo en empresa Y…), con una prioridad de 1 a 3, el texto literal de origen con el ID del campo, `empresas_objetivo` (P26), `historial`, `canal` (P25), `zona` y `franjas`. Con 200 perfiles son 200 llamadas, se precalcula. Opcional: embeddings locales del texto libre (p. ej. un MiniLM multilingüe) para lo que no cae en la taxonomía. Anthropic no ofrece embeddings, así que habría que usar otro proveedor o un modelo local.

**Paso 1. Generar candidatos (reglas, barato).** Para cada A:
- Filtros duros: misma ciudad o zona razonable; franjas compatibles; no conectados ya (arista directa en el grafo); no descartados antes; no propuestos en las últimas N semanas.
- Señales: cruce de `A.busca` con `B.ofrece` **y** de `B.busca` con `A.ofrece`; B trabajó o trabaja en una empresa de `A.empresas_objetivo`; **camino de confianza** de 2 saltos con confianza alta (aval); canal compatible.
- Nos quedamos con los mejores ~15 por persona (unión de los dos sentidos).

**Paso 2. Valor en cada sentido.** `s(A←B)` ∈ [0,1] = cuánto cubre B lo que busca A:
`s(A←B) = Σ prioridad·cobertura(busca_i, B.ofrece) / Σ prioridad` + bonus por empresa objetivo + bonus por aval (camino de confianza) − penalización por pocos datos (como el 1/n de OkCupid).
**Valor mutuo** = media armónica `2·s1·s2/(s1+s2)` (RECON), más una **regla dura**: `min(s1,s2) ≥ τ` (p. ej. 0,25). Es la traducción literal de "razón para A y razón para B": un emparejamiento de un solo sentido nunca sale.

**Paso 3. Reordenar con Claude (top ~6 por persona, unas 500 parejas únicas, precalculado).** Prompt por pareja (no por lista) con los dos JSON anonimizados. Salida estructurada: `{gana_A: {puntuacion 1-5, razon, citas:[{campo, texto}]}, gana_B: {...}, riesgo}`. Segunda pasada con A y B invertidos; se promedia. Peso final `w = 0,5·mutuo_reglas + 0,5·armónica(llm_A, llm_B)`, solo si **el verificador pasa en los dos sentidos**.

**Paso 4. Verificador (ampliar el v0).** Comprueba que (a) cada cita existe literalmente en el campo indicado; (b) la razón de A cita algo de B.ofrece o B.historial, y al revés; (c) no hay datos que identifiquen a nadie (nombre, empresa actual, cargo exacto) porque el emparejamiento es a ciegas; (d) hay razón para los dos lados. Si algo falla, reintento una vez y luego razón de plantilla o descarte.

**Paso 5. Restricciones y asignación global.** Grafo no bipartito con pesos `w`:
- Capacidad por persona `c_u` = 3 por semana (o menos si lo pide).
- **Superestrellas**: demanda de B = número de personas que tienen a B en su top. Peso ajustado `w' = w / (1 + λ·log(1+demanda_B))` y capacidad reducida (p. ej. 1-2) para los perfiles muy demandados o senior que lo elijan. Es la idea de congestión y Nash de §2.
- **Asignación**: 3 rondas de **emparejamiento de peso máximo** (`networkx.max_weight_matching`, Edmonds, sirve para grafos no bipartitos; 200 nodos es instantáneo). En cada ronda, cada persona recibe como mucho 1 propuesta; después se quitan las parejas usadas y las personas sin capacidad. Para el reparto justo, usar `log(w)` como peso (aproxima Nash: favorece que todos reciban algo frente a dar mucho a pocos).
- **Umbral**: si para alguien no hay nada por encima de τ, recibe 0 propuestas y un mensaje honesto ("esta semana no hay nadie que te aporte de verdad"), como Boardy.
- **Exploración**: 1 de cada ~5 propuestas se elige entre las de alta incertidumbre (categorías poco probadas), siempre por encima de τ.

**Paso 6. Bucle de aprendizaje.** Las señales, de más débil a más fuerte: aceptar o pasar (con un toque opcional para el motivo: "no me aporta", "mal momento", "ya le conozco"), **toque NFC** (prueba de que el encuentro ocurrió, algo que las apps de citas no tienen) y "¿te ha ayudado?" **en cada sentido**.
- Corto plazo (en la demo): pesos por persona y etiqueta con actualización bayesiana Beta(α,β). Si A acepta y luego dice que le ayudó en propuestas de "inversión", sube la prioridad efectiva de esa etiqueta para A. Como la valoración es por sentido, actualiza `s(A←B)`, no la pareja entera.
- Medio plazo: regresión logística sobre características de la pareja (solapamiento de etiquetas, aval, diferencia de seniority, mismo o distinto sector, canal) para predecir P(los dos aceptan ∧ toque ∧ los dos dicen que ayudó). Sustituye a los pesos fijos del paso 2 cuando haya unos cientos de encuentros.
- Lo que pasa también enseña: si A pasa con "ya le conozco", se añade la arista al grafo.

## 6. Qué medir

| Métrica | Definición | Para qué |
|---|---|---|
| Aceptación mutua | % de propuestas que aceptan los dos | calidad de la propuesta |
| Aceptación por lado | % aceptado por A y por B por separado | detectar emparejamientos de un solo sentido |
| Asistencia | toques NFC / cafés aceptados | ausencias (lo que mató a Lunchclub) |
| **Ayudó a los dos** (métrica principal) | % de encuentros con "sí" en los dos sentidos | el valor mutuo real |
| Cobertura | % de usuarios con ≥1 propuesta por semana | equidad |
| Concentración | Gini y máximo de propuestas recibidas por persona | superestrellas |
| Fiabilidad de razones | % de razones que pasan el verificador a la primera | alucinaciones |
| Tiempo hasta el café | días desde la propuesta hasta el toque | fricción |

## 7. Cómo demostrarlo con los 200 perfiles

Evaluación sin conexión, con números en una diapositiva (precalculada y en modo demo):
1. **Comparar 4 motores** con los mismos 200 perfiles: aleatorio; un solo sentido (solo las necesidades de A, como un buscador); mutuo con voraz por usuario; **mutuo + asignación global + límite para superestrellas** (el nuestro). Para cada uno: valor mínimo medio del lado peor, % de propuestas de un solo sentido (min < τ), cobertura, máximo de propuestas que recibe la persona más demandada y Gini. Lo esperado [I]: el voraz entierra a 2-3 perfiles senior con decenas de propuestas y deja a mucha gente sin ninguna; el nuestro limita a cada uno a su capacidad y cubre a casi todos.
2. **Juez independiente**: 30 parejas al azar de cada motor, evaluadas a ciegas (sin saber de qué motor vienen) por 2 miembros del equipo con la pregunta "¿ganan los dos?". [I] Evitar usar solo Claude como juez de su propio emparejamiento, porque es circular; si se usa, que sea con otro prompt y diciéndolo.
3. **Alucinaciones**: mostrar el verificador rechazando una razón inventada en directo (una pareja preparada con una cita falsa).
4. **Bucle de aprendizaje simulado**: utilidades ocultas por persona, 4 rondas semanales simuladas y la curva de "ayudó a los dos" subiendo frente a un motor sin aprendizaje. Etiquetarlo como **simulación**.
5. **En directo**: un miembro del jurado se registra (o importa su perfil de Nova), recibe sus 3 propuestas a ciegas con la razón de cada lado, y dos móviles se tocan para crear la conexión.

## 8. Riesgos y objeciones

- [I] Con 200 perfiles y una sola ronda no hay datos de comportamiento: todo el aprendizaje del día de la demo es simulado. Hay que decirlo así ante el jurado.
- [I] La taxonomía de etiquetas decide el techo de calidad; si es mala, ni Claude lo arregla. Revisar a mano las ~40 etiquetas con 20 perfiles reales antes de precalcular.
- [I] La media armónica con τ puede dejar sin propuestas a quien ofrece poco (estudiantes). Solución: contar como oferta valores "blandos" (perspectiva joven, acceso a una universidad, tiempo) en la taxonomía, o la regla de Nash.
- [I] Que Nova haga el matching central (requisito del 20 %): los perfiles importados de Nova deben alimentar los pasos 0 y 1, y hay que nombrarlo en la demo.
