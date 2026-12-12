import CoreGraphics
import Testing
@testable import Kith

struct IslaGeometriaTests {
    @Test func tipoSegunMargenSuperior() {
        #expect(IslaGeometria.tipo(safeTop: 59) == .isla)
        #expect(IslaGeometria.tipo(safeTop: 62) == .isla)
        #expect(IslaGeometria.tipo(safeTop: 47) == .notch)
        #expect(IslaGeometria.tipo(safeTop: 20) == .ninguna)
        #expect(IslaGeometria.tipo(safeTop: 0) == .ninguna)
    }

    @Test func marcoDeLaIslaEnUnIPhone15() {
        #expect(IslaGeometria.marco(safeTop: 59, ancho: 393) == CGRect(x: 133.5, y: 11, width: 126, height: 37))
    }

    @Test func notchPegadoArribaYSinIslaComoAviso() {
        #expect(IslaGeometria.marco(safeTop: 47, ancho: 390) == CGRect(x: 115, y: 0, width: 160, height: 30))
        #expect(IslaGeometria.marco(safeTop: 20, ancho: 375).minY == 6)
        #expect(IslaGeometria.marco(safeTop: 0, ancho: 375).minY == 6)
    }

    @Test func siempreCentradoEnHorizontal() {
        for ancho in [320.0, 375, 390, 393, 430, 1024] as [CGFloat] {
            for safeTop in [0.0, 20, 44, 47, 50, 54, 59, 62] as [CGFloat] {
                #expect(abs(IslaGeometria.marco(safeTop: safeTop, ancho: ancho).midX - ancho / 2) < 0.001)
            }
        }
    }
}
