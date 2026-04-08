import Foundation
import FirebaseFirestore
import FirebaseAuth

class DatabaseManager {
    private let db = Firestore.firestore()
    
    func guardarProducto(producto: Producto) async throws {
        let coleccion = db.collection("productos")
        do {
            try coleccion.document().setData(from: producto)
            print("✅ Producto guardado como una joya")
        } catch {
            print("❌ Error al guardar producto: \(error.localizedDescription)")
            throw error
        }
    }
}