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
                    .font(.kithTexto(16, .semibold, relativeTo: .callout))
                    .foregroundStyle(Color.white.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Chip de un toque sobre el azul: cristal blanco en reposo, blanco lleno con texto noche al elegirlo.
/// Mide lo mismo en los dos estados; al elegirlo da un pequeño salto con muelle.
private struct ChipAlta: View {
    let texto: String
    let elegido: Bool
    let accion: () -> Void
    @State private var salto = false

    var body: some View {
        Button {
            accion()
            salto = true
            Task { try? await Task.sleep(for: .milliseconds(140)); salto = false }
        } label: {
            Text(texto).multilineTextAlignment(.leading)
                .font(.kithTexto(16, .semibold, relativeTo: .callout))
                .padding(.horizontal, 16).padding(.vertical, 11)
                .frame(minHeight: Theme.minTouch)
                .foregroundStyle(elegido ? Theme.noche : Color.white)
                .background(elegido ? Color.white : Color.white.opacity(0.16), in: .capsule)
                .overlay(Capsule().strokeBorder(Color.white.opacity(elegido ? 0 : 0.45), lineWidth: 1.2))
                .shadow(color: Theme.noche.opacity(elegido ? 0.25 : 0), radius: 10, y: 4)
                .scaleEffect(salto ? 1.08 : 1)
                .animation(.spring(duration: 0.3, bounce: 0.5), value: salto)
                .animation(.smooth(duration: 0.2), value: elegido)
        }
        .buttonStyle(.softPlain)
        .accessibilityAddTraits(elegido ? .isSelected : [])
    }
}

/// Casilla de la rejilla de "¿Qué buscas?": mismo ancho y alto en todas, texto a la izquierda y marca al elegirla.
private struct CasillaAlta: View {
    let texto: String
    let elegido: Bool
    var alto: CGFloat = 64
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            HStack(alignment: .center, spacing: 8) {
                Text(texto)
                    .font(.kithTexto(15, .semibold, relativeTo: .callout))
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: elegido ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(elegido ? Theme.azul : Color.white.opacity(0.55))
            }
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: alto)
            .foregroundStyle(elegido ? Theme.noche : Color.white)
            .background(elegido ? Color.white : Color.white.opacity(0.16), in: .rect(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color.white.opacity(elegido ? 0 : 0.45), lineWidth: 1.2))
            .shadow(color: Theme.noche.opacity(elegido ? 0.22 : 0), radius: 10, y: 4)
            .animation(.smooth(duration: 0.2), value: elegido)
        }
        .buttonStyle(.softPlain)
        .accessibilityAddTraits(elegido ? .isSelected : [])
    }
}

/// Etiqueta pequeña de una fila de chips, en blanco sobre el azul.
private struct EtiquetaAlta: View {
    let texto: String
    var body: some View {
        Text(texto).font(.kithTexto(14, .bold, relativeTo: .subheadline)).foregroundStyle(Color.white.opacity(0.8))
    }
}

/// Campo de una línea sobre blanco: borde 3,37:1, noche al enfocar.
private struct CampoAlta: View {
    let etiqueta: String?
    let placeholder: String
    @Binding var texto: String
    var capitalizacion: TextInputAutocapitalization = .sentences
    var teclado: UIKeyboardType = .default
    var contenido: UITextContentType?

    @FocusState private var propio: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let etiqueta {
                EtiquetaAlta(texto: etiqueta)
            }
            TextField("", text: $texto, prompt: Text(placeholder).foregroundStyle(Color.white.opacity(0.6)))
                .font(.kithTexto(18, .semibold, relativeTo: .body))
                .foregroundStyle(Color.white)
                .tint(Color.white)
                .textInputAutocapitalization(capitalizacion)
                .keyboardType(teclado)
                .textContentType(contenido)
                .autocorrectionDisabled(teclado == .emailAddress)
                .submitLabel(.done)
                .focused($propio)
                .padding(.horizontal, 16).frame(minHeight: 52)
                .background(Color.white.opacity(propio ? 0.24 : 0.16), in: .rect(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color.white.opacity(propio ? 1 : 0.45), lineWidth: propio ? 2 : 1.2))
                .animation(.smooth(duration: 0.15), value: propio)
        }
    }
}

// MARK: - Pasos

struct PasoNombre: View {
    @Bindable var modelo: AltaModel

    var body: some View {
        TituloPaso(titulo: "¿Cómo te llamas?", detalle: "Tu nombre firma la carta. El correo es para avisarte de tu café; no se lo enseñamos a nadie.")
        CampoAlta(etiqueta: "Nombre", placeholder: "Tu nombre", texto: $modelo.nombre, capitalizacion: .words, contenido: .name)
        CampoAlta(etiqueta: "Correo", placeholder: "tu@correo.com", texto: $modelo.email, capitalizacion: .never, teclado: .emailAddress, contenido: .emailAddress)
    }
}

/// La ciudad va primero (ya viene Madrid); el rol se elige y se confirma con el botón.
struct PasoRol: View {
    @Bindable var modelo: AltaModel
    @State private var otroRol = false
    @State private var otraCiudad = false

    var body: some View {
        TituloPaso(titulo: "¿A qué te dedicas?", detalle: "Elige tu ciudad y tu rol.")
            .onAppear {
                // Al volver o al recuperar el borrador, lo escrito a mano ("CTO", "Sevilla") sigue a la vista.
                otroRol = !modelo.rolLimpio.isEmpty && !OpcionesAlta.roles.contains(modelo.rol)
                otraCiudad = !modelo.ciudadLimpia.isEmpty && !OpcionesAlta.ciudades.contains(modelo.ciudad)
            }
        EtiquetaAlta(texto: "Ciudad")
        FlujoChips {
            ForEach(OpcionesAlta.ciudades, id: \.self) { c in
                ChipAlta(texto: c, elegido: !otraCiudad && modelo.ciudad == c) { otraCiudad = false; modelo.ciudad = c }
            }
            ChipAlta(texto: "Otra", elegido: otraCiudad) { otraCiudad = true; modelo.ciudad = "" }
        }
        if otraCiudad { CampoAlta(etiqueta: nil, placeholder: "Sevilla", texto: $modelo.ciudad, capitalizacion: .words) }
        EtiquetaAlta(texto: "Rol")
        FlujoChips {
            ForEach(OpcionesAlta.roles, id: \.self) { r in
                ChipAlta(texto: r, elegido: !otroRol && modelo.rol == r) { otroRol = false; modelo.rol = r }
            }
            ChipAlta(texto: "Otro", elegido: otroRol) { otroRol = true; modelo.rol = "" }
        }
        if otroRol { CampoAlta(etiqueta: nil, placeholder: "Product manager en una startup", texto: $modelo.rol) }
    }
}

/// Busca y ofrece: chips de un toque y una línea opcional que concreta.
struct PasoOpciones: View {
    @Bindable var modelo: AltaModel
    let paso: AltaModel.Paso
    /// Cada toque de chip: la vista de alta cuenta un momento y pasa sola si no hay más toques.
    var tocado: () -> Void = {}
    var escribiendo: () -> Void = {}

    @State private var otro = false
    private var esBusca: Bool { paso == .busca }
    private var mostrarOtro: Bool { otro || !modelo.buscaOtro.isEmpty }
    private var opciones: [OpcionAlta] { esBusca ? OpcionesAlta.busca : OpcionesAlta.ofrece }
    private var elegidas: [OpcionAlta] { esBusca ? modelo.buscaElegidas : modelo.ofreceElegidas }

    var body: some View {
        TituloPaso(
            titulo: esBusca ? "¿Qué buscas ahora?" : "¿En qué te piden consejo?",
            detalle: esBusca ? "Elige hasta 3."
                             : "Elige hasta 3. Es lo que puedes aportar en la mesa.")
        if esBusca {
            // Rejilla de dos columnas iguales: cada opción en su casilla y "Otro" a lo ancho al final.
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                ForEach(opciones) { o in
                    CasillaAlta(texto: o.texto, elegido: elegidas.contains(o)) { modelo.alternar(o, en: paso); tocado() }
                }
            }
            CasillaAlta(texto: "Otro", elegido: mostrarOtro, alto: Theme.buttonHeight) {
                if mostrarOtro { otro = false; modelo.buscaOtro = "" } else { otro = true; escribiendo() }
            }
        } else {
            FlujoChips {
                ForEach(opciones) { o in
                    ChipAlta(texto: o.texto, elegido: elegidas.contains(o)) { modelo.alternar(o, en: paso); tocado() }
                }
            }
        }
        if esBusca && mostrarOtro {
            CampoAlta(etiqueta: "Otra cosa, en 10 palabras como mucho", placeholder: "socios para abrir una cafetería", texto: $modelo.buscaOtro)
                .onChange(of: modelo.buscaOtro) { viejo, nuevo in
                    // Pasada la décima palabra no se escribe más (recortar pegaba las letras nuevas a la última).
                    guard AltaModel.palabras(nuevo) > AltaModel.maxPalabrasOtro else { return }
                    modelo.buscaOtro = AltaModel.palabras(viejo) <= AltaModel.maxPalabrasOtro ? viejo : AltaModel.recortarPalabras(nuevo)
                }
        }
        CampoAlta(
            etiqueta: "¿En qué? (opcional)",
            placeholder: elegidas.first?.ejemplo ?? (esBusca ? "en fintech B2B" : "B2B para sanidad"),
            texto: esBusca ? $modelo.buscaDetalle : $modelo.ofreceDetalle)
    }
}

/// Solo sale si algún chip de busca necesita área ("un mentor en…"): va en su propia pantalla.
struct PasoArea: View {
    @Bindable var modelo: AltaModel
    @State private var otraArea = false

    var body: some View {
        TituloPaso(titulo: "¿De qué área?", detalle: "Así el café es con alguien de tu terreno.")
        FlujoChips {
            ForEach(OpcionesAlta.areas, id: \.texto) { a in
                ChipAlta(texto: a.texto, elegido: !otraArea && modelo.buscaArea == a.frase) { otraArea = false; modelo.buscaArea = a.frase }
            }
            ChipAlta(texto: "Otra", elegido: otraArea) { otraArea = true; modelo.buscaArea = "" }
        }
        .onAppear {
            otraArea = !modelo.areaLimpia.isEmpty && !OpcionesAlta.areas.contains { $0.frase == modelo.buscaArea }
        }
        if otraArea { CampoAlta(etiqueta: nil, placeholder: "Climate tech", texto: $modelo.buscaArea) }
    }
}

struct PasoRegla: View {
    @Bindable var modelo: AltaModel

    var body: some View {
        TituloPaso(titulo: "Si te escribe alguien que no conoces, ¿qué te gusta?", detalle: "Elige una. Kith lo tiene en cuenta al proponerte el café.")
        FlujoChips {
            ForEach(OpcionesAlta.regla, id: \.self) { r in
                ChipAlta(texto: r, elegido: modelo.reglaElegidas.contains(r)) { modelo.reglaElegidas = [r] }
            }
        }
    }
}

/// Última pantalla: la carta llega cerrada en su sobre. Al tocar el sello se rompe (golpe rígido),
/// la solapa se abre y la carta sale hacia arriba con tus respuestas; entonces aparecen los botones de firmar.
struct PasoCarta: View {
    @Bindable var modelo: AltaModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var abre = 0.0
    @State private var latido = false
    @State private var fuera = false
    @State private var abriendo = false
    @State private var golpeSello = 0
    @State private var golpeSale = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            TituloPaso(
                titulo: "Esta es tu carta.",
                detalle: "Fírmala y sale hacia quien pueda ayudarte.")
                .id(fuera)
                .transition(.opacity)
            ZStack(alignment: .top) {
                if fuera {
                    ResumenCarta(modelo: modelo)
                        .shadow(color: Theme.noche.opacity(0.2), radius: 20, y: 12)
                        .transition(.asymmetric(insertion: .offset(y: 240).combined(with: .opacity), removal: .opacity))
                } else {
                    Button(action: abrir) {
                        SobreView(ancho: 300, abre: abre, selloEscala: latido ? 1.1 : 1) { lineas }
                            .shadow(color: Theme.noche.opacity(0.15), radius: 16, y: 8)
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: .infinity)
                    // Hueco para la solapa abierta: sin él tapaba el subtítulo.
                    .padding(.top, 84)
                    .accessibilityLabel("Abrir tu carta")
                    .transition(.offset(y: 220).combined(with: .opacity))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .sensoryFeedback(Haptics.sello, trigger: golpeSello)
        .sensoryFeedback(Haptics.golpeMedio, trigger: golpeSale)
        .onAppear {
            // El sobre llega sellado, se deja ver un momento y se abre solo, despacio, hasta enseñar la carta.
            guard !modelo.cartaAbierta else { fuera = true; return }
            if reduceMotion { fuera = true; modelo.cartaAbierta = true; return }
            Task {
                try? await Task.sleep(for: .milliseconds(900))
                abrir()
            }
        }
    }

    /// Renglones de la carta que asoman al abrir la solapa.
    private var lineas: some View {
        VStack(alignment: .leading, spacing: 7) {
            Capsule().fill(Theme.noche).frame(width: 90, height: 6)
            Capsule().fill(Theme.hielo).frame(height: 6)
            Capsule().fill(Theme.hielo).frame(width: 140, height: 6)
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func abrir() {
        guard !abriendo, !fuera else { return }
        abriendo = true
        golpeSello += 1
        withAnimation(.easeOut(duration: 0.12)) { latido = false }
        if reduceMotion {
            fuera = true
            modelo.cartaAbierta = true
            return
        }
        Task {
            // El sello late, la solapa se abre despacio y la carta sube con calma: se tiene que poder leer el gesto.
            withAnimation(.spring(duration: 0.3, bounce: 0.5)) { latido = true }
            try? await Task.sleep(for: .milliseconds(320))
            withAnimation(.easeOut(duration: 0.2)) { latido = false }
            withAnimation(.easeInOut(duration: 1.3)) { abre = 1 }
            try? await Task.sleep(for: .milliseconds(1400))
            golpeSale += 1
            withAnimation(.spring(duration: 1.3, bounce: 0.12)) { fuera = true }
            try? await Task.sleep(for: .milliseconds(1200))
            withAnimation(.smooth(duration: 0.6)) { modelo.cartaAbierta = true }
        }
    }
}

/// La carta escrita: papel blanco, tinta azul y tus respuestas en frases, firmada con tu nombre.
struct ResumenCarta: View {
    let modelo: AltaModel

    private var tinta: Color { Theme.azul700 }
    private var primerNombre: String {
        modelo.nombre.trimmingCharacters(in: .whitespacesAndNewlines).split(separator: " ").first.map(String.init) ?? ""
    }
    /// Los roles de la lista van en minúscula dentro de la frase; lo escrito a mano se deja como está.
    private var rol: String {
        let r = modelo.rolLimpio
        return OpcionesAlta.roles.contains(r) ? r.prefix(1).lowercased() + r.dropFirst() : r
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                Text(primerNombre.isEmpty ? "Hola." : "Hola, soy \(primerNombre).")
                    .font(.kithDisplay(26, .heavy, relativeTo: .title2))
                    .tracking(-0.6)
                Spacer(minLength: 8)
                KithWordmark(tinta: Theme.azul, alto: 18)
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 12) {
                frase("Soy \(resalte(rol)) en \(resalte(modelo.ciudadLimpia)).")
                frase("Busco \(resalte(modelo.resumenBusca)).")
                frase("Me suelen pedir consejo en \(resalte(modelo.resumenOfrece)).")
                if let r = modelo.resumenRegla { frase("Si me escribes, mejor \(resalte(r)).") }
            }
            Rectangle().fill(Theme.hielo).frame(height: 1.5)
            VStack(alignment: .leading, spacing: 2) {
                Text("Un abrazo,").font(.kithTexto(15, .medium, relativeTo: .subheadline))
                Text(primerNombre.isEmpty ? "Tu kith" : primerNombre)
                    .font(.kithDisplay(22, .heavy, relativeTo: .title3))
            }
        }
        .foregroundStyle(tinta)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(22)
        .background(Color.white, in: .rect(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(Theme.hielo, lineWidth: 1))
        .accessibilityElement(children: .combine)
    }

    private func resalte(_ texto: String) -> Text {
        Text(texto).font(.kithTexto(17, .bold, relativeTo: .body)).foregroundStyle(tinta)
    }

    /// Las palabras de unión en gris azulado; tus respuestas, en negrita y tinta azul.
    private func frase(_ texto: LocalizedStringKey) -> some View {
        Text(texto)
            .font(.kithTexto(17, .medium, relativeTo: .body))
            .foregroundStyle(Theme.pizarra)
            .lineSpacing(3)
            .fixedSize(horizontal: false, vertical: true)
    }
}
