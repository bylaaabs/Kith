# Kith para iOS

App nativa (SwiftUI, iOS 17+, Swift 6 con concurrencia estricta). La IA te propone cada semana a 3 personas a ciegas; quedáis; os encontráis con flecha y distancia como en Buscar; y solo al juntar los iPhone se revela quién es. **El tap es la única forma de conectar.**

## Generar y abrir

```sh
brew install xcodegen          # si no lo tienes
cd ios && xcodegen generate && open Kith.xcodeproj
```

El `.xcodeproj` se genera a partir de `project.yml` y no se versiona. Compilar desde la terminal:

```sh
xcodebuild -project Kith.xcodeproj -scheme Kith -destination 'generic/platform=iOS Simulator' build
xcodebuild -project Kith.xcodeproj -scheme Kith -destination 'platform=iOS Simulator,name=<tu simulador>' test
```

Firma: Debug automática y Release manual (perfil `kith appstore`) con el equipo `3862GT8D5W`. Para otro equipo, crea `Config/Signing.local.xcconfig` con `DEVELOPMENT_TEAM = <tu equipo>` (no se versiona).

## Servidor y modo demo

- La URL del servidor se cambia en **Yo › Servidor** (por defecto `http://localhost:8787`; en un iPhone de verdad, pon la IP del Mac, p. ej. `http://192.168.1.20:8787`). El token va al Llavero.
- **Modo demo local**: datos de ejemplo dentro de la app (`Services/DemoService.swift`), sin red. Se activa solo si el servidor no responde al abrir o en cualquier llamada, y se puede forzar en **Yo › Modo demo**. Con él toda la app funciona en el simulador: propuestas, match, sitio y hora, Buscar con distancia simulada, "Estamos juntos", revelado, Mi red, valoración y modo evento.
- Si el servidor está en modo demo (`/api/salud` → `demo: true`), Buscar también simula la distancia y "Estamos juntos" envía `POST /api/tap { con: <id de la quedada> }` cuando no hay otro iPhone por Multipeer (contrato v1.1).
- **Yo › Demo**: empareja tu usuario con otro por id (`POST /api/demo/pareja`) para probar con dos iPhone.

## Probar en dos iPhone

1. Los dos en la misma red que el Mac con el servidor (`cd server && …`, puerto 8787) y la URL puesta en Yo.
2. Entra en cada uno (Apple o "Entrar como persona de demo"; para dos personas distintas usa Sign in with Apple en al menos uno). Mira tu id en Yo › Demo y empareja uno con el otro.
3. Quedadas › elegid sitio y hora › "He llegado" en los dos. Cada iPhone manda su token de NearbyInteraction al servidor (`ni_token`) y lo recibe del otro (`otro_ni_token`); también se lo pasan por MultipeerConnectivity (servicio `kith-tap`) cuando están cerca.
4. Buscar: flecha y metros (iPhone 11 o posterior con UWB). Al bajar de 1,5 m pasa a "Estáis cara a cara".
5. Juntad la parte de arriba de los iPhone: con UWB, el tap salta a menos de 10 cm (dos lecturas seguidas). Sin UWB, botón "Estamos juntos" con los dos conectados por Multipeer. Los dos envían `POST /api/tap` y se revela la otra persona.
6. Mi red › "He conocido a alguien" hace lo mismo con cualquier persona en persona, sin quedada.

## Permisos (Info.plist)

| Clave | Para qué |
|---|---|
| `NSNearbyInteractionUsageDescription` | Flecha, distancia y detección del tap |
| `NSLocalNetworkUsageDescription` + `NSBonjourServices` (`_kith-tap._tcp`, `_kith-tap._udp`) | MultipeerConnectivity con el otro iPhone |
| `NSMicrophoneUsageDescription`, `NSSpeechRecognitionUsageDescription` | Entrevista por voz (transcripción en el iPhone, es-ES). Si se deniegan, se puede escribir |
| `NSMotionUsageDescription` | Agitar en modo evento |
| Sign in with Apple (entitlement) | Alta |
| `NSAppTransportSecurity › NSAllowsLocalNetworking` | Servidor por HTTP en la red local |

## Estructura

```
ios/
  project.yml                 XcodeGen
  Config/Signing.xcconfig     equipo de firma
  Kith/
    App/KithApp.swift         raíz, alta y TabView (Propuestas, Quedadas, Mi red, Yo)
    Assets.xcassets           icono y color de acento
    Theme/Theme.swift         colores, medidas y estilos: único archivo para rebrandear
    Model/Models.swift        tipos de shared/api.md (Codable, snake_case ↔ camelCase)
    Logic/EncounterLogic.swift detección de agitar y de tap, flecha (puro, con tests)
    Services/                 APIClient, DemoService, AppModel, Keychain, Voice (voz),
                              NearbyFinder (NI), PeerLink (Multipeer), Encounter, ShakeMonitor
    Views/                    Onboarding, Proposals, Meetups, Encounter (Buscar, tap, revelado,
                              valoración), Network, Event, Me, Components
  KithTests/                  Swift Testing: contrato, agitar, tap, flujo demo
  scripts/testflight.sh       archivar y subir a TestFlight
```

Convención: tipos y campos del dominio en español, como el contrato (`Propuesta`, `Quedada`…); infraestructura en inglés (`APIClient`, `Theme`…).

## Capturas sin pasar por el alta (DEBUG)

`xcrun simctl launch <sim> com.laaabs.kith -kithPantalla <p>` abre la app en modo demo directamente en `tirada`, `tirada-evento`, `evento` (hoja de aviso), `match`, `porque` o `final`. Capturas en `ios/docs/capturas/`. En el simulador, «Estoy en el evento» (Yo › Demo) viene activado: simula estar dentro de la geocerca sin GPS.

## TestFlight

`ios/scripts/testflight.sh` (o `--export` para sacar el `.ipa`). Antes hace falta: el certificado Apple Distribution en el llavero, la app `com.laaabs.kith` en App Store Connect y el perfil App Store `kith appstore`. El script dice qué falta si no lo encuentra.
