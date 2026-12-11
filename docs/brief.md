# Brief — Hackathon Nova × Claude community (Nova House, Madrid, dic 2026)

## Reto
Construir un producto (casi seguro con IA) que conecte **a la persona adecuada con la persona adecuada en el momento adecuado** (lema de Nova).

Tesis de Nova: el networking está roto y la IA lo empeora.
- La IA abarató las candidaturas y el outreach: candidaturas por oferta x3, 11.000 aplicaciones/min en LinkedIn (+45 % interanual), ~40 % del texto de los perfiles generado por IA, el 75 % de los managers dice que contratar bien es más difícil.
- Baja la contratación vía candidatura online. Los referidos tienen ~13x más probabilidad de contratación. En Nova, el 95 % de los contratados no viene de ofertas publicadas.
- El cold outreach hiperpersonalizado con IA ya no se distingue del genuino.
- Lo que queda es la **confianza y las relaciones** (junto con criterio y agencia).
- Aviso de Nova: montar un negocio sobre comunidades y networking es más difícil de lo que parece (se ve en el dataset).

## Recursos
- 100 créditos de la API de Claude.
- Dataset sintético de Nova: encuestas reales a miembros, anonimizadas, sobre sus problemas al hacer networking.
- **MCP de Nova Recruiter**: búsqueda en millones de perfiles reales anonimizados (sin nombres; experiencia y trayectoria reales).

## Evaluación (según el dashboard de Builderbase, 11-12-2026)
Tres criterios, cada uno puntuado de 1 a 5:
| Peso | Criterio | Qué miran |
|---|---|---|
| 25 % | **Pitch** | Una historia clara y una demo **en directo (no vale el vídeo de respaldo)**, dentro del tiempo |
| 50 % | **MVP** | Que el producto funcione en directo, la profundidad técnica, el buen uso de Claude y el **uso real del dataset y de la API de Nova** |
| 25 % | **Negocio** | Un problema claro y un usuario definido: **quién paga, por qué y por qué ahora** |

Esto coincide con lo que se dijo en la charla. La lista de 5 criterios que circulaba antes (25/25/20/15/15) **no es la que vale**.

Enunciado oficial: *"Reinvent networking for the AI era. AI is changing how we work, yet networking still runs on small talk and luck. How should people meet, connect and build meaningful professional relationships when AI is part of everything we do?"* Es un reto abierto. Lo organiza Nova con Karumi y Prosper AI, y lo monta Pitchless.

## Dashboard (Builderbase)
- Lugar: C/ de Aranjuez, Madrid (Nova House).
- Horario: viernes 11 desde las 17:30 hasta las 23:00 · sábado 12 de 07:00 a 18:00 · domingo 13 de 07:00 a 18:00. **Las entregas cierran el domingo a las 15:30.**
- Equipo **laaabs** (lo lidera Álvaro), con Antonio, Ángel y Álvaro (3 de 4). Equipos de 2 a 4 personas.
- La entrega tiene que incluir el **repositorio de código**, la **presentación** y el **vídeo de demo**, que son obligatorios, y además "Cómo lo construiste con Claude Code", que es opcional.
- Recursos: `kit_hackathon_networking.zip` con 200 perfiles reales de profesionales en España, anonimizados, y respuestas simuladas sobre sus problemas de networking. Viene en Excel, CSV y JSON, en español, e incluye las diapositivas con el acceso a Nova Recruiter. Además están `Nova_Hackathon_The_Challenge.pdf` y el PDF de créditos de la API de Claude. Todo va a `resources/`.
- Hay que hacer check-in cada día en el registro de entrada.

## Entrega
- **Domingo 15:30**: código y enlace al repo en Builderspace.
- Pitch: 5 diapositivas, 5 min de presentación con demo y 3 min de preguntas. Llevar un **vídeo de respaldo** de la demo.

## Premios
1. 1.000 € en vales de Amazon y membresía vitalicia de Nova para todo el equipo.
2. 500 € y membresía anual.
3. Membresía anual (~200 €/año).
- Al resto, fast track para entrar en Nova.

## Contexto de Nova
Comunidad con selección de entrada, de unos 30.000 miembros (sobre todo España, Italia, Suecia y Reino Unido). También hace headhunting y tiene la Nova House de Madrid.

## Pendiente
- Recursos descargados y documentados en `docs/recursos.md`. Falta activar Nova Recruiter (cuenta en staging) y reclamar los créditos.
- La conversación previa ya está resumida en `docs/ideas.md`.
