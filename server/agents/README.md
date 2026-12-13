<img alt="Kith engine" src="../../brand/banner/cabeceras/server-agents.png" width="100%">

# server/agents/: Stream A (Antonio) · motor de emparejamiento de Kith

Propone cafés a ciegas **solo si ganan los dos**: porqué para cada lado con citas literales, primera pregunta y reparto semanal de máx. 3 por persona. Pipeline de `docs/investigacion-matching.md` §5.

## Piezas

| Archivo | Qué hace |
|---|---|
| `personas.ts` | Carga las 200 del kit (`server/data/kit/` → `NOVA_KIT_DIR` → `resources/kit/`). `desdePerfilTexto` y `aPersona` meten a los usuarios reales (U…) en el mismo formato. |
| `etiquetas.ts` | Paso 0. Taxonomía fija de 40 etiquetas (20 funcionales + 20 de área) en `busca` / `ofrece`, con prioridad 1-3 y cita literal. Claude etiqueta una vez por perfil (caché por id + hash en `cache/etiquetas.json`); sin clave, etiquetador por palabras clave. |
| `puntuacion.ts` | Pasos 1-2. `s(A←B)` y `s(B←A)`, media armónica, mínimo por lado `τ = 0,25` (`KITH_TAU`), descarta a los que ya se conocen, suma si hay amigo de confianza en común o empresa objetivo (P26). |
| `match.ts` | Paso 3-4. Claude reordena (una llamada por pareja y sentido, dos pasadas con A y B cambiados, se promedian) y escribe `porque_para_a`, `porque_para_b`, `pregunta` y citas. `verificarPar()`: citas literales en su campo, cada porqué habla del otro, nada identificable antes del tap (nombre, empresas), los dos porqués presentes. Si falla, plantilla sin IA (que también se verifica). |
| `reparto.ts` | Paso 5. Rondas de emparejamiento voraz por peso conjunto, máx. 3, capacidad 2 para los más demandados, 0 si nadie encaja. |
| `index.ts` | Interfaz de `shared/api.md`: `etiquetar`, `proponerSemana`, `proponerPara`, `turnoEntrevista`, `importarNova`, `registrarSenal`, `configurarFuente`. |
| `nova.ts` | Nova Recruiter en el centro: normaliza los criterios de `agent_search_criteria` (roles, nivel, ubicación, sector, empresas) para lo que busca cada persona, `encajeNova(A→B)` y `personaQueFalta` (`search_execute`, fuera de la comunidad). |
| `generar-nova.ts` | Precalcula los criterios de Nova de las 200 en `cache/nova-criterios.json` y recalcula `cache/semana.json` sin Claude. |
| `bench.ts` | Banco de pruebas (#33): 4 motores, métricas y 120 pares a ciegas en `bench/`. |
| `generar-cache.ts` | Regenera `cache/` (modo demo). |

## Decisiones

- **Puntuación por sentido**: mezcla de "o-ruidoso" (cubrir bien una necesidad importante ya vale) y fracción cubierta (que no gane quien ofrece de todo). Mentoría, empleo, entrevistas… de alguien de otro área valen ×0,25; un junior mentorizando a un senior, ×0,3. Distinta ciudad ×0,8 (no se descarta: hay ciudades con 1-2 personas).
- **Los que ofrecen poco** (juniors, estudiantes): las reglas les dan valores "blandos" que sí ofrecen: `mirada_fresca` (la busca quien contrata o monta algo), `talento` (quien busca trabajo se lo ofrece a quien contrata), y etiquetas simétricas (`pares` entre gente del mismo nivel, `conocer_ciudad` en la misma ciudad, `cofundador`). Así dos juniors de la misma ciudad pasan τ entre sí (hay test).
- **Por qué no Gale-Shapley**: el grafo no es bipartito y en "compañeros de piso" puede no haber emparejamiento estable; además buscamos valor conjunto y reparto justo, no estabilidad. El voraz por peso es una 1/2-aproximación del de peso máximo, instantáneo y explicable. En un voraz, `log(w)` da el mismo orden que `w`; la justicia sale de que cada ronda da como mucho 1 propuesta por persona, de `w' = w / (1 + 0,3·log(1 + demanda))` y de la capacidad 2 para el 5 % más demandado.
- **Aprendizaje** (`registrarSenal`): Beta por persona y etiqueta, solo en el sentido de quien valora (acepta/tap +0,5, servido +1, gracias +1,5; pasa +0,5 y no_servido +1 al fallo). El multiplicador va de 0,5 a 1,5 sobre la prioridad. Señales y pesos en `estado/` (sin versionar).
- **Nova decide a quién se propone**: lo que busca A (P11) lo estructura el agente de búsqueda de Nova, el mismo que encuentra talento en sus 800M de perfiles. `s(A←B) = (1 − w)·etiquetas + w·encajeNova`, con `w = 0,35` (`KITH_PESO_NOVA`): rol 0,5, sector 0,2, nivel 0,15, ubicación 0,15, +0,2 si B está en una empresa que nombra. Sin sesión de Nova, los mismos criterios salen por reglas del texto y pesan la mitad. Los usuarios reales piden sus criterios a Nova en segundo plano al entrar (`estado/nova-criterios-usuarios.json`). `agent_search_criteria` no ejecuta búsquedas ni gasta créditos de contacto, pero crea una búsqueda guardada en la cuenta por persona.
- **Nova Recruiter**: `importarNova` usa `server/nova/` (OAuth guardado con `node ../nova/login.ts`), con caché en `estado/nova.json` (datos reales, sin versionar). Nada inventado: sin sesión de Nova o con `DEMO=1` devuelve `null`.
- **Pool de Nova** (`nova-pool.ts`): tras la entrevista del alta se busca en Nova lo que la persona dijo que busca; los perfiles que devuelve entran como candidatos `NV-…` (el servidor los guarda con `kit = 2`, contestan solos) en el reparto junto a las 200 del dataset. Su lado de la puntuación vale `CONFIG.novaAcepta` (0,5): de ellos solo sabemos lo que ofrecen. Antes del revelado solo se ven rol (sin empresa), nivel, ciudad y frases como «Ha trabajado como X durante N años»; nombre (anonimizado por Nova) y empresa solo al revelar. El pool vive en `estado/nova-pool.json` (sin versionar); `npm run nova:pool` lo precalienta con búsquedas típicas y `node server/agents/precalentar-nova.ts --rescatar <searchId> "texto"` recupera una búsqueda que Nova terminó pero dio timeout. Sin sesión de Nova el pool es solo el dataset.

## Modo demo

`DEMO=1` o sin `ANTHROPIC_API_KEY`: sin red ni Claude. Etiquetas, propuestas de la semana de las 200 (`cache/semana.json`) y entrevistas de ejemplo salen de `cache/` (versionado). Los usuarios reales se puntúan al momento con reglas y plantillas (~0,1 s). La entrevista sigue un guion fijo de 3 preguntas (4 sin perfil de Nova).

**Estado actual de la caché: generada SIN IA** (no había clave en la máquina). Con clave: `ANTHROPIC_API_KEY=… node generar-cache.ts --forzar` (unas 200 llamadas de etiquetado + ~2 por pareja del top 6, en lotes de 8).

## Conectar Nova (una vez, con una cuenta que tenga MCP)

```bash
npm run nova        # desde la raíz: instala, abre el navegador para "Permitir" y genera los criterios de las 200 (~10 min)
npm run bench       # repite el bench con los criterios de Nova
git add server/agents/cache server/agents/bench && git commit -m "motor: criterios de Nova"
```

Reanuda si se corta (salta a quien ya tiene criterios). Si sale `access_denied`, la cuenta no tiene acceso al MCP (las de prueba no lo traen). Si avisa de criterios vacíos, Nova ha cambiado la forma de la respuesta: el ejemplo en bruto queda en `estado/nova-crudo.json` y se ajusta `normalizarCriterios()`. Con el servidor arrancado y sesión de Nova, cada alta nueva pide sus criterios sola.

## Uso

```bash
cd server/agents && npm install
npm test                         # verificador, reparto, puntuación, interfaz en modo demo
node cli.ts R007 --sin-claude    # etiquetas, candidatos en los dos sentidos y propuestas de la semana
node cli.ts R007                 # con Claude (ANTHROPIC_API_KEY)
node bench.ts                    # bench/resultados.md y pares a ciegas
node generar-cache.ts            # regenera cache/
```

## Pendiente

- Conectar Nova con la cuenta de Antonio y generar `cache/nova-criterios.json` (`npm run nova`). Ahora mismo los criterios salen por reglas.
- Enseñar en la app "la persona que falta" (`personaQueFalta`) a quien se queda sin propuesta.

- Generar la caché con Claude (etiquetas y porqués) y repetir el bench con esas etiquetas.
- Valorar a ciegas `bench/pares-ciegos.md` (2 personas del equipo) y destapar `bench/clave.json`.
- Revisar a mano la taxonomía con ~20 perfiles: el etiquetador por reglas es ruidoso (p. ej. "aprender" o "producto" en textos genéricos).
- Exploración (1 de cada 5 propuestas entre las de más incertidumbre): no implementada.
