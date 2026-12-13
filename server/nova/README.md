<img alt="Nova Recruiter" src="../../brand/banner/cabeceras/server-nova.png" width="100%">

# server/nova/: Nova Recruiter (Stream A, Antonio)

"La persona que falta": busca fuera de la sala, en los perfiles de Nova Recruiter (MCP por HTTP con OAuth).

```bash
cd server/nova && npm install
node login.ts                     # una vez por máquina: abre el navegador, pulsa Permitir
node buscar-cli.ts R007           # usa lo que busca esa persona del dataset (P11)
node buscar-cli.ts "Head of Product in Barcelona"
NOVA_DEBUG=1 node buscar-cli.ts R007   # tiempos por paso
```

- El token se guarda en `.nova-auth.json` (ignorado por git, permisos 600) y se renueva solo.
- Flujo: `agent_search_criteria` (texto a criterios, ~4-24 s) → `search_update` (~1 s) → `search_execute` (**~95 s**).
- Se piden 15, se ordenan por encaje de Nova y se quedan los de 50 % o más (quita ruido como "CPO" = Chief People Officer).
- Buscar no gasta créditos de contacto (300 antes y después).

**Ojo para la demo:** una búsqueda tarda unos 2 minutos. Hay que lanzarla en segundo plano al darse de alta y enseñar el resultado cuando llegue, o tenerla precalculada.

**Staging lento (12 dic):** `search_execute` dio 43 s por la mañana y después `Search execution timed out` (~120 s) o `GET /me/searches/N failed: timeout`. La búsqueda termina igualmente en Nova: el cliente espera hasta 60 s más con `search_results`. Si aun así falla, `node server/agents/precalentar-nova.ts --rescatar <searchId> "texto"` recupera lo ya terminado. No lances varias búsquedas en paralelo: se satura. Algunas respuestas de `agent_search_criteria` no pasan la validación de `search_update`: se repite la petición (hasta 3 veces).
