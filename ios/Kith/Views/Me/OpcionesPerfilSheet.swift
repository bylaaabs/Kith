import SwiftUI

/// Lo que se abre desde la hoja de opciones de Yo. La hoja se cierra y Yo abre el destino.
enum OpcionPerfil: Hashable {
    case repaso, disponibilidad, ajustes, servidor, demo, galeria
}

/// Hoja de opciones del perfil (el botón «…» de Yo): azul de Kith, blanco encima y filas de cristal.
/// Lo que cierra o borra la cuenta va aparte, abajo, y siempre pide confirmación.
struct OpcionesPerfilSheet: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    let elegir: (OpcionPerfil) -> Void

    @State private var confirmarSalida = false
    @State private var confirmarBorrado = false
    @State private var borrando = false
    @State private var fallo: String?
    @State private var toques = 0

    private var hayDemo: Bool { app.atajosDemo || app.servidorDemo || app.usuario?.demoEquipo == true }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                cabecera
                if app.usuario != nil {
                    grupo("Tu semana") {
                        fila("Repaso semanal", "¿Sigue valiendo lo que buscas?", "arrow.triangle.2.circlepath") { ir(.repaso) }
                        fila("Disponibilidad", app.usuario.map { Franjas.resumen($0.disponibilidad ?? []) } ?? "", "calendar") { ir(.disponibilidad) }
                    }
                }
                grupo("App") {
                    fila("Ajustes", "Cuenta, permisos y herramientas", "gearshape") { ir(.ajustes) }
                    fila("Servidor", URL(string: app.serverURL)?.host() ?? app.serverURL, "antenna.radiowaves.left.and.right") { ir(.servidor) }
                    if hayDemo {
                        fila("Demo", "Emparejar, simular y probar", "play.circle") { ir(.demo) }
                    }
                    fila("Ver todas las pantallas", "Galería con datos de muestra", "square.grid.2x2") { ir(.galeria) }
                }
                grupo("Cuenta") {
                    fila("Cerrar sesión", "Tus kith y quedadas siguen guardados", "rectangle.portrait.and.arrow.right",
                         destructiva: true) { toques += 1; confirmarSalida = true }
                    if app.usuario != nil {
                        fila(borrando ? "Eliminando…" : "Eliminar cuenta", "Se borra todo. No se puede deshacer", "trash",
                             destructiva: true, cargando: borrando) { toques += 1; confirmarBorrado = true }
                            .disabled(borrando)
                    }
                }
                if let fallo {
                    Text(fallo)
                        .font(.kithTexto(15, .semibold))
                        .foregroundStyle(Theme.blancoSuave)
                        .padding(.horizontal, 4)
                }
            }
            .foregroundStyle(.white)
            .padding(.horizontal, Theme.margin)
            .padding(.top, 28)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(Theme.cardRadius)
        .presentationBackground { FondoAzulHoja() }
        .sensoryFeedback(Haptics.elegir, trigger: toques)
        .sensoryFeedback(.error, trigger: fallo) { _, ahora in ahora != nil }
        .confirmationDialog("¿Cerrar sesión?", isPresented: $confirmarSalida, titleVisibility: .visible) {
            Button("Cerrar sesión", role: .destructive) {
                Haptics.confirmarAhora()
                dismiss()
                app.cerrarSesion()
            }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Tus kith, tus quedadas y lo que buscas siguen guardados. Vuelve a entrar cuando quieras.")
        }
        .confirmationDialog("¿Eliminar tu cuenta?", isPresented: $confirmarBorrado, titleVisibility: .visible) {
            Button("Eliminar cuenta", role: .destructive) { Task { await borrar() } }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Se borran tu carta, tus propuestas, tus quedadas y tus kith. No se puede deshacer.")
        }
    }

    private var cabecera: some View {
        HStack(spacing: 14) {
            AvatarYo(usuario: app.usuario, size: 52)
            VStack(alignment: .leading, spacing: 2) {
                Text(app.usuario?.nombre ?? "Tu perfil")
                    .font(.kithDisplay(24, .heavy, relativeTo: .title2))
                    .accessibilityAddTraits(.isHeader)
                if let id = app.usuario?.id {
                    Text("Tu id: \(id)")
                        .font(.kithTexto(14, .semibold, relativeTo: .footnote))
                        .foregroundStyle(Theme.blancoSuave)
                        .textSelection(.enabled)
                }
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }

    private func grupo<Filas: View>(_ titulo: LocalizedStringKey, @ViewBuilder filas: () -> Filas) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titulo)
                .font(.kithTexto(14, .bold, relativeTo: .footnote))
                .textCase(.uppercase)
                .tracking(0.6)
                .foregroundStyle(Theme.blancoSuave)
                .padding(.leading, 6)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: 8) { filas() }
        }
    }

    private func fila(_ titulo: LocalizedStringKey, _ detalle: String, _ simbolo: String, destructiva: Bool = false,
                      cargando: Bool = false, accion: @escaping () -> Void) -> some View {
        Button(action: accion) {
            HStack(spacing: 14) {
                Image(systemName: simbolo)
                    .font(.kith(.body, .semibold))
                    .foregroundStyle(destructiva ? Theme.error : .white)
                    .frame(width: 36, height: 36)
                    .background(destructiva ? Color.white : Color.white.opacity(0.16), in: .circle)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(titulo).font(.kith(.headline))
                    if !detalle.isEmpty {
                        Text(detalle)
                            .font(.kithTexto(14, .semibold, relativeTo: .footnote))
                            .foregroundStyle(Theme.blancoSuave)
                            .lineLimit(2)
                    }
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                if cargando {
                    ProgressView().tint(.white)
                } else if !destructiva {
                    Image(systemName: "chevron.right")
                        .font(.kith(.footnote, .bold))
                        .foregroundStyle(Theme.blancoSuave)
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
            .contentShape(.rect(cornerRadius: 22, style: .continuous))
            .cristalInteractivo(in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.softPlain)
    }

    private func ir(_ opcion: OpcionPerfil) {
        toques += 1
        elegir(opcion)
        dismiss()
    }

    private func borrar() async {
        borrando = true
        defer { borrando = false }
        fallo = nil
        if await app.eliminarCuenta() {
            Haptics.confirmarAhora()
            dismiss()
        } else {
            fallo = app.ultimoError ?? "No se ha podido eliminar. Prueba otra vez."
        }
    }
}

/// Fondo de las hojas de Yo: el azul de Kith con su textura.
struct FondoAzulHoja: View {
    var body: some View {
        ZStack {
            Theme.azul700
            FondoKith(fondo: .datos)
        }
        .ignoresSafeArea()
    }
}

extension View {
    /// Cristal líquido que responde al toque en iOS 26; material blanco antes; sólido con «Reducir transparencia».
    func cristalInteractivo<S: Shape>(in forma: S) -> some View {
        modifier(CristalInteractivo(forma: forma))
    }
}

private struct CristalInteractivo<S: Shape>: ViewModifier {
    let forma: S
    @Environment(\.accessibilityReduceTransparency) private var solido

    @ViewBuilder func body(content: Content) -> some View {
        if solido {
            content.background(Theme.azul700, in: forma)
        } else if #available(iOS 26.0, *) {
            content
                .background(Color.white.opacity(0.06), in: forma)
                .glassEffect(.regular.interactive(), in: forma)
        } else {
            content
                .background(Color.white.opacity(0.10), in: forma)
                .background(.ultraThinMaterial, in: forma)
                .overlay { forma.stroke(Color.white.opacity(0.28), lineWidth: 1) }
        }
    }
}

/// Tu cara en Yo: la foto si la hay; si no, un círculo de cristal blanco con el símbolo de Kith (nunca un círculo negro).
struct AvatarYo: View {
    let usuario: Usuario?
    var size: CGFloat = 92

    var body: some View {
        Group {
            if let foto = usuario?.fotoUrl, let url = URL(string: foto) {
                AsyncImage(url: url) { $0.resizable().scaledToFill() } placeholder: { simbolo }
                    .frame(width: size, height: size)
                    .clipShape(.circle)
            } else {
                simbolo
            }
        }
        .accessibilityHidden(true)
    }

    private var simbolo: some View {
        Image("SimboloCristal")
            .resizable()
            .scaledToFit()
            .padding(size * 0.2)
            .frame(width: size, height: size)
            .background(Color.white.opacity(0.22), in: .circle)
            .kithGlass(in: Circle())
            .overlay { Circle().strokeBorder(Color.white.opacity(0.6), lineWidth: 1) }
    }
}
