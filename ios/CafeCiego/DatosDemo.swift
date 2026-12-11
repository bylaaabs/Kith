import Foundation

/// Datos inventados para la primera build. Se cambian por los del servidor (motor + dataset + Nova).
enum DatosDemo {
    static let perfiles: [PerfilCiego] = [
        PerfilCiego(
            id: "demo-1",
            area: "Producto · fintech",
            seniority: "Senior, 9 años",
            busca: "Diseñadores que hayan llevado una app de pagos de cero a lanzamiento",
            ofrece: "Revisar tu portfolio y presentarte a dos equipos que están contratando",
            porque: "Tú buscas entrar en producto y esta persona contrata perfiles como el tuyo este trimestre.",
            cita: "\"Prefiero que me pregunten algo concreto a que me pidan un café sin más\"",
            primeraPregunta: "¿Qué fue lo más difícil de lanzar vuestra primera versión?",
            nombre: "Lucía",
            rol: "Head of Product"
        ),
        PerfilCiego(
            id: "demo-2",
            area: "Arquitectura · hoteles",
            seniority: "Intermedio, 5 años",
            busca: "Pasar a project management en una constructora de Madrid",
            ofrece: "Contactos en tres estudios de interiorismo hotelero",
            porque: "Los dos habéis trabajado en reformas de hoteles y él quiere el salto que tú ya diste.",
            cita: "\"Contesto si me llega de parte de alguien o con una pregunta clara\"",
            primeraPregunta: "¿Qué te llevó a dejar el estudio por la obra?",
            nombre: "Marcos",
            rol: "Arquitecto técnico"
        ),
        PerfilCiego(
            id: "demo-3",
            area: "Datos · salud",
            seniority: "Senior, 12 años",
            busca: "Cofundador técnico para un piloto con dos clínicas",
            ofrece: "Mentoría en ventas a hospitales privados",
            porque: "Buscas tu primer cliente en salud y esta persona ya vende a clínicas.",
            cita: "\"Solo quedo si sé de antemano para qué\"",
            primeraPregunta: "¿Cómo conseguisteis la primera clínica?",
            nombre: "Inés",
            rol: "CEO"
        ),
    ]

    /// El local destacado es el que paga por posicionarse: siempre sale primero.
    static let locales: [Local] = [
        Local(id: "l1", nombre: "Café del Barrio", barrio: "Chamberí", minutosAndando: 6, destacado: true),
        Local(id: "l2", nombre: "La Tostadora", barrio: "Malasaña", minutosAndando: 11, destacado: false),
        Local(id: "l3", nombre: "Grano Norte", barrio: "Tetuán", minutosAndando: 14, destacado: false),
    ]

    static let horas = ["Hoy 18:30", "Mañana 09:00", "Mañana 13:30"]
}
