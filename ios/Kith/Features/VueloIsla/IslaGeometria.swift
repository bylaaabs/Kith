import SwiftUI
import UIKit

/// Dónde está la isla dinámica (o el notch) a partir del margen seguro superior.
/// Margen ≥ 59 pt: isla. 44-54 pt: notch. Lo demás (SE, iPad): sin isla, se usa una cápsula de aviso arriba.
nonisolated enum IslaGeometria {
    enum Tipo: Equatable, Sendable { case isla, notch, ninguna }

    static func tipo(safeTop: CGFloat) -> Tipo {
        if safeTop >= 59 { return .isla }
        if (44...54).contains(safeTop) { return .notch }
        return .ninguna
    }

    /// Marco de la isla en coordenadas de pantalla, siempre centrado en horizontal.
    static func marco(safeTop: CGFloat, ancho: CGFloat) -> CGRect {
        switch tipo(safeTop: safeTop) {
        case .isla: CGRect(x: ancho / 2 - 63, y: 11, width: 126, height: 37)
        case .notch: CGRect(x: ancho / 2 - 80, y: 0, width: 160, height: 30)
        case .ninguna: CGRect(x: ancho / 2 - 63, y: max(safeTop / 2 - 14, 6), width: 126, height: 37)
        }
    }

    @MainActor static var ventana: UIWindow? {
        UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    }

    @MainActor static var safeTopActual: CGFloat { ventana?.safeAreaInsets.top ?? 0 }

    @MainActor static var anchoActual: CGFloat { ventana?.bounds.width ?? 393 }
}
