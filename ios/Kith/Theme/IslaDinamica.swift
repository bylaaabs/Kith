import SwiftUI
import UIKit

/// La isla dinámica del iPhone, o una falsa donde no la hay (notch o SE).
/// Se mide desde la ventana: los avisos que añaden un margen arriba no la mueven.
nonisolated struct IslaDinamica: Equatable, Sendable {
    enum Tipo: Sendable { case isla, notch, ninguna }
    let tipo: Tipo
    /// Dónde se pinta la píldora en reposo, en coordenadas de la ventana (siempre válido).
    let rect: CGRect
    var centro: CGPoint { CGPoint(x: rect.midX, y: rect.midY) }
    var bajo: CGFloat { rect.maxY }

    @MainActor static func actual() -> IslaDinamica {
        let w = ventana()
        return medir(arriba: w?.safeAreaInsets.top ?? 59, ancho: w?.bounds.width ?? 393)
    }

    @MainActor static func ventana() -> UIWindow? {
        let ventanas = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
        return ventanas.first(where: \.isKeyWindow) ?? ventanas.first
    }

    static func medir(arriba: CGFloat, ancho: CGFloat) -> IslaDinamica {
        let x = (ancho - 126) / 2
        switch arriba {
        case 51...:   // 59 (14 Pro-16), 62 (16 Pro/Pro Max): la isla está 48 pt por encima del margen.
            return .init(tipo: .isla, rect: CGRect(x: x, y: arriba - 48, width: 126, height: 37))
        case 40..<51: // notch (44, 47, 48, 50): píldora flotante bajo la barra de estado.
            return .init(tipo: .notch, rect: CGRect(x: x, y: arriba + 6, width: 126, height: 37))
        default:      // SE (20)
            return .init(tipo: .ninguna, rect: CGRect(x: x, y: arriba + 8, width: 126, height: 37))
        }
    }
}
