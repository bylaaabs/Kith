# Brief común: 5 brand kits para Kith

Lo leen todos los agentes que trabajan en `brand/`. Si algo choca con tu encargo concreto, manda tu encargo.

## El nombre

**Kith.** Palabra inglesa real para "la gente que conoces de verdad" (de *kith and kin*). Rara, limpia y muy elegante. Se escribe siempre **Kith** (K mayúscula). No inventes otro nombre ni lo cambies.

## El producto (versión que decidió Antonio, sáb 12 dic)

App nativa de iOS de **cafés profesionales a ciegas** en bares y restaurantes. Solo uso profesional.

1. **Alta:** entras con Apple y respondes un cuestionario corto (basado en el de Nova): qué buscas ahora, en qué puedes ayudar, sector, nivel, tu reto, a quién te gustaría conocer, qué te hace contestar a un desconocido.
2. **Match a ciegas:** la IA (Claude) junta a dos personas que **ganan las dos** (cada una puede ayudar en lo que busca la otra) y que coinciden en disponibilidad. Crea la cita sola: día, hora y bar.
3. **Antes de la cita no sabes nada de la otra persona:** ni nombre, ni foto, ni empresa, ni cargo. Solo una frase breve de **por qué** os ha juntado. Aceptas o no.
4. **En el bar os encontráis** acercando los móviles: flecha y distancia, como "Buscar" de Apple. Esa pequeña incomodidad de buscarse es parte de la experiencia.
5. **Al acabar el café** (mínimo una hora y solo si los dos fuisteis), botón **"fin del café"**: ahí se revela todo de la otra persona. La conexión solo existe si os habéis visto en persona.
6. **Negocio:** los bares y restaurantes **pagan por salir destacados** como sitio de la cita (publicidad), no por visita. Si en una zona hay un local que paga, la cita va a ese.

Frase que resume la idea (puedes reescribirla, no es obligatoria): *"No sabrás con quién. Sabrás por qué."*

## Datos reales que se pueden citar (y ninguno más)

Del dataset de Nova (200 profesionales, 415 relaciones):
- A 91 de 200 les llegan "a menudo" o "casi siempre" mensajes que parecen escritos con IA.
- Para 63 de 200, el canal más útil son los antiguos compañeros; LinkedIn, para 20.
- 291 de las 415 relaciones son débiles, y en 196 la persona no se atrevería a pedir ayuda.
- 40 de 200 piden algo cara a cara cuando describen su herramienta ideal.
- 63 de 200 se sienten incómodos haciendo networking.

De la charla de Nova: los recomendados tienen unas 13 veces más probabilidad de ser contratados, y el 95 % de los contratados por los clientes de Nova no vienen de ofertas publicadas.

**Prohibido inventar** cifras, usuarios, testimonios, logos de clientes, bares reales "asociados" o premios. Si una sección pide prueba social, usa los datos de arriba o déjala fuera. Los bares de ejemplo son inventados y se dice que son de ejemplo.

## Contexto

Hackathon Claude Community × Nova, Madrid, 11-13 dic 2026. Equipo **laaabs.** (Antonio, Álvaro y Ángel). Reto: reinventar el networking con IA.

## Lo que pide Antonio

- **Lo más tech, soft y clean posible.** Producto de verdad, no plantilla.
- Muy buen branding, con el método de Ángel: lee `brand/referencia-angel.md` y mira `brand/_ref/` (capturas de Priv8, Cerebro, HiveMind y benchmaaark, y `priv8-tokens.css` como ejemplo de cómo escribe los tokens). Inspírate en el método, **no copies** sus colores, fuentes ni personajes.

## Reglas de diseño (no negociables)

- **Nada de degradados en texto.** Degradados en fondos, solo si son muy sutiles y tienen sentido.
- Sin emojis. Sin glassmorphism genérico. Sin iconos de librería sin tratar. Sin fotos de stock ni imágenes generadas con IA: solo tipografía, SVG hecho a mano, CSS y animación.
- Nada que huela a IA: ni morado-azul por defecto, ni "Unlock your potential", ni tarjetas idénticas en rejilla de 3 sin motivo, ni espaciados uniformes sin jerarquía.
- Mobile-first, y que se vea perfecto en 390 px y en 1440 px. Objetivos táctiles de 44 px o más.
- Accesible: contraste AA en el texto (anota los ratios en los tokens, como hace Ángel), foco visible y `prefers-reduced-motion` respetado.
- Animación con intención y contenida (entradas escalonadas de unos 50 ms, transiciones de 160 a 240 ms). Nada de efectos de feria.

## Técnica

- HTML, CSS y JS sin compilar, sin frameworks ni dependencias. Cada página abre con doble clic (`file://`) y también servida en una subruta (`/kit-x/landing-a/`): **solo rutas relativas**.
- Google Fonts permitido (máx. 3 familias por kit).
- Idioma: **español por defecto**, con conmutador ES/EN que funcione (el texto en inglés también escrito con cuidado, no traducción literal).
- **Funcional:** navegación, anclas, conmutador de idioma, acordeones, demos animadas y formulario de lista de espera con validación y estado de éxito (guarda en `localStorage`; sin servidor todavía; nunca digas que se ha enviado un correo).

## Estructura de carpetas

```
brand/
  BRIEF.md                (este archivo)
  kit-N-<slug>/
    marca.html            guía de marca viva
    tokens.css            variables de marca
    logo.svg              logotipo (wordmark)
    simbolo.svg           símbolo o personaje
    favicon.svg
    voz.md                tono de voz y frases tipo
    landing-a/index.html  (+ css/js propios si hace falta)
    landing-b/index.html
    landing-c/index.html
```

Toca **solo tu carpeta**. No hagas commits: los hace el orquestador al final.
