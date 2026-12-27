// Guía por canción. en = segundo de la canción en que empieza el cambio.
struct Paso: Codable {
    let en: Double
    let esfuerzo: Int
    let rpm: String
    let accion: String
    let frase: String
}

struct ClaseGuiada: Codable {
    let lista: String
    let orden: [String]?
    let canciones: [GuiaCancion]
}

struct GuiaCancion: Codable {
    let titulo: String
    var desde: Double? = nil
    var hasta: Double? = nil
    var ritmo: Double? = nil
    let pasos: [Paso]
}

let guia: [GuiaCancion] = [
    GuiaCancion(titulo: "Home To You", pasos: [
        Paso(en: 0, esfuerzo: 3, rpm: "80-90", accion: "Sentado, suave", frase: "Bienvenidos. Resistencia suave, suelta los hombros y respira."),
        Paso(en: 120, esfuerzo: 4, rpm: "80-90", accion: "Sentado, coge ritmo", frase: "Un toque de resistencia. Pedaleo redondo.")
    ]),
    GuiaCancion(titulo: "LET ME BE", pasos: [
        Paso(en: 0, esfuerzo: 4, rpm: "90-100", accion: "Sentado, más ágil", frase: "Acelera un poco las piernas, sin rebotar."),
        Paso(en: 95, esfuerzo: 5, rpm: "90-100", accion: "Suma resistencia", frase: "Un punto más de resistencia. Terminamos de calentar.")
    ]),
    GuiaCancion(titulo: "Feel The Fire", pasos: [
        Paso(en: 0, esfuerzo: 6, rpm: "90-100", accion: "Llano rápido", frase: "Entramos en el llano. Ritmo constante y abdomen firme."),
        Paso(en: 130, esfuerzo: 6, rpm: "90-100", accion: "Mantén el llano", frase: "Mantén el ritmo. Hombros lejos de las orejas.")
    ]),
    GuiaCancion(titulo: "Can't Stop Us", pasos: [
        Paso(en: 0, esfuerzo: 6, rpm: "90-100", accion: "Llano rápido", frase: "Seguimos en llano. Vienen tres sprints."),
        Paso(en: 90, esfuerzo: 8, rpm: "100-105", accion: "Sprint 1 de 3", frase: "¡Acelera! Treinta segundos."),
        Paso(en: 120, esfuerzo: 6, rpm: "90-95", accion: "Recupera pedaleando", frase: "Recupera sin parar las piernas."),
        Paso(en: 210, esfuerzo: 8, rpm: "100-105", accion: "Sprint 2 de 3", frase: "¡Segundo sprint! Vamos."),
        Paso(en: 240, esfuerzo: 6, rpm: "90-95", accion: "Recupera pedaleando", frase: "Baja el ritmo y respira."),
        Paso(en: 330, esfuerzo: 8, rpm: "100-105", accion: "Sprint 3 de 3", frase: "¡Último sprint del bloque!"),
        Paso(en: 360, esfuerzo: 6, rpm: "90-95", accion: "Recupera pedaleando", frase: "Muy bien. Suelta poco a poco.")
    ]),
    GuiaCancion(titulo: "Hymn for the Weekend", pasos: [
        Paso(en: 0, esfuerzo: 5, rpm: "80-90", accion: "Recupera y bebe", frase: "Quita resistencia, bebe agua y disfruta."),
        Paso(en: 120, esfuerzo: 5, rpm: "80-90", accion: "Prepárate", frase: "Recoloca las manos. Ahora trabajamos la posición.")
    ]),
    GuiaCancion(titulo: "Tactical Training", pasos: [
        Paso(en: 0, esfuerzo: 6, rpm: "80-90", accion: "Sentado", frase: "Añade resistencia. Cambiamos cada treinta segundos."),
        Paso(en: 30, esfuerzo: 6, rpm: "80-90", accion: "De pie", frase: "Arriba. Peso en las piernas, no en las manos."),
        Paso(en: 60, esfuerzo: 6, rpm: "80-90", accion: "Sentado", frase: "Abajo, con control."),
        Paso(en: 90, esfuerzo: 6, rpm: "80-90", accion: "De pie", frase: "Arriba otra vez."),
        Paso(en: 120, esfuerzo: 6, rpm: "80-90", accion: "Sentado", frase: "Abajo. Se acerca la montaña.")
    ]),
    GuiaCancion(titulo: "Touch The Fire", pasos: [
        Paso(en: 0, esfuerzo: 7, rpm: "75-80", accion: "Montaña, sentado", frase: "Empieza la montaña. Sube la resistencia."),
        Paso(en: 90, esfuerzo: 7, rpm: "70-80", accion: "Un punto más", frase: "Un punto más de resistencia. Mantén la cadencia."),
        Paso(en: 180, esfuerzo: 7, rpm: "70-75", accion: "Otro punto más", frase: "Otro punto. Empuja y tira."),
        Paso(en: 260, esfuerzo: 7, rpm: "70-75", accion: "Aguanta sentado", frase: "Aguanta. Pronto nos levantamos.")
    ]),
    GuiaCancion(titulo: "The Spark Inside", pasos: [
        Paso(en: 0, esfuerzo: 8, rpm: "60-70", accion: "De pie, escala", frase: "Arriba. Resistencia alta y paso firme."),
        Paso(en: 60, esfuerzo: 8, rpm: "65-75", accion: "Sentado", frase: "Abajo, sin quitar resistencia."),
        Paso(en: 120, esfuerzo: 8, rpm: "60-70", accion: "De pie, escala", frase: "Arriba otra vez. Cadera atrás."),
        Paso(en: 180, esfuerzo: 8, rpm: "65-75", accion: "Sentado", frase: "Sentados hasta el final de la canción.")
    ]),
    GuiaCancion(titulo: "Desert Chant", pasos: [
        Paso(en: 0, esfuerzo: 5, rpm: "70", accion: "Respira, sentado", frase: "Quita resistencia. Respira y bebe."),
        Paso(en: 90, esfuerzo: 5, rpm: "70", accion: "Mira la cumbre", frase: "Concéntrate. Queda la cumbre.")
    ]),
    GuiaCancion(titulo: "Time", pasos: [
        Paso(en: 0, esfuerzo: 7, rpm: "70-75", accion: "Sube, sentado", frase: "Vuelve la resistencia. La cima está ahí."),
        Paso(en: 75, esfuerzo: 8, rpm: "65-75", accion: "Más resistencia", frase: "Un punto más. No pierdas el ritmo."),
        Paso(en: 145, esfuerzo: 9, rpm: "60-70", accion: "De pie, a la cumbre", frase: "¡Arriba! Hasta la cumbre.")
    ]),
    GuiaCancion(titulo: "A Sky Full of Stars", pasos: [
        Paso(en: 0, esfuerzo: 6, rpm: "90", accion: "Suelta y prepárate", frase: "Baja resistencia. Cinco sprints de treinta segundos."),
        Paso(en: 30, esfuerzo: 9, rpm: "100-110", accion: "Sprint 1 de 5", frase: "¡Ahora! Con resistencia, sin rebotar."),
        Paso(en: 60, esfuerzo: 6, rpm: "90", accion: "Recupera", frase: "Recupera."),
        Paso(en: 90, esfuerzo: 9, rpm: "100-110", accion: "Sprint 2 de 5", frase: "¡Vamos, segundo!"),
        Paso(en: 120, esfuerzo: 6, rpm: "90", accion: "Recupera", frase: "Suelta y respira."),
        Paso(en: 150, esfuerzo: 9, rpm: "100-110", accion: "Sprint 3 de 5", frase: "¡Tercero! Mitad del trabajo."),
        Paso(en: 180, esfuerzo: 6, rpm: "90", accion: "Recupera", frase: "Recupera."),
        Paso(en: 210, esfuerzo: 9, rpm: "100-110", accion: "Sprint 4 de 5", frase: "¡Cuarto! Mantén la técnica."),
        Paso(en: 240, esfuerzo: 6, rpm: "90", accion: "Recupera", frase: "Respira. Solo queda uno."),
        Paso(en: 270, esfuerzo: 9, rpm: "100-110", accion: "Sprint 5 de 5", frase: "¡El último! Todo lo que tengas.")
    ]),
    GuiaCancion(titulo: "destroyer of worlds", pasos: [
        Paso(en: 0, esfuerzo: 7, rpm: "80-90", accion: "Encuentra tu ritmo", frase: "Último tema fuerte. Coge aire y ritmo."),
        Paso(en: 45, esfuerzo: 8, rpm: "80-90", accion: "Esfuerzo sostenido", frase: "Suma resistencia. Quien lo necesite, que baje un punto."),
        Paso(en: 165, esfuerzo: 9, rpm: "80-90", accion: "Final épico", frase: "¡Final! A tu nivel, pero sin parar.")
    ]),
    GuiaCancion(titulo: "Free", pasos: [
        Paso(en: 0, esfuerzo: 3, rpm: "70-80", accion: "Vuelta a la calma", frase: "Quita resistencia. Respira hondo."),
        Paso(en: 120, esfuerzo: 2, rpm: "60-70", accion: "Muy suave", frase: "Piernas sueltas. Gran trabajo, equipo."),
        Paso(en: 195, esfuerzo: 2, rpm: "60", accion: "Frena despacio", frase: "Frena poco a poco. Al bajar, estiramos juntos.")
    ]),
]
