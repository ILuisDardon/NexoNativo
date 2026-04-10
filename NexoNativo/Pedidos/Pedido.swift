//
//  Pedido.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 09/04/26.
//


import Foundation
import FirebaseFirestore
import FirebaseAuth
internal import Combine

// 1. EL MODELO DE DATOS
struct Pedido: Identifiable, Codable {
    @DocumentID var id: String?
    var compradorID: String
    var productoID: String
    var vendedorID: String
    var nombreProducto: String
    var precio: Double
    var imagenURL: String
    var fechaCompra: Date
    var estado: String
}

// 2. EL CEREBRO
@MainActor
class PedidosViewModel: ObservableObject {
    @Published var misPedidos: [Pedido] = []
    @Published var isLoading = true
    
    private let db = Firestore.firestore()
    
    func escucharMisPedidos() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        db.collection("pedidos")
            .whereField("compradorID", isEqualTo: uid)
            .order(by: "fechaCompra", descending: true)
            .addSnapshotListener { querySnapshot, error in
                self.isLoading = false
                guard let documentos = querySnapshot?.documents else {
                    print("Error cargando pedidos: \(error?.localizedDescription ?? "")")
                    return
                }
                
                self.misPedidos = documentos.compactMap { try? $0.data(as: Pedido.self) }
            }
    }
}
