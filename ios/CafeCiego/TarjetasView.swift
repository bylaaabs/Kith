import SwiftUI

/// Matches a ciegas por valor: qué busca, qué ofrece y por qué os conviene. Nada de físico.
struct TarjetasView: View {
    let elegir: (PerfilCiego) -> Void
    @State private var indice = 0

    private let perfiles = DatosDemo.perfiles

    var body: some View {
        VStack(spacing: 20) {
            if indice < perfiles.count {
                TarjetaCiega(perfil: perfiles[indice])
                    .id(perfiles[indice].id)
                    .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                            removal: .move(edge: .leading).combined(with: .opacity)))

                HStack(spacing: 12) {
                    Button {
                        withAnimation(.snappy) { indice += 1 }
                    } label: {
                        Text("Paso").frame(maxWidth: .infinity).padding(.vertical, 14)
                    }
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.capsule)

                    Button {
                        elegir(perfiles[indice])
                    } label: {
                        Text("Quiero ese café").frame(maxWidth: .infinity).padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.capsule)
                }
                .font(.headline)
            } else {
                ContentUnavailableView("No hay más por hoy",
                                       systemImage: "cup.and.saucer",
                                       description: Text("Mañana te enseñamos gente nueva."))
            }
            Spacer(minLength: 0)
        }
        .padding(20)
        .background(Tema.fondo.ignoresSafeArea())
        .navigationTitle("\(min(indice + 1, perfiles.count)) de \(perfiles.count)")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct TarjetaCiega: View {
    let perfil: PerfilCiego

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Label(perfil.area, systemImage: "eye.slash")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Text(perfil.seniority)
                    .font(.caption)
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(Tema.fondo, in: Capsule())
            }
            .foregroundStyle(Tema.suave)

            Bloque(titulo: "Busca", texto: perfil.busca)
            Bloque(titulo: "Ofrece", texto: perfil.ofrece)

            VStack(alignment: .leading, spacing: 8) {
                Text("Por qué vosotros")
                    .font(.caption.weight(.bold))
                    .textCase(.uppercase)
                    .foregroundStyle(Tema.acento)
                Text(perfil.porque)
                    .font(.body.weight(.medium))
                    .foregroundStyle(Tema.tinta)
                Text(perfil.cita)
                    .font(.callout.italic())
                    .foregroundStyle(Tema.suave)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Tema.acento.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))

            Bloque(titulo: "Primera pregunta", texto: perfil.primeraPregunta)
        }
        .padding(20)
        .background(Tema.tarjeta, in: RoundedRectangle(cornerRadius: 22))
        .shadow(color: Tema.tinta.opacity(0.06), radius: 16, y: 6)
    }
}

private struct Bloque: View {
    let titulo: String
    let texto: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(titulo)
                .font(.caption.weight(.bold))
                .textCase(.uppercase)
                .foregroundStyle(Tema.suave)
            Text(texto)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Tema.tinta)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
