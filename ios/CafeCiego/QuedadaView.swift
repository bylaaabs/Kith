import SwiftUI

/// Elegís sitio y hora. El local que paga por posicionarse sale siempre el primero.
struct QuedadaView: View {
    let perfil: PerfilCiego
    let confirmar: (Quedada) -> Void

    @State private var local: Local = DatosDemo.locales.sorted { $0.destacado && !$1.destacado }[0]
    @State private var hora = DatosDemo.horas[0]

    private var locales: [Local] {
        DatosDemo.locales.sorted { $0.destacado && !$1.destacado }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("Los dos habéis dicho que sí. Elegid dónde.")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Tema.tinta)

                VStack(spacing: 10) {
                    ForEach(locales) { opcion in
                        FilaLocal(local: opcion, elegido: opcion == local)
                            .onTapGesture { local = opcion }
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Hora").font(.headline).foregroundStyle(Tema.tinta)
                    Picker("Hora", selection: $hora) {
                        ForEach(DatosDemo.horas, id: \.self) { Text($0) }
                    }
                    .pickerStyle(.segmented)
                }

                Button {
                    confirmar(Quedada(perfil: perfil, local: local, hora: hora,
                                      colorFaro: ColorFaro.allCases.randomElement() ?? .naranja))
                } label: {
                    Text("Confirmar café").font(.headline).frame(maxWidth: .infinity).padding(.vertical, 16)
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
            }
            .padding(24)
        }
        .background(Tema.fondo.ignoresSafeArea())
        .navigationTitle("Quedada")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct FilaLocal: View {
    let local: Local
    let elegido: Bool

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "cup.and.saucer.fill")
                .font(.title2)
                .foregroundStyle(Tema.acento)
                .frame(width: 44, height: 44)
                .background(Tema.acento.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(local.nombre).font(.headline).foregroundStyle(Tema.tinta)
                    if local.destacado {
                        Text("Destacado")
                            .font(.caption2.weight(.bold))
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(Tema.tinta, in: Capsule())
                            .foregroundStyle(.white)
                    }
                }
                Text("\(local.barrio) · \(local.minutosAndando) min andando")
                    .font(.subheadline)
                    .foregroundStyle(Tema.suave)
            }
            Spacer()
            Image(systemName: elegido ? "checkmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundStyle(elegido ? Tema.acento : Tema.suave.opacity(0.4))
        }
        .padding(14)
        .background(Tema.tarjeta, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(elegido ? Tema.acento : .clear, lineWidth: 2))
        .contentShape(Rectangle())
    }
}
