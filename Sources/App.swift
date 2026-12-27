import SwiftUI
import MediaPlayer

@main
struct IgniteApp: App {
    var body: some Scene { WindowGroup { Pantalla() } }
}

let fondo = Color(red: 0.17, green: 0.02, blue: 0.06)
let coral = Color(red: 1.0, green: 0.32, blue: 0.28)
let claro = Color(red: 1.0, green: 0.86, blue: 0.83)

func reloj(_ s: Double) -> String {
    let n = max(0, Int(s.rounded(.up)))
    return String(format: "%d:%02d", n / 60, n % 60)
}

struct Pantalla: View {
    @StateObject private var clase = Clase()
    @State private var arrastre: Double?
    @State private var confirmar = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Menu {
                    ForEach(clase.listas, id: \.persistentID) { l in
                        Button(l.name ?? "Sin nombre") { clase.elegir(l) }
                    }
                } label: {
                    Label(clase.nombre.isEmpty ? "Elegir playlist" : clase.nombre, systemImage: "music.note.list")
                        .font(.headline)
                }
                if !clase.aviso.isEmpty { Text(clase.aviso) }
                if let t = clase.tramoActual {
                    tiempos
                    guiaActual(t)
                    Perfil(tramos: clase.tramos, actual: clase.actual).frame(height: 140)
                    if let s = clase.tramoSiguiente {
                        Text("Después: \(s.paso.accion), \(clase.rpm(s.paso.rpm)) RPM, esfuerzo \(s.paso.esfuerzo)")
                    }
                    barra
                    mandos
                    reinicios
                    cortes
                    velocidad
                    lista(t.cancion)
                }
            }
            .padding()
        }
        .foregroundColor(claro)
        .tint(coral)
        .background(fondo.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .onAppear { clase.conectar() }
    }

    private func guiaActual(_ t: Tramo) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("\(t.cancion + 1) de \(clase.canciones.count) · \(clase.canciones[t.cancion].title ?? "")").opacity(0.8)
            Text(t.paso.accion).font(.system(size: 42, weight: .heavy)).minimumScaleFactor(0.6)
            Text(t.paso.frase).font(.title3)
            HStack(alignment: .top) {
                dato("Cambia en", reloj((t.hasta - clase.segundo) / clase.ritmo))
                dato("RPM", clase.rpm(t.paso.rpm))
                dato("Esfuerzo", "\(t.paso.esfuerzo)")
            }
        }
    }

    private func dato(_ nombre: String, _ valor: String) -> some View {
        VStack(alignment: .leading) {
            Text(nombre).font(.footnote).opacity(0.8)
            Text(valor).font(.system(size: 32, weight: .bold)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.5)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var mandos: some View {
        HStack(spacing: 12) {
            Button { clase.anterior() } label: { Image(systemName: "backward.fill").frame(width: 44, height: 50) }
                .accessibilityLabel("Canción anterior")
            Button { clase.alternar() } label: {
                Text(clase.sonando ? "Pausar" : "Empezar").font(.title2.bold())
                    .frame(maxWidth: .infinity, minHeight: 58)
                    .background(coral).foregroundColor(fondo).cornerRadius(12)
            }
            Button { clase.siguiente() } label: { Image(systemName: "forward.fill").frame(width: 44, height: 50) }
                .accessibilityLabel("Canción siguiente")
            Button { clase.silenciar() } label: {
                Image(systemName: clase.voz ? "speaker.wave.2.fill" : "speaker.slash.fill").frame(width: 44, height: 50)
            }
            .accessibilityLabel(clase.voz ? "Quitar la voz" : "Activar la voz")
        }
    }

    private var tiempos: some View {
        HStack(alignment: .top) {
            dato("Llevas", reloj(clase.hecho / clase.ritmo))
            dato("Queda", reloj((clase.totalClase - clase.hecho) / clase.ritmo))
            dato("Total", reloj(clase.totalClase / clase.ritmo))
        }
        .accessibilityElement(children: .combine)
    }

    private var barra: some View {
        VStack(spacing: 2) {
            Slider(value: Binding(get: { min(max(arrastre ?? clase.segundo, clase.inicioCancion), clase.duracion) }, set: { arrastre = $0 }),
                   in: clase.inicioCancion...max(clase.duracion, clase.inicioCancion + 1)) { tocando in
                if !tocando, let a = arrastre { clase.irA(a); arrastre = nil }
            }
            .accessibilityLabel("Posición en la canción")
            HStack {
                Text(reloj(arrastre ?? clase.segundo))
                Spacer()
                Text(reloj(clase.duracion))
            }
            .font(.footnote).monospacedDigit().opacity(0.8)
        }
        .disabled(!clase.empezada)
    }

    private var reinicios: some View {
        HStack(spacing: 12) {
            Button { clase.irA(0) } label: {
                Label("Reiniciar canción", systemImage: "arrow.counterclockwise").frame(maxWidth: .infinity, minHeight: 48)
            }
            Button { confirmar = true } label: {
                Label("Reiniciar clase", systemImage: "backward.end.fill").frame(maxWidth: .infinity, minHeight: 48)
            }
        }
        .font(.subheadline.bold())
        .disabled(!clase.empezada)
        .confirmationDialog("¿Volver a empezar la clase desde la primera canción?", isPresented: $confirmar, titleVisibility: .visible) {
            Button("Reiniciar clase", role: .destructive) { clase.reiniciarClase() }
            Button("Cancelar", role: .cancel) {}
        }
    }

    private var cortes: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Cortar esta canción").font(.footnote).opacity(0.8)
            HStack(spacing: 10) {
                Button { clase.cortar(inicio: true) } label: { Text("Empieza aquí").frame(maxWidth: .infinity, minHeight: 48) }
                Button { clase.cortar(inicio: false) } label: { Text("Termina aquí").frame(maxWidth: .infinity, minHeight: 48) }
                Button { clase.quitarCortes() } label: { Text("Entera").frame(maxWidth: .infinity, minHeight: 48) }
            }
            .font(.subheadline.bold())
        }
        .disabled(!clase.empezada)
    }

    private var velocidad: some View {
        HStack(spacing: 12) {
            Text("Velocidad de la música")
            Spacer()
            Button { clase.cambiarRitmo(-0.02) } label: { Image(systemName: "minus").frame(width: 48, height: 48) }
                .accessibilityLabel("Más lento")
            Text("\(Int((clase.ritmo * 100).rounded()))%").font(.title3.bold()).monospacedDigit()
            Button { clase.cambiarRitmo(0.02) } label: { Image(systemName: "plus").frame(width: 48, height: 48) }
                .accessibilityLabel("Más rápido")
        }
    }

    private func lista(_ suena: Int) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(Array(clase.canciones.enumerated()), id: \.offset) { i, c in
                Button { clase.irACancion(i) } label: { HStack {
                    Text("\(i + 1). \(c.title ?? "")")
                    Spacer()
                    Text(reloj(clase.finales.indices.contains(i) ? clase.finales[i] - clase.inicios[i] : c.playbackDuration)).monospacedDigit()
                }
                .frame(minHeight: 40).multilineTextAlignment(.leading).contentShape(Rectangle()) }
                .buttonStyle(.plain)
                .foregroundColor(i == suena ? coral : claro)
            }
        }
    }
}

struct Perfil: View {
    let tramos: [Tramo]
    let actual: Int

    var body: some View {
        GeometryReader { g in
            let total = max(1, tramos.reduce(0) { $0 + $1.hasta - $1.desde })
            HStack(alignment: .bottom, spacing: 0) {
                ForEach(tramos) { t in
                    Rectangle()
                        .fill(t.id == actual ? coral : coral.opacity(t.id < actual ? 0.2 : 0.5))
                        .frame(width: g.size.width * (t.hasta - t.desde) / total,
                               height: g.size.height * Double(t.paso.esfuerzo) / 10)
                }
            }
            .frame(width: g.size.width, height: g.size.height, alignment: .bottomLeading)
        }
        .accessibilityLabel("Perfil de esfuerzo de la clase")
    }
}
