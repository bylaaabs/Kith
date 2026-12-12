import Foundation
import Testing
@testable import Kith

struct IslaDinamicaTests {
    @Test func islaEnLosPro() {
        let i = IslaDinamica.medir(arriba: 59, ancho: 393)
        #expect(i.tipo == .isla)
        #expect(i.rect.minY == 11)
        #expect(i.centro.x == 393 / 2)
    }

    @Test func notchYSE() {
        #expect(IslaDinamica.medir(arriba: 47, ancho: 390).tipo == .notch)
        #expect(IslaDinamica.medir(arriba: 20, ancho: 375).tipo == .ninguna)
        #expect(IslaDinamica.medir(arriba: 20, ancho: 375).rect.minY == 28)
    }
}
