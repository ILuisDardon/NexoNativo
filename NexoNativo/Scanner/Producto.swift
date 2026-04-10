//
//  Producto.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 09/04/26.
//


import Foundation
import FirebaseFirestore


struct Producto: Identifiable, Codable {
    @DocumentID var id: String?
    var vendorID: String
    var nombre: String
    var categoriaEscaneada: String
    var precio: Double
    var stock: Int 
    var atributosDinamicos: [String: String]
    var fechaCreacion: Date
    var imagenURL: String?
}
