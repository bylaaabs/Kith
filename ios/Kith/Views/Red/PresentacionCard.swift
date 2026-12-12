import SwiftUI

/// Versión completa para la ficha del encuentro en Mi red: contenido y acciones en la misma tarjeta.
/// No cambia el estado por su cuenta: avisa con `accion` y quien la use actualiza `vista`.
/// En una hoja con botón fijo abajo se usan `PresentacionContenido` y `PresentacionAcciones` por separado.
struct PresentacionCard: View {
    let vista: PresentacionVista
    /// Con `true` el revelado de Bruno corre al aparecer la tarjeta (solo tiene sentido si se acaba de aceptar).
    /// Por defecto la ficha ya sale revelada y quieta; el revelado se lanza solo cuando el estado cambia ante los ojos.
    var revelarAlAparecer = false
    var accion: AccionPresentacion = { _ in true }

    @State private var pedido = false

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            PresentacionContenido(vista: vista, pedido: pedido || vista.pedida, revelarAlAparecer: revelarAlAparecer) { a in
                Task { _ = await accion(a) }
            }
            .kithTarjeta(padding: 20)
            PresentacionAcciones(vista: vista, pedido: $pedido, accion: accion)
        }
    }
}

/// Cabecera de trío, titular y cuerpo según papel y estado. Sin botones.
struct PresentacionContenido: View {
    let vista: PresentacionVista
    /// Bruno ya ha pedido que se lo digan a Ana (local, solo mientras no hay respuesta del servidor).
    var pedido = false
    var revelarAlAparecer = false
    /// La unión de una presentación recién confirmada (la orquesta `PresentacionDetalle`).
    var unir = false
    var contacto = false
    /// Frase de cierre de la unión: sustituye al cuerpo con un fundido.
    var cierreUnion: CierreUnion?
    var accion: (PresentacionAccion) -> Void = { _ in }

    @Environment(\.accessibilityReduceMotion) private var reducirMovimiento
    @State private var revelada = false
    @State private var lanzar = 0
    @State private var exito = 0

    private var estado: PresentacionVista.Estado { vista.estadoVisible }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                CabeceraTrio(vista: vista, revelada: revelada, unir: unir, contacto: contacto)
                Spacer(minLength: 0)
                MenuSeguridad(nombre: vista.otra?.pila) { accion($0) }
            }
            .aparicion(0)
            Text("Presentación de tu red")
                .font(Red.rotulo)
                .foregroundStyle(Theme.azul700)
                .aparicion(1)
            Text(vista.titulo)
                .font(Red.titular)
                .foregroundStyle(Red.texto)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .aparicion(2)
            Group {
                if let cierreUnion {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(cierreUnion.titulo)
                            .font(.kithDisplay(22, .heavy, relativeTo: .title2))
                            .foregroundStyle(Theme.noche)
                        Text(cierreUnion.detalle)
                            .font(.kithTexto(16, .semibold))
                            .foregroundStyle(Theme.pizarra)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityElement(children: .combine)
                } else {
                    cuerpo
                }
            }
                .id(CuerpoId(estado: estado, pedido: pedido, union: cierreUnion != nil, pedida: vista.pedida))
                .transition(reducirMovimiento ? AnyTransition.opacity : AnyTransition(.blurReplace))
                .aparicion(3)
        }
        .animation(.smooth(duration: 0.35), value: estado)
        .animation(.smooth(duration: 0.35), value: pedido)
        .animation(reducirMovimiento ? .easeInOut(duration: 0.2) : .smooth(duration: 0.4), value: cierreUnion)
        .sensoryFeedback(.success, trigger: exito)
        .onAppear {
            guard vista.estaRevelada else { return }
            if revelarAlAparecer { lanzar += 1 } else { revelada = true }
        }
        .onChange(of: vista.estaRevelada) { _, ahora in
            if ahora { lanzar += 1 } else { revelada = false }
        }
        // `.task(id:)` se cancela si la tarjeta desaparece: no queda ningún Task suelto.
        .task(id: lanzar) {
            guard lanzar > 0 else { return }
            try? await Task.sleep(for: .seconds(0.4))
            revelada = true
            // La vibración llega cuando la cara ya está casi nítida (muelle de 0,6 s).
            try? await Task.sleep(for: .seconds(reducirMovimiento ? 0.1 : 0.6))
            exito += 1
        }
    }

    private struct CuerpoId: Hashable {
        let estado: PresentacionVista.Estado
        let pedido: Bool
        let union: Bool
        var pedida = false
    }

    // MARK: Cuerpo por papel y estado

    @ViewBuilder private var cuerpo: some View {
        let otra = vista.otra?.pila ?? "ella"
        switch (vista.papel, estado) {
        case (.presentas, .sugerida):
            VStack(alignment: .leading, spacing: 12) {
                if let aviso = vista.avisoPedida {
                    Label(aviso, systemImage: "hand.wave.fill")
                        .font(.kith(.subheadline, .bold))
                        .foregroundStyle(Theme.azul700)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Red.accentSoft, in: .capsule)
                        .transition(.opacity)
                }
                PorqueBloque(porque: vista.porque)
            }
        case (.presentas, .aceptada):
            cierre("\(otra) ha dicho que sí. Ya se lo hemos contado a \(vista.quien.pila).")
        case (.presentas, _):
            espera("Se lo hemos preguntado a \(otra).\(plazoTexto(" Tiene hasta")) Te avisamos cuando haya respuesta.")

        case (.recibes, .sugerida) where pedido:
            espera("Se lo decimos a \(vista.quien.pila). Si lo ve bien, se lo pregunta a ella.")
        case (.recibes, .sugerida):
            PorqueBloque(porque: vista.porque)
        case (.recibes, .aceptada) where vista.estaRevelada:
            VStack(alignment: .leading, spacing: 16) {
                PorqueBloque(porque: vista.porque)
                Text(vista.conCafe ? "Kith os propone un café a los dos." : "\(vista.quien.pila) os ha presentado.")
                    .font(Red.secundario).foregroundStyle(Red.textoSecundario)
            }
        case (.recibes, _):
            espera("\(vista.quien.pila) se lo está preguntando a ella. Te avisamos cuando haya respuesta.")

        case (.tePresentan, .aceptada):
            cierre(vista.conCafe ? "Hecho. Kith os propone un café a los dos." : "Hecho. Se lo contamos a \(vista.otra?.pila ?? "él").")
        case (.tePresentan, .rechazada):
            cierre("Lo dejamos aquí. Nadie se entera.")
        case (.tePresentan, _):
            PorqueBloque(porque: vista.porque)
        }
    }

    private func plazoTexto(_ prefijo: String) -> String {
        vista.plazo.map { "\(prefijo) \($0)." } ?? ""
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
}

/// Lo que se dice al cerrar la unión de una presentación.
struct CierreUnion: Equatable {
    let titulo: String
    let detalle: String
}
