# Ideas (antes del dataset)

Ataque al enunciado: quitar la **suerte** (a quién conoces) y la **charla trivial** (de qué habláis).
Baza física: tenemos **tags NFC**. Cada tag lleva una URL con un ID (`/t/<id>`) que el móvil abre sin instalar nada.

## Idea principal: los agentes hacen networking antes que vosotros
1. Alta en 2 minutos, por voz o texto: qué buscas y qué ofreces.
2. Los agentes cruzan perfiles y, con la API de Nova, sacan 3 personas con las que merece la pena hablar y el motivo de cada una (adiós a la suerte).
3. Al encontraros, acercáis los tags NFC: los dos móviles enseñan por qué tenéis que hablar y la primera pregunta concreta (adiós a la charla trivial).
4. Un segundo tap confirma que la conversación ha ocurrido, y el agente prepara el mensaje de seguimiento a las 48 h.

Alcance del MVP: el alta, el matching (Claude y la API de Nova), la página que abre el tap y el borrador de seguimiento.

## Alternativas
- **Pide, no te presentes:** dices por voz qué necesitas ahora y la app te dice con quién hablar. Es el plan B.
- **El tercero que falta:** dos personas acercan sus tags y la app les propone a quién deberían conocer las dos.
- **Complementarios, no parecidos:** te junta con quien tiene lo que a ti te falta.
- **Interés mutuo a ciegas:** el tap dice "me interesa hablar contigo" y solo se revela si es mutuo.
- **Al revés:** la app te dice a quién puedes ayudar tú.
- **Mesas temáticas:** cada mesa tiene un tag y un tema que se asigna en directo según quién haya en la sala.

## Cómo diferenciarnos (todos usarán Claude y les saldrán ideas parecidas)
1. **Usuarios reales este fin de semana:** dar de alta el sábado a los demás participantes y enseñar en el pitch datos reales (personas, taps, conversaciones).
2. **Investigación propia:** observar el networking en el evento y entrevistar a 5 o 6 personas. Abrir el pitch con una frase real de alguien de la sala.
3. **Lo físico:** repartir tags al jurado durante la demo y mirar la pantalla lo menos posible.
4. **Ejecución:** demo con respaldo y ensayada 5 veces, README que arranque a la primera y un registro honesto del uso de Claude Code (`docs/build-log.md`).

## Por mirar en el dataset y la API
- Campos de los perfiles (habilidades, intereses, qué buscan).
- Si la API busca por texto libre.
- Límites de uso.
- **Clave:** el MCP de Nova Recruiter busca en millones de perfiles anonimizados de gente que **no está en la sala**. Hay que decidir qué papel tiene en el matching. Propuesta: la sala se empareja entre sí y Nova encuentra a la persona que falta fuera de la sala, a quien Nova presenta en caliente (los referidos tienen ~13x más probabilidad de contratación).
