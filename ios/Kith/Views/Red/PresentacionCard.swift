import SwiftUI

/// Versión completa: la ficha del encuentro en Mi red. Sirve a los tres papeles y a los cuatro estados.
/// No cambia el estado por su cuenta: avisa con `accion` y quien la use actualiza `vista`.
struct PresentacionCard: View {
    let vista: PresentacionVista
    /// Con `false` la ficha de Carla ya aparece revelada, sin animación (para listas o previews estáticas).
    var revelarAlAparecer = true
    var accion: (PresentacionAccion) -> Void = { _ in }

    @Environment(\.accessibilityReduceMotion) private var reducirMovimiento
    @State private var revelada = false
    @State private var sello = 0
    @State private var seleccion = 0
    @State private var exito = 0

    private var estado: PresentacionVista.Estado { vista.estadoVisible }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            cabecera.aparicion(0)
            Text("Presentación de tu red")
                .font(Red.rotulo)
                .foregroundStyle(Red.accion)
                .aparicion(1)
            Text(vista.titulo)
                .font(Red.titular)
                .foregroundStyle(Red.texto)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .aparicion(2)
            cuerpo
                .id(estado)
                .transition(reducirMovimiento ? AnyTransition.opacity : AnyTransition(.blurReplace))
                .aparicion(3)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Red.tarjeta, in: .rect(cornerRadius: Theme.cardRadius))
        .animation(.smooth(duration: 0.35), value: estado)
        .sensoryFeedback(.impact(weight: .medium), trigger: sello)
        .sensoryFeedback(.selection, trigger: seleccion)
        .sensoryFeedback(.success, trigger: exito)
        .onAppear(perform: prepararRevelado)
        .onChange(of: vista.estaRevelada) { _, ahora in
            if ahora { lanzarRevelado(retraso: 0.35) } else { revelada = false }
        }
    }

    // MARK: Cabecera

    private var cabecera: some View {
        HStack(alignment: .top) {
            avatar
            Spacer()
            if vista.papel == .presentas || vista.estaRevelada {
                MenuSeguridad { accion($0) }
            }
        }
    }

    @ViewBuilder private var avatar: some View {
        switch vista.papel {
        case .presentas:
            if let otra = vista.otra {
                VStack(alignment: .leading, spacing: 8) {
                    AvatarPresentacion(persona: otra, size: 64)
                    Text(otra.nombre).font(Red.rotulo).foregroundStyle(Red.textoSecundario)
                }
                .accessibilityElement(children: .combine)
            }
        case .recibes:
            avatarRevelable
        case .tePresentan:
            SiluetaCiega(size: 64, etiqueta: "\(vista.otra?.nombre ?? "La otra persona"), a ciegas hasta el café")
        }
    }

    /// Bruno: silueta que se desenfoca y deja paso a Carla (borroso a nítido, con muelle).
    private var avatarRevelable: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                SiluetaCiega(size: 64, etiqueta: "Persona a ciegas")
                    .opacity(revelada ? 0 : 1)
                if let otra = vista.otra, vista.estaRevelada {
                    AvatarPresentacion(persona: otra, size: 64)
                        .blur(radius: revelada || reducirMovimiento ? 0 : 24)
                        .scaleEffect(revelada || reducirMovimiento ? 1 : 0.6)
                        .opacity(revelada ? 1 : 0)
                }
            }
            .animation(animacionRevelado, value: revelada)
            if let otra = vista.otra, vista.estaRevelada {
                VStack(alignment: .leading, spacing: 2) {
                    Text(otra.nombre).font(Red.cuerpo.weight(.semibold)).foregroundStyle(Red.texto)
                    if let puesto = otra.puesto {
                        Text(puesto).font(Red.secundario).foregroundStyle(Red.textoSecundario)
                    }
                }
                .opacity(revelada ? 1 : 0)
                .offset(y: revelada || reducirMovimiento ? 0 : 12)
                .animation(reducirMovimiento ? .easeIn(duration: 0.3) : .smooth(duration: 0.5).delay(0.75), value: revelada)
                .accessibilityElement(children: .combine)
            }
        }
    }

    private var animacionRevelado: Animation {
        reducirMovimiento ? .easeIn(duration: 0.3) : .spring(duration: 0.9, bounce: 0.3).delay(0.1)
    }

    // MARK: Cuerpo por papel y estado

    @ViewBuilder private var cuerpo: some View {
        switch (vista.papel, estado) {
        case (.presentas, .sugerida):
            porqueYPie(pie: "Solo se lo diremos si también quiere") {
                Button("Presentar") { sello += 1; accion(.presentar) }.buttonStyle(.kithPrimary)
                Button("Proponer un café entre los dos") { sello += 1; accion(.proponerCafe) }.buttonStyle(.kithSecondary)
            }
        case (.presentas, .aceptada):
            cierre("Carla ha dicho que sí. Ya se lo hemos contado a \(vista.quien.nombre).")
        case (.presentas, _):
            espera("Se lo hemos preguntado a \(vista.otra?.nombre ?? "ella"). Te avisamos cuando haya respuesta.")

        case (.recibes, .sugerida):
            porqueYPie(pie: "Solo se lo diremos si también quiere") {
                Button("Pedírselo a \(vista.quien.nombre)") { sello += 1; accion(.pedirleAAna) }.buttonStyle(.kithPrimary)
            }
        case (.recibes, .aceptada) where vista.estaRevelada:
            VStack(alignment: .leading, spacing: 16) {
                PorqueBloque(porque: vista.porque)
                Text("Kith os propone un café a los dos.")
                    .font(Red.secundario).foregroundStyle(Red.textoSecundario)
            }
        case (.recibes, _):
            espera("\(vista.quien.nombre) se lo está pensando. Te avisamos cuando haya respuesta.")

        case (.tePresentan, .aceptada):
            cierre("Hecho. Kith os propone un café a los dos.")
        case (.tePresentan, .rechazada):
            cierre("Lo dejamos aquí. Nadie se entera.")
        case (.tePresentan, _):
            porqueYPie(pie: "Sin tu sí no se comparte nada") {
                Button("Aceptar") { sello += 1; accion(.aceptar) }.buttonStyle(.kithPrimary)
                Button("Pasar") { seleccion += 1; accion(.pasar) }
                    .font(.headline)
                    .foregroundStyle(Red.textoSecundario)
                    .frame(maxWidth: .infinity, minHeight: Theme.minTouch)
            }
        }
    }

    private func porqueYPie<Botones: View>(pie: String, @ViewBuilder botones: () -> Botones) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            PorqueBloque(porque: vista.porque)
            VStack(spacing: 8) { botones() }.padding(.top, 8)
            Text(pie)
                .font(Red.rotulo)
                .foregroundStyle(Red.textoTerciario)
                .frame(maxWidth: .infinity)
        }
    }

    private func espera(_ texto: String) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            PorqueBloque(porque: vista.porque)
            HStack(spacing: 16) {
                PuntosEnEspera()
                Text(texto).font(Red.secundario).foregroundStyle(Red.textoSecundario)
            }
            .accessibilityElement(children: .combine)
        }
    }

    private func cierre(_ texto: String) -> some View {
        Text(texto)
            .font(Red.cuerpo)
            .foregroundStyle(Red.texto)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Revelado

    private func prepararRevelado() {
        guard vista.estaRevelada else { return }
        if revelarAlAparecer { lanzarRevelado(retraso: 0.5) } else { revelada = true }
    }

    private func lanzarRevelado(retraso: Double) {
        Task {
            try? await Task.sleep(for: .seconds(retraso))
            revelada = true
            exito += 1
        }
    }
}
