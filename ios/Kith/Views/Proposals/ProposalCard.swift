import SwiftUI

/// Una propuesta de la tirada: una hoja de cristal sobre el azul, toda en blanco.
/// Sin porcentajes: el porqué va en una frase y el largo, en una hoja. Nombre, cara y empresa se desvelan en el café.
struct ProposalCard: View {
    let propuesta: Propuesta
    let busy: Bool
    /// Solo en modo demo: sello «Perfil comprobado».
    var demo: Bool = false
    /// Primera vez que se ve esta carta: entra en dos tiempos. Las siguientes, con un fundido.
    var primeraVez: Bool = true
    /// Posición en la tirada: la segunda y la tercera entran más rápido.
    var orden: Int = 0
    let onPorQue: () -> Void
    let onAnswer: (Bool) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    /// 0 oculta · 1 hoja · 2 pistas y rol · 3 porqué · 4 aportes · 5 todo.
    @State private var etapa = 0
    @State private var golpeSello = 0
    @State private var caidaSello = 0

    private static let completa = 5
    private let forma = RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)

    var body: some View {
        VStack(spacing: 14) {
            ViewThatFits(in: .vertical) {
                hoja
                ScrollView { hoja.padding(.top, 12) }
                    .scrollIndicators(.hidden)
                    .scrollBounceBehavior(.basedOnSize)
            }
            acciones
                .aparece(etapa >= Self.completa, reduceMotion: reduceMotion)
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .foregroundStyle(Theme.tinta)
        .contentShape(.rect)
        .simultaneousGesture(
            TapGesture().onEnded {
                guard etapa < Self.completa else { return }
                withTransaction(Transaction(animation: nil)) { etapa = Self.completa }
            },
            including: etapa < Self.completa ? .all : .subviews)
        .sensoryFeedback(Haptics.aterriza, trigger: etapa) { viejo, nuevo in viejo == 0 && nuevo > 0 && primeraVez }
        .sensoryFeedback(Haptics.sello, trigger: golpeSello)
        .onChange(of: propuesta.estado) { _, estado in
            guard estado == .aceptada else { return }
            caidaSello += 1
            Task {
                try? await Task.sleep(for: .milliseconds(300))
                golpeSello += 1
            }
        }
        .task { await coreografia() }
    }

    // MARK: Hoja

    private var hoja: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 12) {
                pistas
                if demo && propuesta.origen == "nova" { SelloVerificado() }
                cabecera
            }
            .aparece(etapa >= 2, reduceMotion: reduceMotion)
            porque.aparece(etapa >= 3, reduceMotion: reduceMotion)
            aportes.aparece(etapa >= 4, reduceMotion: reduceMotion)
            hueco.aparece(etapa >= Self.completa, reduceMotion: reduceMotion)
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .kithCristal(in: forma)
        .overlay(alignment: .topTrailing) { marca }
        .opacity(etapa >= 1 ? 1 : 0)
        .scaleEffect(etapa >= 1 || reduceMotion ? 1 : 0.96)
    }

    /// Gota de la marca en una tinta; al aceptar, cae el sello de Kith.
    @ViewBuilder private var marca: some View {
        if propuesta.estado == .aceptada {
            KithArtwork(mark: .symbol)
                .fill(.white)
                .frame(width: 40, height: 42)
                .frame(width: 64, height: 64)
                .kithCristal(in: Circle())
                .keyframeAnimator(initialValue: CaidaSello(), trigger: caidaSello) { vista, v in
                    vista.scaleEffect(v.escala).rotationEffect(.degrees(v.giro))
                } keyframes: { _ in
                    KeyframeTrack(\.escala) {
                        MoveKeyframe(reduceMotion ? 1 : 1.4)
                        SpringKeyframe(1, duration: 0.35, spring: .init(duration: 0.35, bounce: 0.3))
                    }
                    KeyframeTrack(\.giro) {
                        MoveKeyframe(reduceMotion ? 0 : -8)
                        SpringKeyframe(0, duration: 0.35, spring: .init(duration: 0.35, bounce: 0.3))
                    }
                }
                .offset(x: 8, y: -12)
                .transition(.scale(0.6).combined(with: .opacity))
                .accessibilityHidden(true)
        } else {
            GotaKith()
                .fill(.white.opacity(0.9))
                .frame(width: 18, height: 24)
                .padding(20)
                .accessibilityHidden(true)
        }
    }

    /// Pistas: sector, distancia y comunidad en común.
    private var pistas: some View {
        let sector = propuesta.otro.sector
        let distancia = Formato.distancia(km: propuesta.otro.distanciaKm)
        let comunidad = propuesta.comunidad ?? propuesta.otro.comunidad
        func fila(conComunidad: Bool) -> some View {
            HStack(spacing: 8) {
                if !sector.isEmpty { ChipKith(texto: sector, icono: AporteChip.icono(sector), estilo: .contorno) }
                if let distancia { ChipKith(texto: distancia, icono: "mappin", estilo: .contorno) }
                if conComunidad, let comunidad, !comunidad.isEmpty {
                    ChipKith(texto: "Los dos en \(comunidad)", icono: "person.2.fill", estilo: .contorno)
                }
            }
        }
        return ViewThatFits(in: .horizontal) {
            fila(conComunidad: true)
            fila(conComunidad: false)
        }
        .padding(.trailing, 28)
    }

    private var cabecera: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(propuesta.otro.rol)
                .font(.kithDisplay(28, .heavy, relativeTo: .title))
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .fixedSize(horizontal: false, vertical: true)
            if !propuesta.otro.nivel.isEmpty {
                Text(propuesta.otro.nivel)
                    .font(.kithTexto(15, .semibold))
                    .foregroundStyle(Theme.tintaSuave)
                    .lineLimit(1)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private var porque: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text("Os juntamos porque")
                    .font(.kithTexto(14, .bold))
                    .foregroundStyle(Theme.tintaSuave)
                Spacer(minLength: 8)
                Button(action: onPorQue) {
                    HStack(spacing: 4) {
                        Text("Ver el porqué")
                        Image(systemName: "chevron.right").font(.kithTexto(12, .bold))
                    }
                    .font(.kithTexto(15, .semibold))
                    .foregroundStyle(Theme.tinta)
                    .padding(.horizontal, 12)
                    .frame(minHeight: 32)
                    .kithCristal(in: Capsule())
                    .frame(minHeight: Theme.minTouch)
                    .contentShape(.rect)
                }
                .buttonStyle(.softPlain)
                .accessibilityIdentifier("porque")
            }
            Text(propuesta.porqueParaTi)
                .font(.kithDisplay(21, .bold, relativeTo: .title3))
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder private var aportes: some View {
        VStack(alignment: .leading, spacing: 12) {
            filaAportes("Te aporta", propuesta.teAporta, max: 3, estilo: .relleno)
            filaAportes("Le aportas", propuesta.leAportas, max: 2, estilo: .contorno)
        }
    }

    @ViewBuilder
    private func filaAportes(_ titulo: String, _ lista: [String]?, max: Int, estilo: ChipKith.Estilo) -> some View {
        if let lista, !lista.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text(titulo).font(.kithTexto(14, .bold)).foregroundStyle(Theme.tintaSuave)
                let chips = HStack(spacing: 8) {
                    ForEach(lista.prefix(max), id: \.self) { ChipKith(texto: $0, estilo: estilo) }
                }
                ViewThatFits(in: .horizontal) {
                    chips
                    ScrollView(.horizontal) { chips.padding(.trailing, 24) }
                        .scrollIndicators(.hidden)
                        .mask(LinearGradient(stops: [.init(color: .black, location: 0.85), .init(color: .clear, location: 1)],
                                             startPoint: .leading, endPoint: .trailing))
                }
            }
            .accessibilityElement(children: .combine)
        }
    }

    /// El hueco de curiosidad: lo que no sabes aún y se desvela en el café.
    private var hueco: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                tapado("person.crop.circle")
                tapado("textformat")
                tapado("building.2")
            }
            Text("Se desvela en el café")
                .font(.kithTexto(14, .bold))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("A ciegas. Su nombre, su cara y su empresa se desvelan cuando os veáis.")
    }

    private func tapado(_ icono: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icono).font(.kithTexto(13, .bold))
            Capsule().fill(.white.opacity(0.35)).frame(width: 34, height: 8)
        }
        .padding(.horizontal, 12)
        .frame(height: 32)
        .kithCristal(in: Capsule())
    }

    // MARK: Acciones

    @ViewBuilder
    private var acciones: some View {
        switch propuesta.estado {
        case .pendiente:
            VStack(spacing: 10) {
                HStack(spacing: 12) {
                    Button { onAnswer(false) } label: {
                        Image(systemName: "xmark")
                            .font(.kith(.title3, .bold))
                            .foregroundStyle(Theme.tinta)
                            .frame(width: 56, height: 56)
                            .kithCristal(in: Circle())
                            .contentShape(.circle)
                    }
                    .buttonStyle(.softPlain)
                    .accessibilityLabel("Pasar")
                    Button { onAnswer(true) } label: {
                        if busy {
                            ProgressView().tint(Theme.azul700)
                        } else {
                            Label("Quedamos", systemImage: "cup.and.saucer.fill")
                                .symbolEffect(.bounce, value: busy)
                        }
                    }
                    .buttonStyle(.kithBlanco)
                    .frame(height: 56)
                    .accessibilityIdentifier("aceptar")
                }
                .disabled(busy)
                Text("1 h · esta semana · cerca de los dos")
                    .font(.kithTexto(14, .semibold))
                    .foregroundStyle(Theme.tintaSuave)
            }
            .transition(.opacity)
        case .aceptada:
            HStack(spacing: 10) {
                LiveDot()
                Label("Has dicho que sí · esperando su sí", systemImage: "checkmark.seal.fill")
                    .font(.kithTexto(16, .semibold))
                    .symbolEffect(.bounce, value: propuesta.estado)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
            }
            .foregroundStyle(Theme.tinta)
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity, minHeight: 56)
            .kithCristal(in: Capsule())
            .accessibilityElement(children: .combine)
            .transition(.scale(0.9).combined(with: .opacity))
        case .match, .pasada, .caducada:
            EmptyView()
        }
    }

    // MARK: Coreografía

    /// Dos tiempos la primera vez: la hoja aterriza y, 280 ms después, las líneas en cascada de 80 ms.
    private func coreografia() async {
        guard etapa < Self.completa else { return }
        if voiceOver {
            etapa = Self.completa
            AccessibilityNotification.Announcement("Nueva propuesta: \(propuesta.otro.rol). \(propuesta.porqueParaTi)").post()
            return
        }
        if !primeraVez {
            withAnimation(.easeOut(duration: 0.25)) { etapa = Self.completa }
            return
        }
        if reduceMotion {
            withAnimation(Theme.Motion.fundido) { etapa = Self.completa }
            return
        }
        withAnimation(orden > 0 ? .spring(duration: 0.2, bounce: 0.2) : Theme.Motion.aterriza) { etapa = 1 }
        try? await Task.sleep(for: .seconds(orden > 0 ? 0.16 : Theme.Motion.segundoLatido))
        for n in 2...Self.completa {
            guard !Task.isCancelled, etapa < n else { return }
            withAnimation(Theme.Motion.linea) { etapa = n }
            if n < Self.completa { try? await Task.sleep(for: .seconds(Theme.Motion.escalon)) }
        }
    }
}

private struct CaidaSello {
    var escala: CGFloat = 1
    var giro: Double = 0
}

private extension View {
    /// Aparición de una línea: fundido y 8 pt hacia arriba (solo fundido con «Reducir movimiento»).
    func aparece(_ visible: Bool, reduceMotion: Bool) -> some View {
        opacity(visible ? 1 : 0)
            .offset(y: visible || reduceMotion ? 0 : 8)
    }
}

/// Hoja del porqué: los dos porqués, la frase literal si la hay y la pregunta para romper el hielo.
struct PorQueSheet: View {
    let propuesta: Propuesta
    var demo: Bool = false

    private let forma = RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Os juntamos porque").font(.kithTexto(14, .bold)).foregroundStyle(Theme.cielo)
                    Text(propuesta.otro.rol)
                        .font(.kithDisplay(26, .heavy, relativeTo: .title2))
                        .accessibilityAddTraits(.isHeader)
                }
                if demo, let cita = propuesta.citas.first(where: { $0.delOtro == true && $0.verificada == true }) {
                    CitaVerificadaView(texto: cita.texto)
                }
                bloque("Para ti", propuesta.porqueParaTi)
                bloque("Para la otra persona", propuesta.porqueParaElOtro)
                if let t = propuesta.teAporta, !t.isEmpty { bloque("Te aporta", t.joined(separator: " · ")) }
                if let l = propuesta.leAportas, !l.isEmpty { bloque("Le aportas", l.joined(separator: " · ")) }
                VStack(alignment: .leading, spacing: 10) {
                    Text("Para romper el hielo").font(.kithTexto(14, .bold)).foregroundStyle(Theme.cielo)
                    Text("«\(propuesta.pregunta)»")
                        .font(.kithDisplay(19, .bold, relativeTo: .headline))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 24)
                .frame(maxWidth: .infinity, alignment: .leading)
                .kithCristal(in: forma)
                .accessibilityElement(children: .combine)
                if demo {
                    Text("Encaje calculado con la red de Nova Recruiter.")
                        .font(.kithTexto(13, .semibold))
                        .foregroundStyle(Theme.tintaSuave)
                }
            }
            .padding(Theme.margin)
            .padding(.top, 8)
        }
        .foregroundStyle(Theme.tinta)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationBackground { FondoKith(fondo: .propuestas) }
    }

    private func bloque(_ titulo: String, _ texto: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(titulo).font(.kithDisplay(17, .bold, relativeTo: .headline))
            Text(texto).font(.kithTexto(16, .semibold)).fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}
