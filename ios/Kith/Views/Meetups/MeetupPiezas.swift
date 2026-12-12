import SwiftUI
import UIKit

// MARK: - Cuándo: días y horas de los dos

/// Las horas que se pueden proponer, agrupadas por día: una tira de días arriba y las horas de ese día debajo.
/// Vienen del servidor (`Quedada.huecos`: franjas de los dos, 14 días); los días con hueco común llevan un punto.
struct SelectorHora: View {
    let huecos: [HuecoQuedada]
    @Binding var hora: String?
    @State private var dia: Date?

    private var cal: Calendar { .current }

    private var dias: [Date] {
        var vistos: [Date] = []
        for h in huecos {
            guard let d = Formato.fecha(h.hora) else { continue }
            let inicio = cal.startOfDay(for: d)
            if vistos.last != inicio { vistos.append(inicio) }
        }
        return vistos
    }

    private var diaElegido: Date? {
        dia ?? Formato.fecha(hora).map(cal.startOfDay(for:)) ?? dias.first
    }

    private func horasDe(_ d: Date) -> [HuecoQuedada] {
        huecos.filter { Formato.fecha($0.hora).map { cal.isDate($0, inSameDayAs: d) } ?? false }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ScrollViewReader { lector in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(dias, id: \.self) { d in
                            let elegido = diaElegido.map { cal.isDate($0, inSameDayAs: d) } ?? false
                            Button {
                                withAnimation(Movimiento.cambio) { dia = d }
                            } label: {
                                DiaChip(dia: d, selected: elegido, comun: horasDe(d).contains(where: \.comun))
                            }
                            .buttonStyle(.plain)
                            .id(d)
                        }
                    }
                    .padding(.vertical, 6)
                }
                .scrollClipDisabled()
                .onAppear { if let d = diaElegido { lector.scrollTo(d, anchor: .center) } }
            }
            .sensoryFeedback(Haptics.elegir, trigger: dia)

            if let d = diaElegido {
                let horas = horasDe(d)
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                    ForEach(horas, id: \.hora) { h in
                        Button { withAnimation(Movimiento.cambio) { hora = h.hora } } label: {
                            HoraChip(iso: h.hora, selected: hora == h.hora, comun: h.comun, conDia: false)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .id(d)
                .transition(.opacity)
                if horas.contains(where: \.comun) {
                    Label("Os va bien a los dos", systemImage: "circle.fill")
                        .labelStyle(PuntoLabelStyle())
                        .font(.kithTexto(13, .semibold))
                        .foregroundStyle(Theme.textPrimary.opacity(0.88))
                }
            }
        }
    }
}

/// Etiqueta con un punto pequeño delante (la leyenda de "común").
private struct PuntoLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 6) {
            Circle().frame(width: 6, height: 6)
            configuration.title
        }
    }
}

/// Un día de la tira: "Hoy", "Mañana" o "lun" con el número; punto si hay hueco común.
struct DiaChip: View {
    let dia: Date
    let selected: Bool
    let comun: Bool

    var body: some View {
        let es = Locale(identifier: "es_ES")
        let cal = Calendar.current
        let arriba = cal.isDateInToday(dia) ? "Hoy" : cal.isDateInTomorrow(dia) ? "Mañana" : dia.formatted(.dateTime.weekday(.abbreviated).locale(es))
        let forma = RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
        VStack(spacing: 2) {
            Text(arriba.prefix(1).uppercased() + arriba.dropFirst())
                .font(.kithTexto(13, .semibold))
                .foregroundStyle(selected ? Theme.pizarra : Theme.textPrimary.opacity(0.88))
            Text(dia.formatted(.dateTime.day().locale(es)))
                .font(.kithDato(20, .semibold))
                .monospacedDigit()
            Circle()
                .fill(comun ? (selected ? Theme.accent : Theme.textPrimary) : .clear)
                .frame(width: 5, height: 5)
        }
        .lineLimit(1)
        .frame(width: 62, height: 70)
        .foregroundStyle(selected ? Theme.noche : Theme.textPrimary)
        .background { if selected { forma.fill(Color.white) } }
        .modifier(CristalSiNoPieza(activo: !selected, forma: forma))
        .shadow(color: selected ? Theme.noche.opacity(0.22) : .clear, radius: 12, y: 6)
        .animation(Movimiento.cambio, value: selected)
        .contentShape(.rect)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(dia.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(es)) + (comun ? ", os va bien a los dos" : ""))
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Cristal solo en lo no elegido (lo elegido va en blanco).
struct CristalSiNoPieza<S: Shape>: ViewModifier {
    let activo: Bool
    let forma: S

    @ViewBuilder func body(content: Content) -> some View {
        if activo { content.kithGlass(in: forma) } else { content }
    }
}

// MARK: - Ventaja Kith y patrocinado

/// "Ventaja Kith · <oferta>": sobre blanco en hielo con tinta azul; sobre azul, cristal con texto blanco.
struct ChipVentaja: View {
    let oferta: String
    var sobreBlanco = true

    var body: some View {
        Label {
            Text("Ventaja Kith · \(oferta)").lineLimit(2).fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: "gift.fill")
        }
        .font(.kithTexto(13, .semibold))
        .foregroundStyle(sobreBlanco ? Theme.azul700 : Theme.textPrimary)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(sobreBlanco ? Theme.hielo : Color.white.opacity(0.18), in: Capsule())
        .accessibilityElement(children: .combine)
    }
}

/// Marca pequeña "Patrocinado": transparente sobre lo que Kith gana con cada sitio.
struct MarcaPatrocinado: View {
    var sobreBlanco = true

    var body: some View {
        Text("Patrocinado")
            .font(.kithTexto(11, .bold))
            .textCase(.uppercase)
            .foregroundStyle(sobreBlanco ? Theme.pizarra : Theme.textPrimary.opacity(0.88))
            .accessibilityLabel("Sitio patrocinado")
    }
}

extension Local {
    /// "8 min tú · 12 min la otra persona": cada uno ve lo suyo, sin esconderlo tras un máximo.
    /// Solo con minutos de verdad (la zona que mandó cada app); sin ellos, `nil`.
    var minutosDeLosDos: String? {
        switch (minutosA, minutosB) {
        case let (a?, b?): "\(a) min tú · \(b) min la otra persona"
        case let (a?, nil): "\(a) min desde ti"
        default: nil
        }
    }
}

// MARK: - Aviso flotante

/// Aviso que no bloquea: cristal arriba, se va solo. Para lo que cambió mientras tanto o un fallo de red.
struct AvisoFlotante: View {
    let texto: String

    var body: some View {
        Label(texto, systemImage: "arrow.triangle.2.circlepath")
            .font(.kithTexto(15, .semibold))
            .foregroundStyle(Theme.textPrimary)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .kithGlass(in: Capsule())
            .shadow(color: Theme.noche.opacity(0.22), radius: 16, y: 8)
            .padding(.horizontal, Theme.margin)
            .accessibilityAddTraits(.isStaticText)
    }
}

// MARK: - Recordatorio del café

/// Bajo el ticket confirmado: explica el aviso antes de pedir permiso y, si están desactivados, lleva a Ajustes.
struct TarjetaAvisos: View {
    let quedada: Quedada
    @State private var permiso: PermisoAvisos?
    @State private var pidiendo = false
    @Environment(\.scenePhase) private var scenePhase

    private var hayAviso: Bool { Recordatorios.aviso(para: quedada, ahora: .now) != nil }

    var body: some View {
        Group {
            if hayAviso, let permiso {
                switch permiso {
                case .pendiente: tarjeta(
                    titulo: "¿Te avisamos 1 h antes?",
                    texto: "Un aviso en este iPhone con el sitio y la hora. Nada de la otra persona.",
                    boton: "Avisarme", accion: activar)
                case .desactivados: tarjeta(
                    titulo: "Los avisos están desactivados",
                    texto: "Actívalos para que Kith te recuerde el café 1 h antes.",
                    boton: "Activar en Ajustes", accion: abrirAjustes)
                case .activos:
                    Label("Te avisamos 1 h antes", systemImage: "bell.fill")
                        .font(.kithTexto(15, .semibold))
                        .foregroundStyle(Theme.textPrimary.opacity(0.88))
                        .transition(.opacity)
                }
            }
        }
        .animation(Movimiento.cambio, value: permiso)
        .task(id: scenePhase) { if scenePhase == .active { permiso = await PermisoAvisos.actual() } }
    }

    private func tarjeta(titulo: String, texto: String, boton: String, accion: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "bell.badge.fill").font(.kith(.title3)).foregroundStyle(Theme.textPrimary)
                VStack(alignment: .leading, spacing: 4) {
                    Text(titulo).font(.kithTexto(16, .bold))
                    Text(texto).font(.kithTexto(15, .semibold)).foregroundStyle(Theme.textPrimary.opacity(0.88))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Button(action: accion) {
                if pidiendo { ProgressView().tint(Theme.noche) } else { Text(boton) }
            }
            .buttonStyle(BotonBlancoKith())
            .disabled(pidiendo)
        }
        .foregroundStyle(Theme.textPrimary)
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .kithGlass(in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
        .transition(.opacity)
    }

    private func activar() {
        Task {
            pidiendo = true
            await Recordatorios.shared.sincronizar(quedada, pedirPermiso: true)
            permiso = await PermisoAvisos.actual()
            pidiendo = false
        }
    }

    /// Los ajustes de avisos de Kith (el único sitio donde se pueden volver a activar).
    private func abrirAjustes() {
        guard let url = URL(string: UIApplication.openNotificationSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}
