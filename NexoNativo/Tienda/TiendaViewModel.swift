//
//  TiendaViewModel.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 09/04/26.
//


import Foundation
import FirebaseFirestore
internal import Combine

@MainActor
class TiendaViewModel: ObservableObject {
    @Published var productos: [Producto] = []
    @Published var productosFiltrados: [Producto] = []
    @Published var categoriaSeleccionada: String = "Todos"
    
    private let db = Firestore.firestore()
    
    let categorias = ["Todos", "Textiles", "Cerámica", "Madera", "Joyas", "Decoración", "Otros"]
    
    func escucharProductos() {
        db.collection("productos")
            .order(by: "fechaCreacion", descending: true)
            .addSnapshotListener { querySnapshot, _ in
                guard let documentos = querySnapshot?.documents else { return }
                
                self.productos = documentos.compactMap { try? $0.data(as: Producto.self) }
                self.filtrar()
            }
    }
    
    func filtrar() {
        if categoriaSeleccionada == "Todos" {
            productosFiltrados = productos
        } else {
            productosFiltrados = productos.filter { $0.categoriaEscaneada.localizedCaseInsensitiveContains(categoriaSeleccionada) }
        }
    }
}
