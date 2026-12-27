import SwiftUI
import MediaPlayer
import AVFoundation

struct Tramo: Identifiable {
    let id: Int
    let cancion: Int      // posición en la playlist
    let desde: Double     // segundo dentro de la canción
    let hasta: Double
    let paso: Paso
}

final class Clase: NSObject, ObservableObject {
    @Published var listas: [MPMediaPlaylist] = []
    @Published var nombre = ""
    @Published var canciones: [MPMediaItem] = []
    @Published var tramos: [Tramo] = []
    @Published var actual = 0
    @Published var segundo = 0.0
    @Published var sonando = false
    @Published var aviso = ""
    @Published var voz = true
    @Published var ritmo = 1.0

    // Usa la app Música, que conserva tu ajuste de Transición entre canciones.
    private let player = MPMusicPlayerController.systemMusicPlayer
    private let locutor = AVSpeechSynthesizer()
    private var reloj: Timer?
    @Published private(set) var empezada = false
    private var esperaHasta = Date.distantPast
    private var remotas: [ClaseGuiada] = []
    private var avisado = -1
    @Published private(set) var inicios: [Double] = []
    @Published private(set) var finales: [Double] = []
    private var cortes = UserDefaults.standard.dictionary(forKey: "cortes") as? [String: [Double]] ?? [:]
    private var ritmos = UserDefaults.standard.dictionary(forKey: "ritmos") as? [String: Double] ?? [:]
    private var ultima: MPMediaEntityPersistentID = 0

    override init() {
        super.init()
        // Solo mezclar, nunca .duckOthers: la voz suena encima y la música no baja de volumen.
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
        if let d = UserDefaults.standard.data(forKey: "clases"),
           let c = try? JSONDecoder().decode([ClaseGuiada].self, from: d) { remotas = c }
        bajarClases()
    }

    // Clases nuevas publicadas en el repositorio: se guardan para usarlas sin internet.
    private func bajarClases() {
        guard let url = URL(string: "https://raw.githubusercontent.com/andreaaguilargarcia2024-maker/Andrea-Aguilar/ignite-app/clases.json") else { return }
        var pet = URLRequest(url: url)
        pet.cachePolicy = .reloadIgnoringLocalCacheData
        URLSession.shared.dataTask(with: pet) { datos, _, _ in
            guard let d = datos, let c = try? JSONDecoder().decode([ClaseGuiada].self, from: d) else { return }
            DispatchQueue.main.async {
                UserDefaults.standard.set(d, forKey: "clases")
                self.remotas = c
                if !self.empezada, let l = self.listas.first(where: { ($0.name ?? "") == self.nombre }) { self.elegir(l) }
            }
        }.resume()
    }

    func conectar() {
        MPMediaLibrary.requestAuthorization { estado in
            DispatchQueue.main.async {
                if estado == .authorized { self.leerListas() }
                else { self.aviso = "Activa el acceso a Apple Music en Ajustes para esta app." }
            }
        }
    }

    func leerListas() {
        listas = (MPMediaQuery.playlists().collections ?? []).compactMap { $0 as? MPMediaPlaylist }
        if let l = listas.first(where: { ($0.name ?? "").uppercased().contains("IGNITE") }) { elegir(l) }
        else { aviso = "No encuentro IGNITE en tu biblioteca. Elige tu playlist arriba." }
    }

    func elegir(_ lista: MPMediaPlaylist) {
        if empezada { player.stop() }
        nombre = lista.name ?? "Playlist"
        canciones = lista.items
        // Si la clase trae un orden propio, manda sobre el de la playlist.
        if let orden = remotas.first(where: { limpio(nombre).contains(limpio($0.lista)) })?.orden {
            let puesto = { (c: MPMediaItem) -> Int in
                let t = self.limpio(c.title ?? "")
                return orden.firstIndex(where: { t.hasPrefix(self.limpio($0)) }) ?? orden.count
            }
            canciones = canciones.enumerated()
                .sorted { (puesto($0.element), $0.offset) < (puesto($1.element), $1.offset) }
                .map { $0.element }
        }
        aviso = canciones.isEmpty ? "Esta playlist está vacía." : ""
        montar()
        ritmo = ritmoDe(0)
        actual = 0; segundo = inicios.first ?? 0; empezada = false; sonando = false
    }

    // Convierte canciones, cortes y guía en los tramos de la clase.
    private func montar() {
        var nuevos: [Tramo] = []
        inicios = []; finales = []
        for (i, c) in canciones.enumerated() {
            let dura = c.playbackDuration > 0 ? c.playbackDuration : 240
            let g = guiaPara(c.title ?? "")
            let mio = cortes[c.title ?? ""] ?? [-1, -1]
            var ini = mio[0] >= 0 ? mio[0] : (g.desde ?? 0)
            var fin = mio[1] >= 0 ? mio[1] : (g.hasta ?? dura)
            fin = min(fin, dura)
            if fin - ini < 10 { ini = 0; fin = dura }
            inicios.append(ini); finales.append(fin)
            let pasos = g.pasos.filter { $0.en < fin }
            for (j, p) in pasos.enumerated() {
                let a = max(p.en, ini)
                let b = j + 1 < pasos.count ? pasos[j + 1].en : fin
                if b > a { nuevos.append(Tramo(id: nuevos.count, cancion: i, desde: a, hasta: b, paso: p)) }
            }
        }
        tramos = nuevos
        if actual >= tramos.count { actual = 0 }
    }

    // Cortes hechos por el usuario: se guardan por título de canción.
    func cortar(inicio: Bool) {
        guard let t = tramoActual else { return }
        let titulo = canciones[t.cancion].title ?? ""
        var c = cortes[titulo] ?? [-1, -1]
        c[inicio ? 0 : 1] = segundo
        let ini = c[0] >= 0 ? c[0] : 0
        let fin = c[1] >= 0 ? c[1] : canciones[t.cancion].playbackDuration
        guard fin - ini >= 10 else { aviso = "El corte dejaría menos de 10 segundos de canción."; return }
        aviso = ""
        cortes[titulo] = c
        guardarCortes()
    }

    func quitarCortes() {
        guard let t = tramoActual else { return }
        cortes[canciones[t.cancion].title ?? ""] = [0, 100000]
        guardarCortes()
    }

    private func guardarCortes() {
        UserDefaults.standard.set(cortes, forKey: "cortes")
        let cancion = tramoActual?.cancion ?? 0
        montar()
        actual = tramos.lastIndex(where: { $0.cancion == cancion && $0.desde <= segundo })
            ?? tramos.firstIndex(where: { $0.cancion == cancion }) ?? 0
    }

    var inicioCancion: Double {
        guard let t = tramoActual, inicios.indices.contains(t.cancion) else { return 0 }
        return inicios[t.cancion]
    }

    private func limpio(_ s: String) -> String {
        s.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
            .replacingOccurrences(of: "’", with: "'")
    }

    private func guiaPara(_ titulo: String) -> GuiaCancion {
        let t = limpio(titulo)
        let suyas = remotas.filter { limpio(nombre).contains(limpio($0.lista)) }
        for clase in suyas + remotas {
            if let g = clase.canciones.first(where: { t.hasPrefix(limpio($0.titulo)) }) { return g }
        }
        if let g = guia.first(where: { t.hasPrefix(limpio($0.titulo)) }) { return g }
        return GuiaCancion(titulo: titulo, pasos: [Paso(en: 0, esfuerzo: 6, rpm: "80-95", accion: "Ritmo constante",
                     frase: "Mantén un ritmo constante y escucha tu respiración.")])
    }

    func alternar() { sonando ? pausar() : empezar() }

    private func empezar() {
        guard !canciones.isEmpty else { return }
        if !empezada {
            let cola = MPMusicPlayerMediaItemQueueDescriptor(itemCollection: MPMediaItemCollection(items: canciones))
            for (i, c) in canciones.enumerated() {
                if inicios[i] > 0 { cola.setStartTime(inicios[i], for: c) }
                if finales[i] < c.playbackDuration - 1 { cola.setEndTime(finales[i], for: c) }
            }
            player.setQueue(with: cola)
            player.shuffleMode = .off
            player.repeatMode = .none
            empezada = true
            avisado = -1
        }
        player.play()
        ultima = 0
        sonando = true
        UIApplication.shared.isIdleTimerDisabled = true
        reloj?.invalidate()
        reloj = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in self?.mirar() }
        if let t = tramoActual { decir(t.paso.frase) }
    }

    private func pausar() {
        player.pause()
        sonando = false
        locutor.stopSpeaking(at: .immediate)
        UIApplication.shared.isIdleTimerDisabled = false
    }

    // Velocidad propia de cada canción: la que elija el usuario manda sobre la de la clase.
    func ritmoDe(_ i: Int) -> Double {
        guard canciones.indices.contains(i) else { return 1 }
        let titulo = canciones[i].title ?? ""
        return ritmos[titulo] ?? guiaPara(titulo).ritmo ?? 1
    }

    func cambiarRitmo(_ d: Double) {
        ritmo = min(1.2, max(0.85, ((ritmo + d) * 100).rounded() / 100))
        if let t = tramoActual {
            ritmos[canciones[t.cancion].title ?? ""] = ritmo
            UserDefaults.standard.set(ritmos, forKey: "ritmos")
        }
        if player.playbackState == .playing { player.currentPlaybackRate = Float(ritmo) }
    }

    func siguiente() { player.skipToNextItem() }
    func anterior() { player.skipToPreviousItem() }

    private func largo(_ i: Int) -> Double { inicios.indices.contains(i) ? (finales[i] - inicios[i]) / ritmoDe(i) : 0 }
    var totalClase: Double { canciones.indices.reduce(0) { $0 + largo($1) } }

    // Tiempo de clase que ya ha pasado, contando las canciones anteriores.
    var hecho: Double {
        guard let t = tramoActual else { return 0 }
        return (0..<t.cancion).reduce(0) { $0 + largo($1) } + max(0, segundo - inicioCancion) / ritmo
    }

    var duracion: Double {
        guard let t = tramoActual else { return 1 }
        return max(1, tramos.last(where: { $0.cancion == t.cancion })?.hasta ?? 1)
    }

    func irA(_ s: Double) {
        guard empezada else { return }
        let t = min(max(inicioCancion, s), duracion - 1)
        player.currentPlaybackTime = t
        segundo = t
        esperaHasta = Date().addingTimeInterval(0.7)
        avisado = -1
    }

    func irACancion(_ i: Int) {
        guard canciones.indices.contains(i) else { return }
        if !empezada { empezar() }
        player.nowPlayingItem = canciones[i]
        player.play()
        avisado = -1
    }

    func reiniciarClase() {
        guard empezada else { return }
        player.stop()
        empezada = false
        actual = 0
        segundo = 0
        empezar()
    }

    func rpm(_ texto: String) -> String {
        guard ritmo != 1 else { return texto }
        return texto.split(separator: "-").map { p in
            Int(p).map { String(Int((Double($0) * ritmo).rounded())) } ?? String(p)
        }.joined(separator: "-")
    }

    // La guía sigue siempre a la canción y al segundo que suenan de verdad.
    private func mirar() {
        guard Date() > esperaHasta, let item = player.nowPlayingItem else { return }
        let estado = player.playbackState
        sonando = estado == .playing
        let i = player.indexOfNowPlayingItem
        let cancion: Int
        if i < canciones.count, canciones[i].persistentID == item.persistentID { cancion = i }
        else if let j = canciones.firstIndex(where: { $0.persistentID == item.persistentID }) { cancion = j }
        else { return }
        // Cada canción nueva vuelve a velocidad normal: se reaplica el ritmo elegido.
        if sonando, item.persistentID != ultima {
            ultima = item.persistentID
            ritmo = ritmoDe(cancion)
            player.currentPlaybackRate = Float(ritmo)
        }
        let t = player.currentPlaybackTime
        guard t.isFinite, t >= 0 else { return }
        if sonando, t < inicios[cancion] - 1 { player.currentPlaybackTime = inicios[cancion]; return }
        if sonando, t > finales[cancion] + 0.4, finales[cancion] < item.playbackDuration - 1 {
            esperaHasta = Date().addingTimeInterval(1)
            player.skipToNextItem()
            return
        }
        segundo = t
        guard let n = tramos.lastIndex(where: { $0.cancion == cancion && $0.desde <= t }) else { return }
        if n != actual {
            actual = n
            if sonando { decir(tramos[n].paso.frase) }
        } else if sonando, avisado != n, n + 1 < tramos.count {
            let queda = (tramos[n].hasta - t) / ritmo
            let sig = tramos[n + 1]
            if sig.cancion != cancion, queda < 15, queda > 10 {
                avisado = n
                decir("En quince segundos: \(sig.paso.accion).")
            } else if sig.cancion == cancion, sig.paso.esfuerzo - tramos[n].paso.esfuerzo >= 2, queda < 5, queda > 3 {
                avisado = n
                decir("Preparados. Tres, dos, uno.")
            }
        }
    }

    var tramoActual: Tramo? { tramos.indices.contains(actual) ? tramos[actual] : nil }
    var tramoSiguiente: Tramo? { tramos.indices.contains(actual + 1) ? tramos[actual + 1] : nil }

    func silenciar() {
        voz.toggle()
        if !voz { locutor.stopSpeaking(at: .immediate) }
    }

    private func decir(_ texto: String) {
        guard voz else { return }
        locutor.stopSpeaking(at: .immediate)
        let u = AVSpeechUtterance(string: texto)
        u.voice = AVSpeechSynthesisVoice(language: "es-ES")
        u.volume = 1
        locutor.speak(u)
    }
}
