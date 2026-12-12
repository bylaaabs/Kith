import MessageUI
import SwiftUI

/// Ficha de un kith: quién es, cómo os conocisteis, vuestra pregunta, su contacto (si lo dio) y tu valoración.
/// Todo dentro de Kith: LinkedIn en Safari en hoja y el correo en el redactor del sistema.
struct ConexionDetalleView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var conexion: Conexion
    /// La lista viene de la copia guardada: se ve todo, pero valorar espera a la red.
    let sinRed: Bool
    let actualizada: (Conexion) -> Void
    let abrirPresentaciones: () -> Void

    @State private var guardando: Bool?
    @State private var falloValoracion: String?
    @State private var valoradoOK = 0
    @State private var verLinkedIn: EnlaceWeb?
    @State private var escribir = false
    @State private var copiado: String?
    @State private var compartirMio = false

    init(conexion: Conexion, sinRed: Bool, actualizada: @escaping (Conexion) -> Void, abrirPresentaciones: @escaping () -> Void) {
        _conexion = State(initialValue: conexion)
        self.sinRed = sinRed
        self.actualizada = actualizada
        self.abrirPresentaciones = abrirPresentaciones
    }

    private var otra: PersonaRevelada { conexion.otra }
    private var nombrePila: String { otra.nombre.split(separator: " ").first.map(String.init) ?? otra.nombre }
    private var trabajo: String {
        [otra.puesto, otra.empresa].map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }.joined(separator: " · ")
    }
    private var presentaciones: [Presentacion] { app.presentaciones.filter { $0.conexionId == conexion.id } }
    private var contacto: Contacto? { otra.contacto.flatMap { $0.vacio ? nil : $0 } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                cabecera.entradaKith(0)
                comoOsConocisteis.entradaKith(0.05)
                if let pregunta = conexion.pregunta?.trimmingCharacters(in: .whitespacesAndNewlines), !pregunta.isEmpty {
                    tarjeta(titulo: "Vuestra pregunta", icono: "quote.opening") {
                        Text(pregunta)
                            .font(.kithDisplay(20, .bold, relativeTo: .title3))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .entradaKith(0.1)
                }
                tarjetaContacto.entradaKith(0.15)
                tarjetaValoracion.entradaKith(0.2)
                if !presentaciones.isEmpty {
                    Button(action: abrirPresentaciones) {
                        HStack(spacing: 12) {
                            Image("KithRed").resizable().scaledToFit().frame(width: 32, height: 32).accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Presentaciones de este café").font(.kithDisplay(17, .bold, relativeTo: .headline))
                                Text(presentaciones.count == 1 ? "1 persona que encaja" : "\(presentaciones.count) personas que encajan")
                                    .font(.kithTexto(15, .semibold)).foregroundStyle(Theme.blancoSuave)
                            }
                            Spacer(minLength: 0)
                            Image(systemName: "chevron.right").font(.kith(.subheadline, .semibold)).accessibilityHidden(true)
                        }
                        .kithFila(padding: 16)
                        .contentShape(.rect(cornerRadius: Theme.cardRadius, style: .continuous))
                    }
                    .buttonStyle(.softPlain)
                    .entradaKith(0.25)
                }
            }
            .foregroundStyle(.white)
            .padding(.horizontal, Theme.margin)
            .padding(.top, 20)
            .padding(.bottom, 32)
        }
        .scrollIndicators(.hidden)
        .overlay(alignment: .topTrailing) {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.kith(.subheadline, .bold))
                    .foregroundStyle(.white)
                    .frame(width: Theme.minTouch, height: Theme.minTouch)
                    .kithGlass(in: Circle())
            }
            .buttonStyle(.softPlain)
            .accessibilityLabel("Cerrar")
            .padding(.trailing, Theme.margin)
            .padding(.top, 14)
        }
        .sensoryFeedback(.success, trigger: valoradoOK)
        .sensoryFeedback(.warning, trigger: falloValoracion) { _, nuevo in nuevo != nil }
        .sensoryFeedback(.success, trigger: copiado) { _, nuevo in nuevo != nil }
        .sensoryFeedback(Haptics.pulsar, trigger: escribir) { _, abierto in abierto }
        .sheet(item: $verLinkedIn) { enlace in
            NavegadorEnApp(url: enlace.url).ignoresSafeArea()
        }
        .sheet(isPresented: $escribir) {
            if let email = contacto?.email {
                CorreoEnApp(
                    para: email, asunto: "Nuestro café con Kith",
                    cuerpo: "Hola, \(nombrePila):\n\n",
                    terminado: { _ in escribir = false })
                    .ignoresSafeArea()
            }
        }
        .sheet(isPresented: $compartirMio) {
            ContactoKithView()
                .presentationDetents([.large])
                .presentationBackground { FondoKith(fondo: .datos) }
                .presentationCornerRadius(Theme.cardRadius)
                .presentationDragIndicator(.visible)
        }
    }

    // MARK: Piezas

    private var cabecera: some View {
        VStack(alignment: .leading, spacing: 10) {
            PersonAvatar(nombre: otra.nombre, fotoUrl: otra.fotoUrl, size: 88)
                .overlay(Circle().strokeBorder(Color.white.opacity(0.6), lineWidth: 2))
            Text(otra.nombre)
                .font(.kithDisplay(32, .heavy, relativeTo: .largeTitle))
                .accessibilityAddTraits(.isHeader)
                .padding(.trailing, Theme.minTouch)
            if !trabajo.isEmpty {
                Text(trabajo).font(.kithTexto(17, .semibold)).foregroundStyle(Theme.blancoSuave)
            }
            if !otra.ciudad.isEmpty {
                Label(otra.ciudad, systemImage: "mappin.and.ellipse")
                    .font(.kithTexto(15, .semibold)).foregroundStyle(Theme.blancoSuave)
            }
        }
        .padding(.bottom, 4)
    }

    private var comoOsConocisteis: some View {
        tarjeta(titulo: "Cómo os conocisteis", icono: icono(conexion.origen)) {
            VStack(alignment: .leading, spacing: 8) {
                Text("\(conexion.origen.etiqueta) en \(conexion.donde)")
                    .font(.kithDisplay(18, .bold, relativeTo: .headline))
                    .fixedSize(horizontal: false, vertical: true)
                Text(Formato.dia(conexion.cuando))
                    .font(.kithDato(15, .semibold, relativeTo: .subheadline))
                    .foregroundStyle(Theme.blancoSuave)
                if let quien = conexion.presentadaPor?.nombre {
                    Label("Te lo presentó \(quien)", systemImage: "arrow.triangle.branch")
                        .font(.kithTexto(15, .semibold))
                }
                ComunidadChip(comunidad: conexion.comunidad, prefijo: "Vía", sobreAzul: true)
            }
        }
    }

    private var tarjetaContacto: some View {
        tarjeta(titulo: "Seguir en contacto", icono: "person.crop.circle.badge.checkmark") {
            VStack(alignment: .leading, spacing: 10) {
                if let contacto {
                    if let url = contacto.linkedinURL {
                        filaContacto(icono: "link", texto: "LinkedIn", detalle: url.path().replacingOccurrences(of: "/in/", with: ""),
                                     accion: "Ver perfil", hacer: { verLinkedIn = EnlaceWeb(url: url) }, copiar: url.absoluteString)
                    }
                    if let email = contacto.email, !email.isEmpty {
                        filaContacto(icono: "envelope.fill", texto: "Correo", detalle: email,
                                     accion: CorreoEnApp.disponible ? "Escribir" : nil, hacer: { escribir = true }, copiar: email)
                    }
                    if let copiado {
                        Text(copiado)
                            .font(.kithTexto(14, .semibold)).foregroundStyle(Theme.blancoSuave)
                            .transition(.opacity)
                    }
                } else {
                    Text("\(nombrePila) aún no ha compartido cómo contactar. Si compartes el tuyo, lo verá en su ficha.")
                        .font(.kithTexto(15, .semibold)).foregroundStyle(Theme.blancoSuave)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if app.usuario?.contacto?.vacio ?? true {
                    Button("Compartir mi contacto") { compartirMio = true }
                        .buttonStyle(BotonBlancoKith())
                        .padding(.top, 4)
                }
            }
            .animation(.smooth(duration: 0.25), value: copiado)
        }
    }

    private func filaContacto(icono: String, texto: String, detalle: String, accion: String?, hacer: @escaping () -> Void, copiar: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icono).font(.kith(.body, .semibold)).frame(width: 24).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(texto).font(.kithTexto(13, .semibold, relativeTo: .caption)).foregroundStyle(Theme.blancoSuave)
                Text(detalle).font(.kithTexto(16, .semibold)).lineLimit(1).truncationMode(.middle)
            }
            Spacer(minLength: 4)
            Button {
                UIPasteboard.general.string = copiar
                copiado = "\(texto) copiado"
                Task { try? await Task.sleep(for: .seconds(2)); if copiado == "\(texto) copiado" { copiado = nil } }
            } label: {
                Image(systemName: "doc.on.doc")
                    .font(.kith(.subheadline, .semibold))
                    .frame(width: Theme.minTouch, height: Theme.minTouch)
                    .kithGlass(in: Circle())
            }
            .buttonStyle(.softPlain)
            .accessibilityLabel("Copiar \(texto.lowercased())")
            if let accion {
                Button(accion, action: hacer)
                    .font(.kithTexto(15, .semibold))
                    .foregroundStyle(Theme.noche)
                    .padding(.horizontal, 14)
                    .frame(minHeight: Theme.minTouch)
                    .background(Color.white, in: .capsule)
                    .buttonStyle(.softPlain)
            }
        }
        .accessibilityElement(children: .contain)
    }

    private var tarjetaValoracion: some View {
        tarjeta(titulo: "¿Te sirvió el café?", icono: "lock.fill") {
            VStack(alignment: .leading, spacing: 10) {
                Text("Es privado: \(nombrePila) no lo verá. Puedes cambiarlo cuando quieras.")
                    .font(.kithTexto(15, .semibold)).foregroundStyle(Theme.blancoSuave)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 10) {
                    opcion("No tanto", valor: false)
                    opcion("Sí, mucho", valor: true)
                }
                if let falloValoracion {
                    Label(falloValoracion, systemImage: "exclamationmark.circle.fill")
                        .font(.kithTexto(14, .semibold))
                        .transition(.opacity)
                }
            }
            .animation(.smooth(duration: 0.25), value: falloValoracion)
        }
    }

    private func opcion(_ texto: String, valor: Bool) -> some View {
        let elegida = conexion.servido == valor
        return Button { Task { await valorar(valor) } } label: {
            HStack(spacing: 6) {
                if guardando == valor {
                    ProgressView().tint(elegida ? Theme.noche : .white)
                } else if elegida {
                    Image(systemName: "checkmark").font(.kith(.footnote, .bold)).accessibilityHidden(true)
                }
                Text(texto)
            }
            .font(.kith(.headline))
            .foregroundStyle(elegida ? Theme.noche : .white)
            .frame(maxWidth: .infinity, minHeight: Theme.buttonHeight)
            .background(elegida ? Color.white : Color.white.opacity(0.16), in: .capsule)
            .overlay(Capsule().strokeBorder(Color.white.opacity(elegida ? 0 : 0.5), lineWidth: 1))
            .contentShape(.capsule)
        }
        .buttonStyle(.softPlain)
        .disabled(guardando != nil || sinRed)
        .accessibilityAddTraits(elegida ? .isSelected : [])
    }

    private func tarjeta<C: View>(titulo: String, icono: String, @ViewBuilder _ contenido: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(titulo, systemImage: icono)
                .font(.kithTexto(13, .bold, relativeTo: .caption))
                .textCase(.uppercase)
                .foregroundStyle(Theme.blancoSuave)
                .accessibilityAddTraits(.isHeader)
            contenido()
        }
        .kithFila(padding: 18)
    }

    private func icono(_ origen: OrigenConexion) -> String {
        switch origen {
        case .quedada: "cup.and.saucer.fill"
        case .evento: "person.3.fill"
        case .encuentro: "hand.wave.fill"
        case .presentacion: "arrow.triangle.branch"
        }
    }

    // MARK: Acciones

    /// Se guarda de verdad antes de darlo por hecho: si falla, vuelve como estaba y lo dice.
    private func valorar(_ servido: Bool) async {
        guard guardando == nil, conexion.servido != servido else { return }
        guardando = servido
        falloValoracion = nil
        let id = conexion.id
        let r = await app.intentar(reintentos: 1, silencioso: true) { try await $0.valorar(conexion: id, servido: servido) }
        guardando = nil
        if let r {
            withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(duration: 0.35, bounce: 0.25)) { conexion = r }
            valoradoOK += 1
            actualizada(r)
        } else {
            falloValoracion = "No se ha guardado. Prueba otra vez."
        }
    }
}

/// Enlace para abrir en la hoja de Safari.
private struct EnlaceWeb: Identifiable {
    let url: URL
    var id: String { url.absoluteString }
}
