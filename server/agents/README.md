# server/agents/: Stream A (Antonio)

Motor de emparejamiento: a quién merece la pena conocer, por qué (con citas literales de las fichas) y la primera pregunta.

## Cómo funciona

1. `personas.ts`: carga las 200 personas del kit (`resources/kit/`, no versionado) como fichas: qué busca (P9-P11), qué ofrece (P22), su regla para contestar (P25), empresas objetivo (P26), historial y relaciones.
2. `preseleccion.ts`: sin IA. Puntúa a toda la sala: lo que uno busca frente al perfil del otro, empresa objetivo, misma ciudad, mentoría, si coincidieron en una empresa. Cada punto deja una pista.
3. `match.ts`: Claude (`claude-opus-5-5`, salida JSON con esquema) elige el top 3 con porqué, citas literales, primera pregunta y cómo respeta la regla P25 del otro. Después `verificar()` comprueba sin IA que cada cita existe en el campo que dice; si alguna es inventada, la recomendación sale marcada.

## Uso

```bash
cd server/agents && npm install
node cli.ts R007 --sin-claude   # solo la preselección, no gasta nada
node cli.ts R007                # con Claude: hace falta ANTHROPIC_API_KEY (o `ant auth login`)
npm test                        # pruebas del verificador
```

## Pendiente

- Probar la llamada a Claude (falta clave en el Mac de Antonio).
- Modo demo: guardar resultados para cuando falle la red.
- Nova Recruiter para "la persona que falta" fuera de la sala (`server/nova/`).
- Banco de pruebas con las 200 personas (v1 → v2).
