# Plan: idea y trabajo hasta el domingo a las 15:30

> Propuesta de Álvaro (11-12, noche), pendiente de que la valide el equipo. Las cifras salen de `resources/kit` (200 personas, 415 relaciones).

## La idea en una frase
**Nadie contesta a un desconocido, pero casi todos contestan si llegas de parte de alguien.** "De parte de" convierte cada encuentro en persona en una relación de confianza registrada. Cuando necesitas a alguien, el agente encuentra a esa persona **y el camino de confianza para llegar a ella**, y prepara una presentación que sí va a contestar.

Une las dos conversaciones:
- **De la primera:** el tap NFC como gancho físico ("por qué tenéis que hablar" y la primera pregunta, que quita la charla trivial), "pide, no te presentes" (dices lo que necesitas, no quién eres), el seguimiento después del encuentro y usuarios reales en la sala este fin de semana.
- **De los datos de Nova:** el frío no funciona, la confianza sí, pero la red de confianza no está registrada en ningún sitio. El tap es justo lo que la registra.

## Por qué esta idea (datos del kit)
- **El frío está muerto:** 91 de 200 dicen que les llegan mensajes que parecen escritos con IA "a menudo" o "casi todos". En P12 se repite lo de "escribo y nadie contesta" y "creen que les quiero vender algo".
- **Lo que funciona es la confianza:** el canal más útil para 63 de 200 son los **antiguos compañeros**, muy por delante de LinkedIn (20). En P25, lo que hace contestar es "si me llega de parte de un conocido" y "que me pregunten algo concreto".
- **La red existe, pero no se usa:** de 415 relaciones, 291 son débiles y en 196 la persona **no se atrevería a pedir ayuda**. Hay 40 relaciones de confianza (Sí o Quizá) sin contacto en más de un año.
- **Hay oferta de sobra:** las 200 personas pueden mentorizar en algo y 109 pueden presentar a gente de su red.
- **Discreción:** 69 de 200 tienen trabajo y buscan cambiar, sin que se entere su empresa (es una de las citas de Nova).

## Cómo funciona: tres momentos
1. **Tap (en persona).** Dos personas acercan sus tags NFC y en los dos móviles se abre `/t/<id>`, sin instalar nada. Cada uno ve **por qué tiene que hablar con el otro y la primera pregunta** (fin de la charla trivial). Al despedirse, un segundo tap con un botón, "me fío de esta persona: la presentaría", crea una **arista de confianza** con su contexto (dónde, de qué hablasteis).
2. **Pide (cuando lo necesitas).** "Quiero pasar de arquitectura a project management en una constructora de Madrid", por texto o por voz. El agente busca **a quién**: primero en la comunidad (las 200 personas del dataset y lo que ofrece cada una en P22, más la gente de la sala) y, si nadie encaja, en **Nova Recruiter** (más de 800 millones de perfiles). Luego busca **el camino**: quién de tu red de confianza lo conoce, usando las relaciones del dataset, la empresa en común del historial y los taps del evento. Se enseña la cadena: tú → Marisol (tap del sábado, "la presentaría") → objetivo.
3. **Presenta (doble aceptación).** El agente escribe un mensaje para el puente y otro para el objetivo, según **su regla P25** y con citas del perfil. El puente acepta presentar y el objetivo acepta la conversación. Nadie recibe nada en frío, y la discreción viene de serie. A las 48 h, recordatorio de seguimiento.

**Por qué el tap no es un adorno:** el gran problema de cualquier producto de intros es de dónde sale el grafo de confianza. Aquí sale de los encuentros en persona, en eventos como los de Nova. Cada evento hace la red más útil.

**Usuarios reales:** el sábado por la mañana repartimos tags a otros participantes. En el pitch: "X personas, Y taps, Z caminos de confianza que no existían el viernes". En la demo, el jurado hace tap y su arista aparece en directo en un camino.

## Negocio (25 %)
- **Quién paga:** **las empresas que contratan y Nova**, no el usuario. 100 de 200 no pagarían por algo así, y 19 solo si paga su empresa. En cambio, 32 de 200 están contratando ahora o lo harán en 6 meses, y 38 influyen en contratar. Los recomendados tienen unas 13 veces más probabilidad de ser contratados (dato de la charla de Nova).
- **Modelo:** gratis para los miembros de la comunidad. La empresa paga por **intro aceptada** a un candidato pasivo, como un bonus por recomendación pero externo. Nova lo integra en Nova Recruiter: de "800M de perfiles en frío" a "800M de perfiles, y quién de tu comunidad te puede presentar".
- **Por qué ahora:** la IA ha abaratado tanto el mensaje en frío que ya no vale nada. Lo que se ha vuelto escaso es la confianza.
- **Siguiente paso realista:** un piloto con miembros de Nova y un cliente de headhunting de Nova.

## Qué tiene que funcionar en directo (MVP, 50 %)
- [ ] Una petición en texto da el top 3 de objetivos con su porqué citado. (El motor v0 de Antonio ya lo hace en parte.)
- [ ] El camino de confianza en la red, usando relaciones e historial, con su puntuación.
- [ ] Una búsqueda real en Nova Recruiter cuando la comunidad no basta.
- [ ] Borradores de las intros que respetan la P25 del objetivo, más un verificador que comprueba que las citas existen.
- [ ] La pantalla de doble aceptación: el puente y el objetivo aceptan o rechazan.
- [ ] La página del tap (`/t/<id>`): por qué hablar, primera pregunta y "la presentaría", que crea una arista en el grafo.
- [ ] **Desplegado en una URL pública** (no localhost), para que los móviles de la sala abran el tap.
- [ ] Un modo demo con resultados guardados para cuando falle la red.

## Reparto
| Stream | Quién | Qué |
|---|---|---|
| A · Motor | Antonio | Match y camino de confianza (grafo de relaciones e historial), integración con Nova Recruiter, verificador |
| B · Web | Ángel | Página del tap, petición, resultados, cadena, borradores, pantalla de aceptación y modo demo (pensado para móvil) |
| C · Datos y flujo | Álvaro | Grafo (dataset más taps), estado de las intros (pedida → aceptada por el puente → aceptada por el objetivo), API, `shared/`, despliegue y grabar los tags NFC |
| Pitch y negocio | Álvaro (con todos) | Cifras del dataset, 3 entrevistas simuladas (P19 = Sí), 5 diapositivas, vídeo de 1 minuto y ensayo |

**Stack:** Node 26 + TypeScript sin compilar y sin dependencias (la propuesta de Antonio, aceptada). La web es estática y la sirve el mismo servidor, así que se arranca con un solo comando: `node server/main.ts`.
**Contrato (`shared/`):** el `Match` de Antonio más `camino: [{persona_id, relacion, confianza}]` y `origen: "comunidad" | "nova"`.

## Calendario
| Cuándo | Qué |
|---|---|
| **Vie, antes de cerrar** | Validar la idea. Cada uno reclama sus créditos. Antonio prueba el motor con su clave. Comprobar si el MCP de Nova se puede llamar **desde el servidor** (riesgo principal). |
| **Sáb, a las 10:00** | Tags grabados y página del tap desplegada: se reparten a los participantes. |
| **Sáb, hasta las 13:00** | El motor devuelve el camino. La web pinta petición, resultados y cadena con datos de prueba. Contrato cerrado. |
| **Sáb, hasta las 18:00** | Todo conectado de principio a fin con datos reales. Nova Recruiter dentro. Entrevistas simuladas para el pitch. |
| **Sáb, hasta las 22:00** | Doble aceptación y modo demo. Primer ensayo del pitch. Congelar funcionalidades. |
| **Dom, hasta las 12:00** | Solo pulir y arreglar fallos. README de un comando probado en un ordenador limpio. Grabar el vídeo de 1 minuto. |
| **Dom, hasta las 15:30** | 3 ensayos cronometrados (5 min). Entregar el repo, las diapositivas y el vídeo en BuilderBase. |

## Riesgos
1. **El MCP de Nova Recruiter desde el servidor:** está pensado para un cliente como Claude con inicio de sesión. Opciones: el conector MCP de la API de Claude con el token de sesión, o preparar búsquedas reales con Claude Code y guardarlas. Hay que decidirlo esta noche.
2. **Los perfiles de Nova no están en el grafo de relaciones del dataset.** El camino hacia alguien de fuera se construye por empresa en común: quién de tu red trabajó en la empresa actual del objetivo.
3. **El despliegue público** es necesario para el tap, y tiene que estar listo el sábado a primera hora.
4. **La demo en directo:** que el modo demo siempre esté listo, y que el directo use un caso ensayado.
