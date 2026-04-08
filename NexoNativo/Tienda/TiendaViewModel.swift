import Foundation
import FirebaseFirestore
internal import Combine

@MainActor
class TiendaViewModel: ObservableObject {
    @Published var productos: [Producto] = []
    private let db = Firestore.firestore()
    
    func escucharProductos() {
        // Esto crea una conexión en vivo. Si un artesano sube algo, aparece instantáneamente.
        db.collection("productos")
            .order(by: "fechaCreacion", descending: true)
            .addSnapshotListener { querySnapshot, error in
                guard let documentos = querySnapshot?.documents else {
                    print("Error obteniendo productos: \(error?.localizedDescription ?? "")")
                    return
                }
                
                self.productos = documentos.compactMap { documento -> Producto? in
                    try? documento.data(as: Producto.self)
                }
            }
    }
}