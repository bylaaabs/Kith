import SwiftUI

/// Presentaciones como grafo: tú en el centro, tus kith alrededor y cada presentación como un camino.
/// - Una rama cuelga del kith que te puede presentar (o que te quiere presentar) a alguien.
/// - Si tú presentas a dos de tus kith entre sí, un puente los une con un bocadillo («¿Presentas a Carla?»).
/// Es un lienzo sin bordes: se arrastra para moverse, se pellizca para acercar y dos toques lo vuelven a centrar.
/// Caben todos tus kith (sin tope): el mundo crece con ellos. Sin contadores ni «+N».
struct GrafoPresentacionesView: View {
    let grafo: GrafoPresentaciones
    /// Sin bocadillos: solo nodos (la pantalla de Kith). El texto va en la campana.
    var compacto = false
    /// Tocar un kith (por id de conexión). nil: los kith no se tocan.
    var abrirKith: ((String) -> Void)? = nil
    let abrir: (String) -> Void
    @State private var visto = false
    @State private var zoom: CGFloat = 1
    @State private var zoomBase: CGFloat = 1
    @State private var desplazado: CGSize = .zero
    @State private var desplazadoBase: CGSize = .zero
    @State private var centrados = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Primero los kith que tienen caminos, para que queden juntos y arriba.
    private var kith: [GrafoPresentaciones.Kith] {
        let conRamas = Set(grafo.ramas.flatMap { [$0.kith] + ($0.puente.map { [$0] } ?? []) })
        return grafo.kith.filter { conRamas.contains($0.id) } + grafo.kith.filter { !conRamas.contains($0.id) }
    }

    var body: some View {
        GeometryReader { geo in
            let l = Lienzo(kith: kith, ramas: grafo.ramas)
            // Al abrir, lo que hay dibujado cabe en la pantalla y queda centrado (sin pasar de tamaño real).
            let caja = l.caja
            let ajuste = min(1, min(geo.size.width / caja.width, geo.size.height / caja.height))
            ZStack {
                mundo(l)
                    .frame(width: l.lado, height: l.lado)
                    .offset(x: l.lado / 2 - caja.midX, y: l.lado / 2 - caja.midY)
                    .scaleEffect(ajuste * zoom)
                    .offset(desplazado)
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .contentShape(Rectangle())
            .clipped()
            .gesture(arrastre.simultaneously(with: pellizco))
            .onTapGesture(count: 2) { centrar() }
            .overlay(alignment: .bottomTrailing) {
                Button { centrar() } label: {
                    Image(systemName: "scope")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 48, height: 48)
                        .background(Color.white.opacity(0.18), in: Circle())
                        .overlay(Circle().strokeBorder(Color.white.opacity(0.35), lineWidth: 1))
                }
                .accessibilityLabel("Centrar el mapa")
                .padding(20)
                .opacity(zoom == 1 && desplazado == .zero ? 0 : 1)
                .animation(.smooth(duration: 0.25), value: zoom == 1 && desplazado == .zero)
            }
            .overlay(alignment: .bottom) {
                Text("Arrastra para moverte · pellizca para acercar")
                    .font(.kithTexto(13, .semibold))
                    .foregroundStyle(Theme.blancoSuave)
                    .padding(.bottom, 28)
                    .opacity(zoom == 1 && desplazado == .zero && !compacto ? 1 : 0)
                    .animation(.smooth(duration: 0.25), value: zoom == 1 && desplazado == .zero)
                    .allowsHitTesting(false)
            }
        }
        .sensoryFeedback(.selection, trigger: centrados)
        .onAppear { visto = true }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Tus caminos")
    }

    private var arrastre: some Gesture {
        DragGesture(minimumDistance: 8)
            .onChanged { v in
                desplazado = CGSize(width: desplazadoBase.width + v.translation.width,
                                    height: desplazadoBase.height + v.translation.height)
            }
            .onEnded { _ in desplazadoBase = desplazado }
    }

    private var pellizco: some Gesture {
        MagnifyGesture()
            .onChanged { v in zoom = min(max(zoomBase * v.magnification, 0.5), 3) }
            .onEnded { _ in zoomBase = zoom }
    }

    /// Los caminos de ejemplo de la demo no abren nada.
    private func tocar(_ id: String) {
        guard !GrafoPresentaciones.esEjemplo(id) else { return }
        abrir(id)
    }

    private func centrar() {
        withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(duration: 0.45, bounce: 0.15)) {
            zoom = 1; zoomBase = 1; desplazado = .zero; desplazadoBase = .zero
        }
        centrados += 1
    }

    /// Todo el grafo en coordenadas del mundo (un cuadrado de `l.lado` con «Tú» en el centro).
    private func mundo(_ l: Lienzo) -> some View {
        ZStack {
            lineas(l)
            ForEach(l.puentes) { r in
                Group {
                    if compacto || r.bocadillo.isEmpty {
                        NodoPuente(tono: r.tono)
                    } else {
                        Bocadillo(texto: r.bocadillo, tono: r.tono, cafe: r.cafe)
                    }
                }
                    .position(l.medioPuente(r))
                    .onTapGesture { tocar(r.id) }
                    .modifier(Entrada(visto: visto || compacto, retraso: 0.45, reduceMotion: reduceMotion))
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction { tocar(r.id) }
            }
            ForEach(Array(l.colgadas.enumerated()), id: \.element.id) { n, r in
                VStack(spacing: 6) {
                    NodoRama(nombre: r.nombre, cafe: r.cafe, tono: r.tono, aviso: compacto && r.tono == .teToca)
                    if !compacto, !r.bocadillo.isEmpty {
                        Bocadillo(texto: r.bocadillo, tono: r.tono, cafe: false)
                    }
                }
                .position(l.rama(r))
                .onTapGesture { tocar(r.id) }
                .modifier(Entrada(visto: visto || compacto, retraso: 0.35 + 0.04 * Double(min(n, 10)), reduceMotion: reduceMotion))
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { tocar(r.id) }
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
                .onTapGesture {
                    guard let abrirKith, !GrafoPresentaciones.esEjemplo(k.id) else { return }
                    abrirKith(k.conexionId)
                }
                .modifier(Entrada(visto: visto || compacto, retraso: 0.12 + 0.03 * Double(min(i, 10)), reduceMotion: reduceMotion))
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(abrirKith != nil && !GrafoPresentaciones.esEjemplo(k.id) ? .isButton : [])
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

    /// Líneas: tú → kith (firmes), kith → rama (discontinuas hasta que está hecha) y puentes curvos entre dos kith.
    private func lineas(_ l: Lienzo) -> some View {
        Canvas { ctx, _ in
            for i in kith.indices {
                var p = Path(); p.move(to: l.centro); p.addLine(to: l.posKith(i))
                ctx.stroke(p, with: .color(.white.opacity(0.7)), lineWidth: 2)
            }
            for r in l.colgadas {
                guard let i = l.indice(r.kith) else { continue }
                var p = Path(); p.move(to: l.posKith(i)); p.addLine(to: l.rama(r))
                ctx.stroke(p, with: .color(.white.opacity(r.tono == .hecho ? 0.8 : 0.5)),
                           style: StrokeStyle(lineWidth: 1.5, dash: r.tono == .hecho ? [] : [5, 4]))
            }
            for r in l.puentes {
                guard let a = l.indice(r.kith), let b = r.puente.flatMap(l.indice) else { continue }
                var p = Path(); p.move(to: l.posKith(a)); p.addQuadCurve(to: l.posKith(b), control: l.controlPuente(r))
                ctx.stroke(p, with: .color(.white.opacity(0.6)), style: StrokeStyle(lineWidth: 1.5, dash: r.tono == .hecho ? [] : [5, 4]))
            }
        }
        .opacity(visto || compacto ? 1 : 0)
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

/// Geometría en coordenadas del mundo. Cada kith tiene un sector del círculo, tan ancho como sus ramas
/// (al menos uno, aunque no tenga): sus ramas se abren en abanico dentro de él, en un anillo exterior.
/// El mundo crece con el número de ramas para que los bocadillos no se pisen (unos 140 pt de arco cada uno).
/// Con un solo kith, todo cuelga hacia abajo como un árbol.
struct Lienzo {
    let kith: [GrafoPresentaciones.Kith]
    let ramas: [GrafoPresentaciones.Rama]

    /// Arco por rama en el anillo exterior y por kith en el interior.
    static let arcoRama: CGFloat = 140
    static let arcoKith: CGFloat = 96
    /// Lo que sobresale un nodo con su bocadillo por fuera del anillo exterior.
    static let margen: CGFloat = 110

    let puentes: [GrafoPresentaciones.Rama]
    let colgadas: [GrafoPresentaciones.Rama]
    let radioKith: CGFloat
    let radioRamas: CGFloat
    private let anguloKith: [Double]
    private let anguloRama: [String: Double]
    private let escalonRama: Set<String>

    init(kith: [GrafoPresentaciones.Kith], ramas: [GrafoPresentaciones.Rama]) {
        self.kith = kith
        self.ramas = ramas
        let ids = Set(kith.map(\.id))
        let puentes = ramas.filter { r in r.puente.map { ids.contains($0) && ids.contains(r.kith) && $0 != r.kith } ?? false }
        let enPuente = Set(puentes.map(\.id))
        let colgadas = ramas.filter { !enPuente.contains($0.id) && ids.contains($0.kith) }
        self.puentes = puentes
        self.colgadas = colgadas

        let porKith = kith.map { k in colgadas.filter { $0.kith == k.id } }
        let huecos = porKith.map { max($0.count, 1) }
        let total = CGFloat(huecos.reduce(0, +))
        let rk = max(150, Self.arcoKith * CGFloat(kith.count) / (2 * .pi))
        let rr = max(rk + 160, Self.arcoRama * total / (2 * .pi))
        radioKith = rk
        radioRamas = rr

        // Sectores: cada uno tan ancho como sus ramas; lo que sobra del círculo, repartido entre kith.
        let sectores = huecos.map { Double(CGFloat($0) * Self.arcoRama / rr) }
        let sobra = max(0, 2 * .pi - sectores.reduce(0, +))
        let hueco = kith.isEmpty ? 0 : sobra / Double(kith.count)
        var angulos: [Double] = []
        var porRama: [String: Double] = [:]
        var escalon: Set<String> = []
        // Con uno, el sector se centra hacia abajo; con más, el primero arriba y en el sentido del reloj.
        var a = kith.count == 1 ? .pi / 2 - sectores[0] / 2 : -.pi / 2 - (sectores.first ?? 0) / 2
        for (i, suyas) in porKith.enumerated() {
            let centro = a + sectores[i] / 2
            angulos.append(centro)
            let paso = sectores[i] / Double(max(suyas.count, 1))
            for (j, r) in suyas.enumerated() {
                porRama[r.id] = a + paso * (Double(j) + 0.5)
                // Si el arco va justo, una de cada dos un poco más fuera, para que los bocadillos respiren.
                if suyas.count > 2, j % 2 == 1 { escalon.insert(r.id) }
            }
            a += sectores[i] + hueco
        }
        anguloKith = angulos
        anguloRama = porRama
        escalonRama = escalon
    }

    /// Lado del cuadrado del mundo.
    var lado: CGFloat { 2 * (radioRamas + 70 + Self.margen) }
    var centro: CGPoint { CGPoint(x: lado / 2, y: lado / 2) }

    /// Lo que de verdad ocupa el dibujo (nodos con su bocadillo), para encuadrarlo al abrir.
    var caja: CGRect {
        var puntos = [centro] + kith.indices.map(posKith) + colgadas.map(rama) + puentes.map(medioPuente)
        if puntos.isEmpty { puntos = [centro] }
        let xs = puntos.map(\.x), ys = puntos.map(\.y)
        // Medio bocadillo a cada lado; arriba el nodo y abajo el bocadillo.
        return CGRect(x: xs.min()! - 80, y: ys.min()! - 50, width: xs.max()! - xs.min()! + 160, height: ys.max()! - ys.min()! + 130)
    }
    func indice(_ id: String) -> Int? { kith.firstIndex { $0.id == id } }

    private func punto(_ a: Double, _ r: CGFloat) -> CGPoint {
        CGPoint(x: centro.x + r * CGFloat(cos(a)), y: centro.y + r * CGFloat(sin(a)))
    }

    func posKith(_ i: Int) -> CGPoint { punto(anguloKith[i], radioKith) }

    func rama(_ r: GrafoPresentaciones.Rama) -> CGPoint {
        guard let a = anguloRama[r.id] else { return centro }
        return punto(a, radioRamas + (escalonRama.contains(r.id) ? 70 : 0))
    }

    func controlPuente(_ r: GrafoPresentaciones.Rama) -> CGPoint {
        guard let a = indice(r.kith), let b = r.puente.flatMap(indice) else { return centro }
        let pa = posKith(a), pb = posKith(b)
        let medio = CGPoint(x: (pa.x + pb.x) / 2, y: (pa.y + pb.y) / 2)
        // La curva se abre hacia fuera del centro para no tapar al «Tú».
        let dx = medio.x - centro.x, dy = medio.y - centro.y
        let d = max(sqrt(dx * dx + dy * dy), 1)
        return CGPoint(x: medio.x + dx / d * radioKith * 0.6, y: medio.y + dy / d * radioKith * 0.6)
    }

    func medioPuente(_ r: GrafoPresentaciones.Rama) -> CGPoint {
        guard let a = indice(r.kith), let b = r.puente.flatMap(indice) else { return centro }
        let pa = posKith(a), pb = posKith(b), c = controlPuente(r)
        // Punto medio de la curva cuadrática (t = 0,5).
        return CGPoint(x: 0.25 * pa.x + 0.5 * c.x + 0.25 * pb.x, y: 0.25 * pa.y + 0.5 * c.y + 0.25 * pb.y)
    }
}

/// La persona de la rama: con candado si aún no se sabe quién es, con sus iniciales si ya sí, y una taza si hay café.
private struct NodoRama: View {
    let nombre: String?
    let cafe: Bool
    let tono: GrafoPresentaciones.Tono
    /// Te toca: un anillo que late alrededor (sin texto, en la pantalla de Kith).
    var aviso = false
    @State private var latido = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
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
        .background {
            if aviso {
                Circle()
                    .fill(Color.white.opacity(0.35))
                    .scaleEffect(latido && !reduceMotion ? 1.5 : 1.1)
                    .opacity(latido && !reduceMotion ? 0 : 1)
                    .animation(reduceMotion ? nil : .easeOut(duration: 1.6).repeatForever(autoreverses: false), value: latido)
                    .onAppear { latido = true }
            }
        }
        .contentShape(Circle())
    }
}

/// Puente entre dos kith sin texto: un nodo pequeño con las dos flechas.
private struct NodoPuente: View {
    let tono: GrafoPresentaciones.Tono
    var body: some View {
        Image(systemName: "arrow.left.arrow.right")
            .font(.system(size: 11, weight: .bold))
            .foregroundStyle(tono == .teToca ? Theme.noche : .white)
            .frame(width: 30, height: 30)
            .background(tono == .teToca ? Color.white : Color.white.opacity(0.2), in: Circle())
            .overlay(Circle().strokeBorder(Color.white.opacity(0.6), lineWidth: 1))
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
