//
//  PlantillaProductoIA.swift
//  NexoNativo
//
//  Created by ADMIN UNACH on 09/04/26.
//


import Foundation
import FoundationModels
import SwiftUI

@Generable
struct PlantillaProductoIA {
    @Guide(description: "Lista de 4 características físicas clave que definen a este producto (ej: Color, Talla, Material, Medidas).")
    var camposRequeridos: [String]
    
    @Guide(description: "Precio justo sugerido en MXN para un producto artesanal de esta categoría.")
    var precioSugerido: Double
}

@MainActor
class ProductAIManager: ObservableObject {
    @Published var isGenerating = false
    @Published var camposGenerados: [String] = []
    @Published var precioSugerido: Double = 0.0
    
    func generarCampos(para categoria: String) async {
        self.isGenerating = true
        
        guard SystemLanguageModel.default.availability == .available else {
            // Respaldo por si la IA falla
            self.camposGenerados = ["Material", "Color", "Peso"]
            self.precioSugerido = 500.0
            self.isGenerating = false
            return
        }
        
        do {
            let prompt = """
            Eres un tasador experto de productos artesanales en México. 
            El usuario va a vender un objeto de categoría: '\(categoria)'.
            Genera los campos necesarios para su ficha técnica y un precio sugerido de venta B2B.
            """
            
            let session = LanguageModelSession()
            let respuesta = try await session.respond(to: prompt, generating: PlantillaProductoIA.self)
            
            self.camposGenerados = respuesta.content.camposRequeridos
            self.precioSugerido = respuesta.content.precioSugerido
            self.isGenerating = false
            
        } catch {
            print("❌ Error IA: \(error)")
            self.camposGenerados = ["Material", "Dimensiones", "Color"]
            self.isGenerating = false
        }
    }
}