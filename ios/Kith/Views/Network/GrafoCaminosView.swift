import SwiftUI

/// Tus caminos: tú en el centro, tus kith alrededor y, colgando de cada uno, la gente de su red que te podría presentar
/// (con candado: solo su frase). Detrás de cada oculta, puntitos con los caminos que se abren después.
/// Se dibuja en anillos fijos, sin física: así se lee de un vistazo y no se mueve mientras lo miras.
struct GrafoCaminosView: View {
    let grafo: Grafo
    @State private var elegido: Elegido?
    @State private var visto = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Como mucho 6 kith en el dibujo: con más, los anillos se pisan.
    private var kith: [GrafoKith] { Array(grafo.kith.prefix(6)) }
    private var totalOcultos: Int { kith.reduce(0) { $0 + $1.ocultos.count } }

    struct Elegido: Identifiable, Hashable {
        let kith: GrafoKith
        let oculto: GrafoOculto
        var id: String { oculto.id }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Tus caminos")
                    .font(.kithDisplay(17, .bold, relativeTo: .headline))
                Text(totalOcultos == 1 ? "1 persona por desbloquear a través de tus kith"
                                       : "\(totalOcultos) personas por desbloquear a través de tus kith")
                    .font(.kithTexto(15, .semibold))
                    .foregroundStyle(Theme.blancoSuave)
            }
            GeometryReader { geo in
                let lienzo = Lienzo(tamaño: geo.size, kith: kith)
                ZStack {
                    lineas(lienzo)
                    ForEach(Array(kith.enumerated()), id: \.element.id) { i, k in
                        ForEach(Array(k.ocultos.enumerated()), id: \.element.id) { j, o in
                            ForEach(0..<min(o.caminos, 3), id: \.self) { n in
                                Circle().fill(Color.white.opacity(0.35))
                                    .frame(width: 6, height: 6)
                                    .position(lienzo.puntito(kith: i, oculto: j, n: n))
                                    .opacity(visto ? 1 : 0)
                                    .animation(entrada(0.5 + 0.05 * Double(n)), value: visto)
                            }
                            NodoOculto(caminos: o.caminos)
                                .position(lienzo.oculto(kith: i, oculto: j))
                                .scaleEffect(visto ? 1 : 0.4)
                                .opacity(visto ? 1 : 0)
                                .animation(entrada(0.3 + 0.08 * Double(i + j)), value: visto)
                                .onTapGesture { elegido = Elegido(kith: k, oculto: o) }
                                .accessibilityElement(children: .ignore)
                                .accessibilityLabel("Persona de la red de \(k.nombre), por desbloquear")
                                .accessibilityValue(o.cita)
                                .accessibilityAddTraits(.isButton)
                                .accessibilityAction { elegido = Elegido(kith: k, oculto: o) }
                        }
                        VStack(spacing: 4) {
                            PersonAvatar(nombre: k.nombre, fotoUrl: k.fotoUrl, size: 40)
                                .overlay(Circle().strokeBorder(Color.white, lineWidth: 2))
                            Text(primerNombre(k.nombre))
                                .font(.kithTexto(12, .bold))
                                .lineLimit(1)
                        }
                        .position(lienzo.posKith(i))
                        .scaleEffect(visto ? 1 : 0.6)
                        .opacity(visto ? 1 : 0)
                        .animation(entrada(0.12 + 0.06 * Double(i)), value: visto)
                        .accessibilityElement(children: .combine)
                    }
                    Text("Tú")
                        .font(.kithDisplay(16, .heavy))
                        .foregroundStyle(Theme.noche)
                        .frame(width: 52, height: 52)
                        .background(Color.white, in: Circle())
                        .shadow(color: Theme.noche.opacity(0.25), radius: 10, y: 4)
                        .position(lienzo.centro)
                        .accessibilityLabel("Tú")
                }
            }
            .frame(height: 320)
            Text("Toca un candado para ver por qué te encaja.")
                .font(.kithTexto(13, .semibold))
                .foregroundStyle(Theme.blancoSuave)
        }
        .kithFila(padding: 16)
        .onAppear { visto = true }
        .sheet(item: $elegido) { e in
            DetalleOculto(kith: e.kith, oculto: e.oculto)
                .presentationDetents([.medium])
                .presentationBackground(Theme.noche)
        }
    }

    private func entrada(_ retraso: Double) -> Animation {
        reduceMotion ? .easeInOut(duration: 0.2) : .spring(duration: 0.5, bounce: 0.3).delay(retraso)
    }

    /// Líneas: tú → kith (firmes), kith → oculta (discontinuas), oculta → sus caminos (punteadas y tenues).
    private func lineas(_ l: Lienzo) -> some View {
        Canvas { ctx, _ in
            for (i, k) in kith.enumerated() {
                var firme = Path(); firme.move(to: l.centro); firme.addLine(to: l.posKith(i))
                ctx.stroke(firme, with: .color(.white.opacity(0.75)), lineWidth: 2)
                for (j, o) in k.ocultos.enumerated() {
                    var p = Path(); p.move(to: l.salida(i)); p.addLine(to: l.oculto(kith: i, oculto: j))
                    ctx.stroke(p, with: .color(.white.opacity(0.5)), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                    for n in 0..<min(o.caminos, 3) {
                        var t = Path(); t.move(to: l.oculto(kith: i, oculto: j)); t.addLine(to: l.puntito(kith: i, oculto: j, n: n))
                        ctx.stroke(t, with: .color(.white.opacity(0.22)), style: StrokeStyle(lineWidth: 1, dash: [2, 3]))
                    }
                }
            }
        }
        .opacity(visto ? 1 : 0)
        .animation(entrada(0.05), value: visto)
        .accessibilityHidden(true)
    }

    private func primerNombre(_ n: String) -> String { n.split(separator: " ").first.map(String.init) ?? n }
}

/// Geometría de los anillos. Con un solo kith el árbol cuelga hacia abajo; con más, se reparten alrededor.
private struct Lienzo {
    let tamaño: CGSize
    let kith: [GrafoKith]

    var centro: CGPoint { CGPoint(x: tamaño.width / 2, y: kith.count == 1 ? tamaño.height * 0.1 : tamaño.height / 2) }
    private var radio: CGFloat { min(tamaño.width, tamaño.height) / 2 }

    private func angulo(_ i: Int) -> Double {
        kith.count == 1 ? .pi / 2 : -.pi / 2 + 2 * .pi * Double(i) / Double(kith.count)
    }
    private func punto(_ a: Double, _ r: CGFloat) -> CGPoint {
        CGPoint(x: centro.x + r * CGFloat(cos(a)), y: centro.y + r * CGFloat(sin(a)))
    }
    /// Separación entre las ocultas de un mismo kith: más abierta cuando hay pocos kith.
    private var abanico: Double { kith.count <= 1 ? 0.75 : kith.count <= 3 ? 0.42 : 0.26 }

    func posKith(_ i: Int) -> CGPoint {
        kith.count == 1 ? CGPoint(x: centro.x, y: tamaño.height * 0.4) : punto(angulo(i), radio * 0.48)
    }
    /// De dónde salen las líneas hacia sus ocultas: con un solo kith, por debajo de su nombre.
    func salida(_ i: Int) -> CGPoint {
        let p = posKith(i)
        return kith.count == 1 ? CGPoint(x: p.x, y: p.y + 34) : p
    }

    private func anguloOculto(kith i: Int, oculto j: Int) -> Double {
        let n = kith[i].ocultos.count
        let desplazamiento = n <= 1 ? 0 : (Double(j) - Double(n - 1) / 2) * abanico
        return angulo(i) + desplazamiento
    }
    func oculto(kith i: Int, oculto j: Int) -> CGPoint {
        if kith.count == 1 { // árbol hacia abajo: las ocultas debajo del kith, a los lados
            let base = posKith(0)
            let n = kith[0].ocultos.count
            let dx = n <= 1 ? 0 : (CGFloat(j) - CGFloat(n - 1) / 2) * tamaño.width * 0.42
            return CGPoint(x: base.x + dx, y: tamaño.height * 0.72)
        }
        return punto(anguloOculto(kith: i, oculto: j), radio * 0.86)
    }
    func puntito(kith i: Int, oculto j: Int, n: Int) -> CGPoint {
        let o = oculto(kith: i, oculto: j)
        if kith.count == 1 {
            return CGPoint(x: o.x + CGFloat(n - 1) * 22, y: o.y + 38)
        }
        let a = anguloOculto(kith: i, oculto: j) + Double(n - 1) * 0.09
        return CGPoint(x: o.x + 26 * CGFloat(cos(a)), y: o.y + 26 * CGFloat(sin(a)))
    }
}

/// Persona oculta: círculo de cristal con candado y, debajo, cuántos caminos más hay detrás.
private struct NodoOculto: View {
    let caminos: Int
    var body: some View {
        Image(systemName: "lock.fill")
            .font(.system(size: 14, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: 38, height: 38)
            .background(Color.white.opacity(0.18), in: Circle())
            .overlay(Circle().strokeBorder(Color.white.opacity(0.7), style: StrokeStyle(lineWidth: 1.5, dash: [4, 3])))
            .overlay(alignment: .topTrailing) {
                if caminos > 0 {
                    Text("+\(caminos)")
                        .font(.kithDato(10, .bold))
                        .foregroundStyle(Theme.noche)
                        .padding(.horizontal, 4)
                        .frame(minHeight: 16)
                        .background(Color.white, in: Capsule())
                        .offset(x: 8, y: -6)
                }
            }
            .frame(width: 44, height: 44)
            .contentShape(Circle())
    }
}

/// Hoja al tocar un candado: por qué te encaja, de quién es la red y cuánto sigue el árbol detrás.
private struct DetalleOculto: View {
    let kith: GrafoKith
    let oculto: GrafoOculto
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 10) {
                Image(systemName: "lock.fill")
                    .frame(width: 36, height: 36)
                    .background(Color.white.opacity(0.18), in: Circle())
                    .accessibilityHidden(true)
                Text("En la red de \(kith.nombre)")
                    .font(.kithDisplay(20, .heavy, relativeTo: .title3))
            }
            Text("«\(oculto.cita)»")
                .font(.kithTexto(19, .bold, relativeTo: .body))
                .fixedSize(horizontal: false, vertical: true)
            Text(oculto.porque)
                .font(.kithTexto(16, .medium))
                .foregroundStyle(Theme.blancoSuave)
                .fixedSize(horizontal: false, vertical: true)
            if oculto.caminos > 0 {
                Label(oculto.caminos == 1 ? "Detrás hay 1 camino más" : "Detrás hay \(oculto.caminos) caminos más",
                      systemImage: "point.3.connected.trianglepath.dotted")
                    .font(.kithTexto(15, .semibold))
            }
            Spacer(minLength: 0)
            Text("Se desbloquea cuando \(kith.nombre) os presente y os toméis el café.")
                .font(.kithTexto(14, .semibold))
                .foregroundStyle(Theme.blancoSuave)
        }
        .foregroundStyle(.white)
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
