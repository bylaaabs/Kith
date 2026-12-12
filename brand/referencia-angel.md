# Cómo hace Ángel el branding y las landings (análisis 12 dic 2026)

Base para los 5 brand kits del hackathon Nova. Fuente: repos públicos de `aaangelmartin` (Priv8, Cerebro, HiveMind, claude-code-wrapped, benchmaaark) y capturas de sus webs.

## Proyectos

| Proyecto | Contexto | Color | Tipografía | Recurso de marca |
|---|---|---|---|---|
| Priv8 (priv8.es) | HackFinanc€ 2026 | Cobalto #2D45D6 + noche #0B1B33, fondo niebla #EEF2F8 | Sora 600/700 (titulares), IBM Plex Sans (texto), IBM Plex Mono (etiquetas y datos) | Personaje "8": un 8 de Sora girado cuyos huecos son ojos animados (parpadeo, emociones por JSON). Es el logo. Hero cobalto a sangre con un muro de datos tokenizados en mono |
| Cerebro | Ganador The Bazaar (Causa Prima × Claude) | Negro + amarillo de acento | Hanken Grotesk, Geist Mono, Big Shoulders Display | Cromos coleccionables ilustrados; landing tipo "hub": badge WINNER, diagrama de arquitectura interactivo, tarjetas a repo, dashboard, vídeo y deck |
| HiveMind | Hackathon, "built in 48h" | Negro #0E0E0E + amarillo colmena #F9C900 | Bricolage Grotesque | Hexágono/abeja; hero con ventana de producto real, fila de 4 cifras, 6 tarjetas de funciones, waitlist, ES/EN |
| Claude Code Wrapped | Personal | Crema #faf9f5, tinta #141413, terracota #d97757 | Source Serif (titulares), Instrument Sans, JetBrains Mono | Historias deslizables, saludo con serif grande |
| aaangelmartin / benchmaaark | Marca personal | Cian sólido #00B5E2 | Outfit | Logo "aaa." y marca de equipo **laaabs** (favicon propio) |

## Patrones que repite

1. **Un color de marca sólido y valiente**, a sangre en hero o fondo. Nada de degradados.
2. **Trío tipográfico:** display con carácter + sans de lectura + mono para etiquetas, cifras y datos (mayúsculas, tracking +0.12em).
3. **Tokens escritos a mano** (`brand/tokens.css`): color con rol semántico y ratios de contraste AA comentados, escala de espacio de 4 px, radios (10/6/16/22 px), duraciones de movimiento con nombre.
4. **Guía de marca viva en HTML** (`docs/marca.html`) además de los tokens.
5. **Un personaje o motivo que es el concepto**: los ojos de 8 (privacidad = qué ve el agente), cromos (mercado), colmena (enjambre de agentes).
6. **Producto real en el hero**, no ilustraciones genéricas: ventana de app, diagrama, consola.
7. **Juego con el nombre**: Priv8, benchmaaark, laaabs, "aaa.".
8. **Landing de hackathon = hub**: badge del hackathon, cifras, enlaces a repo, demo, vídeo y deck.
9. Bilingüe ES/EN con conmutador.

## Lo que no hace

Degradados en texto, iconos genéricos de librería sin tratar, fotos de stock, glassmorphism.

## Relacionado

- [[proyectos/hackathon-nova-networking/hackathon-nova-networking]]
- [[proyectos/hackathon-nova-networking/estrategia/idea-final-cafe-a-ciegas-2026-12-11]]
