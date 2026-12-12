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
                .foregroundStyle(Theme.noche)
                .fixedSize(horizontal: false, vertical: true)
            if let detalle {
                Text(detalle)
                    .font(.kithTexto(15, .regular, relativeTo: .callout))
                    .foregroundStyle(Theme.pizarra)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Chip de un toque: hielo en reposo, noche al elegirlo. Mide lo mismo en los dos estados
/// (sin check ni escala), así que al pulsarlo no se recoloca nada en la fila.
private struct ChipAlta: View {
    let texto: String
    let elegido: Bool
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            Text(texto).multilineTextAlignment(.leading)
                .font(.kithTexto(15, .semibold, relativeTo: .callout))
                .padding(.horizontal, 14).padding(.vertical, 10)
                .frame(minHeight: Theme.minTouch)
                .foregroundStyle(elegido ? Color.white : Theme.noche)
                .background(elegido ? Theme.noche : Theme.hielo, in: .capsule)
                .animation(.smooth(duration: 0.2), value: elegido)
        }
        .buttonStyle(.softPlain)
        .accessibilityAddTraits(elegido ? .isSelected : [])
    }
}

/// Campo de una línea sobre blanco: borde 3,37:1, noche al enfocar.
private struct CampoAlta: View {
    let etiqueta: String?
    let placeholder: String
    @Binding var texto: String
    var capitalizacion: TextInputAutocapitalization = .sentences

    @FocusState private var propio: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let etiqueta {
                Text(etiqueta).font(.kithTexto(14, .semibold, relativeTo: .subheadline)).foregroundStyle(Theme.pizarra)
            }
            TextField("", text: $texto, prompt: Text(placeholder).foregroundStyle(Theme.pizarra.opacity(0.8)))
                .font(.kithTexto(18, .medium, relativeTo: .body))
                .foregroundStyle(Theme.noche)
                .tint(Theme.azul700)
                .textInputAutocapitalization(capitalizacion)
                .submitLabel(.done)
                .focused($propio)
                .padding(.horizontal, 16).frame(minHeight: 52)
                .background(Color.white, in: .rect(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(propio ? Theme.noche : Theme.lineaFuerte, lineWidth: propio ? 2 : 1.5))
                .animation(.smooth(duration: 0.15), value: propio)
        }
    }
}

// MARK: - Pasos

struct PasoNombre: View {
    @Bindable var modelo: AltaModel

    var body: some View {
        TituloPaso(titulo: "¿Cómo te llamas?", detalle: "Es la demo: firmas con tu nombre, sin Apple. Solo se lo enseñamos a quien te toque.")
        CampoAlta(etiqueta: nil, placeholder: "Tu nombre", texto: $modelo.nombre, capitalizacion: .words)
    }
}

struct PasoRol: View {
    @Bindable var modelo: AltaModel
    @State private var otroRol = false
    @State private var otraCiudad = false

    var body: some View {
        TituloPaso(titulo: "¿A qué te dedicas?", detalle: "Tu cargo y tu ciudad, como lo dirías en una mesa.")
        Text("Rol").font(.kithTexto(14, .semibold, relativeTo: .subheadline)).foregroundStyle(Theme.pizarra)
        FlujoChips {
            ForEach(OpcionesAlta.roles, id: \.self) { r in
                ChipAlta(texto: r, elegido: !otroRol && modelo.rol == r) { otroRol = false; modelo.rol = r }
            }
            ChipAlta(texto: "Otro", elegido: otroRol) { otroRol = true; modelo.rol = "" }
        }
        if otroRol { CampoAlta(etiqueta: nil, placeholder: "Product manager en una startup", texto: $modelo.rol) }
        Text("Ciudad").font(.kithTexto(14, .semibold, relativeTo: .subheadline)).foregroundStyle(Theme.pizarra)
        FlujoChips {
            ForEach(OpcionesAlta.ciudades, id: \.self) { c in
                ChipAlta(texto: c, elegido: !otraCiudad && modelo.ciudad == c) { otraCiudad = false; modelo.ciudad = c }
            }
            ChipAlta(texto: "Otra", elegido: otraCiudad) { otraCiudad = true; modelo.ciudad = "" }
        }
        if otraCiudad { CampoAlta(etiqueta: nil, placeholder: "Sevilla", texto: $modelo.ciudad, capitalizacion: .words) }
    }
}

/// Busca y ofrece: chips de un toque y una línea opcional que concreta.
struct PasoOpciones: View {
    @Bindable var modelo: AltaModel
    let paso: AltaModel.Paso

    @State private var otro = false
    private var esBusca: Bool { paso == .busca }
    private var mostrarOtro: Bool { otro || !modelo.buscaOtro.isEmpty }
    private var opciones: [OpcionAlta] { esBusca ? OpcionesAlta.busca : OpcionesAlta.ofrece }
    private var elegidas: [OpcionAlta] { esBusca ? modelo.buscaElegidas : modelo.ofreceElegidas }

    var body: some View {
        TituloPaso(
            titulo: esBusca ? "¿Qué buscas ahora?" : "¿En qué te piden consejo?",
            detalle: esBusca ? "Elige hasta 3. Cuanto más concreto, mejor encaja el café."
                             : "Elige hasta 3. Es lo que puedes aportar en la mesa.")
        FlujoChips {
            ForEach(opciones) { o in
                ChipAlta(texto: o.texto, elegido: elegidas.contains(o)) { modelo.alternar(o, en: paso) }
            }
            if esBusca {
                ChipAlta(texto: "Otro", elegido: mostrarOtro) {
                    if mostrarOtro { otro = false; modelo.buscaOtro = "" } else { otro = true }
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
        TituloPaso(titulo: "Si te escribe alguien que no conoces, ¿qué te gusta?", detalle: "Opcional. Kith lo tiene en cuenta al proponerte el café.")
        FlujoChips {
            ForEach(OpcionesAlta.regla, id: \.self) { r in
                ChipAlta(texto: r, elegido: modelo.reglaElegidas.contains(r)) { modelo.alternarRegla(r) }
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
                titulo: fuera ? "Esta es tu carta." : "Abre tu carta.",
                detalle: fuera ? "Se firma con Apple y sale hacia quien pueda ayudarte." : "Toca el sello.")
                .id(fuera)
                .transition(.opacity)
            ZStack(alignment: .top) {
                if fuera {
                    ResumenCarta(modelo: modelo)
                        .padding(14)
                        .background(Color.white, in: .rect(cornerRadius: 24))
                        .shadow(color: Theme.noche.opacity(0.18), radius: 18, y: 10)
                        .transition(.asymmetric(insertion: .offset(y: 150).combined(with: .opacity), removal: .opacity))
                } else {
                    Button(action: abrir) {
                        SobreView(ancho: 300, abre: abre, selloEscala: latido ? 1.1 : 1) { lineas }
                            .shadow(color: Theme.noche.opacity(0.15), radius: 16, y: 8)
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 24)
                    .accessibilityLabel("Abrir tu carta")
                    .transition(.offset(y: 220).combined(with: .opacity))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .sensoryFeedback(Haptics.sello, trigger: golpeSello)
        .sensoryFeedback(Haptics.golpeMedio, trigger: golpeSale)
        .onAppear {
            fuera = modelo.cartaAbierta
            guard !fuera, !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) { latido = true }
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
            withAnimation(.easeInOut(duration: 0.6)) { abre = 1 }
            try? await Task.sleep(for: .milliseconds(620))
            golpeSale += 1
            withAnimation(.spring(duration: 0.65, bounce: 0.22)) { fuera = true }
            try? await Task.sleep(for: .milliseconds(380))
            withAnimation(.smooth(duration: 0.3)) { modelo.cartaAbierta = true }
        }
    }
}

/// La ventanilla noche del sobre de la marca con tus respuestas: la misma pieza en la carta y al plegarla.
struct ResumenCarta: View {
    let modelo: AltaModel
    var compacta = false

    var body: some View {
        VStack(alignment: .leading, spacing: compacta ? 9 : 12) {
            fila("Soy", "\(modelo.rolLimpio) en \(modelo.ciudadLimpia)")
            fila("Busco", modelo.resumenBusca)
            fila("Me piden consejo en", modelo.resumenOfrece)
            if let r = modelo.resumenRegla { fila("Si me escribe alguien", r) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(compacta ? 14 : 18)
        .background(Theme.noche, in: .rect(cornerRadius: 14))
        .accessibilityElement(children: .combine)
    }

    private func fila(_ etiqueta: String, _ valor: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(etiqueta).font(.kithDato(11, .medium, relativeTo: .caption2)).foregroundStyle(Theme.bruma)
            Text(valor).font(.kithDisplay(compacta ? 15 : 17, .bold, relativeTo: .headline)).foregroundStyle(Color.white)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
