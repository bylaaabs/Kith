# Kith | Identidad visual

Material para [#57](https://github.com/bylaaabs/Claude-x-Nova/issues/57) e integración de [#67](https://github.com/bylaaabs/Claude-x-Nova/issues/67). Descomprime y abre **index.html** en el navegador. La guía funciona en local. Conserva la estructura de carpetas. El pack se puede copiar dentro de la raíz del proyecto sin sustituir el trabajo de marca de Ángel.

## Qué archivo elegir

| Uso | Archivo |
|---|---|
| Firma principal de cristal | original/kith-cristal.svg |
| Dos gotas sin fondo | original/simbolo-cristal.svg |
| Textura del boceto con transparencia | original/kith-cristal.png y original/simbolo-cristal.png |
| Presentación sobre fondo oscuro | original/kith-noche.png y original/simbolo-noche.png |
| Contornos editables | original/kith-blanco.svg y original/simbolo-blanco.svg |
| Firma para espacios reducidos | interfaz/kith-duo.svg |
| Marca en una tinta | Sufijos -azul.svg, -blanco.svg y -noche.svg |
| Referencia inferior del boceto | referencia/firma-inferior.svg y referencia/icono-calado.svg |
| Compartir un enlace | web/kith-og.png · 1200 × 630 |

La firma original conserva el gesto de la «i» y el espaciado de la imagen superior. La variante de interfaz abre los huecos y centra la gota. La versión inferior del boceto se trazó por separado. El contorno de la firma principal es el mismo en las variantes de cristal y de tinta de la carpeta original.

El cristal SVG se reconstruyó con capas de color, máscaras y desenfoque suave. No lleva bitmaps ni texto. Si el editor pierde filtros, utiliza el PNG para el acabado y el SVG de una tinta para editar las curvas. Los PNG de 3904 × 1532 y 1216 × 1296 son ampliaciones del boceto con una máscara vectorial. En el SVG, noche es tinta #03192E. En el PNG, noche es el fondo #050B14.

## iOS

1. Integra los conjuntos de app/Kith.xcassets en el catálogo del target. Elige un único AppIcon. Si el proyecto ya lo tiene, conserva una copia antes de sustituirlo. El catálogo incluye tres archivos de 1024 × 1024 sin máscara de esquinas, con variantes universal, dark y tinted. Deja que iOS aplique las esquinas.
2. Añade app/KithArtwork.swift y app/KithCard.swift al target. Los tipos se han comprobado para iOS 17. El acabado nativo de iOS 26 se compila con su SDK. La tarjeta respeta Reducir transparencia y recurre a material en versiones anteriores. El argumento headline acepta la fuente de titulares del tema. La Allo en fuente/ es WOFF2 para la guía web, con su licencia OFL.
3. En KithArtwork, .wordmark conserva el dibujo original, .spaced aumenta la separación y .symbol dibuja las dos gotas. Superpón .drop en el mismo marco que .wordmark para aplicar un degradado en la «i». Para una imagen de dos tintas usa KithOriginal o KithInterfaz.
4. Los fondos FondoBienvenida, FondoPropuestas, FondoMatch, FondoFaro y FondoRed se exportan a 780 × 1688 y 1170 × 2532. Úsalos con escalado para rellenar y recorte centrado. Los SVG editables están en app/fondos. Reserva el blanco para el texto sobre el fondo. Valida de nuevo el contraste si añades cristal o cambias la opacidad.
5. Símbolos a 24 pt en modo plantilla · KithPropuestas, KithQuedadas, KithRed, KithYo, KithMatch, KithFaro, KithVerificado y KithComunidad. AvatarCiego y SelloKith conservan el color original. Asigna las etiquetas accesibles a cada acción.
6. KithCard admite .proposal, .ticket, .memory e .introduction. La vista que la llama aporta los textos, el contexto y la acción. Usa la variante .memory solo tras la verificación. Evita poner datos identificativos en .proposal. La guía muestra maquetas con textos ilustrativos.

## Comprobaciones

- Intersección sobre unión de las siluetas a resolución de origen · 99,77 % en la firma y 99,75 % en el símbolo. Comparación de la máscara SVG con alfa ≥ 128 y el canal azul del recorte > 88. No mide la semejanza de los reflejos.
- Catálogo compilado con actool y tipos de SwiftUI comprobados con swiftc para iPhone. Comprobada reducción del icono a 29 px.
- Contraste mínimo de blanco sobre los diez fondos rasterizados superior a 6,9:1 según la luminancia máxima. Esta prueba cubre el fondo sin componentes superpuestos.
- Pendiente de integración y revisión en simulador o dispositivo con las vistas reales. El pack no modifica Views, Theme, Model ni Services.
