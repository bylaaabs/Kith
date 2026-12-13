import SwiftUI

/// Presentaciones como grafo: tú en el centro, tus kith alrededor y cada presentación como un camino.
/// - Una rama con candado cuelga del kith que te puede presentar (o que te quiere presentar) a alguien.
/// - Si tú presentas a dos de tus kith entre sí, un puente los une con un bocadillo («¿Presentas a Carla?»).
/// Sin contadores ni «+N»: solo lo que de verdad está pasando. Tocar una rama abre su ficha con la acción.
struct GrafoPresentacionesView: View {
    let grafo: GrafoPresentaciones
    let abrir: (String) -> Void
    @State private var visto = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Como mucho 8 kith en el dibujo: con más, los anillos se pisan. Primero los que tienen caminos.
    private var kith: [GrafoPresentaciones.Kith] {
        let conRamas = Set(grafo.ramas.flatMap { [$0.kith] + ($0.puente.map { [$0] } ?? []) })
        return Array((grafo.kith.filter { conRamas.contains($0.id) } + grafo.kith.filter { !conRamas.contains($0.id) }).prefix(8))
    }

    var body: some View {
        GeometryReader { geo in
            let l = Lienzo(tamaño: geo.size, kith: kith, ramas: grafo.ramas)
            ZStack {
                lineas(l)
                ForEach(l.puentes) { r in
                    Bocadillo(texto: r.bocadillo, tono: r.tono, cafe: r.cafe)
                        .position(l.medioPuente(r))
                        .onTapGesture { abrir(r.id) }
                        .modifier(Entrada(visto: visto, retraso: 0.45, reduceMotion: reduceMotion))
                        .accessibilityAddTraits(.isButton)
                        .accessibilityAction { abrir(r.id) }
                }
                ForEach(Array(l.colgadas.enumerated()), id: \.element.id) { n, r in
                    VStack(spacing: 6) {
                        NodoRama(nombre: r.nombre, cafe: r.cafe, tono: r.tono)
                        Bocadillo(texto: r.bocadillo, tono: r.tono, cafe: false)
                    }
                    .position(l.rama(r))
                    .onTapGesture { abrir(r.id) }
                    .modifier(Entrada(visto: visto, retraso: 0.35 + 0.06 * Double(n), reduceMotion: reduceMotion))
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction { abrir(r.id) }
                }
                ForEach(Array(kith.enumerated()), id: \.element.id) { i, k in
                    VStack(spacing: 4) {
                        PersonAvatar(nombre: k.nombre, fotoUrl: k.fotoUrl, size: 44)
                            .overlay(Circle().strokeBorder(Color.white, lineWidth: 2))
                        Text(k.nombre.split(separator: " ").first.map(String.init) ?? k.nombre)
                            .font(.kithTexto(12, .bold))
                            .lineLimit(1)
                            .fixedSize()
                    }
                    .position(l.posKith(i))
                    .modifier(Entrada(visto: visto, retraso: 0.12 + 0.05 * Double(i), reduceMotion: reduceMotion))
                    .accessibilityElement(children: .combine)
                }
                Text("Tú")
                    .font(.kithDisplay(16, .heavy))
                    .foregroundStyle(Theme.noche)
                    .frame(width: 54, height: 54)
                    .background(Color.white, in: Circle())
                    .shadow(color: Theme.noche.opacity(0.25), radius: 10, y: 4)
                    .position(l.centro)
            }
            .foregroundStyle(.white)
        }
        .frame(height: kith.count <= 1 ? 440 : 460)
        .onAppear { visto = true }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Tus caminos")
    }

    /// Líneas: tú → kith (firmes), kith → rama (discontinuas) y puentes entre dos kith (curvos, discontinuos).
    private func lineas(_ l: Lienzo) -> some View {
        Canvas { ctx, _ in
            for i in kith.indices {
                var p = Path(); p.move(to: l.centro); p.addLine(to: l.posKith(i))
                ctx.stroke(p, with: .color(.white.opacity(0.7)), lineWidth: 2)
            }
            for r in l.colgadas {
                guard let i = l.indice(r.kith) else { continue }
                var p = Path(); p.move(to: l.salida(i)); p.addLine(to: l.rama(r))
                ctx.stroke(p, with: .color(.white.opacity(r.tono == .hecho ? 0.8 : 0.5)),
                           style: StrokeStyle(lineWidth: 1.5, dash: r.tono == .hecho ? [] : [5, 4]))
            }
            for r in l.puentes {
                guard let a = l.indice(r.kith), let b = r.puente.flatMap(l.indice) else { continue }
                var p = Path(); p.move(to: l.posKith(a)); p.addQuadCurve(to: l.posKith(b), control: l.controlPuente(r))
                ctx.stroke(p, with: .color(.white.opacity(0.6)), style: StrokeStyle(lineWidth: 1.5, dash: r.tono == .hecho ? [] : [5, 4]))
            }
        }
        .opacity(visto ? 1 : 0)
        .animation(reduceMotion ? .easeInOut(duration: 0.2) : .easeOut(duration: 0.5), value: visto)
        .accessibilityHidden(true)
    }
}

/// Aparece con un muelle y un pequeño retraso; con Reducir movimiento, solo un fundido.
private struct Entrada: ViewModifier {
    let visto: Bool
    let retraso: Double
    let reduceMotion: Bool
    func body(content: Content) -> some View {
        content
            .scaleEffect(visto || reduceMotion ? 1 : 0.6)
            .opacity(visto ? 1 : 0)
            .animation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(duration: 0.5, bounce: 0.3).delay(retraso), value: visto)
    }
}

/// Geometría: con un kith, árbol hacia abajo; con más, anillos. Las ramas salen hacia fuera de su kith.
private struct Lienzo {
    let tamaño: CGSize
    let kith: [GrafoPresentaciones.Kith]
    let ramas: [GrafoPresentaciones.Rama]

    private var dibujados: Set<String> { Set(kith.map(\.id)) }
    /// Ramas de Ana que unen dos kith dibujados.
    var puentes: [GrafoPresentaciones.Rama] {
        ramas.filter { r in r.puente.map { dibujados.contains($0) && dibujados.contains(r.kith) && $0 != r.kith } ?? false }
    }
    /// El resto: cuelgan de su kith (si está dibujado).
    var colgadas: [GrafoPresentaciones.Rama] {
        let p = Set(puentes.map(\.id))
        return ramas.filter { !p.contains($0.id) && dibujados.contains($0.kith) }
    }
    func indice(_ id: String) -> Int? { kith.firstIndex { $0.id == id } }

    private var uno: Bool { kith.count == 1 }
    var centro: CGPoint { CGPoint(x: tamaño.width / 2, y: uno ? tamaño.height * 0.1 : tamaño.height / 2) }
    private var radio: CGFloat { min(tamaño.width, tamaño.height) / 2 }
    private func angulo(_ i: Int) -> Double { uno ? .pi / 2 : -.pi / 2 + 2 * .pi * Double(i) / Double(kith.count) }
    private func punto(_ a: Double, _ r: CGFloat) -> CGPoint { CGPoint(x: centro.x + r * CGFloat(cos(a)), y: centro.y + r * CGFloat(sin(a))) }

    func posKith(_ i: Int) -> CGPoint { uno ? CGPoint(x: centro.x, y: tamaño.height * 0.4) : punto(angulo(i), radio * 0.46) }
    func salida(_ i: Int) -> CGPoint { let p = posKith(i); return uno ? CGPoint(x: p.x, y: p.y + 34) : p }

    private func hermanas(_ r: GrafoPresentaciones.Rama) -> (Int, Int) {
        let suyas = colgadas.filter { $0.kith == r.kith }
        return (suyas.firstIndex { $0.id == r.id } ?? 0, suyas.count)
    }
    func rama(_ r: GrafoPresentaciones.Rama) -> CGPoint {
        guard let i = indice(r.kith) else { return centro }
        let (j, n) = hermanas(r)
        if uno {
            // Árbol hacia abajo. Con más de 2 ramas, en zigzag (dos alturas) para que quepan sin salirse.
            let paso = n <= 2 ? min(tamaño.width * 0.42, 150) : (tamaño.width - 120) / CGFloat(n - 1)
            let dx = n <= 1 ? 0 : (CGFloat(j) - CGFloat(n - 1) / 2) * paso
            let y = n <= 2 || j % 2 == 0 ? tamaño.height * 0.66 : tamaño.height * 0.86
            return CGPoint(x: min(max(centro.x + dx, 62), tamaño.width - 62), y: y)
        }
        let abanico = kith.count <= 3 ? 0.5 : 0.3
        let a = angulo(i) + (n <= 1 ? 0 : (Double(j) - Double(n - 1) / 2) * abanico)
        let p = punto(a, radio * 0.84)
        // Que el bocadillo no se salga por los lados.
        return CGPoint(x: min(max(p.x, 62), tamaño.width - 62), y: min(max(p.y, 30), tamaño.height - 40))
    }
    func controlPuente(_ r: GrafoPresentaciones.Rama) -> CGPoint {
        guard let a = indice(r.kith), let b = r.puente.flatMap(indice) else { return centro }
        let pa = posKith(a), pb = posKith(b)
        let medio = CGPoint(x: (pa.x + pb.x) / 2, y: (pa.y + pb.y) / 2)
        // La curva se abre hacia fuera del centro para no tapar al «Tú».
        let dx = medio.x - centro.x, dy = medio.y - centro.y
        let d = max(sqrt(dx * dx + dy * dy), 1)
        return CGPoint(x: medio.x + dx / d * radio * 0.35, y: medio.y + dy / d * radio * 0.35)
    }
    func medioPuente(_ r: GrafoPresentaciones.Rama) -> CGPoint {
        guard let a = indice(r.kith), let b = r.puente.flatMap(indice) else { return centro }
        let pa = posKith(a), pb = posKith(b), c = controlPuente(r)
        // Punto medio de la curva cuadrática (t = 0,5).
        let p = CGPoint(x: 0.25 * pa.x + 0.5 * c.x + 0.25 * pb.x, y: 0.25 * pa.y + 0.5 * c.y + 0.25 * pb.y)
        return CGPoint(x: min(max(p.x, 70), tamaño.width - 70), y: p.y)
    }
}

/// La persona de la rama: con candado si aún no se sabe quién es, con sus iniciales si ya sí, y una taza si hay café.
private struct NodoRama: View {
    let nombre: String?
    let cafe: Bool
    let tono: GrafoPresentaciones.Tono
    var body: some View {
        Group {
            if let nombre {
                PersonAvatar(nombre: nombre, fotoUrl: nil, size: 38)
                    .overlay(Circle().strokeBorder(Color.white, lineWidth: 1.5))
            } else {
                Image(systemName: cafe ? "cup.and.saucer.fill" : "lock.fill")
                    .font(.system(size: 14, weight: .bold))
                    .frame(width: 38, height: 38)
                    .background(Color.white.opacity(0.18), in: Circle())
                    .overlay(Circle().strokeBorder(Color.white.opacity(0.75), style: StrokeStyle(lineWidth: 1.5, dash: [4, 3])))
            }
        }
        .frame(width: 44, height: 44)
        .contentShape(Circle())
    }
}

/// Bocadillo con lo que pasa en ese camino. En blanco si te toca a ti; en cristal si esperas o ya está hecho.
private struct Bocadillo: View {
    let texto: String
    let tono: GrafoPresentaciones.Tono
    let cafe: Bool
    var body: some View {
        HStack(spacing: 4) {
            if cafe { Image(systemName: "cup.and.saucer.fill").font(.system(size: 10, weight: .bold)) }
            Text(texto)
                .font(.kithTexto(12, .bold))
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .foregroundStyle(tono == .teToca ? Theme.noche : .white)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .frame(maxWidth: 128)
        .background(tono == .teToca ? Color.white : Color.white.opacity(tono == .hecho ? 0.12 : 0.2), in: Capsule())
        .overlay(Capsule().strokeBorder(Color.white.opacity(tono == .teToca ? 0 : 0.4), lineWidth: 1))
        .shadow(color: Theme.noche.opacity(tono == .teToca ? 0.25 : 0), radius: 8, y: 3)
        .fixedSize(horizontal: false, vertical: true)
    }
}
