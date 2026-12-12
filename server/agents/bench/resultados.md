# Banco de pruebas del motor (#33)

Generado con `node bench.ts` · 200 personas del kit · etiquetas: Claude (caché) · τ = 0.25 · capacidad 3/semana.

| Motor | Propuestas | Dos lados ≥ τ | Lado peor (media) | Cobertura | Cobertura útil | Gini recibidas | Máx. recibidas |
|---|---|---|---|---|---|---|---|
| aleatorio | 600 | 32 % | 0.20 | 100 % | 66 % | 0.34 | 8 |
| un_lado | 600 | 74 % | 0.44 | 100 % | 97 % | 0.60 | 19 |
| voraz_dos_lados | 600 | 100 % | 0.66 | 100 % | 100 % | 0.47 | 17 |
| nuestro | 566 | 100 % | 0.62 | 100 % | 100 % | 0.05 | 3 |

- **Dos lados ≥ τ**: % de propuestas en las que los dos ganan algo (min(s(A←B), s(B←A)) ≥ τ).
- **Lado peor**: media de min(s(A←B), s(B←A)); mide si el que menos gana gana algo.
- **Cobertura**: % de personas con al menos una propuesta; **útil**: con al menos una que pase τ.
- **Gini / máx. recibidas**: cuántas veces se propone a cada persona como "el otro". Alto = unos pocos acaparan.

Motores: **aleatorio** (3 al azar entre los que no se conocen); **un_lado** (las 3 que más cubren lo que busca A, como un buscador); **voraz_dos_lados** (las 3 con más media armónica para A, sin límite para el otro); **nuestro** (media armónica con mínimo τ por lado, rondas de emparejamiento, máx. 3 por persona y menos capacidad para los más demandados).

Ojo: las métricas usan la misma puntuación que optimiza nuestro motor, así que "dos lados" favorece por construcción a los que usan la puntuación. Por eso está la valoración a ciegas: `bench/pares-ciegos.md` tiene 120 pares (30 por motor, barajados y sin nombres ni empresas); la clave está en `bench/clave.json`.
