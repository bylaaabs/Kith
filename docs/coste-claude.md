# Coste de Claude por alta y por emparejamiento (#44)

Medido el 13 dic a las 04:00 sobre `main` (a382321). Para el deck: **Claude cuesta menos de un céntimo al mes por miembro activo, en torno al 4 % de lo que paga la comunidad por él.**

## Cifras

El motor usa **Claude Haiku 5.5** para las etiquetas y los porqués (`KITH_MODELO_TEXTO`, por defecto desde el 12 dic a las 12:12). Precio de la API: 0,10 $ por millón de tokens de entrada y 0,50 $ por millón de salida.

| Qué | Llamadas | Tokens de entrada | Tokens de salida | Coste |
|---|---|---|---|---|
| Alta: etiquetar el perfil (`etiquetarClaude`) | 1 por persona | 1.544 | 956 | **0,0006 $** |
| Emparejamiento: porqué para los dos (`explicarConClaude`) | 2 por pareja, una por cada lado | 2.583 cada una | 459 cada una | **0,001 $ por pareja** |
| Miembro activo al mes (6 sobres por semana, cada pareja compartida entre dos) | ~12 por persona | | | **~0,013 $** |

Frente al precio de salida del deck (0,30 € por miembro activo al mes, o 149 € al mes hasta 500 activos), Claude es **en torno al 4 %** de ese ingreso: 500 activos son unos 6,5 $ al mes.

## Cómo se ha medido

- **Entrada:** tokens contados con el endpoint `count_tokens` de la API, que no genera nada ni cobra.
  - Etiquetas: los mensajes exactos que envía el motor para 20 personas del kit, capturados con un cliente falso.
  - Porqués: el prompt de sistema real del motor y las fichas de 10 parejas. Llevan todas las respuestas citables, así que es una cota alta: el motor quita los campos privados.
- **Salida:** tokens de lo que la caché guarda como respuesta de Claude (`cache/etiquetas.json` y `cache/textos.json`), 10 ejemplos de cada.
- **Sin contar:**
  - El esquema de la salida estructurada, que añade algo de entrada.
  - Los reintentos. Si ninguna pasada supera el verificador, el motor usa una plantilla sin volver a llamar.
- **Comprobación:** con precios de Opus 5.5, etiquetar saldría a 0,025 $ por perfil. Cuadra con el gasto real que apuntó el motor (`estado/gasto.json`: 5,23 $ en etiquetar unas 200 personas, de cuando el modelo por defecto era Opus).

## Lo que no cuesta nada

- **El modo demo** sirve etiquetas y porqués desde la caché: cero llamadas a Claude.
- **Tope de gasto:**
  - El servidor deja de llamar a Claude al llegar a `KITH_PRESUPUESTO_USD` (25 $ por defecto).
  - Cada persona tiene además un tope diario de 0,10 $ (`server/api/gasto.ts`).
  - Pasado el tope, el motor usa las plantillas.
