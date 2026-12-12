import SwiftUI

// MARK: - Piezas comunes

private struct TituloPaso: View {
    let titulo: String
    var detalle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titulo)
                .font(.kithDisplay(32, .heavy, relativeTo: .largeTitle))
                .tracking(-0.8)
                .foregroundStyle(Theme.noche)
                .fixedSize(horizontal: false, vertical: true)
            if let detalle {
                Text(detalle)
                    .font(.kithTexto(16, .regular, relativeTo: .callout))
                    .foregroundStyle(Theme.pizarra)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Chip grande de un toque: hielo en reposo, noche al elegirlo.
private struct ChipAlta: View {
    let texto: String
    let elegido: Bool
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            HStack(spacing: 8) {
                if elegido { Image(systemName: "checkmark").font(.system(size: 13, weight: .bold)) }
                Text(texto).multilineTextAlignment(.leading)
            }
            .font(.kithTexto(16, .semibold, relativeTo: .callout))
            .padding(.horizontal, 16).padding(.vertical, 12)
            .frame(minHeight: 48)
            .foregroundStyle(elegido ? Color.white : Theme.noche)
            .background(elegido ? Theme.noche : Theme.hielo, in: .capsule)
            .scaleEffect(elegido ? 1.03 : 1)
            .animation(.spring(duration: 0.35, bounce: 0.35), value: elegido)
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

    @State private var otraArea = false
    private var esBusca: Bool { paso == .busca }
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
        }
        if esBusca && modelo.necesitaArea {
            VStack(alignment: .leading, spacing: 10) {
                Text("¿De qué área?").font(.kithTexto(14, .semibold, relativeTo: .subheadline)).foregroundStyle(Theme.pizarra)
                FlujoChips {
                    ForEach(OpcionesAlta.areas, id: \.texto) { a in
                        ChipAlta(texto: a.texto, elegido: !otraArea && modelo.buscaArea == a.frase) { otraArea = false; modelo.buscaArea = a.frase }
                    }
                    ChipAlta(texto: "Otra", elegido: otraArea) { otraArea = true; modelo.buscaArea = "" }
                }
                if otraArea { CampoAlta(etiqueta: nil, placeholder: "Climate tech", texto: $modelo.buscaArea) }
            }
            .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .top)))
        }
        CampoAlta(
            etiqueta: "¿En qué? (opcional)",
            placeholder: elegidas.first?.ejemplo ?? (esBusca ? "en fintech B2B" : "B2B para sanidad"),
            texto: esBusca ? $modelo.buscaDetalle : $modelo.ofreceDetalle)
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

/// Última pregunta: la carta con lo que has contestado, lista para firmar.
struct PasoCarta: View {
    let modelo: AltaModel

    var body: some View {
        TituloPaso(titulo: "Esta es tu carta.", detalle: "Se firma con Apple y sale hacia quien pueda ayudarte.")
        ResumenCarta(modelo: modelo)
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
