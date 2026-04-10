//
//  DatabaseManager.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 09/04/26.
//

import Foundation
import FirebaseFirestore
import FirebaseStorage
import UIKit

class DatabaseManager {
    private let db = Firestore.firestore()
    private let storage = Storage.storage()
    
    func subirImagen(foto: UIImage) async throws -> String {
        guard let imageData = foto.jpegData(compressionQuality: 0.6) else {
            throw URLError(.cannotDecodeRawData)
        }
        
        let nombreArchivo = UUID().uuidString + ".jpg"
        let ref = storage.reference().child("productos/\(nombreArchivo)")
        
        let metadata = StorageMetadata()
        metadata.contentType = "image/jpeg"
        
        _ = try await ref.putDataAsync(imageData, metadata: metadata)
        let url = try await ref.downloadURL()
        
        return url.absoluteString
    }
    
    func guardarProducto(producto: Producto) async throws {
        let coleccion = db.collection("productos")
        do {
            try coleccion.document().setData(from: producto)
            print("✅ Producto guardado con éxito")
        } catch {
            print("❌ Error al guardar producto: \(error.localizedDescription)")
            throw error
        }
    }
    
    
    func subirFotoPerfil(uid: String, foto: UIImage) async throws -> String {
        guard let imageData = foto.jpegData(compressionQuality: 0.5) else {
            throw URLError(.cannotDecodeRawData)
        }
        
        let ref = storage.reference().child("perfiles/\(uid).jpg")
        
        let metadata = StorageMetadata()
        metadata.contentType = "image/jpeg"
        
        _ = try await ref.putDataAsync(imageData, metadata: metadata)
        let url = try await ref.downloadURL()
        
        try await db.collection("users").document(uid).updateData([
            "profileImageURL": url.absoluteString
        ])
        
        return url.absoluteString
    }
    
    
    func registrarVista(productoID: String) {
        let ref = db.collection("productos").document(productoID)
        ref.updateData([
            "vistas": FieldValue.increment(Int64(1))
        ])
    }
    
        func procesarCompraSegura(producto: Producto, compradorID: String) async throws {
            guard let productoID = producto.id else { throw URLError(.badURL) }
            
            let productoRef = db.collection("productos").document(productoID)
            let pedidoRef = db.collection("pedidos").document()
            
            _ = try await db.runTransaction { (transaction, errorPointer) -> Any? in
                let productoSnapshot: DocumentSnapshot
                do {
                    try productoSnapshot = transaction.getDocument(productoRef)
                } catch let fetchError as NSError {
                    errorPointer?.pointee = fetchError
                    return nil
                }
                
                guard let stockActual = productoSnapshot.data()?["stock"] as? Int, stockActual > 0 else {
                    let error = NSError(domain: "AppErrorDomain", code: -1, userInfo: [NSLocalizedDescriptionKey: "Producto Agotado"])
                    errorPointer?.pointee = error
                    return nil
                }
                
                transaction.updateData(["stock": stockActual - 1], forDocument: productoRef)
                
                let nuevoPedido: [String: Any] = [
                    "id": pedidoRef.documentID,
                    "compradorID": compradorID,
                    "productoID": productoID,
                    "vendedorID": producto.vendorID,
                    "nombreProducto": producto.nombre,
                    "precio": producto.precio,
                    "imagenURL": producto.imagenURL ?? "",
                    "fechaCompra": FieldValue.serverTimestamp(),
                    "estado": "Pagado y Procesando"
                ]
                transaction.setData(nuevoPedido, forDocument: pedidoRef)
                
                return nil
            }
        }
}
