import SwiftUI

// MARK: - Piezas comunes

private struct TituloPaso: View {
    let titulo: String
    var detalle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(titulo)
                .font(.kithDisplay(28, .heavy, relativeTo: .largeTitle))
                .tracking(-0.8)
                .foregroundStyle(Color.white)
                .fixedSize(horizontal: false, vertical: true)
            if let detalle {
                Text(detalle)
                    .font(.kithTexto(17, .semibold, relativeTo: .body))
                    .foregroundStyle(Color.white)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Chip de un toque sobre el azul: velo noche en reposo (blanco a ~4,5:1), blanco lleno con marca al elegirlo.
/// Al elegirlo da un pequeño salto con muelle; la marca dice que está elegido sin depender del color.
private struct ChipAlta: View {
    let texto: String
    let elegido: Bool
    let accion: () -> Void
    @State private var salto = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button {
            accion()
            guard !reduceMotion else { return }
            salto = true
            Task { try? await Task.sleep(for: .milliseconds(140)); salto = false }
        } label: {
            HStack(spacing: 6) {
                if elegido {
                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .bold))
                        .transition(.scale.combined(with: .opacity))
                }
                Text(texto).multilineTextAlignment(.leading)
            }
            .font(.kithTexto(17, .semibold, relativeTo: .body))
            .padding(.horizontal, 16).padding(.vertical, 11)
            .frame(minHeight: Theme.minTouch)
            .foregroundStyle(elegido ? Theme.noche : Color.white)
            .background(elegido ? Color.white : Theme.veloSobreAzul, in: .capsule)
            .modifier(VidrioChip(activo: !elegido))
            .overlay(Capsule().strokeBorder(elegido ? Color.clear : Theme.filoSobreAzul, lineWidth: 1.2))
            .shadow(color: Theme.noche.opacity(elegido ? 0.25 : 0), radius: 10, y: 4)
            .scaleEffect(salto ? 1.08 : 1)
            .animation(.spring(duration: 0.3, bounce: 0.3), value: salto)
            .animation(.smooth(duration: 0.2), value: elegido)
        }
        .buttonStyle(.softPlain)
        .accessibilityAddTraits(elegido ? .isSelected : [])
    }
}

/// En iOS 26 el chip en reposo deja ver las burbujas a través del cristal; antes, solo el velo.
private struct VidrioChip: ViewModifier {
    let activo: Bool
    @Environment(\.accessibilityReduceTransparency) private var solido

    @ViewBuilder func body(content: Content) -> some View {
        if #available(iOS 26.0, *), activo, !solido {
            content.glassEffect(.clear, in: Capsule())
        } else {
            content
        }
    }
}

/// Etiqueta pequeña de una fila de chips, en blanco sobre el azul.
private struct EtiquetaAlta: View {
    let texto: String
    var body: some View {
        Text(texto).font(.kithTexto(14, .bold, relativeTo: .subheadline)).foregroundStyle(Color.white)
    }
}

/// Campo de una línea sobre el azul: velo noche, filo blanco; al enfocar, velo más hondo y filo blanco de 2 pt.
private struct CampoAlta: View {
    let etiqueta: String?
    let placeholder: String
    @Binding var texto: String
    var capitalizacion: TextInputAutocapitalization = .sentences
    /// Se enfoca solo al aparecer (al tocar "Otro" o "+ Concretar").
    var enfocar = false

    @FocusState private var propio: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let etiqueta {
                EtiquetaAlta(texto: etiqueta)
            }
            TextField("", text: $texto, prompt: Text(placeholder).foregroundStyle(Color.white.opacity(0.75)))
                .font(.kithTexto(18, .semibold, relativeTo: .body))
                .foregroundStyle(Color.white)
                .tint(Color.white)
                .textInputAutocapitalization(capitalizacion)
                .submitLabel(.done)
                .focused($propio)
                .padding(.horizontal, 16).frame(minHeight: 52)
                .background(propio ? Theme.veloSobreAzulFoco : Theme.veloSobreAzul, in: .rect(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(propio ? Color.white : Theme.filoSobreAzul, lineWidth: propio ? 2 : 1.2))
                .animation(.smooth(duration: 0.15), value: propio)
        }
        .transition(.opacity.combined(with: .move(edge: .top)))
        .task {
            guard enfocar else { return }
            try? await Task.sleep(for: .milliseconds(250))
            propio = true
        }
    }
}

// MARK: - Pasos

struct PasoNombre: View {
    @Bindable var modelo: AltaModel

    var body: some View {
        TituloPaso(titulo: "¿Cómo te llamas?", detalle: "Es la demo: firmas con tu nombre, sin Apple. Solo lo ve quien te toque.")
        CampoAlta(etiqueta: nil, placeholder: "Tu nombre", texto: $modelo.nombre, capitalizacion: .words, enfocar: true)
    }
}

/// La ciudad va primero (ya viene Madrid); tocar un rol elige y pasa sola a la siguiente pregunta.
struct PasoRol: View {
    @Bindable var modelo: AltaModel
    var listo: () -> Void = {}
    @State private var otroRol = false
    @State private var otraCiudad = false

    var body: some View {
        TituloPaso(titulo: "¿A qué te dedicas?", detalle: "Toca tu rol y seguimos.")
        EtiquetaAlta(texto: "Ciudad")
        FlujoChips {
            ForEach(OpcionesAlta.ciudades, id: \.self) { c in
                ChipAlta(texto: c, elegido: !otraCiudad && modelo.ciudad == c) {
                    otraCiudad = false; modelo.ciudad = c; libre()
                }
            }
            ChipAlta(texto: "Otra", elegido: otraCiudad) { otraCiudad = true; modelo.ciudad = ""; libre() }
        }
        if otraCiudad { CampoAlta(etiqueta: nil, placeholder: "Sevilla", texto: $modelo.ciudad, capitalizacion: .words, enfocar: true) }
        EtiquetaAlta(texto: "Rol")
        FlujoChips {
            ForEach(OpcionesAlta.roles, id: \.self) { r in
                ChipAlta(texto: r, elegido: !otroRol && modelo.rol == r) {
                    otroRol = false; modelo.rol = r; libre()
                    if !modelo.ciudadLimpia.isEmpty { listo() }
                }
            }
            ChipAlta(texto: "Otro", elegido: otroRol) { otroRol = true; modelo.rol = ""; libre() }
        }
        .onAppear {
            // Un rol o una ciudad que no están en los chips (perfil importado o borrador) abren su campo.
            otroRol = !modelo.rolLimpio.isEmpty && !OpcionesAlta.roles.contains(modelo.rol)
            otraCiudad = !modelo.ciudadLimpia.isEmpty && !OpcionesAlta.ciudades.contains(modelo.ciudad)
            libre()
        }
        if otroRol { CampoAlta(etiqueta: nil, placeholder: "Product manager en una startup", texto: $modelo.rol, enfocar: true) }
    }

    private func libre() { modelo.escribiendoLibre = otroRol || otraCiudad }
}

/// Busca y ofrece: chips de un toque; "+ Concretar" abre una línea opcional que concreta.
struct PasoOpciones: View {
    @Bindable var modelo: AltaModel
    let paso: AltaModel.Paso
    /// Cada toque de chip: la vista de alta cuenta un momento y pasa sola si no hay más toques.
    var tocado: () -> Void = {}
    var escribiendo: () -> Void = {}

    @State private var otro = false
    @State private var concretar = false
    private var esBusca: Bool { paso == .busca }
    private var mostrarOtro: Bool { otro || !modelo.buscaOtro.isEmpty }
    private var detalle: Binding<String> { esBusca ? $modelo.buscaDetalle : $modelo.ofreceDetalle }
    private var mostrarDetalle: Bool { concretar || !detalle.wrappedValue.isEmpty }
    private var opciones: [OpcionAlta] { esBusca ? OpcionesAlta.busca : OpcionesAlta.ofrece }
    private var elegidas: [OpcionAlta] { esBusca ? modelo.buscaElegidas : modelo.ofreceElegidas }

    var body: some View {
        TituloPaso(
            titulo: esBusca ? "¿Qué buscas ahora?" : "¿En qué te piden consejo?",
            detalle: esBusca ? "Hasta 3. Seguimos solos." : "Hasta 3. Es lo que aportas en la mesa.")
        FlujoChips {
            ForEach(opciones) { o in
                ChipAlta(texto: o.texto, elegido: elegidas.contains(o)) { modelo.alternar(o, en: paso); tocado() }
            }
            if esBusca {
                ChipAlta(texto: "Otro", elegido: mostrarOtro) {
                    withAnimation(.smooth(duration: 0.25)) {
                        if mostrarOtro { otro = false; modelo.buscaOtro = "" } else { otro = true; escribiendo() }
                    }
                    libre()
                }
            }
            ChipAlta(texto: "+ Concretar", elegido: mostrarDetalle) {
                withAnimation(.smooth(duration: 0.25)) {
                    if mostrarDetalle, detalle.wrappedValue.isEmpty { concretar = false } else { concretar = true; escribiendo() }
                }
                libre()
            }
        }
        .onAppear { libre() }
        if esBusca && mostrarOtro {
            CampoAlta(etiqueta: "Otra cosa, en 10 palabras como mucho", placeholder: "socios para abrir una cafetería", texto: $modelo.buscaOtro, enfocar: otro)
                .onChange(of: modelo.buscaOtro) { viejo, nuevo in
                    // Pasada la décima palabra no se escribe más (recortar pegaba las letras nuevas a la última).
                    guard AltaModel.palabras(nuevo) > AltaModel.maxPalabrasOtro else { return }
                    modelo.buscaOtro = AltaModel.palabras(viejo) <= AltaModel.maxPalabrasOtro ? viejo : AltaModel.recortarPalabras(nuevo)
                }
        }
        if mostrarDetalle {
            CampoAlta(
                etiqueta: "¿En qué? (opcional)",
                placeholder: elegidas.first?.ejemplo ?? (esBusca ? "en fintech B2B" : "B2B para sanidad"),
                texto: detalle, enfocar: concretar)
        }
    }

    private func libre() { modelo.escribiendoLibre = mostrarOtro || mostrarDetalle }
}

/// Solo sale si algún chip de busca necesita área ("un mentor en…"): va en su propia pantalla.
struct PasoArea: View {
    @Bindable var modelo: AltaModel
    var listo: () -> Void = {}
    @State private var otraArea = false

    var body: some View {
        TituloPaso(titulo: "¿De qué área?", detalle: "Así el café es con alguien de tu terreno.")
        FlujoChips {
            ForEach(OpcionesAlta.areas, id: \.texto) { a in
                ChipAlta(texto: a.texto, elegido: !otraArea && modelo.buscaArea == a.frase) {
                    otraArea = false; modelo.escribiendoLibre = false; modelo.buscaArea = a.frase; listo()
                }
            }
            ChipAlta(texto: "Otra", elegido: otraArea) { otraArea = true; modelo.escribiendoLibre = true; modelo.buscaArea = "" }
        }
        .onAppear {
            otraArea = !modelo.areaLimpia.isEmpty && !OpcionesAlta.areas.contains { $0.frase == modelo.buscaArea }
            modelo.escribiendoLibre = otraArea
        }
        if otraArea { CampoAlta(etiqueta: nil, placeholder: "Climate tech", texto: $modelo.buscaArea, enfocar: true) }
    }
}

struct PasoRegla: View {
    @Bindable var modelo: AltaModel
    var listo: () -> Void = {}
    /// "Prefiero no decirlo" elegido en esta visita (sin regla no hay nada que marcar en el modelo).
    @State private var nada = false

    var body: some View {
        TituloPaso(titulo: "Si te escribe alguien que no conoces, ¿qué te gusta?", detalle: "Toca una.")
        FlujoChips {
            ForEach(OpcionesAlta.regla, id: \.self) { r in
                ChipAlta(texto: r, elegido: !nada && modelo.reglaElegidas.contains(r)) { nada = false; modelo.reglaElegidas = [r]; listo() }
            }
            ChipAlta(texto: "Prefiero no decirlo", elegido: nada) { nada = true; modelo.reglaElegidas = []; listo() }
        }
    }
}

/// Última pantalla: tu carta se escribe delante de ti, renglón a renglón, y el sello cae al final.
/// Sin sesión salen entonces los botones de firmar; con sesión la carta sale sola (lo decide `AltaView` con `onLista`).
struct PasoCarta: View {
    @Bindable var modelo: AltaModel
    var tieneSesion = false
    var onLista: () -> Void = {}
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @State private var visibles = 0
    @State private var sello = 0.0
    @State private var golpeSello = 0
    @State private var avisada = false

    private var filas: Int { modelo.resumenRegla == nil ? 3 : 4 }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            TituloPaso(
                titulo: "Tu carta, lista.",
                detalle: tieneSesion ? "Sale ahora hacia quien puede ayudarte." : "Fírmala y sale hacia quien puede ayudarte.")
            ResumenCarta(modelo: modelo, escribiendo: true, visibles: visibles, sello: sello)
                .contentShape(.rect)
                .onTapGesture { completar() }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .sensoryFeedback(Haptics.golpeSuave, trigger: visibles) { a, b in b > a }
        .sensoryFeedback(Haptics.golpeMedio, trigger: golpeSello)
        .task { await escribir() }
    }

    /// Un renglón cada 160 ms con un golpe suave; el sello cae el último con un golpe medio.
    private func escribir() async {
        if reduceMotion || voiceOver {
            withAnimation(.easeOut(duration: 0.2)) { visibles = filas; sello = 1 }
            golpeSello += 1
            AccessibilityNotification.Announcement("Tu carta: \(resumen)").post()
            avisar()
            return
        }
        for i in 0..<filas {
            try? await Task.sleep(for: .milliseconds(160))
            guard !Task.isCancelled, !avisada else { return }
            withAnimation(.spring(duration: 0.5, bounce: 0.12)) { visibles = max(visibles, i + 1) }
        }
        try? await Task.sleep(for: .milliseconds(180))
        guard !Task.isCancelled, !avisada else { return }
        withAnimation(.spring(duration: 0.35, bounce: 0.3)) { sello = 1 }
        golpeSello += 1
        try? await Task.sleep(for: .milliseconds(320))
        guard !Task.isCancelled else { return }
        avisar()
    }

    /// Un toque en la carta la termina de golpe.
    private func completar() {
        guard !avisada else { return }
        withAnimation(.spring(duration: 0.35, bounce: 0.2)) { visibles = filas; sello = 1 }
        golpeSello += 1
        avisar()
    }

    private func avisar() {
        guard !avisada else { return }
        avisada = true
        onLista()
    }

    private var resumen: String {
        var partes = ["Soy \(modelo.rolLimpio) en \(modelo.ciudadLimpia)", "Busco \(modelo.resumenBusca)", "Me piden consejo en \(modelo.resumenOfrece)"]
        if let r = modelo.resumenRegla { partes.append("Si me escribe alguien: \(r)") }
        return partes.joined(separator: ". ")
    }
}

/// La carta: un solo papel blanco con tus respuestas. La misma pieza en el alta y dentro del sobre al enviarla.
struct ResumenCarta: View {
    let modelo: AltaModel
    var compacta = false
    /// En el alta: cabecera "Para:" y sello que cae al final.
    var escribiendo = false
    /// Renglones visibles (se escriben uno a uno).
    var visibles = Int.max
    /// 0 = sello aún en el aire, 1 = posado.
    var sello = 1.0

    var body: some View {
        VStack(alignment: .leading, spacing: compacta ? 8 : 12) {
            if !compacta {
                Text("Para: alguien que puede ayudarte")
                    .font(.kithTexto(15, .semibold, relativeTo: .subheadline))
                    .foregroundStyle(Theme.pizarra)
                filete
            }
            ForEach(Array(filasCarta.enumerated()), id: \.offset) { i, f in
                if i > 0 { filete.opacity(i < visibles ? 1 : 0) }
                fila(f.etiqueta, f.valor)
                    .opacity(i < visibles ? 1 : 0)
                    .offset(y: i < visibles ? 0 : 8)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, compacta ? 0 : 30)
        .padding(compacta ? 16 : 22)
        .background(Color.white, in: .rect(cornerRadius: Theme.papelRadio, style: .continuous))
        .overlay(alignment: .bottomTrailing) {
            if !compacta {
                PosoView(size: 44)
                    .rotationEffect(.degrees(-8))
                    .scaleEffect(1.3 - 0.3 * sello)
                    .opacity(sello)
                    .offset(x: -14, y: -14)
            }
        }
        .shadow(color: Theme.noche.opacity(compacta ? 0.10 : 0.18), radius: compacta ? 10 : 24, y: compacta ? 4 : 12)
        .accessibilityElement(children: .combine)
    }

    private var filasCarta: [(etiqueta: String, valor: String)] {
        var f: [(String, String)] = [
            ("Soy", "\(modelo.rolLimpio) en \(modelo.ciudadLimpia)"),
            ("Busco", modelo.resumenBusca),
            ("Me piden consejo en", modelo.resumenOfrece),
        ]
        if let r = modelo.resumenRegla { f.append(("Si me escribe alguien", r)) }
        return f
    }

    private var filete: some View {
        Rectangle().fill(Theme.lineaClara).frame(height: 1)
    }

    private func fila(_ etiqueta: String, _ valor: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(etiqueta).font(.kithDato(12, .semibold, relativeTo: .caption)).foregroundStyle(Theme.pizarra)
            Text(valor).font(.kithDisplay(compacta ? 16 : 19, .bold, relativeTo: .headline)).foregroundStyle(Theme.noche)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
