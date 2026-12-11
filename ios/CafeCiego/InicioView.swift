import SwiftUI

/// Pides, no te presentas: dices qué buscas y qué puedes dar.
struct InicioView: View {
    @Binding var busco: String
    @Binding var ofrezco: String
    let continuar: () -> Void

    private var listo: Bool {
        !busco.trimmingCharacters(in: .whitespaces).isEmpty
            && !ofrezco.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Café a ciegas")
                        .font(.system(size: 40, weight: .heavy, design: .serif))
                        .foregroundStyle(Tema.tinta)
                    Text("Sin fotos ni nombres. Te enseñamos con quién merece la pena un café y por qué. Quién es, lo sabes al llegar.")
                        .font(.body)
                        .foregroundStyle(Tema.suave)
                }

                Campo(titulo: "¿Qué buscas ahora mismo?",
                      ejemplo: "Pasar de arquitectura a project management en Madrid",
                      texto: $busco)
                Campo(titulo: "¿Qué puedes ofrecer tú?",
                      ejemplo: "Revisar portfolios, contactos en estudios de interiorismo",
                      texto: $ofrezco)

                Button(action: continuar) {
                    Text("Ver con quién tomar un café")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .disabled(!listo)
            }
            .padding(24)
        }
        .background(Tema.fondo.ignoresSafeArea())
        .scrollDismissesKeyboard(.interactively)
    }
}

private struct Campo: View {
    let titulo: String
    let ejemplo: String
    @Binding var texto: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(titulo)
                .font(.headline)
                .foregroundStyle(Tema.tinta)
            TextField(ejemplo, text: $texto, axis: .vertical)
                .lineLimit(2...4)
                .padding(14)
                .background(Tema.tarjeta, in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Tema.tinta.opacity(0.08)))
        }
    }
}
