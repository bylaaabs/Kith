<img alt="Kith for iOS" src="../brand/banner/cabeceras/ios.png" width="100%">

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

## Servidor y demo

- La URL del servidor por defecto sale de `KITH_SERVER_URL` (Info.plist, desde `Config/Kith.xcconfig`; si no, `http://localhost:8787`, que en un iPhone no sirve). Para fijarla en el build crea `Config/Server.local.xcconfig` (no versionado) con:

  ```
  KITH_SERVER_URL = http:/$()/192.168.1.20:8787
  ```

  (en xcconfig `//` empieza un comentario: por eso `http:/$()/`). Luego `xcodegen generate` y compilar. En la app, **Yo › Servidor** tiene el campo y el botón **Probar** (se guarda si responde) y "Usar la del build". El token va al Llavero.
- **Yo › Preparar este iPhone para la demo** pide en orden red local, dispositivos cercanos, cámara y ubicación, para que no salten en Buscar.
- **La app no lleva datos de ejemplo**: todo sale del servidor (personas del dataset del reto y de Nova Recruiter). Sin servidor sale "No hay conexión con el servidor" con **Reintentar** y acceso a **Yo › Servidor**; la app vuelve a probar `/api/salud` cada 15 s y se recupera sola.
- **Entrar con la demo** (bienvenida) hace `POST /api/demo/entrar` con la persona del kit `R007` (`AppModel.personaDemoId`).
- Si el servidor está en modo demo (`/api/salud` → `demo: true`), Buscar también simula la distancia y "Estamos juntos" envía `POST /api/tap { con: <id de la quedada> }` cuando no hay otro iPhone por Multipeer (contrato v1.1).
- **Yo › Demo**: empareja tu usuario con otro por id (`POST /api/demo/pareja`) para probar con dos iPhone.

## Probar en dos iPhone

1. Los dos en la misma red que el Mac con el servidor (`cd server && …`, puerto 8787) y la URL puesta en Yo.
2. Entra en cada uno (Apple o "Entrar con la demo"; para dos personas distintas usa Sign in with Apple en al menos uno). Mira tu id en Yo › Demo y empareja uno con el otro.
3. Quedadas › elegid sitio y hora › "He llegado" en los dos. Cada iPhone manda su token de NearbyInteraction al servidor (`ni_token`) y lo recibe del otro (`otro_ni_token`); también se lo pasan por MultipeerConnectivity (servicio `kith-tap`) cuando están cerca.
4. Buscar: flecha y metros. iPhone 11-13 (U1): flecha por UWB. iPhone 14 en adelante: la flecha necesita la ayuda de la cámara (ARKit, `setARSession`); sale "Mueve un poco el iPhone para orientar la flecha" hasta que converge. Al bajar de 1,5 m pasa a "Estáis cara a cara". La pantalla no se apaga en Buscar ni en el evento.
5. Juntad la parte de arriba de los iPhone: el tap salta con dos lecturas seguidas a menos de 20 cm (o si se pierde al otro a menos de 30 cm). "Estamos juntos" está siempre a la vista si hay quedada o par conectado, y basta con que lo pulse uno: el otro dispara al recibir `{"tap":true}` por Multipeer. En una quedada los dos mandan `POST /api/tap` con el id de la quedada y se revela la otra persona.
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
| `NSCameraUsageDescription` | iPhone 14+: la flecha de NearbyInteraction necesita la ayuda de la cámara (ARKit) |
| `KITH_SERVER_URL` | URL del servidor por defecto, desde `Config/Server.local.xcconfig` |

## Estructura

```
ios/
  project.yml                 XcodeGen
  Config/Kith.xcconfig        incluye Signing.xcconfig y la URL del servidor (Server.local.xcconfig)
  Config/Signing.xcconfig     equipo de firma
  Kith/
    App/KithApp.swift         raíz, alta y TabView (Propuestas, Quedadas, Mi red, Yo)
    Assets.xcassets           icono y color de acento
    Theme/Theme.swift         colores, medidas y estilos: único archivo para rebrandear
    Model/Models.swift        tipos de shared/api.md (Codable, snake_case ↔ camelCase)
    Logic/EncounterLogic.swift detección de agitar y de tap, flecha (puro, con tests)
    Services/                 APIClient, AppModel, Keychain, Voice (voz),
                              NearbyFinder (NI), PeerLink (Multipeer), Encounter, ShakeMonitor
    Views/                    Onboarding, Proposals, Meetups, Encounter (Buscar, tap, revelado,
                              valoración), Network, Event, Me, Components
  KithTests/                  Swift Testing: contrato, agitar, tap, sin servidor
  scripts/testflight.sh       archivar y subir a TestFlight
```

Convención: tipos y campos del dominio en español, como el contrato (`Propuesta`, `Quedada`…); infraestructura en inglés (`APIClient`, `Theme`…).

En el simulador, «Estoy en el evento» (Yo › Demo) viene activado: simula estar dentro de la geocerca sin GPS.

## TestFlight

`ios/scripts/testflight.sh` (o `--export` para sacar el `.ipa`). Antes hace falta: el certificado Apple Distribution en el llavero, la app `com.laaabs.kith` en App Store Connect y el perfil App Store `kith appstore`. El script dice qué falta si no lo encuentra.

Con la cuenta de Antonio (equipo `59C2VPGX5S`, app `com.antonioriveroto.kith`), crea `ios/Config/Signing.local.xcconfig` con:

```
DEVELOPMENT_TEAM = 59C2VPGX5S
KITH_BUNDLE_ID = com.antonioriveroto.kith
```

Sin el perfil `kith appstore` de ese equipo, el script firma en automático con la cuenta de Xcode (`-allowProvisioningUpdates`); basta con tenerla en Xcode › Settings › Accounts. El número de build es el número de commits de HEAD y la versión sale de `MARKETING_VERSION` en `project.yml`.
