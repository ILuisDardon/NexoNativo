import Foundation
import FirebaseFirestore

struct Producto: Identifiable, Codable {
    @DocumentID var id: String?
    var vendorID: String
    var nombre: String
    var categoriaEscaneada: String
    var precio: Double
    var atributosDinamicos: [String: String] // Aquí vivirá la magia de la IA
    var fechaCreacion: Date
    // Nota: Por ahora no subiremos la foto real a Storage para no complicar el flujo hoy, 
    // pero dejamos el espacio preparado.
    var imagenURL: String? 
}