# Decisiones de la app (propuesta de Álvaro, sáb 12, madrugada)

Hay que ponerlas en común con todo el equipo. **Sustituyen** lo que diga `docs/plan.md` sobre la web, el despliegue y el negocio.

| # | Tema | Decisión |
|---|---|---|
| 1 | Nombre | Sin cerrar. Va por algo tipo **"Kith"** (amigos o conocidos de confianza). Hasta tener marca propia, se diseña con la de **Nova** |
| 2 | Identidad | Nombre y foto se revelan **al hacer tap**, móvil con móvil, como AirDrop |
| 3 | Match | Solo si **ganan los dos** (porqué para ti y porqué para el otro) |
| 4 | Límite | 3 propuestas por semana, para empezar. Se irá ajustando |
| 5 | Comunidad | Las 200 del dataset (perfiles inventados, para el motor y la demo) más los usuarios reales. Se queda solo con gente que tiene la app |
| 6 | Encontrarse | **"Buscar"** (flecha y distancia, NearbyInteraction) en las quedadas, y **agitar** (estilo Bump) para descubrir a gente en eventos |
| 7 | Tap | Tipo AirDrop: dos iPhone pegados (NearbyInteraction detecta la cercanía y MultipeerConnectivity pasa los datos) |
| 8 | Plataforma | **App nativa de iOS** (SwiftUI). Servidor: el motor de Antonio (Node + TS). Rust solo si hace falta (de momento, no) |
| 9 | Distribución | **TestFlight**: hay cuenta de Apple Developer de pago y al menos 2 iPhone 11+. Para gente de fuera del equipo hace falta la revisión beta. Si se atasca, se tira de web |
| 10 | Negocio | Los **negocios pagan por salir** en la app como sitio de la quedada: cuanto más pagas, más sales (como los anuncios de Meta o Amazon). Eventos y lo demás, cuando la app esté acabada. Pendiente: marcar "patrocinado" y poner una distancia máxima para que el usuario no deje de fiarse |
| 11 | Nova Recruiter | **Importa tu perfil en el alta.** Es el sustituto de la API de LinkedIn, así que tu agente te conoce sin formularios. No se usa para emparejar, porque esos perfiles no tienen la app |
| 12 | Alta | El perfil importado de Nova **más una mini entrevista por voz** con el agente: qué buscas ahora, qué ofreces y cómo te gusta que te escriban |
| 13 | Agente | **Mínimo**: hace la entrevista del alta y un repaso semanal de 30 s ("¿sigue valiendo lo que buscas?"). Sin chat y sin agentes que hablen entre sí |
| 14 | Después de quedar | **Sin seguimiento a las 48 h.** Solo una valoración privada de 2 toques ("¿os ha servido?") que alimenta el emparejamiento |
| 15 | Conectar | **El tap es la única forma de conectar.** No hay botón de "conectar": en LinkedIn conectas con cualquiera, aquí solo si os habéis visto. Vale para quedadas y para cualquier encuentro en persona |
| 16 | Nova | Que **Nova lo pueda adoptar** sin depender de nosotros: motor y API separados de la app, tema visual cambiable y un perfil compatible con el de Nova |
| 17 | Créditos | 300 $ de créditos de la API de Claude para el motor y para pruebas cuando esté montado |
| 18 | Alta (actualiza la 12) | **Chat con voz y texto**: el agente pregunta en burbujas y cada respuesta se escribe o se dicta. Se descarta el cuestionario de Antonio (BRIEF de marca, sáb 12) porque es menos personal. Al final, la disponibilidad por franjas con chips |
| 19 | Quedada | **Kith la propone sola** al hacer match (decisión de Antonio): primera franja libre de los dos en 7 días y el mejor local (los patrocinados primero, dentro de la distancia máxima). Cada uno acepta o la cambia, y solo queda confirmada cuando aceptan los dos |
| 20 | Revelado (**a debatir**) | Antonio propone un botón **"Fin del café"** (mínimo 1 h y solo si fuisteis los dos) que revela todo. Álvaro prefiere dejar solo el tap (decisiones 2 y 15). Hasta decidirlo, la app revela con el tap |

## Flujo
Entrar con Apple → importar perfil (Nova) → mini entrevista por voz → tu ficha → **3 propuestas a ciegas** (aceptar o pasar) → match → sitio y hora (locales, con los patrocinados destacados) → quedada (check-in) → **Buscar** (flecha y distancia) → **tap tipo AirDrop** → se revelan nombre y foto, y aparece la primera pregunta → conexión → valoración y seguimiento a las 48 h → **mi red** (solo gente vista en persona).
Modo evento: "estoy aquí" y **agitar** → personas de la sala a ciegas → Buscar → tap.

## Pantallas (para Pencil)
1. Bienvenida y entrar · 2. Importar perfil · 3. Mini entrevista por voz · 4. Tu ficha · 5. Inicio con las propuestas · 6. Detalle de una propuesta · 7. Match: sitio y hora · 8. Quedada · 9. Buscar · 10. Tap y revelado · 11. Conexión y valoración · 12. Mi red · 13. Modo evento (agitar)
