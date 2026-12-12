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
        TituloPaso(titulo: "¿Cómo te llamas?", detalle: "Solo se lo enseñamos a quien te toque, y cuando termináis el café.")
        CampoAlta(etiqueta: nil, placeholder: "Tu nombre", texto: $modelo.nombre, capitalizacion: .words)
    }
}

/// El perfil que viene de Nova: solo hay que confirmarlo.
struct PasoPerfilNova: View {
    let modelo: AltaModel

    var body: some View {
        let u = modelo.importado
        TituloPaso(titulo: "Esto es lo que sabe Nova de ti", detalle: "Si algo no es así, lo cambias ahora.")
        HStack(spacing: 14) {
            PersonAvatar(nombre: u?.nombre ?? "", fotoUrl: u?.fotoUrl, size: 56)
            VStack(alignment: .leading, spacing: 3) {
                Text(u?.nombre ?? "").font(.kithDisplay(20, .bold, relativeTo: .title3)).foregroundStyle(Theme.noche)
                Text([u?.puesto, u?.empresa, u?.ciudad].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " · "))
                    .font(.kithTexto(15, .regular, relativeTo: .subheadline)).foregroundStyle(Theme.pizarra)
            }
            Spacer(minLength: 0)
            Image(systemName: "checkmark.seal.fill").foregroundStyle(Theme.azul700).accessibilityLabel("Importado de Nova")
        }
        .padding(16)
        .background(Theme.hielo, in: .rect(cornerRadius: 20))
    }
}

struct PasoRol: View {
    @Bindable var modelo: AltaModel

    var body: some View {
        TituloPaso(titulo: "¿A qué te dedicas?", detalle: "Tu cargo y tu ciudad, como lo dirías en una mesa.")
        CampoAlta(etiqueta: "Rol", placeholder: "Product manager en una startup", texto: $modelo.rol)
        FlujoChips {
            ForEach(OpcionesAlta.roles, id: \.self) { r in
                ChipAlta(texto: r, elegido: modelo.rol == r) { modelo.rol = r }
            }
        }
        CampoAlta(etiqueta: "Ciudad", placeholder: "Madrid", texto: $modelo.ciudad, capitalizacion: .words)
        FlujoChips {
            ForEach(OpcionesAlta.ciudades, id: \.self) { c in
                ChipAlta(texto: c, elegido: modelo.ciudad == c) { modelo.ciudad = c }
            }
        }
    }
}

/// Busca y ofrece: chips de un toque y una línea opcional que concreta.
struct PasoOpciones: View {
    @Bindable var modelo: AltaModel
    let paso: AltaModel.Paso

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
