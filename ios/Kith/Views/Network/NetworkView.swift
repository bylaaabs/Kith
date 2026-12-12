import SwiftUI

/// Tus kith: solo gente con la que ya te has tomado un café. El tap es la única forma de añadir a alguien.
struct NetworkView: View {
    @Environment(AppModel.self) private var app
    @State private var conexiones: [Conexion]?
    @State private var meeting = false
    @State private var rating: Conexion?
    @State private var encounter = Encounter()
    @State private var verPresentaciones = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Tus kith")
                        .font(.kithDisplay(34, .heavy, relativeTo: .largeTitle))
                        .padding(.bottom, 4)
                    PresentacionesEntrada(pendientes: pendientes) { verPresentaciones = true }
                        .padding(.bottom, 8)
                    if let conexiones {
                        if conexiones.isEmpty {
                            vacio
                        } else {
                            Text("\(conexiones.count) \(conexiones.count == 1 ? "persona" : "personas")")
                                .font(.kithDato(13, .medium, relativeTo: .footnote))
                                .foregroundStyle(Theme.noche)
                            ForEach(conexiones) { c in
                                ConnectionRow(conexion: c) { rating = c }.entradaKith()
                            }
                        }
                    } else {
                        ForEach(0..<2, id: \.self) { _ in FilaFantasma() }
                    }
                }
                .padding(.horizontal, Theme.margin)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .foregroundStyle(Theme.noche)
            .kithFondo(.red)
            .toolbar(.hidden, for: .navigationBar)
            .overlay(alignment: .topTrailing) {
                Button { meeting = true } label: {
                    Image(systemName: "plus")
                        .font(.kith(.headline, .semibold))
                        .foregroundStyle(Theme.noche)
                        .frame(width: Theme.minTouch, height: Theme.minTouch)
                        .background(Color.white, in: .circle)
                }
                .accessibilityLabel("He conocido a alguien")
                .padding(.trailing, Theme.margin)
                .padding(.top, 8)
            }
            .refreshable { await cargar() }
            .task { await cargar() }
            .sensoryFeedback(Haptics.pulsar, trigger: verPresentaciones) { _, abierta in abierta }
            .sensoryFeedback(.success, trigger: pendientes) { antes, ahora in ahora > antes }
            .fullScreenCover(isPresented: $meeting, onDismiss: { Task { await cargar() } }) {
                EncounterFlowView(mode: .encuentro, encounter: encounter)
            }
            .sheet(isPresented: $verPresentaciones, onDismiss: { Task { await app.cargarPresentaciones() } }) {
                PresentacionesHoja(nombres: nombresPorConexion)
                    .presentationDetents([.large])
                    .presentationBackground(Theme.background)
            }
            .sheet(item: $rating, onDismiss: { Task { await cargar() } }) { c in
                RatingView(conexion: c) { rating = nil }
                    .presentationDetents([.medium])
                    .presentationBackground { FondoKith(fondo: .red) }
            }
        }
    }

    private var vacio: some View {
        VStack(spacing: 18) {
            DosTazas(size: 88).entradaKith(0.23)
            Text("Aún no tienes kith. Tu primer café lo cambia.")
                .font(.kithDisplay(22, .bold, relativeTo: .title3))
                .multilineTextAlignment(.center)
            Button("Ver mi café de esta semana") { app.selectedTab = .propuestas }
                .buttonStyle(.kithPrimarySobreClaro)
                .padding(.horizontal, 24)
        }
        .frame(maxWidth: .infinity)
        .padding(18).background(Color.white.opacity(0.94), in: .rect(cornerRadius: Theme.cardRadius))
        .entradaKith(0.08)
        .padding(.top, 60)
    }

    private func cargar() async {
        if let c = await app.intentar({ try await $0.red() }) { conexiones = c }
        await app.cargarPresentaciones()
    }

    /// Presentaciones que esperan algo de ti (presentar, responder o ver la respuesta).
    private var pendientes: Int {
        app.presentaciones.filter { $0.estado == .sugerida || ($0.papel == .tePresentan && $0.estado == .propuesta) }.count
    }

    private var nombresPorConexion: [String: String] {
        Dictionary((conexiones ?? []).map { ($0.id, $0.otra.nombre) }, uniquingKeysWith: { a, _ in a })
    }
}

/// Dos filas fantasma mientras carga.
private struct FilaFantasma: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var tenue = false

    var body: some View {
        RoundedRectangle(cornerRadius: Theme.cardRadius)
            .fill(Color.white.opacity(0.84))
            .frame(height: 84)
            .opacity(tenue ? 0.8 : 1)
            .animation(reduceMotion ? nil : .easeInOut(duration: 3.5).repeatForever(autoreverses: true), value: tenue)
            .onAppear { tenue = true }
            .accessibilityHidden(true)
    }
}

/// Servilleta pequeña: nombre en Gabarito, puesto y empresa en Onest, dónde y cuándo en Martian Mono.
private struct ConnectionRow: View {
    let conexion: Conexion
    let onRate: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            PersonAvatar(nombre: conexion.otra.nombre, fotoUrl: conexion.otra.fotoUrl)
            VStack(alignment: .leading, spacing: 2) {
                Text(conexion.otra.nombre)
                    .font(.kithDisplay(17, .bold, relativeTo: .headline))
                    .foregroundStyle(Theme.noche)
                Text([conexion.otra.puesto, conexion.otra.empresa].filter { !$0.isEmpty }.joined(separator: " · "))
                    .font(.kithTexto(15)).foregroundStyle(Theme.pizarra)
                Text("\(conexion.donde) · \(Formato.dia(conexion.cuando))")
                    .font(.kithDato(12, .medium, relativeTo: .caption)).foregroundStyle(Theme.pizarra)
                    .lineLimit(1).minimumScaleFactor(0.7)
                ComunidadChip(comunidad: conexion.comunidad, prefijo: "Os conocisteis en").padding(.top, 4)
            }
            Spacer(minLength: 0)
            if conexion.servido == nil {
                Button("Valorar", action: onRate)
                    .font(.kithTexto(15, .semibold))
                    .foregroundStyle(Theme.azul700)
                    .frame(minHeight: Theme.minTouch)
            } else if conexion.servido == true {
                Text("Os sirvió")
                    .font(.kithTexto(14, .semibold))
                    .foregroundStyle(Theme.azul700)
            }
        }
        .padding(14)
        .background(Color.white, in: .rect(cornerRadius: Theme.cardRadius))
        .accessibilityElement(children: .contain)
    }
}
